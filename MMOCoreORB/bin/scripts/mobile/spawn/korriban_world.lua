-- Korriban Spawn Groups
--
-- Ghosts 2026-11-30: this file shipped with a `mobile = { ... }` table holding the
-- doubled/quadrupled dark jedi, mutant and apex entries. The spawn engine never
-- reads that table (SpawnGroup only loads `lairSpawns`), so none of it spawned.
-- Rewritten as lair spawn groups, and the dark jedi lair templates that were
-- registered but never referenced are wired in here.

korriban_world = {
	lairSpawns = {
		{
			lairTemplateName = "global_dark_jedi_knight_neutral_none",
			spawnLimit = -1,
			minDifficulty = 45,
			maxDifficulty = 75,
			numberToSpawn = 0,
			weighting = 20,
			size = 20
		},
		{
			lairTemplateName = "global_dark_adept_neutral_none",
			spawnLimit = -1,
			minDifficulty = 40,
			maxDifficulty = 70,
			numberToSpawn = 0,
			weighting = 20,
			size = 20
		},
		-- Dark Jedi temple defenders
		{
			lairTemplateName = "korriban_dark_jedi_knight_lair_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 240,
			maxDifficulty = 300,
			numberToSpawn = 0,
			weighting = 20,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_knight_lair2_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 240,
			maxDifficulty = 300,
			numberToSpawn = 0,
			weighting = 20,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_knight_lair3_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 240,
			maxDifficulty = 300,
			numberToSpawn = 0,
			weighting = 20,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_sentinel_lair_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 260,
			maxDifficulty = 330,
			numberToSpawn = 0,
			weighting = 18,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_sentinel_lair2_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 260,
			maxDifficulty = 330,
			numberToSpawn = 0,
			weighting = 18,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_sentinel_imperial_lair_neutral_medium",
			spawnLimit = -1,
			minDifficulty = 260,
			maxDifficulty = 330,
			numberToSpawn = 0,
			weighting = 14,
			size = 20
		},
		{
			lairTemplateName = "korriban_dark_jedi_master_lair_neutral_large",
			spawnLimit = -1,
			minDifficulty = 280,
			maxDifficulty = 350,
			numberToSpawn = 0,
			weighting = 10,
			size = 20
		},
		-- Creatures
		{
			lairTemplateName = "korriban_terentatek_lair",
			spawnLimit = -1,
			minDifficulty = 180,
			maxDifficulty = 220,
			numberToSpawn = 30,
			weighting = 20,
			size = 25,
		},
		{
			lairTemplateName = "korriban_hssiss_lair",
			spawnLimit = -1,
			minDifficulty = 150,
			maxDifficulty = 180,
			numberToSpawn = 30,
			weighting = 30,
			size = 25,
		},
		{
			lairTemplateName = "korriban_tukata_lair",
			spawnLimit = -1,
			minDifficulty = 120,
			maxDifficulty = 150,
			numberToSpawn = 30,
			weighting = 50,
			size = 25,
		},
		{
			lairTemplateName = "korriban_shyrack_lair",
			spawnLimit = -1,
			minDifficulty = 80,
			maxDifficulty = 110,
			numberToSpawn = 30,
			weighting = 60,
			size = 25,
		},
		{
			lairTemplateName = "korriban_klor_slug_lair",
			spawnLimit = -1,
			minDifficulty = 60,
			maxDifficulty = 90,
			numberToSpawn = 30,
			weighting = 50,
			size = 25,
		},
		-- Apex predators and Force manifestations
		{
			lairTemplateName = "korriban_apex_lair",
			spawnLimit = -1,
			minDifficulty = 200,
			maxDifficulty = 320,
			numberToSpawn = 0,
			weighting = 8,
			size = 30
		},
		{
			lairTemplateName = "korriban_dark_essence_lair",
			spawnLimit = -1,
			minDifficulty = 240,
			maxDifficulty = 320,
			numberToSpawn = 0,
			weighting = 10,
			size = 25
		},
		{
			lairTemplateName = "korriban_sith_dragon_lair",
			spawnLimit = -1,
			minDifficulty = 280,
			maxDifficulty = 380,
			numberToSpawn = 0,
			weighting = 4,
			size = 25
		},
	},
}

addSpawnGroup("korriban_world", korriban_world);
