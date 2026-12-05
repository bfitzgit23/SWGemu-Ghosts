#!/usr/bin/env python3
"""Publish the Revan client TREs, mount order and launcher manifest entry."""
import hashlib
import json
import shutil
import time
from pathlib import Path

TRE = Path("/var/www/html/tre")
R09 = Path("/home/bossman/revan-admin/client/ghosts_revan_full_visor_and_paint_r09_test.tre")
R01 = Path("/home/bossman/revan-work/ghosts_revan_helmets_live_r01.tre")
R09_NAME = R09.name
R01_NAME = R01.name
BASE_URL = "https://212.28.185.14.sslip.io/tre/"
STAMP = time.strftime("%Y%m%d-%H%M%S")


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main():
    cfg_path = TRE / "swgemu_live.cfg"
    man_path = TRE / "required-files.json"
    shutil.copy2(cfg_path, cfg_path.with_name(cfg_path.name + ".bak-revan-" + STAMP))
    shutil.copy2(man_path, man_path.with_name(man_path.name + ".bak-revan-" + STAMP))

    for src in (R09, R01):
        dst = TRE / src.name
        shutil.copy2(src, dst)
        dst.chmod(0o644)
        print("published", dst.name, dst.stat().st_size, md5(dst))

    text = cfg_path.read_bytes().decode("latin1")
    mounts = (
        "searchTree_00_87=" + R09_NAME + "\r\n"
        "searchTree_00_86=" + R01_NAME + "\r\n"
    )
    if mounts in text:
        print("cfg mounts already present")
    else:
        if R01_NAME in text or R09_NAME in text:
            raise SystemExit("Revan TREs mounted at unexpected text")
        marker = "maxSearchPriority=90\r\n"
        if marker not in text:
            raise SystemExit("maxSearchPriority marker missing")
        text = text.replace(marker, marker + mounts, 1)
        cfg_path.write_bytes(text.encode("latin1"))
        print("cfg updated", cfg_path.stat().st_size, md5(cfg_path))

    data = json.loads(man_path.read_text(encoding="utf-8"))
    by_name = {e["name"]: e for e in data}
    for src in (R09, R01):
        entry = by_name.get(src.name)
        if entry is None:
            entry = {"name": src.name, "url": BASE_URL + src.name}
            data.append(entry)
        entry["url"] = BASE_URL + src.name
        entry["md5"] = md5(src)
        entry["size"] = src.stat().st_size
    cfg_entry = by_name["swgemu_live.cfg"]
    cfg_entry["md5"] = md5(cfg_path)
    cfg_entry["size"] = cfg_path.stat().st_size
    man_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print("manifest updated", man_path.stat().st_size, "entries", len(data))

    # verification
    cfg = cfg_path.read_bytes().decode("latin1")
    import re
    rows = [(int(n), f) for n, f in re.findall(r"(?im)^searchTree_00_(-?\d+)[ \t]*=[ \t]*(\S+)", cfg)]
    keys = [n for n, _ in rows]
    if len(keys) != len(set(keys)):
        raise SystemExit("duplicate priorities")
    maxp = int(re.search(r"(?im)^maxSearchPriority[ \t]*=[ \t]*(\d+)", cfg).group(1))
    if max(keys) > maxp:
        raise SystemExit("priority exceeds maxSearchPriority")
    order = {f.lower(): n for n, f in rows}
    if not (order[R09_NAME.lower()] > order[R01_NAME.lower()]):
        raise SystemExit("R09 must load above R01")
    if order[R01_NAME.lower()] <= 76 or order[R09_NAME.lower()] <= 76:
        raise SystemExit("Revan TREs must load above ghosts10")
    if order[R01_NAME.lower()] <= 57:
        raise SystemExit("Revan TREs must load above mtg_patch_013")
    if order[R01_NAME.lower()] != 86 or order[R09_NAME.lower()] != 87:
        raise SystemExit("unexpected priorities")
    manifest = json.loads(man_path.read_text(encoding="utf-8"))
    for name in ("swgemu_live.cfg", R09_NAME, R01_NAME):
        e = next(x for x in manifest if x["name"] == name)
        p = TRE / name
        if e["md5"] != md5(p) or e["size"] != p.stat().st_size:
            raise SystemExit("manifest mismatch for " + name)
    print("cfg order: R09", order[R09_NAME.lower()], "> R01", order[R01_NAME.lower()], "> ghosts10 76")
    print("OK")


if __name__ == "__main__":
    main()
