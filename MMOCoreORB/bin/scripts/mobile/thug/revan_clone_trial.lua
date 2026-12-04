-- Revan Clone - Master Trial (phase 1)
-- Trial-only version of revan_clone: noticeably tougher than the Korriban
-- tomb clone, with force powers so a fully trained Jedi cannot simply kite
-- and cheese the fight. The trial itself has no time limit.

revan_clone_trial = Creature:new {
	customName = "Revan (Clone)",
	socialGroup = "dark_jedi",
	pvpFaction = "",
	faction = "",
	level = 400,
	chanceHit = 52.00,
	damageMin = 2300,
	damageMax = 4300,
	baseXp = 278490,
	baseHAM = 700000,
	baseHAMmax = 980000,
	armor = 3,
	resists = {60,60,60,60,60,60,60,60,60},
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
				{group = "mustafar_glowing_elite", chance = 10000000},
			},
			lootChance = 2500000
		},
		{
			groups = {
				{group = "junk", chance = 5000000},
				{group = "armor_all", chance = 4500000},
				{group = "weapons_all", chance = 500000}
			},
			lootChance = 10000000
		},
		{
			groups = {
				{group = "wearables_all", chance = 5000000},
				{group = "loot_kit_parts", chance = 2500000},
				{group = "tailor_components", chance = 2500000}
			},
			lootChance = 10000000
		},
		},
	primaryWeapon = "object/weapon/melee/sword/crafted_saber/sword_lightsaber_one_handed_gen4.iff",
	secondaryWeapon = "object/weapon/melee/sword/crafted_saber/sword_lightsaber_one_handed_gen4.iff",
	reactionStf = "@npc_reaction/slang",
	attacks = merge(lightsabermaster, forcepowermaster)
}

CreatureTemplates:addCreatureTemplate(revan_clone_trial, "revan_clone_trial")
