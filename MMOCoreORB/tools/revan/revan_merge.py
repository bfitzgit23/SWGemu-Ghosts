#!/usr/bin/env python3
"""Build a live-safe Revan R01 TRE.

The package's R01 tables were built against a Test Centre client where the
template CRC table came from Booster's archive.  The live client (and server)
resolve misc/object_template_crc_string_table.iff from ghosts10.tre and
datatables/appearance/appearance_table.iff from mtg_patch_013_configurable_02.tre.
Mounting R01 unmodified would shadow those tables, so this script takes the live
tables and adds only the Revan rows from R01, then rebuilds R01 around them.
"""
import hashlib
import struct
from pathlib import Path

from datatable_tool import DataTable
from iff_tool import Chunk, parse, serialize
from tre_tool import build, read

WORK = Path("/home/bossman/revan-work")
ADMIN = Path("/home/bossman/revan-admin")
CRC_NAME = "misc/object_template_crc_string_table.iff"
APP_NAME = "datatables/appearance/appearance_table.iff"


def cstb_chunks(path):
    tree = parse(Path(path).read_bytes())[0]
    return {c.id.decode(): c.data for c in tree.children[0].children}


def cstb_entries(chunks):
    stng = chunks["STNG"]
    n = struct.unpack("<I", chunks["DATA"])[0]
    crct = struct.unpack("<%dI" % n, chunks["CRCT"])
    strt = struct.unpack("<%dI" % n, chunks["STRT"])
    out = []
    for i in range(n):
        start = strt[i]
        end = stng.index(b"\0", start)
        out.append((crct[i], stng[start:end].decode("latin1")))
    return out


def build_cstb(entries):
    entries = sorted(entries)
    if len({h for h, _ in entries}) != len(entries):
        raise SystemExit("duplicate hash in merged CRC table")
    stng = bytearray()
    strt = []
    crct = []
    for h, s in entries:
        strt.append(len(stng))
        crct.append(h)
        stng += s.encode("latin1") + b"\0"
    data = struct.pack("<I", len(entries))
    chunks = [
        Chunk(b"DATA", data),
        Chunk(b"CRCT", struct.pack("<%dI" % len(crct), *crct)),
        Chunk(b"STRT", struct.pack("<%dI" % len(strt), *strt)),
        Chunk(b"STNG", bytes(stng)),
    ]
    return serialize([Chunk(b"FORM", None, b"CSTB", [Chunk(b"FORM", None, b"0000", chunks)])])


def main():
    live_crc = cstb_chunks(WORK / "live_object_template_crc_string_table.iff")
    r01_crc = cstb_chunks(WORK / "r01_object_template_crc_string_table.iff")
    live_entries = cstb_entries(live_crc)
    r01_entries = cstb_entries(r01_crc)
    live_strings = {s for _, s in live_entries}
    revan = [
        (h, s)
        for h, s in r01_entries
        if s not in live_strings and "armor_revan_" in s
    ]
    if len(revan) != 4:
        raise SystemExit("expected 4 Revan strings, got %d" % len(revan))
    merged_crc = build_cstb(live_entries + revan)

    live_dt = DataTable((WORK / "live_appearance_table.iff").read_bytes())
    r01_dt = DataTable((WORK / "r01_appearance_table.iff").read_bytes())
    if live_dt.cols != r01_dt.cols or live_dt.types != r01_dt.types:
        raise SystemExit("appearance schemas differ")
    live_names = {live_dt.get(r, live_dt.cols[0]) for r in live_dt.rows}
    added_rows = []
    for row in r01_dt.rows:
        name = r01_dt.get(row, r01_dt.cols[0])
        if name not in live_names:
            if "revan" not in name.lower():
                raise SystemExit("unexpected non-Revan appearance row %r" % name)
            added_rows.append(list(row))
    if len(added_rows) != 4:
        raise SystemExit("expected 4 Revan appearance rows, got %d" % len(added_rows))
    live_dt.rows.extend(added_rows)
    merged_app = live_dt.rebuild()

    out_crc = WORK / "merged_object_template_crc_string_table.iff"
    out_app = WORK / "merged_appearance_table.iff"
    out_crc.write_bytes(merged_crc)
    out_app.write_bytes(merged_app)

    r01_path = ADMIN / "client" / "ghosts_revan_helmets_loot_r01.tre"
    r01 = read(r01_path)
    names = list(r01["names"])
    if len(names) != r01["count"] or len(names) != len(set(names)):
        raise SystemExit("R01 name table mismatch")
    files = dict(r01["files"])
    files[CRC_NAME] = merged_crc
    files[APP_NAME] = merged_app
    tre = build([(n, files[n]) for n in names])
    out_tre = WORK / "ghosts_revan_helmets_live_r01.tre"
    out_tre.write_bytes(tre)

    # verification
    check = read(out_tre)
    if check["count"] != r01["count"] or len(check["files"]) != r01["count"]:
        raise SystemExit("built TRE entry count mismatch")
    for name in names:
        if name in (CRC_NAME, APP_NAME):
            continue
        if check["files"][name] != r01["files"][name]:
            raise SystemExit("built TRE altered %s" % name)
    if check["files"][CRC_NAME] != merged_crc or check["files"][APP_NAME] != merged_app:
        raise SystemExit("built TRE tables mismatch")

    got = cstb_entries(cstb_chunks(out_crc))
    if got != sorted(cstb_entries(live_crc) + revan):
        raise SystemExit("merged CRC table round-trip mismatch")
    app2 = DataTable(merged_app)
    if len(app2.rows) != len(live_dt.rows):
        raise SystemExit("merged appearance row count mismatch")

    md5 = hashlib.md5(tre).hexdigest()
    sha = hashlib.sha256(tre).hexdigest()
    print("built", out_tre.name, "entries", check["count"], "bytes", len(tre))
    print("md5", md5)
    print("sha256", sha)
    print("crc table strings", len(got), "appearance rows", len(app2.rows))
    print("revan strings added:")
    for h, s in revan:
        print("  ", h, s)
    print("revan appearance rows:")
    for row in added_rows:
        print("  ", r01_dt.get(row, r01_dt.cols[0]))


if __name__ == "__main__":
    main()
