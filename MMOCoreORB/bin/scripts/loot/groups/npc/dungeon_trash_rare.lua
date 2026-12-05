-- Ghosts: rare dungeon trash group (separate file for LootGroupMap).

dungeon_trash_rare = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{groupTemplate = "clothing_attachments", weight = 1318681},
		{groupTemplate = "armor_attachments", weight = 1318681},
		{groupTemplate = "krayt_pearls", weight = 879121},
		{groupTemplate = "power_crystals", weight = 879121},
		{groupTemplate = "collectiontiertwo", weight = 769231},
		{groupTemplate = "ls_gen5_group", weight = 32967}
	}
}

addLootGroupTemplate("dungeon_trash_rare", dungeon_trash_rare)
