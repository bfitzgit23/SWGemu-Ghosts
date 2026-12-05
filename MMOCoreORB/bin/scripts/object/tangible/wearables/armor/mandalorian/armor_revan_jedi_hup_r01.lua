-- Revan boss loot: medium armor, 85 base protection across all nine damage types.
object_tangible_wearables_armor_mandalorian_shared_armor_revan_jedi_hup_r01 = SharedTangibleObjectTemplate:new {clientTemplateFileName = "object/tangible/wearables/armor/mandalorian/shared_armor_revan_jedi_hup_r01.iff"}
ObjectTemplates:addClientTemplate(object_tangible_wearables_armor_mandalorian_shared_armor_revan_jedi_hup_r01, "object/tangible/wearables/armor/mandalorian/shared_armor_revan_jedi_hup_r01.iff")

object_tangible_wearables_armor_mandalorian_armor_revan_jedi_hup_r01 = object_tangible_wearables_armor_mandalorian_shared_armor_revan_jedi_hup_r01:new {
	templateType = ARMOROBJECT,


	playerRaces = {
		"object/creature/player/human_male.iff",
		"object/creature/player/human_female.iff",
		"object/creature/player/bothan_male.iff",
		"object/creature/player/bothan_female.iff",
		"object/creature/player/rodian_male.iff",
		"object/creature/player/rodian_female.iff",
		"object/creature/player/sullustan_male.iff",
		"object/creature/player/sullustan_female.iff",
		"object/creature/player/trandoshan_male.iff",
		"object/creature/player/trandoshan_female.iff",
		"object/creature/player/twilek_male.iff",
		"object/creature/player/twilek_female.iff",
		"object/creature/player/zabrak_male.iff",
		"object/creature/player/zabrak_female.iff",
	},
	
	-- Damage types in WeaponObject
	vulnerability = 0,

	-- These are default Blue Frog stats, These are also used as temporary DWB crafting stats. Needs to be adjusted to random color, and Blast should be a Special Resist. Encumberance on boots and all arm/hand armor are estimated. Helm/Chest/Leggings are correct. 
	healthEncumbrance = 45,
	actionEncumbrance = 48,
	mindEncumbrance = 286,

	-- LIGHT, MEDIUM, HEAVY
	rating = MEDIUM,
	maxCondition = 40000,

	kinetic = 85,
	energy = 85,
	electricity = 85,
	stun = 85,
	blast = 85,
	heat = 85,
	cold = 85,
	acid = 85,
	lightSaber = 85
}

ObjectTemplates:addTemplate(object_tangible_wearables_armor_mandalorian_armor_revan_jedi_hup_r01, "object/tangible/wearables/armor/mandalorian/armor_revan_jedi_hup_r01.iff")
