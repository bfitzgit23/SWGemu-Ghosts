GatekeeperTrialConvoTemplate = ConvoTemplate:new {
    initialScreen = "intro",
    templateType = "Lua",
    luaClassHandler = "GatekeeperTrialConvoHandler",
    screens = {}
}

local intro = ConvoScreen:new {
    id = "intro",
    leftDialog = "",
    customDialogText = "You have listened. You have studied. You have reached beyond what you once believed possible and touched the currents of the Force.\n\nBut knowledge alone does not make a Jedi.",
    stopConversation = "false",
    options = {{"Then what must I do?", "threshold"}}
}
GatekeeperTrialConvoTemplate:addScreen(intro)

local threshold = ConvoScreen:new {
    id = "threshold",
    leftDialog = "",
    customDialogText = "You stand at the threshold between knowing of the Force and beginning to live by it. What comes next cannot be taught by a holocron.\n\nThe Force will not always find you in moments of peace. Fear may cloud your judgement, pain may weaken your resolve, and an enemy may stand between you and your chosen path.",
    stopConversation = "false",
    options = {{"What must a Padawan possess?", "qualities"}}
}
GatekeeperTrialConvoTemplate:addScreen(threshold)

local qualities = ConvoScreen:new {
    id = "qualities",
    leftDialog = "",
    customDialogText = "A Padawan must possess more than knowledge.\n\nA Padawan must show discipline. Courage. Restraint. And the will to continue when the outcome is uncertain.",
    stopConversation = "false",
    options = {{"How do I prove that?", "trial"}}
}
GatekeeperTrialConvoTemplate:addScreen(qualities)

local trial = ConvoScreen:new {
    id = "trial",
    leftDialog = "",
    customDialogText = "Your final lesson is therefore not a lesson at all. It is a trial.\n\nAn adversary awaits you. You will face this challenge without further instruction from me.",
    stopConversation = "false",
    options = {{"How should I face this adversary?", "guidance"}}
}
GatekeeperTrialConvoTemplate:addScreen(trial)

local guidance = ConvoScreen:new {
    id = "guidance",
    leftDialog = "",
    customDialogText = "Do not fight merely to destroy your opponent.\n\nObserve. Adapt. Trust what you have learned. And above all, trust the Force.",
    stopConversation = "false",
    options = {{"And if I fail?", "failure"}}
}
GatekeeperTrialConvoTemplate:addScreen(guidance)

local failure = ConvoScreen:new {
    id = "failure",
    leftDialog = "",
    customDialogText = "If you fall, then you are not yet ready. Failure does not close the path before you. Learn from it. Return stronger, wiser, and better prepared.\n\nIf you prevail, you will have proven that you are ready to take your first true step along the Jedi path.",
    stopConversation = "false",
    options = {{"Will victory make me a Jedi?", "meaning"}}
}
GatekeeperTrialConvoTemplate:addScreen(failure)

local meaning = ConvoScreen:new {
    id = "meaning",
    leftDialog = "",
    customDialogText = "Victory will not make you a Jedi Master. It will not make you powerful. It will not mark the end of your training.\n\nIt will earn you the right to begin. To become a Padawan learner is to accept that there is still much you do not know. There is no shame in being a student. There is honour in choosing to become one.",
    stopConversation = "false",
    options = {{"I understand. What happens now?", "decision"}}
}
GatekeeperTrialConvoTemplate:addScreen(meaning)

local decision = ConvoScreen:new {
    id = "decision",
    leftDialog = "",
    customDialogText = "Beyond this moment, I can offer you no further guidance. The next step must be yours.\n\nWhen you are ready to face your final trial, acknowledge that you understand.",
    stopConversation = "false",
    options = {{"I Understand", "accept_trial"}, {"I am not ready yet.", "decline"}}
}
GatekeeperTrialConvoTemplate:addScreen(decision)

local acceptTrial = ConvoScreen:new {
    id = "accept_trial",
    leftDialog = "",
    customDialogText = "Very well. Face the dark presence that has answered your awakening. Your waypoint will reveal where it waits.",
    stopConversation = "true",
    options = {}
}
GatekeeperTrialConvoTemplate:addScreen(acceptTrial)

local decline = ConvoScreen:new {
    id = "decline",
    leftDialog = "",
    customDialogText = "Return when your resolve is equal to your knowledge. I will wait, but the Force will not wait forever.",
    stopConversation = "true",
    options = {}
}
GatekeeperTrialConvoTemplate:addScreen(decline)

local notReady = ConvoScreen:new {
    id = "not_ready",
    leftDialog = "",
    customDialogText = "The apparition regards you in silence. Your path has not yet brought you to this moment.",
    stopConversation = "true",
    options = {}
}
GatekeeperTrialConvoTemplate:addScreen(notReady)

local function addGatekeeperScreen(id, text, options, stop)
    local screen = ConvoScreen:new {
        id = id,
        leftDialog = "",
        customDialogText = text,
        stopConversation = stop and "true" or "false",
        options = options or {}
    }
    GatekeeperTrialConvoTemplate:addScreen(screen)
end

-- Knight alignment and four-opponent trial. Answer screens are deliberately
-- separate so the handler can update the existing temporary moral score.
addGatekeeperScreen("knight_intro", "You have come far since the day you first reached for the Force.", {{"Am I ready to become a Jedi Knight?", "knight_judgement"}})
addGatekeeperScreen("knight_judgement", "That is not a question I can answer from your strength alone.\n\nA Knight is defined not only by what they can do, but by what they choose to do when power gives them a choice. You have learned to wield the Force. Now I must learn what guides your hand.", {{"How will you judge me?", "knight_choices"}})
addGatekeeperScreen("knight_choices", "I will present you with choices. There are no enemies here. No lightsabers. No victory to claim. Only decisions.\n\nAnswer as you truly would. Do not tell me what you believe I wish to hear.", {{"Ask your questions.", "knight_q1"}})
addGatekeeperScreen("knight_q1", "An enemy who has hunted you for many days finally lies defeated before you. They are helpless and may one day threaten others again. What do you do?", {{"Show mercy. Defeat does not justify execution.", "knight_q1_light"}, {"Eliminate the future threat while I have the chance.", "knight_q1_dark"}})
addGatekeeperScreen("knight_q1_light", "Mercy can preserve what violence cannot. But mercy also carries responsibility.", {{"What is your next question?", "knight_q2"}})
addGatekeeperScreen("knight_q1_dark", "You would end the danger while it lies within your power. Remember that certainty can become its own weakness.", {{"What is your next question?", "knight_q2"}})
addGatekeeperScreen("knight_q2", "A settlement asks for your protection, but its leaders reject your authority. You know danger is still approaching. What do you do?", {{"Protect them regardless. Their lives matter more than their pride.", "knight_q2_light"}, {"Let them suffer the consequences of their defiance.", "knight_q2_dark"}})
addGatekeeperScreen("knight_q2_light", "Service offered only to the grateful is merely a transaction.", {{"What other choice would test me?", "knight_q3"}})
addGatekeeperScreen("knight_q2_dark", "You would make defiance carry a price. Power often teaches through consequence.", {{"What other choice would test me?", "knight_q3"}})
addGatekeeperScreen("knight_q3", "You discover forbidden knowledge. Its power could save someone you love, but using it means embracing teachings hidden for a reason. What do you do?", {{"Refuse it. Some powers demand too great a price.", "knight_q3_light"}, {"Claim its power. I will decide how it is used.", "knight_q3_dark"}})
addGatekeeperScreen("knight_q3_light", "You would not allow fear of loss to choose your path.", {{"Ask the final question.", "knight_q4"}})
addGatekeeperScreen("knight_q3_dark", "You trust your will more than the warnings of those who came before.", {{"Ask the final question.", "knight_q4"}})
addGatekeeperScreen("knight_q4", "A trusted ally betrays you and causes great harm. Later, they return willingly and ask forgiveness. What do you do?", {{"I would consider whether they can be redeemed.", "knight_q4_light"}, {"Betrayal must be answered with strength.", "knight_q4_dark"}})
addGatekeeperScreen("knight_q4_light", "Redemption is never certain, but you would leave room for it.", {})
addGatekeeperScreen("knight_q4_dark", "You would make betrayal carry an answer that cannot be mistaken.", {})
addGatekeeperScreen("knight_tie", "Your answers reveal conflict within you. You value peace, but understand the temptation of power.\n\nWhen peace and personal power cannot coexist, which do you surrender?", {{"I surrender power.", "knight_result_light"}, {"I surrender peace.", "knight_result_dark"}})
addGatekeeperScreen("knight_result_light", "Your answers reveal patience, mercy and service. You understand that possessing power does not grant the right to use it without restraint.\n\nThe path before you is the path of the Jedi.", {{"Then this is the path I choose.", "knight_accept_light"}, {"I need to reconsider my answers.", "knight_reconsider"}})
addGatekeeperScreen("knight_result_dark", "Your answers reveal passion, dominance and an unwillingness to surrender power. You believe strength exists to be exercised.\n\nThe path before you is the path of the Dark Jedi.", {{"Then this is the path I choose.", "knight_accept_dark"}, {"I need to reconsider my answers.", "knight_reconsider"}})
addGatekeeperScreen("knight_reconsider", "Then answer again, without expectation and without disguise.", {})
addGatekeeperScreen("knight_accept_light", "Your choice is made. The light path is now yours to walk.", {})
addGatekeeperScreen("knight_accept_dark", "Your choice is made. The dark path is now yours to claim.", {})
addGatekeeperScreen("knight_trial_intro", "Choosing a path does not make you a Knight. Your convictions have been revealed; now your ability to stand by them will be tested.\n\nFour opponents await you. You must overcome all four.", {{"What happens if I fail?", "knight_trial_failure"}})
addGatekeeperScreen("knight_trial_failure", "Then you learn. When you are prepared, you return. A trial is not diminished because it must be attempted more than once.", {{"And if I defeat them?", "knight_trial_victory"}})
addGatekeeperScreen("knight_trial_victory", "Then your apprenticeship ends. You will have demonstrated both conviction and the strength to carry it. You will stand not as a learner, but as a Jedi Knight.", {{"I am ready. Begin the trial.", "knight_trial_accept"}, {"I need more time.", "knight_trial_decline"}})
addGatekeeperScreen("knight_trial_accept", "Then stand by the path you chose. Your trial begins now.", {}, true)
addGatekeeperScreen("knight_trial_decline", "Your path is chosen. Return when you are prepared to defend it.", {}, true)

-- First Master trial conversations.
addGatekeeperScreen("master_first_light_intro", "You have travelled farther along this path than most who first touch the Force ever will.", {{"Am I ready to become a Jedi Master?", "master_first_light_ready"}})
addGatekeeperScreen("master_first_light_ready", "Ready? No. And that is precisely why this trial exists. Many mistake knowledge for wisdom, and strength for mastery.", {{"I have studied everything the holocrons could teach me.", "master_first_light_studies"}})
addGatekeeperScreen("master_first_light_studies", "You have sought knowledge, endured the disciplines of the Council, and grown in strength. But a Jedi Master must unite them. Knowledge without strength cannot defend; strength without wisdom destroys.", {{"How do I prove I possess both?", "master_first_light_opponent"}})
addGatekeeperScreen("master_first_light_opponent", "An ancient clone waits beyond this conversation, preserved to test those who would claim mastery. It will know only what you demonstrate before it.", {{"And if I defeat it?", "master_first_light_win"}})
addGatekeeperScreen("master_first_light_win", "You will earn Jedi Master Novice and begin the final stage of your ascent. Do not mistake Novice for completion.", {{"And if I fail?", "master_first_light_fail"}})
addGatekeeperScreen("master_first_light_fail", "You will wait one hour before challenging it again. Use that time to understand why you fell.", {{"I am ready. Summon the clone.", "master_first_accept"}, {"I am not ready yet.", "master_first_decline"}})
addGatekeeperScreen("master_first_dark_intro", "You have endured enemies, trials and teachings that would have destroyed lesser seekers.", {{"Then I have earned the title of Dark Jedi Master.", "master_first_dark_ready"}})
addGatekeeperScreen("master_first_dark_ready", "No. Survival is not dominion. The dark side rewards those who overcome.", {{"I have taken everything the holocrons could teach me.", "master_first_dark_studies"}})
addGatekeeperScreen("master_first_dark_studies", "You have taken their knowledge and bent it to your purpose. But knowledge is only potential. A Dark Jedi Master must prove that nothing can deny their ascent.", {{"What stands in my way?", "master_first_dark_opponent"}})
addGatekeeperScreen("master_first_dark_opponent", "An ancient clone. It will not kneel because you desire a title. You will make it understand.", {{"And when I destroy it?", "master_first_dark_win"}})
addGatekeeperScreen("master_first_dark_win", "You will become Dark Jedi Master Novice and enter the final stage. The title will be within reach, but not yet yours.", {{"And if it defeats me?", "master_first_dark_fail"}})
addGatekeeperScreen("master_first_dark_fail", "For one hour you will live with the knowledge that something stronger still exists. Then return and correct the failure.", {{"Summon it. I will destroy it.", "master_first_accept"}, {"Not yet.", "master_first_decline"}})
addGatekeeperScreen("master_first_accept", "Then face the ancient clone and prove what your studies have made of you.", {}, true)
addGatekeeperScreen("master_first_decline", "Then return when uncertainty no longer speaks louder than purpose.", {}, true)

-- Final Master trial conversations.
addGatekeeperScreen("master_final_light_intro", "Once, victory earned you the right to begin. You became a Padawan, then a Knight, and survived the first trial of mastery. Now only one question remains.", {{"Am I ready for the final trial?", "master_final_light_ready"}})
addGatekeeperScreen("master_final_light_ready", "You have completed the first Master trial, endured the required training, and learned every discipline. There are no further lessons I can give you.", {{"Then what remains?", "master_final_light_opponent"}})
addGatekeeperScreen("master_final_light_opponent", "One opponent. Revan Reborn awaits you. This is not preparation for a later test. This is the final confrontation.", {{"Why Revan?", "master_final_light_why"}})
addGatekeeperScreen("master_final_light_why", "Revan knew light and darkness: warrior, leader, conqueror and redeemer. Overcoming such an adversary demands everything your journey has taught you.", {{"And if I defeat Revan?", "master_final_light_win"}})
addGatekeeperScreen("master_final_light_win", "Then no higher trial remains. You will have proven your mastery and stand as a Jedi Master.", {{"And if I fall?", "master_final_light_fail"}})
addGatekeeperScreen("master_final_light_fail", "Then the title waits. Return when you are ready to prove the defeat temporary.", {{"I am ready. Send me to Revan.", "master_final_accept"}, {"I will face Revan later.", "master_final_decline"}})
addGatekeeperScreen("master_final_dark_intro", "You have taken every step demanded of you. Curiosity became hunger, power and victory. Every obstacle became another thing beneath your feet.", {{"Then there is nothing left to prove.", "master_final_dark_ready"}})
addGatekeeperScreen("master_final_dark_ready", "There is always something left to prove. A Dark Jedi Master who believes otherwise has already begun to weaken. Only one adversary remains.", {{"Who?", "master_final_dark_opponent"}})
addGatekeeperScreen("master_final_dark_opponent", "Luke Skywalker. His strength has survived wars, loss and temptation. He represents precisely what the dark side demands you overcome.", {{"Then I will break him.", "master_final_dark_warning"}})
addGatekeeperScreen("master_final_dark_warning", "Perhaps. Confidence is not victory. Skywalker will force you to prove every claim you have made.", {{"And when he dies?", "master_final_dark_win"}})
addGatekeeperScreen("master_final_dark_win", "Then nothing remains between you and the title of Dark Jedi Master.", {{"And if he defeats me?", "master_final_dark_fail"}})
addGatekeeperScreen("master_final_dark_fail", "Then return, destroy the weakness that allowed it, and challenge him again.", {{"I am ready. Bring me Luke Skywalker.", "master_final_accept"}, {"Not yet.", "master_final_decline"}})
addGatekeeperScreen("master_final_accept", "Then the final confrontation begins.", {}, true)
addGatekeeperScreen("master_final_decline", "The final adversary will remain. Return when you are ready.", {}, true)

-- Context screens selected dynamically by the handler.
addGatekeeperScreen("context_knight_not_ready", "Your apprenticeship is not yet complete.", {{"What remains?", "context_knight_not_ready_detail"}})
addGatekeeperScreen("context_knight_not_ready_detail", "Continue your holocron studies and training. When every current requirement is complete, summon me again.", {}, true)
addGatekeeperScreen("context_stage_wait", "Your knowledge has brought you to the threshold, but the required period of training has not yet passed.", {{"How much longer must I wait?", "context_stage_wait_detail"}})
addGatekeeperScreen("context_stage_wait_detail", "Time and training cannot be replaced by impatience. Return when the required period has ended.", {}, true)
addGatekeeperScreen("context_master_requirements", "Your holocron studies are complete, but the Council has not yet recognised the rank required for this trial.", {{"What remains?", "context_master_requirements_detail"}})
addGatekeeperScreen("context_master_requirements_detail", "Reach Council Rank Ten, then return and speak with me again.", {}, true)
addGatekeeperScreen("context_first_cooldown", "You have already challenged the trial. The lesson of that defeat has not yet had time to settle.", {{"When may I try again?", "context_first_cooldown_detail"}})
addGatekeeperScreen("context_first_cooldown_detail", "Your remaining recovery time is recorded by the Force. Return when that period has ended.", {}, true)
addGatekeeperScreen("context_final_timer", "You passed the first test, but mastery cannot be rushed simply because you desire the title.", {{"What am I waiting for?", "context_final_timer_detail"}})
addGatekeeperScreen("context_final_timer_detail", "Your final seven-day period of preparation has not ended. Continue your training and return when the required time has passed.", {}, true)
addGatekeeperScreen("context_missing_boxes", "The time has passed, but your training is incomplete.", {{"What remains?", "context_missing_boxes_detail"}})
addGatekeeperScreen("context_missing_boxes_detail", "All ten disciplines of your chosen Master path must be trained before the final confrontation.", {}, true)
addGatekeeperScreen("context_complete_light", "There is no trial left for me to give you. You have walked the path from student to Master. What comes next is determined by what you do with what you learned.", {{"I will remember.", "context_close"}})
addGatekeeperScreen("context_complete_dark", "You have taken everything this path demanded of you. No trial remains. Whether you keep the power you claimed is now your concern.", {{"I require nothing more.", "context_close"}})
addGatekeeperScreen("context_close", "Then go. The path beyond this point is yours alone.", {}, true)

addConversationTemplate("GatekeeperTrialConvoTemplate", GatekeeperTrialConvoTemplate)
