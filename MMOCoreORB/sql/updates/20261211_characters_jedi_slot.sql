-- Pre-Pub9 Jedi / Force Sensitive character slot flag.
-- EnumerateCharacterId sends character type 2 when this flag is set.

ALTER TABLE characters ADD COLUMN jedi tinyint(1) NOT NULL DEFAULT 0;
ALTER TABLE characters_dirty ADD COLUMN jedi tinyint(1) NOT NULL DEFAULT 0;
