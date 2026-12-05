if object_static_base_shared_static_flagpole_base == nil then
	object_static_base_shared_static_flagpole_base = SharedBuildingObjectTemplate:new {
		clientTemplateFileName = "object/static/base/shared_static_flagpole_base.iff",
	}
end

object_static_base_static_flagpole_base = object_static_base_shared_static_flagpole_base:new {}ObjectTemplates:addTemplate(object_static_base_static_flagpole_base, "object/static/base/static_flagpole_base.iff")