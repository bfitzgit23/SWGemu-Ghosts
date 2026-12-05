if object_weapon_melee_sword_base_shared_generic_lightsaber_base == nil then
	object_weapon_melee_sword_base_shared_generic_lightsaber_base = SharedObjectTemplate:new {
		clientTemplateFileName = "object/weapon/melee/sword/base/shared_generic_lightsaber_base.iff",
	}
end

object_weapon_melee_sword_base_generic_lightsaber_base = object_weapon_melee_sword_base_shared_generic_lightsaber_base:new {

}

ObjectTemplates:addTemplate(object_weapon_melee_sword_base_generic_lightsaber_base, "object/weapon/melee/sword/base/generic_lightsaber_base.iff")
