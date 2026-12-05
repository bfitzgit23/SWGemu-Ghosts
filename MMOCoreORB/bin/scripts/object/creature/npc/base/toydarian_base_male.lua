if object_creature_npc_base_shared_toydarian_base_male == nil then
	object_creature_npc_base_shared_toydarian_base_male = SharedCreatureObjectTemplate:new {
		clientTemplateFileName = "object/creature/npc/base/shared_toydarian_base_male.iff",
	}
end

object_creature_npc_base_toydarian_base_male = object_creature_npc_base_shared_toydarian_base_male:new {

}

ObjectTemplates:addTemplate(object_creature_npc_base_toydarian_base_male, "object/creature/npc/base/toydarian_base_male.iff")
