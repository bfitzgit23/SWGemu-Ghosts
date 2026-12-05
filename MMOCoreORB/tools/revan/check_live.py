#!/usr/bin/env python3
"""Post-deploy check for the Revan helmets (live server + client tree).

Run on the live server:

    cd /home/bossman/Desktop/SWGemu-Ghosts/MMOCoreORB
    python3 tools/revan/check_live.py

Exits 1 if the server TreFiles mount, the client mount order, the published
archive/manifest hashes or the service state are wrong.
"""
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tre_tool import read

ROOT = Path("/home/bossman/Desktop/SWGemu-Ghosts/MMOCoreORB")
TRE = Path("/var/www/html/tre")
R01 = "ghosts_revan_helmets_live_r01.tre"
R09 = "ghosts_revan_full_visor_and_paint_r09_test.tre"
FILES = [
    "misc/object_template_crc_string_table.iff",
    "datatables/appearance/appearance_table.iff",
] + [
    "object/tangible/wearables/armor/mandalorian/shared_armor_revan_%s_%s_r01.iff" % (faction, hood)
    for faction in ("sith", "jedi") for hood in ("hup", "hdn")
] + [
    "string/en/revanhelm_%s.stf" % name for name in ("name", "detail", "lookat")
]

failures = []


def check(ok, message):
    print(("OK   " if ok else "FAIL ") + message)
    if not ok:
        failures.append(message)


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main():
    cfg = (ROOT / "bin/conf/config.lua").read_text()
    block = re.search(r"TreFiles\s*=\s*\{(.*?)\n\s*\}", cfg, re.S)
    names = re.findall(r'"([^"]+\.tre)"', block.group(1), re.I) if block else []
    check(bool(names) and names[0] == R01,
          "server TreFiles first is %s (got %s)" % (R01, names[0] if names else "none"))

    client = (TRE / "swgemu_live.cfg").read_bytes().decode("latin1")
    mounts = {int(n): f for n, f in re.findall(
        r"(?im)^searchTree_00_(-?\d+)[ \t]*=[ \t]*(\S+)", client)}
    check(mounts.get(87) == R09, "client mount 87 is %s" % R09)
    check(mounts.get(86) == R01, "client mount 86 is %s" % R01)
    check(mounts.get(76, "").lower() == "ghosts10.tre", "ghosts10 is at 76")
    check(mounts.get(57, "").lower().startswith("mtg_patch_013"), "mtg_patch_013 is at 57")

    manifest = {e["name"]: e for e in json.loads(
        (TRE / "required-files.json").read_text(encoding="utf-8"))}
    for name in (R01, R09, "swgemu_live.cfg"):
        path = TRE / name
        entry = manifest.get(name)
        check(entry is not None and path.exists() and
              entry.get("md5") == md5(path) and entry.get("size") == path.stat().st_size,
              "manifest md5/size match for %s" % name)

    archive = read(str(TRE / R01))
    missing = [name for name in FILES if name not in archive["files"]]
    check(not missing, "merged R01 contains both tables, four IFFs and three STFs")
    check(archive["count"] == 185, "merged R01 has 185 entries (got %d)" % archive["count"])

    active = subprocess.run(["systemctl", "--user", "is-active", "core3"],
                            capture_output=True, text=True)
    check(active.stdout.strip() == "active", "core3.service is active (got %r)" % active.stdout.strip())

    print()
    if failures:
        print("%d check(s) failed" % len(failures))
        return 1
    print("all Revan deployment checks passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
