#!/usr/bin/env python3
"""Apply the Revan fixed-85% armour fix to the live Core3 source.

The package's transform assumes a Test Centre baseline ("kinetic = 0;"); the
live file keeps template protection instead, so the same insertions are placed
against the live markers here.  The semantics match the package: the four
loot-only Revan helmets return their configured 85 in every damage type and
skip crafting-value overwrites, while normal condition penalties still apply.
"""
import shutil
import time
from pathlib import Path

P = Path(
    "/home/bossman/Desktop/SWGemu-Ghosts/MMOCoreORB/src/server/zone/objects/"
    "tangible/wearables/ArmorObjectImplementation.cpp"
)
VARIANTS = ("jedi_hdn", "jedi_hup", "sith_hdn", "sith_hup")
PREFIX = "object/tangible/wearables/armor/mandalorian/shared_armor_revan_"


def main():
    text = P.read_text(encoding="utf-8")
    if "isFixedRevanHelmet" in text:
        raise SystemExit("armour fix already present")
    if "kinetic = 0;" in text:
        raise SystemExit("unexpected baseline: package transform applies directly")

    helper = "static bool isFixedRevanHelmet(const String& name) {\n\treturn " + " ||\n\t       ".join(
        'name == "%s%s_r01.iff"' % (PREFIX, v) for v in VARIANTS
    ) + ";\n}\n\n"
    getter = "float ArmorObjectImplementation::getTypeValue(int type, float value) const {\n"
    if text.count(getter) != 1:
        raise SystemExit("getTypeValue marker count %d" % text.count(getter))
    cap = (
        "\t// Loot-only Revan helmets: fixed 85% base resistance in every damage type.\n"
        "\t// Normal condition penalties still apply through the usual paths.\n"
        "\tif (value == 85.f && templateObject != nullptr &&\n"
        "\t    isFixedRevanHelmet(templateObject->getClientTemplateFileName()))\n"
        "\t\treturn 85.f;\n\n"
    )
    text = text.replace(getter, helper + getter + cap, 1)

    update = (
        "void ArmorObjectImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {\n"
        "\tWearableObjectImplementation::updateCraftingValues(values, firstUpdate);\n"
    )
    if text.count(update) != 1:
        raise SystemExit("updateCraftingValues marker count %d" % text.count(update))
    keep = (
        "\n\t// Loot-only Revan helmets keep their configured armour stats.\n"
        "\tif (templateObject != nullptr &&\n"
        "\t    isFixedRevanHelmet(templateObject->getClientTemplateFileName()))\n"
        "\t\treturn;\n"
    )
    text = text.replace(update, update + keep, 1)

    backup = P.with_name(P.name + ".bak-revan-" + time.strftime("%Y%m%d-%H%M%S"))
    shutil.copy2(P, backup)
    P.write_text(text, encoding="utf-8")
    print("patched", P)
    print("backup", backup)

    check = P.read_text(encoding="utf-8")
    assert check.count("isFixedRevanHelmet") == 3
    assert check.count("return 85.f;") == 1
    assert "// Loot-only Revan helmets keep their configured armour stats." in check
    print("OK")


if __name__ == "__main__":
    main()
