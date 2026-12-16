JediTrials = ScreenPlay:new {
	padawanTrialsEnabled = true,
	knightTrialsEnabled = true,

	-- Object ID's of the various force shrines.
	forceShrineIds = {
		corellia = { 7345554, 7345568, 7345533, 7345540, 7345561 },
		dantooine = { 6045480, 6045501, 6045522, 6045494, 6045508 },
		dathomir = { 7325403, 7325410, 7325417, 7325424, 7325438 },
		endor = { 7255422, 7255429, 7255436, 7255443, 7255457 },
		lok = { 6625591, 6625598, 6625605, 6625619, 6625626 },
		naboo = { 7525395, 7525400, 7525447, 7525454 },
		rori = { 6885431, 6885438, 6885445, 6885452, 6885459 },
		talus = { 6535834, 6535841, 6535869, 6535891 },
		tatooine = { 5996497, 5996504, 5996539, 5996546, 5996560 },
		yavin4 = { 6845418, 6845425, 7665623, 7665630 }
	},

	shrinePlanets = { "corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4" },

	COUNCIL_LIGHT = 1,
	COUNCIL_DARK = 2,
}

-- ============================================================
-- Pre-9 conversion
-- ============================================================
local PRE9_FLAG_NAMESPACE = "JediPre9"
local PRE9_FLAG_KEY = "converted"
local PRE9_BRANCHES = { "saber", "healing", "force_power", "force_manipulation" }

-- Pre-9 trees that have to go. The restored Grand Master and Dark Lord
-- extensions are deliberately NOT in this list; conversion must preserve
-- them now that they are part of the supported Pre-9 prestige path.
local PRE9_REVOKE_TREES = {
	{ "jedi_light_side_journeyman", PRE9_BRANCHES },
	{ "jedi_light_side_master", PRE9_BRANCHES },
	{ "jedi_dark_side_journeyman", PRE9_BRANCHES },
	{ "jedi_dark_side_master", PRE9_BRANCHES },
	{ "force_discipline_light_saber", { "one_hand", "two_hand", "polearm", "technique" } },
	{ "force_discipline_powers", { "lightning", "mental", "debuff", "push" } },
	{ "force_discipline_healing", { "damage", "wound", "other", "states" } },
	{ "force_discipline_enhancements", { "movement", "protection", "resistance", "synergy" } },
	{ "force_discipline_defender", { "melee_defense", "ranged_defense", "force_defense", "preternatural_defense" } },
	{ "combat_jedi_elder_rank", { "dark" } },
	{ "combat_jedi_elder", { "lightning", "mental", "debuff", "push" } },
	{ "combat_jedi", { "light", "dark" } },
}
local PRE9_REVOKE_LINEAR = { "force_rank_light", "force_rank_dark", "force_rank_gray" }
local PRE9_REVOKE_ROOTS = { "force_discipline", "force_rank" }
local PRE9_REVOKE_TITLES = { "force_title_jedi_master", "force_title_jedi_rank_04", "force_title_jedi_rank_03" }

local function pre9HasSkill(pPlayer, skillName)
	return CreatureObject(pPlayer):hasSkill(skillName)
end

local function pre9Surrender(pPlayer, skillName)
	if (skillName == nil or skillName == "") then
		return
	end

	if (pre9HasSkill(pPlayer, skillName)) then
		CreatureObject(pPlayer):surrenderSkill(skillName)
	end
end

local function pre9SurrenderTree(pPlayer, prefix, branches)
	pre9Surrender(pPlayer, prefix .. "_master")

	for i = 4, 1, -1 do
		for b = 1, #branches, 1 do
			pre9Surrender(pPlayer, prefix .. "_" .. branches[b] .. string.format("_%02d", i))
		end
	end

	pre9Surrender(pPlayer, prefix .. "_novice")
	pre9Surrender(pPlayer, prefix)
end

local function pre9SurrenderLinear(pPlayer, prefix)
	pre9Surrender(pPlayer, prefix .. "_master")

	for i = 10, 1, -1 do
		pre9Surrender(pPlayer, prefix .. "_rank_" .. string.format("%02d", i))
	end

	pre9Surrender(pPlayer, prefix .. "_novice")
	pre9Surrender(pPlayer, prefix)
end

local function pre9HasTree(pPlayer, prefix)
	return pre9HasSkill(pPlayer, prefix) or pre9HasSkill(pPlayer, prefix .. "_novice") or pre9HasSkill(pPlayer, prefix .. "_master")
end

-- Ghosts: a Grey Jedi is not an old Pre-9 Jedi.  The conversion below used to
-- remove the combat_jedi tree and grant the Padawan and Jedi Knight trees on
-- the first login, so a new Grey Jedi started as a Jedi Knight.
local function pre9IsGreyJedi(pPlayer)
	return pre9HasTree(pPlayer, "combat_jedi") or
			pre9HasTree(pPlayer, "combat_jedi_elder") or
			pre9HasTree(pPlayer, "force_rank_gray")
end

local function pre9HasOldJediSkills(pPlayer)
	for i = 1, #PRE9_REVOKE_TITLES, 1 do
		if (pre9HasSkill(pPlayer, PRE9_REVOKE_TITLES[i])) then
			return true
		end
	end

	for i = 1, #PRE9_REVOKE_TREES, 1 do
		if (pre9HasTree(pPlayer, PRE9_REVOKE_TREES[i][1])) then
			return true
		end
	end

	for i = 1, #PRE9_REVOKE_LINEAR, 1 do
		if (pre9HasTree(pPlayer, PRE9_REVOKE_LINEAR[i])) then
			return true
		end
	end

	for i = 1, #PRE9_REVOKE_ROOTS, 1 do
		if (pre9HasSkill(pPlayer, PRE9_REVOKE_ROOTS[i])) then
			return true
		end
	end

	return false
end

local function pre9Side(pPlayer)
	local council = tonumber(readScreenPlayData(pPlayer, "JediTrials", "JediCouncil"))

	if (council == 2) then
		return "dark"
	elseif (council == 1) then
		return "light"
	end

	local alignment = readScreenPlayData(pPlayer, "HolocronJedi", "jedi_alignment")

	if (alignment == "dark" or alignment == "light") then
		return alignment
	end

	if (pre9HasTree(pPlayer, "jedi_dark_lord") or pre9HasTree(pPlayer, "jedi_dark_side_journeyman")
			or pre9HasTree(pPlayer, "jedi_dark_side_master") or pre9HasTree(pPlayer, "force_rank_dark")
			or pre9HasSkill(pPlayer, "combat_jedi_dark_01") or pre9HasSkill(pPlayer, "combat_jedi_elder_rank_dark_01")) then
		return "dark"
	end

	return "light"
end

local function pre9Grant(pPlayer, skillName)
	if (not pre9HasSkill(pPlayer, skillName)) then
		awardSkill(pPlayer, skillName, true)
	end
end

local function pre9GrantPadawanTree(pPlayer)
	pre9Grant(pPlayer, "jedi_padawan")
	pre9Grant(pPlayer, "jedi_padawan_novice")

	for i = 1, 4, 1 do
		for b = 1, #PRE9_BRANCHES, 1 do
			pre9Grant(pPlayer, "jedi_padawan_" .. PRE9_BRANCHES[b] .. string.format("_%02d", i))
		end
	end

	pre9Grant(pPlayer, "jedi_padawan_master")
end

-- Keep the free profession root box with every Pre-9 novice box.  The root is
-- the tree header in the skills window; the trainer auto-grants it too.
local PRE9_TREE_ROOTS = {
	{ "jedi_padawan_novice", "jedi_padawan" },
	{ "jedi_light_side_journeyman_novice", "jedi_light_side_journeyman" },
	{ "jedi_light_side_master_novice", "jedi_light_side_master" },
	{ "jedi_dark_side_journeyman_novice", "jedi_dark_side_journeyman" },
	{ "jedi_dark_side_master_novice", "jedi_dark_side_master" },
	{ "jedi_grand_master_novice", "jedi_grand_master" },
	{ "jedi_dark_lord_novice", "jedi_dark_lord" },
}

local function pre9EnsureTreeRoots(pPlayer)
	for i = 1, #PRE9_TREE_ROOTS, 1 do
		if (pre9HasSkill(pPlayer, PRE9_TREE_ROOTS[i][1]) and not pre9HasSkill(pPlayer, PRE9_TREE_ROOTS[i][2])) then
			pre9Grant(pPlayer, PRE9_TREE_ROOTS[i][2])
		end
	end
end

local function pre9GrantPadawanTitles(pPlayer)
	pre9Grant(pPlayer, "force_title_jedi_rank_01")
	pre9Grant(pPlayer, "force_title_jedi_rank_02")
end

local function pre9SetSide(pPlayer, side)
	local council = (side == "dark") and 2 or 1

	writeScreenPlayData(pPlayer, "JediTrials", "JediCouncil", tostring(council))
	writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_alignment", side)
	writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_alignment_locked", "1")
end

local function pre9SetPadawanState(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost ~= nil) then
		PlayerObject(pGhost):setJediState(2)
	end

	writeScreenPlayData(pPlayer, "PadawanTrials", "completedTrials", 1)
end

function JediTrials:convertToPre9(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	if (readScreenPlayData(pPlayer, PRE9_FLAG_NAMESPACE, PRE9_FLAG_KEY) == "1") then
		return false
	end

	if (pre9IsGreyJedi(pPlayer)) then
		return false
	end

	local creature = CreatureObject(pPlayer)
	local side = pre9Side(pPlayer)
	local hasOld = pre9HasOldJediSkills(pPlayer)
	local hasPadawan = creature:hasSkill("force_title_jedi_rank_02")
		or creature:hasSkill("jedi_padawan_novice")
		or creature:hasSkill("jedi_light_side_journeyman_novice")
		or creature:hasSkill("jedi_dark_side_journeyman_novice")

	if (not hasOld and not hasPadawan) then
		return false
	end

	if (hasOld) then
		writeScreenPlayData(pPlayer, "Pre9Conversion", "allow", "1")

		-- Two passes: a parent box can only be surrendered after the boxes
		-- that depend on it have gone.
		for pass = 1, 2, 1 do
			for i = 1, #PRE9_REVOKE_TREES, 1 do
				pre9SurrenderTree(pPlayer, PRE9_REVOKE_TREES[i][1], PRE9_REVOKE_TREES[i][2])
			end

			for i = 1, #PRE9_REVOKE_LINEAR, 1 do
				pre9SurrenderLinear(pPlayer, PRE9_REVOKE_LINEAR[i])
			end

			for i = 1, #PRE9_REVOKE_ROOTS, 1 do
				pre9Surrender(pPlayer, PRE9_REVOKE_ROOTS[i])
			end

			for i = 1, #PRE9_REVOKE_TITLES, 1 do
				pre9Surrender(pPlayer, PRE9_REVOKE_TITLES[i])
			end
		end

		writeScreenPlayData(pPlayer, "Pre9Conversion", "allow", "0")

		local pGhost = CreatureObject(pPlayer):getPlayerObject()

		if (pGhost ~= nil) then
			PlayerObject(pGhost):setFrsCouncil(0)
			PlayerObject(pGhost):setFrsRank(0)
		end

		pre9GrantPadawanTree(pPlayer)

		if (side == "dark") then
			pre9Grant(pPlayer, "jedi_dark_side_journeyman")
			pre9Grant(pPlayer, "jedi_dark_side_journeyman_novice")
		else
			pre9Grant(pPlayer, "jedi_light_side_journeyman")
			pre9Grant(pPlayer, "jedi_light_side_journeyman_novice")
		end

		pre9GrantPadawanTitles(pPlayer)
		pre9SetPadawanState(pPlayer)
		pre9SetSide(pPlayer, side)

		writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_status", "knight")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_holocrons_used", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_trial_notified", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_trial_active", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_trial_phase", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_trial_phase1_done", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_revan_id", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "master_novice_unlocked_at", "0")
		writeScreenPlayData(pPlayer, "HolocronJedi", "holocron_studies_total", "")
		writeScreenPlayData(pPlayer, "KnightTrials", "startedTrials", 0)
		writeScreenPlayData(pPlayer, "KnightTrials", "completedTrials", 1)

		CreatureObject(pPlayer):sendSystemMessage("\\#AADDFF[Jedi] \\#FFFFFFYour Jedi training has been converted to the Pre-9 path. You begin again at Jedi Padawan (Rank 02) with the Jedi Knight tree unlocked.")
	else
		-- Current Padawan or already-native Pre-9 character: fill in the
		-- Padawan tree and titles without touching any Knight/Master progress.
		pre9GrantPadawanTree(pPlayer)
		pre9GrantPadawanTitles(pPlayer)
		pre9SetPadawanState(pPlayer)
		pre9SetSide(pPlayer, side)

		if (creature:hasSkill("jedi_light_side_journeyman_novice") or creature:hasSkill("jedi_dark_side_journeyman_novice")) then
			writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_status", "knight")
		elseif (readScreenPlayData(pPlayer, "HolocronJedi", "jedi_status") == "") then
			writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_status", "padawan")
		end

		CreatureObject(pPlayer):sendSystemMessage("\\#AADDFF[Jedi] \\#FFFFFFYour Jedi training has been updated to the Pre-9 path. You remain at Jedi Padawan (Rank 02).")
	end

	writeScreenPlayData(pPlayer, PRE9_FLAG_NAMESPACE, PRE9_FLAG_KEY, 1)
	return true
end

function JediTrials:isEligibleForPadawanTrials(pPlayer)
	if (pPlayer == nil or not self.padawanTrialsEnabled) then
		return false
	end

	local learnedBranches = VillageJediManagerCommon.getLearnedForceSensitiveBranches(pPlayer)

	return CreatureObject(pPlayer):hasScreenPlayState(32, "VillageJediProgression") and not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_02") and learnedBranches >= 6 and tonumber(readScreenPlayData(pPlayer, "PadawanTrials", "completedTrials")) ~= 1
end

function JediTrials:isOnPadawanTrials(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	return tonumber(readScreenPlayData(pPlayer, "PadawanTrials", "startedTrials")) == 1 and tonumber(readScreenPlayData(pPlayer, "PadawanTrials", "completedTrials")) ~= 1
end

function JediTrials:isHolocronJedi(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	local status = readScreenPlayData(pPlayer, "HolocronJedi", "jedi_status")
	return status ~= nil and status ~= "" and status ~= "none"
end

function JediTrials:hasLegacyKnightTrialsAccess(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	return tonumber(readScreenPlayData(pPlayer, "KnightTrials", "legacyAccess")) == 1
end

-- Ghosts: the shrine knight trials used to be the only route to Knight.
-- Characters that were already Jedi on that path keep their access; Jedi
-- raised through the Holocron path never gain it.
function JediTrials:grantLegacyKnightTrialsAccess(pPlayer)
	if (pPlayer == nil or self:hasLegacyKnightTrialsAccess(pPlayer)) then
		return
	end

	if (self:isHolocronJedi(pPlayer)) then
		return
	end

	if (CreatureObject(pPlayer):hasSkill("force_rank_gray_novice")) then
		return
	end

	if (not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_01")
			and not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_02")
			and not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_03")) then
		return
	end

	writeScreenPlayData(pPlayer, "KnightTrials", "legacyAccess", 1)

	CreatureObject(pPlayer):sendSystemMessage("The Force remembers the path you walked: the shrine knight trials are open to you.")
end

function JediTrials:isEligibleForKnightTrials(pPlayer)
	if (pPlayer == nil or not self.knightTrialsEnabled) then
		return false
	end

	-- Holocron-path Jedi use the custom light/dark enclave trials instead of
	-- the original village shrine trials.
	if (self:isHolocronJedi(pPlayer)) then
		return false
	end

	if (CreatureObject(pPlayer):hasSkill("force_rank_light_novice") or CreatureObject(pPlayer):hasSkill("force_rank_dark_novice")) or tonumber(readScreenPlayData(pPlayer, "KnightTrials", "completedTrials")) == 1 then
		return false
	end

	-- Ghosts: grandfathered characters keep the trials without the old
	-- village grind, which no longer exists.
	if (self:hasLegacyKnightTrialsAccess(pPlayer)) then
		return true
	end

	return CreatureObject(pPlayer):villageKnightPrereqsMet("")
end

function JediTrials:isOnKnightTrials(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	return tonumber(readScreenPlayData(pPlayer, "KnightTrials", "startedTrials")) == 1 and tonumber(readScreenPlayData(pPlayer, "KnightTrials", "completedTrials")) ~= 1
end

function JediTrials:onPlayerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	if (pre9IsGreyJedi(pPlayer)) then
		-- Keep the client's Jedi flag current without running any trial or
		-- conversion code.  VillageJediManager already sets the state for a
		-- normal Grey Jedi; this also covers an elder-only Grey.
		local pGhost = CreatureObject(pPlayer):getPlayerObject()
		if (pGhost ~= nil) then
			local jediState = PlayerObject(pGhost):getJediState()
			if (jediState >= 1) then
				PlayerObject(pGhost):setJediState(jediState)
			end
		end
		return
	end

	self:convertToPre9(pPlayer)

	-- Ghosts: repair Pre-9 Jedi whose saved jediState is still 1.  They are
	-- Force users, but isJedi() requires state 2, so other Jedi systems
	-- would treat them as non-Jedi.
	local pGhostState = CreatureObject(pPlayer):getPlayerObject()
	if (pGhostState ~= nil and PlayerObject(pGhostState):getJediState() < 2) then
		if (CreatureObject(pPlayer):hasSkill("jedi_padawan_novice") or
				CreatureObject(pPlayer):hasSkill("jedi_light_side_journeyman_novice") or
				CreatureObject(pPlayer):hasSkill("jedi_dark_side_journeyman_novice") or
				CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_02")) then
			PlayerObject(pGhostState):setJediState(2)
		end
	end

	pre9EnsureTreeRoots(pPlayer)
	self:grantLegacyKnightTrialsAccess(pPlayer)

	if (CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_02") and tonumber(readScreenPlayData(pPlayer, "PadawanTrials", "completedTrials")) ~= 1) then
		writeScreenPlayData(pPlayer, "PadawanTrials", "completedTrials", 1)
	end

	if (CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_03") and tonumber(readScreenPlayData(pPlayer, "KnightTrials", "completedTrials")) ~= 1) then
		writeScreenPlayData(pPlayer, "KnightTrials", "completedTrials", 1)
	end

	if (self:isOnPadawanTrials(pPlayer)) then
		PadawanTrials:onPlayerLoggedIn(pPlayer)
	end

	if (self:isHolocronJedi(pPlayer)) then
		-- Drop any stock knight-trial state left on holocron-path characters
		-- before it can resume the original shrine-hunt flow.
		if (self:isOnKnightTrials(pPlayer)) then
			self:resetTrialData(pPlayer, "knight")
			deleteScreenPlayData(pPlayer, "JediTrials", "trialShrineID")
			deleteScreenPlayData(pPlayer, "JediTrials", "huntTarget")
			deleteScreenPlayData(pPlayer, "JediTrials", "huntTargetCount")
			deleteScreenPlayData(pPlayer, "JediTrials", "huntTargetGoal")
		end
	else
		KnightTrials:onPlayerLoggedIn(pPlayer)
	end

	-- Restore permanent rank schematics for characters that earned their
	-- DJL/GJM boxes before the generation schematics were installed.
	if MasterTrial ~= nil then
		MasterTrial:grantRankLightsaberSchematics(pPlayer)
	end

	-- Re-apply the current state so the login character-list jedi flag is
	-- written for characters that became Jedi before the flag existed.
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if (pGhost ~= nil) then
		local jediState = PlayerObject(pGhost):getJediState()
		if (jediState >= 1) then
			PlayerObject(pGhost):setJediState(jediState)
		end
	end
end

function JediTrials:droppedSkillDuringTrials(pPlayer, pSkill)
	if (pPlayer == nil) then
		return 1
	end

	if (pSkill == nil) then
		return 0
	end

	local droppedSkill = LuaSkill(pSkill)
	local skillName = droppedSkill:getName()

	if (self:isOnPadawanTrials(pPlayer) and not self:isEligibleForPadawanTrials(pPlayer)) then
		local sui = SuiMessageBox.new("JediTrials", "emptyCallback")
		sui.setTitle("@jedi_trials:padawan_trials_title")
		sui.setPrompt("@jedi_trials:padawan_trials_no_longer_eligible")
		sui.setOkButtonText("@jedi_trials:button_close")
		sui.sendTo(pPlayer)
	elseif (self:isOnKnightTrials(pPlayer) and not self:isEligibleForKnightTrials(pPlayer)) then
		local sui = SuiMessageBox.new("JediTrials", "emptyCallback")
		sui.setTitle("@jedi_trials:knight_trials_title")
		sui.setPrompt("@jedi_trials:knight_trials_no_longer_eligible")
		sui.setOkButtonText("@jedi_trials:button_close")
		sui.sendTo(pPlayer)
	end

	return 0
end

function JediTrials:unlockJediPadawan(pPlayer, dontSendSui, bypassRequirements, silent)
	if (pPlayer == nil) then
		return
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return
	end

	if (dontSendSui == nil or dontSendSui == false) then
		local sui = SuiMessageBox.new("JediTrials", "emptyCallback") -- No callback
		sui.setTitle("@jedi_trials:padawan_trials_title")
		sui.setPrompt("@jedi_trials:padawan_trials_completed")
		sui.sendTo(pPlayer)
	end

	if (not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_01")) then
		awardSkill(
			pPlayer,
			"force_title_jedi_rank_01",
			bypassRequirements == true
		)
	end

	awardSkill(
		pPlayer,
		"force_title_jedi_rank_02",
		bypassRequirements == true
	)

	-- Pre-9 Padawan entry box. The rest of the 4x4 Padawan tree is trained
	-- normally from the Jedi trainer.
	if (not CreatureObject(pPlayer):hasSkill("jedi_padawan")) then
		awardSkill(pPlayer, "jedi_padawan", true)
	end
	if (not CreatureObject(pPlayer):hasSkill("jedi_padawan_novice")) then
		awardSkill(pPlayer, "jedi_padawan_novice", true)
	end

	-- Give the new Padawan the first saber box so the saber chain is usable
	-- immediately; the remaining saber boxes are trained from the Jedi trainer.
	if (not CreatureObject(pPlayer):hasSkill("jedi_padawan_saber_01")) then
		awardSkill(pPlayer, "jedi_padawan_saber_01", true)
	end

	-- Mark newly-unlocked characters as native Pre-9 so the login migration
	-- never resets their later Knight/Master progress.
	writeScreenPlayData(pPlayer, "JediPre9", "converted", 1)

	writeScreenPlayData(pPlayer, "PadawanTrials", "completedTrials", 1)

	CreatureObject(pPlayer):playEffect("clienteffect/trap_electric_01.cef", "")
	CreatureObject(pPlayer):playMusicMessage("sound/music_become_jedi.snd")

	PlayerObject(pGhost):setJediState(2)

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("@jedi_spam:inventory_full_jedi_robe")
	else
		local pInventory = CreatureObject(pPlayer):getSlottedObject("inventory")
		local pItem = giveItem(pInventory, "object/tangible/wearables/robe/robe_jedi_padawan.iff", -1)
	end

	if not silent then
	sendMail("system", "@jedi_spam:welcome_subject", "@jedi_spam:welcome_body", CreatureObject(pPlayer):getFirstName())
	end
end

function JediTrials:unlockJediKnight(pPlayer, silent)
	if (pPlayer == nil) then
		return
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return
	end

	local knightRobe, unlockMusic, unlockString, enclaveLoc, enclaveName, jediState
	local councilType = self:getJediCouncil(pPlayer)

	if (councilType == self.COUNCIL_LIGHT) then
		knightRobe = "object/tangible/wearables/robe/robe_jedi_light_s01.iff"
		unlockMusic = "sound/music_become_light_jedi.snd"
		unlockString = "@jedi_trials:knight_trials_completed_light"
		enclaveLoc = { -5575, 4905, "yavin4" }
		enclaveName = "Light Jedi Enclave"
		jediState = 4
	elseif (councilType == self.COUNCIL_DARK) then
		knightRobe = "object/tangible/wearables/robe/robe_jedi_dark_s01.iff"
		unlockMusic = "sound/music_become_dark_jedi.snd"
		unlockString = "@jedi_trials:knight_trials_completed_dark"
		enclaveLoc = { 5079, 305, "yavin4" }
		enclaveName = "Dark Jedi Enclave"
		jediState = 8
	else
		printLuaError("Invalid council type in JediTrials:unlockJediKnight")
		return
	end

	self:setJediCouncil(pPlayer, councilType)
	writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_alignment", (councilType == self.COUNCIL_DARK) and "dark" or "light")
	writeScreenPlayData(pPlayer, "HolocronJedi", "jedi_alignment_locked", "1")

	if (not CreatureObject(pPlayer):hasSkill("force_title_jedi_rank_03")) then
		awardSkill(pPlayer, "force_title_jedi_rank_03")
	end

	-- Pre-9 Rank II entry tree. The old custom/FRS layer is gone, so the
	-- Knight's next tree is the stock light/dark journeyman tree.
	local sideRoot = "jedi_light_side_journeyman"
	local sideNovice = "jedi_light_side_journeyman_novice"
	if (councilType == self.COUNCIL_DARK) then
		sideRoot = "jedi_dark_side_journeyman"
		sideNovice = "jedi_dark_side_journeyman_novice"
	end
	if (not CreatureObject(pPlayer):hasSkill(sideRoot)) then
		awardSkill(pPlayer, sideRoot, true)
	end
	if (not CreatureObject(pPlayer):hasSkill(sideNovice)) then
		awardSkill(pPlayer, sideNovice, true)
	end

	writeScreenPlayData(pPlayer, "KnightTrials", "completedTrials", 1)
	CreatureObject(pPlayer):playMusicMessage(unlockMusic)
	playClientEffectLoc(pPlayer, "clienteffect/trap_electric_01.cef", CreatureObject(pPlayer):getZoneName(), CreatureObject(pPlayer):getPositionX(), CreatureObject(pPlayer):getPositionZ(), CreatureObject(pPlayer):getPositionY(), CreatureObject(pPlayer):getParentID())

	PlayerObject(pGhost):addWaypoint(enclaveLoc[3], enclaveName, "", enclaveLoc[1], 0, enclaveLoc[2], WAYPOINT_YELLOW, true, true, 0)
	PlayerObject(pGhost):setJediState(jediState)

	if not silent then
	local sui = SuiMessageBox.new("JediTrials", "emptyCallback") -- No callback
	sui.setTitle("@jedi_trials:knight_trials_title")
	sui.setPrompt(unlockString)
	sui.sendTo(pPlayer)
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("@jedi_spam:inventory_full_jedi_robe")
	else
		giveItem(pInventory, knightRobe, -1)
	end

end

function JediTrials:emptyCallback(pPlayer)
-- Do nothing.
end

function JediTrials:createClosestShrineWaypoint(pPlayer)
	local playerID = SceneObject(pPlayer):getObjectID()
	local shrineID = readData(playerID .. ":jediShrineWaypointID")

	local pShrine = getSceneObject(shrineID)

	if (pShrine ~= nil) then
		SceneObject(pShrine):destroyObjectFromWorld()
	end

	deleteData(playerID .. ":jediShrineWaypointID")

	pShrine = self:getNearestForceShrine(pPlayer)

	if (pShrine == nil) then
		return
	end

	self:createShrineWaypoint(pPlayer, pShrine)
end

function JediTrials:createShrineWaypoint(pPlayer, pShrine)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost ~= nil) then
		local zoneName = SceneObject(pShrine):getZoneName()
		local waypointID = PlayerObject(pGhost):addWaypoint(zoneName, zoneName:gsub("^%l", string.upper) .. " Force Shrine", "", SceneObject(pShrine):getWorldPositionX(), 0, SceneObject(pShrine):getWorldPositionY(), WAYPOINT_YELLOW, true, true, 0)
		writeData(SceneObject(pPlayer):getObjectID() .. ":jediShrineWaypointID", waypointID)
	end
end

function JediTrials:getRandomDifferentShrinePlanet(pPlayer)
	local shrinePlanet = self.shrinePlanets[getRandomNumber(1, #self.shrinePlanets)]
	local playerPlanet = SceneObject(pPlayer):getZoneName()
	local attempts = 0

	while (shrinePlanet == playerPlanet or not isZoneEnabled(shrinePlanet)) and attempts <= 50 do
		shrinePlanet = self.shrinePlanets[getRandomNumber(1, #self.shrinePlanets)]
		attempts = attempts + 1
	end

	if (attempts >= 50) then
		printLuaError("JediTrials:getRandomDifferentShrinePlanet failed to grab random shrine planet after 50 attempts.")
		return nil
	end

	return shrinePlanet
end

function JediTrials:getRandomShrineOnPlanet(planet)
	local shrineList = self.forceShrineIds[planet]
	local shrineID = shrineList[getRandomNumber(1, #shrineList)]
	local pShrine = getSceneObject(shrineID)
	local attempts = 0

	while pShrine == nil and attempts <= 50 do
		shrineID = shrineList[getRandomNumber(1, #shrineList)]
		pShrine = getSceneObject(shrineID)
		attempts = attempts + 1
	end

	if (attempts >= 50) then
		printLuaError("JediTrials:getRandomShrineOnPlanet failed to grab random shrine after 50 attempts.")
		return nil
	end

	return pShrine
end

function JediTrials:getNearestForceShrine(pPlayer)
	if (pPlayer == nil) then
		return nil
	end

	local planet = SceneObject(pPlayer):getZoneName()
	local onValidPlanet = false

	for i = 1, #self.shrinePlanets, 1 do
		if (self.shrinePlanets[i] == planet) then
			onValidPlanet = true
		end
	end

	if (not onValidPlanet) then
		planet = "naboo"
	end

	local pClosestShrine = nil
	local lastDist = 128000 -- Initialize as anything higher than a SWG zone.

	for i = 1, #self.forceShrineIds[planet], 1 do
		local shrineID = self.forceShrineIds[planet][i]
		local pShrine = getSceneObject(shrineID)

		if (pShrine ~= nil) then
			local curDist = SceneObject(pPlayer):getDistanceTo(pShrine)

			if (lastDist > curDist) then
				lastDist = curDist
				pClosestShrine = pShrine
			end
		end
	end

	return pClosestShrine
end

function JediTrials:setStartedTrials(pPlayer)
	if (self:isEligibleForPadawanTrials(pPlayer)) then
		writeScreenPlayData(pPlayer, "PadawanTrials", "startedTrials", 1)
	elseif (self:isEligibleForKnightTrials(pPlayer)) then
		writeScreenPlayData(pPlayer, "KnightTrials", "startedTrials", 1)
	end
end

function JediTrials:getTrialStateName(pPlayer, number)
	if (number == 0) then
		return nil
	elseif (self:isOnPadawanTrials(pPlayer)) then
		return "JediTrial:" .. padawanTrialQuests[number].trialName
	elseif (self:isOnKnightTrials(pPlayer)) then
		return "JediTrial:" .. knightTrialQuests[number].trialName
	else
		printLuaError("JediTrials:getTrialStateName, player " .. SceneObject(pPlayer):getCustomObjectName() .. " is not currently on padawan or knight trials (trial " .. number .. " sent)")
		return nil
	end
end

function JediTrials:setTrialPlanetAndCity(pPlayer, planet, city)
	writeScreenPlayData(pPlayer, "JediTrials", "trialLocPlanet", planet)
	writeScreenPlayData(pPlayer, "JediTrials", "trialLocCity", city)
end

function JediTrials:getTrialPlanetAndCity(pPlayer)
	local planet = readScreenPlayData(pPlayer, "JediTrials", "trialLocPlanet")
	local city = readScreenPlayData(pPlayer, "JediTrials", "trialLocCity")

	return { planet, city }
end

function JediTrials:setTrialLocation(pPlayer, x, z, y)
	writeScreenPlayData(pPlayer, "JediTrials", "trialLocX", x)
	writeScreenPlayData(pPlayer, "JediTrials", "trialLocZ", z)
	writeScreenPlayData(pPlayer, "JediTrials", "trialLocY", y)
end

function JediTrials:getTrialLocation(pPlayer)
	local locX = tonumber(readScreenPlayData(pPlayer, "JediTrials", "trialLocX"))
	local locZ = tonumber(readScreenPlayData(pPlayer, "JediTrials", "trialLocZ"))
	local locY = tonumber(readScreenPlayData(pPlayer, "JediTrials", "trialLocY"))

	if (locX == nil or locX == 0 or locY == nil or locY == 0) then
		return nil
	end

	return { locX, locZ, locY }
end

function JediTrials:hasTrialArea(pPlayer)
	local locData = self:getTrialLocation(pPlayer)

	if (locData == nil) then
		return false
	end

	local playerID = SceneObject(pPlayer):getObjectID()

	local areaID = readData(playerID .. ":mainLocSpawnAreaID")
	local pArea = getSceneObject(areaID)

	if (pArea == nil) then
		areaID = readData(playerID .. ":destroyAreaID")
		pArea = getSceneObject(areaID)
	end

	if (pArea == nil) then
		areaID = readData(playerID .. ":targetLocSpawnAreaID")
		pArea = getSceneObject(areaID)
	end

	return pArea ~= nil
end

function JediTrials:setCurrentTrial(pPlayer, num)
	writeScreenPlayData(pPlayer, "JediTrials", "currentTrial", num)
end

function JediTrials:getCurrentTrial(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "JediTrials", "currentTrial"))
end

function JediTrials:setJediCouncil(pPlayer, num)
	writeScreenPlayData(pPlayer, "JediTrials", "JediCouncil", num)
end

function JediTrials:getJediCouncil(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "JediTrials", "JediCouncil"))
end

function JediTrials:setTrialFailureCount(pPlayer, num)
	writeScreenPlayData(pPlayer, "JediTrials", "failureCount", num)
end

function JediTrials:getTrialsCompleted(pPlayer)
	if (self:isOnPadawanTrials(pPlayer)) then
		local completed = tonumber(readScreenPlayData(pPlayer, "PadawanTrials", "trialsCompleted"))

		if (completed == nil) then
			writeScreenPlayData(pPlayer, "PadawanTrials", "trialsCompleted", 0)
			return 0
		else
			return completed
		end
	elseif (self:isOnKnightTrials(pPlayer)) then
		local completed = tonumber(readScreenPlayData(pPlayer, "KnightTrials", "trialsCompleted"))

		if (completed == nil) then
			writeScreenPlayData(pPlayer, "KnightTrials", "trialsCompleted", 0)
			return 0
		else
			return completed
		end
	else
		return 0
	end
end

function JediTrials:setTrialsCompleted(pPlayer, num)
	if (self:isOnPadawanTrials(pPlayer)) then
		writeScreenPlayData(pPlayer, "PadawanTrials", "trialsCompleted", num)
	elseif (self:isOnKnightTrials(pPlayer)) then
		writeScreenPlayData(pPlayer, "KnightTrials", "trialsCompleted", num)
	end
end

function JediTrials:resetTrialData(pPlayer, trialType)
	if (trialType == "padawan") then
		deleteScreenPlayData(pPlayer, "PadawanTrials", "trialsCompleted")
		deleteScreenPlayData(pPlayer, "PadawanTrials", "startedTrials")
	elseif (trialType == "knight") then
		deleteScreenPlayData(pPlayer, "KnightTrials", "trialsCompleted")
		deleteScreenPlayData(pPlayer, "KnightTrials", "startedTrials")
		deleteScreenPlayData(pPlayer, "JediTrials", "JediCouncil")
	end

	deleteScreenPlayData(pPlayer, "JediTrials", "currentTrial")
	deleteScreenPlayData(pPlayer, "JediTrials", "failureCount")
end

function JediTrials:getTrialFailureCount(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "JediTrials", "failureCount"))
end

function JediTrials:getTrialNumByName(pPlayer, name)
	local trialTable

	if (self:isOnPadawanTrials(pPlayer)) then
		trialTable = padawanTrialQuests
	elseif (self:isOnKnightTrials(pPlayer)) then
		trialTable = knightTrialQuests
	else
		return -1
	end

	for i = 1, #trialTable, 1 do
		if trialTable[i].trialName == name then
			return i
		end
	end

	return -1
end

function JediTrials:completePadawanForTesting(pPlayer)
	writeScreenPlayData(pPlayer, "PadawanTrials", "startedTrials", 1)
	self:setTrialsCompleted(pPlayer, #padawanTrialQuests)
	self:unlockJediPadawan(pPlayer, true)
end

function JediTrials:completeKnightForTesting(pPlayer, councilType)
	writeScreenPlayData(pPlayer, "KnightTrials", "startedTrials", 1)
	writeScreenPlayData(pPlayer, "JediTrials", "JediCouncil", councilType)
	self:setTrialsCompleted(pPlayer, #knightTrialQuests)
	self:unlockJediKnight(pPlayer)

	local enclaveLoc

	if (isZoneEnabled("yavin4")) then
		if (councilType == self.COUNCIL_LIGHT) then
			enclaveLoc = { -5575, 0, 4905 }
		else
			enclaveLoc = { 5079, 0, 305 }
		end

		local player = CreatureObject(pPlayer)

		if (player:isRidingMount()) then
			player:dismount()
		end
		SceneObject(pPlayer):switchZone("yavin4", enclaveLoc[1], enclaveLoc[2], enclaveLoc[3], 0)
	end
end
