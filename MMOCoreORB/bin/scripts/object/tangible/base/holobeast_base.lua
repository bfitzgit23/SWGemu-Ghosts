if object_tangible_base_shared_holobeast_base == nil then
	object_tangible_base_shared_holobeast_base = SharedTangibleObjectTemplate:new {
		clientTemplateFileName = "object/tangible/base/shared_holobeast_base.iff",
	}
end

object_tangible_base_holobeast_base = object_tangible_base_shared_holobeast_base:new {

}

ObjectTemplates:addTemplate(object_tangible_base_holobeast_base, "object/tangible/base/holobeast_base.iff")
