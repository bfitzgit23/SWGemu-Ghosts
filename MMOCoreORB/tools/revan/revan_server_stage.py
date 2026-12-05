#!/usr/bin/env python3
"""Stage Revan server Lua registries and the server TRE mount."""
import re
import shutil
import time
from pathlib import Path

ROOT = Path("/home/bossman/Desktop/SWGemu-Ghosts/MMOCoreORB")
SCRIPTS = ROOT / "bin" / "scripts"
TRE = Path("/var/www/html/tre")
TRE_NAME = "ghosts_revan_helmets_live_r01.tre"
STAMP = time.strftime("%Y%m%d-%H%M%S")

REGISTRIES = [
    (
        SCRIPTS / "object/tangible/wearables/armor/mandalorian/serverobjects.lua",
        SCRIPTS / "object",
        [
            "includeFile(\"tangible/wearables/armor/mandalorian/armor_revan_sith_hup_r01.lua\")",
            "includeFile(\"tangible/wearables/armor/mandalorian/armor_revan_sith_hdn_r01.lua\")",
            "includeFile(\"tangible/wearables/armor/mandalorian/armor_revan_jedi_hup_r01.lua\")",
            "includeFile(\"tangible/wearables/armor/mandalorian/armor_revan_jedi_hdn_r01.lua\")",
        ],
    ),
    (
        SCRIPTS / "loot/items.lua",
        SCRIPTS / "loot",
        [
            "includeFile(\"items/armor/ghosts_revan_sith_hup.lua\")",
            "includeFile(\"items/armor/ghosts_revan_sith_hdn.lua\")",
            "includeFile(\"items/armor/ghosts_revan_jedi_hup.lua\")",
            "includeFile(\"items/armor/ghosts_revan_jedi_hdn.lua\")",
        ],
    ),
    (
        SCRIPTS / "loot/groups.lua",
        SCRIPTS / "loot",
        [
            "includeFile(\"groups/armor/ghosts_revan_helmets.lua\")",
            "includeFile(\"groups/armor/ghosts_revan_drop_sith_hup.lua\")",
            "includeFile(\"groups/armor/ghosts_revan_drop_sith_hdn.lua\")",
            "includeFile(\"groups/armor/ghosts_revan_drop_jedi_hup.lua\")",
            "includeFile(\"groups/armor/ghosts_revan_drop_jedi_hdn.lua\")",
        ],
    ),
]


def main():
    for path, base, includes in REGISTRIES:
        text = path.read_text(encoding="utf-8")
        missing = [line for line in includes if line not in text]
        if not missing:
            print("already registered", path.name)
            continue
        shutil.copy2(path, path.with_name(path.name + ".bak-revan-" + STAMP))
        for line in includes:
            target = line.split('"')[1]
            if not (base / target).is_file():
                raise SystemExit("missing include target " + target)
        if not text.endswith("\n"):
            text += "\n"
        text += "\n-- Revan helmets (co-dev drop R01).\n" + "\n".join(includes) + "\n"
        path.write_text(text, encoding="utf-8")
        print("registered", len(missing), "includes in", path)

    cfg_path = ROOT / "bin" / "conf" / "config.lua"
    cfg = cfg_path.read_text(encoding="utf-8")
    if TRE_NAME in cfg:
        raise SystemExit("server TRE already mounted")
    if 'TrePath = "/var/www/html/tre"' not in cfg:
        raise SystemExit("unexpected TrePath")
    if not (TRE / TRE_NAME).is_file():
        raise SystemExit("published TRE missing")
    shutil.copy2(cfg_path, cfg_path.with_name(cfg_path.name + ".bak-revan-" + STAMP))
    m = re.search(r"(?m)^(\s*)TreFiles\s*=\s*\{\s*\n", cfg)
    if m is None:
        raise SystemExit("TreFiles block not found")
    indent = m.group(1) + "\t"
    cfg = cfg[:m.end()] + indent + '"' + TRE_NAME + '",\n' + cfg[m.end():]
    cfg_path.write_text(cfg, encoding="utf-8")
    print("mounted", TRE_NAME, "first in TreFiles")

    # verification
    cfg = cfg_path.read_text(encoding="utf-8")
    block = re.search(r"TreFiles\s*=\s*\{(.*?)\n\s*\}", cfg, re.S).group(1)
    names = re.findall(r'"([^"]+\.tre)"', block, re.I)
    if names[0] != TRE_NAME:
        raise SystemExit("TRE is not first: " + names[0])
    if len(names) != len({n.lower() for n in names}):
        raise SystemExit("duplicate TRE mounts")
    if not (TRE / names[0]).is_file():
        raise SystemExit("mounted TRE missing on disk")
    print("TreFiles", len(names), "first", names[0])

    for path, _base, includes in REGISTRIES:
        text = path.read_text(encoding="utf-8")
        for line in includes:
            if text.count(line) != 1:
                raise SystemExit("include count wrong in " + path.name + ": " + line)
    print("registries verified")


if __name__ == "__main__":
    main()
