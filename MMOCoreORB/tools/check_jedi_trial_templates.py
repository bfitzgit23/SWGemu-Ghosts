#!/usr/bin/env python3
"""Assert every template the Jedi final-trial screenplay spawns is registered.

The phase-1 Revan clone once existed as a Lua file but was missing from
`thug/serverobjects.lua`; `spawnMobile` returned nil at runtime and the only
symptom was the Gatekeeper's "summoning failed" line. Run this after editing
the trial screenplays or the mobile registries:

    cd MMOCoreORB
    python3 tools/check_jedi_trial_templates.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MOBILE = ROOT / "bin/scripts/mobile"
SCREENPLAY = ROOT / "bin/scripts/screenplays/jedi/master_trial.lua"

# template name -> file path relative to bin/scripts/mobile
TEMPLATES = {
    "revan_clone_trial": "thug/revan_clone_trial.lua",
    "revan_reborn": "thug/revan_reborn.lua",
    "luke_skywalker_dark_trial": "jedi/luke_skywalker_dark_trial.lua",
}

failures = []


def check(ok, message):
    print(("OK   " if ok else "FAIL ") + message)
    if not ok:
        failures.append(message)


def main():
    includes = set()
    for registry in MOBILE.rglob("serverobjects.lua"):
        text = registry.read_text(errors="replace")
        includes.update(re.findall(r'includeFile\("([^"]+)"\)', text))

    screenplay = SCREENPLAY.read_text(errors="replace") if SCREENPLAY.exists() else ""
    if not screenplay:
        check(False, "master_trial.lua is missing")

    for name, rel in TEMPLATES.items():
        path = MOBILE / rel
        exists = path.exists()
        check(exists, "%s exists" % rel)
        text = path.read_text(errors="replace") if exists else ""
        check('"%s"' % name in text and "addCreatureTemplate" in text,
              "%s registers %s" % (rel, name))
        check(rel in includes, "%s is included by a serverobjects.lua" % rel)
        check('"%s"' % name in screenplay, "master_trial.lua references %s" % name)

    print()
    if failures:
        print("%d check(s) failed" % len(failures))
        return 1
    print("all Jedi trial templates are registered")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
