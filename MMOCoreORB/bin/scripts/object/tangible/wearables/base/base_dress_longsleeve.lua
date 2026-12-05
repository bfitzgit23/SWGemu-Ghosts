if object_tangible_wearables_base_shared_base_dress_longsleeve == nil then
	object_tangible_wearables_base_shared_base_dress_longsleeve = SharedObjectTemplate:new {
		clientTemplateFileName = "object/tangible/wearables/base/shared_base_dress_longsleeve.iff",
	}
end

object_tangible_wearables_base_base_dress_longsleeve = object_tangible_wearables_base_shared_base_dress_longsleeve:new {

}
ObjectTemplates:addTemplate(object_tangible_wearables_base_base_dress_longsleeve, "object/tangible/wearables/base/base_dress_longsleeve.iff")
