# Revan helmets (co-dev drop R01)

Four loot-only Revan helmets from Trev's R01 package:

| Variant | Template | Loot group |
| --- | --- | --- |
| Sith, hood up | `object/tangible/wearables/armor/mandalorian/armor_revan_sith_hup_r01.iff` | `ghosts_revan_drop_sith_hup` |
| Sith, hood down | `object/tangible/wearables/armor/mandalorian/armor_revan_sith_hdn_r01.iff` | `ghosts_revan_drop_sith_hdn` |
| Jedi, hood up | `object/tangible/wearables/armor/mandalorian/armor_revan_jedi_hup_r01.iff` | `ghosts_revan_drop_jedi_hup` |
| Jedi, hood down | `object/tangible/wearables/armor/mandalorian/armor_revan_jedi_hdn_r01.iff` | `ghosts_revan_drop_jedi_hdn` |

All four are MEDIUM, have 14 allowed player races, `maxCondition = 40000`, and 85%
protection in all nine damage types. They are loot-only and cannot be crafted.

## Why the client archive is rebuilt

The package's R01 tables were built against a Test Centre client. The live client
and server resolve:

* `misc/object_template_crc_string_table.iff` from `ghosts10.tre`
* `datatables/appearance/appearance_table.iff` from `mtg_patch_013_configurable_02.tre`

Mounting R01 unmodified would shadow those tables. `revan_merge.py` takes the live
tables, adds only the four Revan CRC strings and four appearance rows, and rebuilds
R01 as `ghosts_revan_helmets_live_r01.tre`. R09
(`ghosts_revan_full_visor_and_paint_r09_test.tre`) is appearance-only and unchanged.

Mount order in `bin/conf/swgemu_live.cfg` (client) is:

```
searchTree_00_87 = ghosts_revan_full_visor_and_paint_r09_test.tre
searchTree_00_86 = ghosts_revan_helmets_live_r01.tre   (above ghosts10 at 76 and mtg_patch_013 at 57)
```

`maxSearchPriority` stays 90. The server mounts only the merged R01, first in
`bin/conf/config.lua` `TreFiles`. That file is covered by
`MMOCoreORB/.gitignore: bin/conf/*`, so the mount is live-only and must be applied
by hand on a fresh checkout.

## TRE format requirements

The live server's `TreeFile` parser uses the 6th field of each 24-byte record as the
name offset into the name block, and reads 16 bytes of MD5 per record after the name
block. A TRE built without either is structurally incomplete:

* every record gets its real offset into the NUL-terminated name block;
* the file ends with `fileCount * 16` bytes of MD5 (uncompressed file data, record order).

`tre_tool.py` implements both. Never publish a TRE from an older copy of that writer.
Check a build with:

```sh
python3 - <<'PY'
import hashlib, struct
from tre_tool import read
p = "ghosts_revan_helmets_live_r01.tre"
t = read(p); data = open(p, "rb").read()
count, meta, comp, rec_size, _, name_size, _ = struct.unpack("<7I", data[8:36])
trail = data[meta + rec_size + name_size:]
assert len(trail) == 16 * count
assert all(trail[i*16:(i+1)*16] == hashlib.md5(t["files"][n]).digest()
           for i, n in enumerate(t["names"]))
print("TRE names and MD5 table OK")
PY
```

## Rebuild and publish

Inputs:

* `/home/bossman/revan-admin` - extracted admin bundle (R01, R09, Lua, `SHA256SUMS.txt`);
* `/home/bossman/revan-work` - live table extracts and these scripts.

```sh
cd /home/bossman/revan-admin
sha256sum -c SHA256SUMS.txt                             # package integrity
cd /home/bossman/revan-work
python3 revan_merge.py                                  # rebuild merged R01
python3 revan_publish_client.py                         # copy R09/R01, cfg mounts, manifest
```

`revan_publish_client.py` is idempotent: it re-copies the archives and refreshes
md5/size in `required-files.json`, and only inserts the two cfg mounts if absent.
It backs up the cfg and manifest with a `.bak-revan-*` suffix - move those out of
`/var/www/html/tre` afterwards; that directory is public.

Server data, registries and the boss drop are installed by `revan_server_stage.py`
and `revan_armour_patch.py`. The four templates, four loot items, five loot groups
and the three registry includes are committed; the C++ fix is in
`src/server/zone/objects/tangible/wearables/ArmorObjectImplementation.cpp`.

## The 85% exception

`isFixedRevanHelmet()` returns 85 for these four client templates before the normal
80% armour floor and 50% lightsaber cap are applied. This is intentional and matches
Trev's spec; it is the only armour in the live build above the 80% floor. Remove the
early return (or lower it) if the owner wants these helmets to follow live balance.

`updateCraftingValues()` also returns early for these templates so a crafting update
cannot overwrite the configured 85s.

## Loot

`groups/armor/ghosts_revan_helmets.lua` is the shared 4-way group (25% per variant
inside the roll). The four `ghosts_revan_drop_*` groups are 100% single variants.
The Revan boss in `bin/scripts/mobile/custom_content/som/revan.lua` has a separate
1% roll (`lootChance = 100000`) against the shared group; the existing boss drops
are unchanged.

Smoke test in game as a GM (not possible from the server console, which has no
CreatureObject inventory):

```
/object createloot ghosts_revan_sith_hup 300
/object createloot ghosts_revan_sith_hdn 300
/object createloot ghosts_revan_jedi_hup 300
/object createloot ghosts_revan_jedi_hdn 300
```

Then verify appearance, MEDIUM rating, nine 85s and the race list, and kill the
Revan boss to observe the 1% roll.

## Post-deploy check

`check_live.py` asserts the live `config.lua` mount, the client 87/86 order, the
published archive/cfg hashes, the two tables and seven Revan files inside the TRE,
and that `core3` is active:

```sh
cd /home/bossman/Desktop/SWGemu-Ghosts/MMOCoreORB
python3 tools/revan/check_live.py
```

## Rollback

* client: remove the two `searchTree_00_8x` lines, restore the previous manifest,
  and delete the two TREs from `/var/www/html/tre`;
* server: remove the first `TreFiles` entry, revert commit `27a643b4f`, rebuild
  `core3`, restart;
* binary: `/home/bossman/core3-pre-revan-20261205` is the pre-change `core3`.
