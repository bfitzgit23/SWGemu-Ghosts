if object_tangible_wearables_base_shared_base_cybernetic_forearm_r == nil then
	object_tangible_wearables_base_shared_base_cybernetic_forearm_r = SharedTangibleObjectTemplate:new {
		clientTemplateFileName = "object/tangible/wearables/base/shared_base_cybernetic_forearm_r.iff",
	}
end

object_tangible_wearables_base_base_cybernetic_forearm_r = object_tangible_wearables_base_shared_base_cybernetic_forearm_r:new {

}
ObjectTemplates:addTemplate(object_tangible_wearables_base_base_cybernetic_forearm_r, "object/tangible/wearables/base/base_cybernetic_forearm_r.iff")
