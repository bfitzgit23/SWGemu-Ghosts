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
    "object/tangible/wearables/robe/shared_robe_revan.iff",
    "object/tangible/tcg/series8/shared_wearable_revan_cape.iff",
] + [
    "object/tangible/wearables/armor/mandalorian/shared_armor_revan_%s_%s_r01.iff" % (faction, hood)
    for faction in ("sith", "jedi") for hood in ("hup", "hdn")
] + [
    "appearance/robe_jedi_revan_s05_m.sat",
    "appearance/cape_tcg_revan_m.sat",
    "appearance/mesh/cape_tcg_revan_m.lmg",
    "shader/cape_tcg_revan_sm_as8.sht",
    "shader/cape_tcg_revan_asc14.sht",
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
    shadowing = []
    for prio, name in sorted(mounts.items(), reverse=True):
        if prio <= 86:
            break
        path = TRE / name
        if not path.exists():
            path = ROOT / "bin" / name
        if path.exists() and "datatables/appearance/appearance_table.iff" in read(str(path))["files"]:
            shadowing.append("%s (%d)" % (name, prio))
    check(not shadowing, "no TRE above R01 shadows appearance_table.iff%s" % (": " + ", ".join(shadowing) if shadowing else ""))
    table = archive["files"].get("datatables/appearance/appearance_table.iff", b"")
    variants = ("sith_hup", "sith_hdn", "jedi_hup", "jedi_hdn")
    keys = [("shared_armor_revan_%s_r01" % v).encode("latin1") for v in variants]
    check(len(table) > 0 and all(k in table for k in keys) and table.count(b"shared_armor_revan_") == 4,
          "R01 appearance table has all four Revan keys")
    check(table.count(b"armor_revan_") == 60,
          "R01 appearance table has 56 Revan .sat entries (armor_revan_ count %d)" % table.count(b"armor_revan_"))
    missing = [name for name in FILES if name not in archive["files"]]
    check(not missing, "merged R01 contains both tables, helmet/robe/cape IFFs and three STFs")
    check(archive["count"] == 194, "merged R01 has 194 entries (got %d)" % archive["count"])
    for variant in ("sith_hup", "sith_hdn", "jedi_hup", "jedi_hdn"):
        path = "object/tangible/wearables/armor/mandalorian/shared_armor_revan_%s_r01.iff" % variant
        data = archive["files"].get(path, b"")
        key = ("appearanceFilename\0\x01shared_armor_revan_%s_r01\0" % variant).encode("latin1")
        old_sat = ("appearance/armor_revan_%s_r01_" % variant).encode("latin1")
        check(key in data and old_sat not in data,
              "shared %s uses the appearance table key" % variant)
    robe = archive["files"]["object/tangible/wearables/robe/shared_robe_revan.iff"]
    check(b"appearanceFilename\0\x01appearance/robe_jedi_revan_s05_m.sat\0" in robe,
          "robe uses the existing male .sat")
    cape = archive["files"]["object/tangible/tcg/series8/shared_wearable_revan_cape.iff"]
    check(b"appearanceFilename\0\x01appearance/cape_tcg_revan_m.sat\0" in cape,
          "cape uses the Revan .sat")

    helmet_sats = [n for n in archive["files"]
                   if n.startswith("appearance/armor_revan_") and n.endswith(".sat")]
    check(len(helmet_sats) == 56,
          "R01 bundles all 56 helmet .sat files (got %d)" % len(helmet_sats))

    ghosts6 = read(str(TRE / "ghosts6.tre"))
    ghosts1 = read(str(TRE / "ghosts1.tre"))
    robe_lmg = "appearance/mesh/robe_jedi_revan_s05_m.lmg"
    robe_sht = "shader/jedi_robe_revan_robe_asb14.sht"
    check(robe_lmg in ghosts6["files"], "robe .lmg present in ghosts6")
    check(robe_sht in ghosts6["files"], "robe .sht present in ghosts6")
    check(b"robe_jedi_revan_s05_m_l0.mgn" in ghosts6["files"].get(robe_lmg, b""),
          "robe .lmg references the real .mgn")
    check(b"cape_tcg_revan_m_l0.mgn" in archive["files"].get("appearance/mesh/cape_tcg_revan_m.lmg", b""),
          "cape .lmg references the real .mgn")
    check(b"cape_tcg_revan_m_l0.mgn" in ghosts1["files"].get("appearance/mesh/cape_tcg_revan_m_l0.mgn", b"") or
          "appearance/mesh/cape_tcg_revan_m_l0.mgn" in ghosts1["files"],
          "cape .mgn present in ghosts1")
    for dds in ("texture/cape_tcg_revan.dds", "texture/cape_tcg_revan_cn.dds", "texture/cape_tcg_revan_sm.dds"):
        check(dds in ghosts1["files"], "%s present in ghosts1" % dds)
    check(b"texture/cape_tcg_revan" in archive["files"].get("shader/cape_tcg_revan_sm_as8.sht", b""),
          "cape shader references the real .dds")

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
