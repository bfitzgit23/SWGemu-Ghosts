-- Level 300 Dark Side Artifact Searcher
-- Dedicated template for the ambusher spawned by holocron studies. The shared
-- level 90 force_trained_archaist keeps its original world-spawn balance.

force_trained_archaist_300 = Creature:new {
	objectName = "@mob/creature_names:force_trained_archaist",
	randomNameType = NAME_GENERIC,
	randomNameTag = true,
	mobType = MOB_NPC,
	socialGroup = "force",
	faction = "",
	level = 300,
	chanceHit = 35.0,
	damageMin = 1200,
	damageMax = 2200,
	baseXp = 30000,
	baseHAM = 90000,
	baseHAMmax = 120000,
	armor = 3,
	resists = {50,50,50,50,50,50,50,50,40},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = PACK + KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_force_trained_archaist.iff"},
	lootGroups = {
		{
			groups = {
				{group = "force_tier_3", chance = 10000000}
			}
		}
	},

	primaryWeapon = "force_sword",
	secondaryWeapon = "force_sword_ranged",
	conversationTemplate = "",
	primaryAttacks = merge(pikemanmaster,swordsmanmaster,fencermaster,brawlermaster,forcewielder),
	secondaryAttacks = forcewielder
}

CreatureTemplates:addCreatureTemplate(force_trained_archaist_300, "force_trained_archaist_300")
