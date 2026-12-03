-- Revan Reborn - Phase 2 Master Trial Boss
-- Final-trial version of Revan: hits harder and resists more than the phase 1
-- trial clone (revan_clone_trial), with double crystal loot groups

revan_reborn = Creature:new {
	customName = "Revan (Reborn)",
	socialGroup = "dark_jedi",
	pvpFaction = "",
	faction = "",
	level = 525,
	chanceHit = 52.50,
	damageMin = 3150,
	damageMax = 5793,
	baseXp = 487358,
	baseHAM = 736750,
	baseHAMmax = 1036000,
	armor = 3,
	resists = {79,79,79,79,79,79,79,79,79},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0.0,
	ferocity = 0,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER + STALKER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	outfit = "revan_outfit",
	templates = {"object/mobile/som/blackguard_wilder.iff"},
	lootGroups = {
		{
			groups = {
				{group = "junk",        chance = 5000000},
				{group = "armor_all",   chance = 4500000},
				{group = "weapons_all", chance = 500000}
			},
			lootChance = 10000000
		},
		{
			groups = {
				{group = "wearables_all",    chance = 5000000},
				{group = "loot_kit_parts",   chance = 2500000},
				{group = "tailor_components",chance = 2500000}
			},
			lootChance = 10000000
		},
		-- Double crystal loot groups (two separate rolls)
		{
			groups = {
				{group = "tierone",    chance = 3500000},
				{group = "tiertwo",    chance = 3500000},
				{group = "tierthree", chance = 1500000},
				{group = "tierdiamond",chance = 1500000},
			},
			lootChance = 10000000
		},
		{
			groups = {
				{group = "tierone",    chance = 3500000},
				{group = "tiertwo",    chance = 3500000},
				{group = "tierthree", chance = 1500000},
				{group = "tierdiamond",chance = 1500000},
			},
			lootChance = 10000000
		},
	},
	primaryWeapon = "object/weapon/melee/sword/crafted_saber/sword_lightsaber_one_handed_gen4.iff",
	secondaryWeapon = "object/weapon/melee/sword/crafted_saber/sword_lightsaber_one_handed_gen4.iff",
	reactionStf = "@npc_reaction/slang",
	attacks = merge(lightsabermaster)
}
CreatureTemplates:addCreatureTemplate(revan_reborn, "revan_reborn")
