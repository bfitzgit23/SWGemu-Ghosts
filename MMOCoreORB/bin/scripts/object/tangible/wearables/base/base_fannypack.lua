if object_tangible_wearables_base_shared_base_fannypack == nil then
	object_tangible_wearables_base_shared_base_fannypack = SharedObjectTemplate:new {
		clientTemplateFileName = "object/tangible/wearables/base/shared_base_fannypack.iff",
	}
end

object_tangible_wearables_base_base_fannypack = object_tangible_wearables_base_shared_base_fannypack:new {

}
ObjectTemplates:addTemplate(object_tangible_wearables_base_base_fannypack, "object/tangible/wearables/base/base_fannypack.iff")
