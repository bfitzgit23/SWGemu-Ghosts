-- Ghosts: greeting used by the enclave Council Elder, Dark Arbiter,
-- Jedi Grand Master and Dark Council Sovereign. Those NPCs were spawned with
-- no conversationTemplate, so they showed a talk cursor and then did nothing.
EnclaveCouncilConvoHandler = {}

function EnclaveCouncilConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	if pPlayer == nil or pNpc == nil then return "" end
	return "intro"
end

function EnclaveCouncilConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	return pConvScreen
end

EnclaveCouncilConvoTemplate = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "EnclaveCouncilConvoHandler",
	screens = {}
}

intro_screen = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "The enclave is open to you, Jedi. The council terminal grants promotion to those who have earned the rank, and the holocrons hold the teachings you still need. Ask, and I will answer what I can.",
	stopConversation = "false",
	options = {
		{"How do I advance in rank?", "rank"},
		{"Farewell.", "farewell"},
	}
}
EnclaveCouncilConvoTemplate:addScreen(intro_screen)

rank_screen = ConvoScreen:new {
	id = "rank",
	leftDialog = "",
	customDialogText = "Rank is earned, not given. Use the enclave terminal and request promotion once you have enough Force Rank experience; the council will judge you, and the robe of your new station will follow.",
	stopConversation = "false",
	options = {
		{"I understand.", "farewell"},
	}
}
EnclaveCouncilConvoTemplate:addScreen(rank_screen)

farewell_screen = ConvoScreen:new {
	id = "farewell",
	leftDialog = "",
	customDialogText = "May the Force guide your path.",
	stopConversation = "true",
	options = {}
}
EnclaveCouncilConvoTemplate:addScreen(farewell_screen)

addConversationTemplate("EnclaveCouncil", EnclaveCouncilConvoTemplate)
