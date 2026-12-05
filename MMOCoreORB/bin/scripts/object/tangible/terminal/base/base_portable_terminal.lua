if object_tangible_terminal_base_shared_base_portable_terminal == nil then
	object_tangible_terminal_base_shared_base_portable_terminal = SharedObjectTemplate:new {
		clientTemplateFileName = "object/tangible/terminal/base/shared_base_portable_terminal.iff",
	}
end

object_tangible_terminal_base_base_portable_terminal = object_tangible_terminal_base_shared_base_portable_terminal:new {
}
ObjectTemplates:addTemplate(object_tangible_terminal_base_base_portable_terminal, "object/tangible/terminal/base/base_portable_terminal.iff")
