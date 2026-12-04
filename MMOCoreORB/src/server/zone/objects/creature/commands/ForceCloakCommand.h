/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef FORCECLOAKCOMMAND_H_
#define FORCECLOAKCOMMAND_H_

#include "JediQueueCommand.h"
#include "server/zone/objects/creature/buffs/ConcealBuff.h"

class ForceCloakFadeTask : public Task {
	ManagedReference<CreatureObject*> player;

public:
	ForceCloakFadeTask(CreatureObject* creo) {
		player = creo;
	}

	void run() {
		if (player == nullptr || !player->isOnline())
			return;

		Locker locker(player);

		uint32 crc = STRING_HASHCODE("skill_buff_mask_scent");

		// Only announce the fade if the cloak actually ended (not recast in the meantime).
		if (!player->hasBuff(crc)) {
			String fadeMessage = "Your Force cloak fades.";
			player->sendSystemMessage(fadeMessage);
		}
	}
};

class ForceCloakCommand : public JediQueueCommand {
public:

	ForceCloakCommand(const String& name, ZoneProcessServer* server)
		: JediQueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		Zone* zone = creature->getZone();

		if (zone == nullptr)
			return GENERALERROR;

		// The concealment buff is the same one the camouflage AI checks for,
		// so creatures lose track of the player the way they do with Conceal.
		uint32 crc = STRING_HASHCODE("skill_buff_mask_scent");

		if (creature->hasBuff(crc) || creature->hasBuff(STRING_HASHCODE("skill_buff_mask_scent_self")) || creature->getSkillModFromBuffs("private_conceal") > 0) {
			creature->sendSystemMessage("You are already hidden from the eyes of the Force.");
			return GENERALERROR;
		}

		if (!creature->checkCooldownRecovery("forcecloak")) {
			int timeLeft = (creature->getCooldownTime("forcecloak")->getMiliTime() / 1000) - System::getTime();
			String waitMessage = "You must wait " + String::valueOf(timeLeft) + " seconds before calling on the Force cloak again.";
			creature->sendSystemMessage(waitMessage);
			return GENERALERROR;
		}

		int res = doJediForceCostCheck(creature);

		if (res != SUCCESS)
			return res;

		String zoneName = zone->getZoneName();

		ManagedReference<ConcealBuff*> buff = new ConcealBuff(creature, creature, crc, duration, zoneName);

		Locker locker(buff, creature);

		buff->addState(CreatureState::MASKSCENT);
		buff->setSkillModifier("private_conceal", 50);

		creature->addBuff(buff);

		// Pay the Force cost without raising Jedi visibility: a cloak is meant to hide you.
		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost != nullptr)
			ghost->setForcePower(ghost->getForcePower() - getFrsModifiedForceCost(creature));

		creature->doAnimation("heal_self");

		String effectFile = "clienteffect/pl_force_absorb_self.cef";
		creature->playEffect(effectFile);

		String cloakMessage = "You draw the Force around yourself like a cloak, hiding your presence from the creatures around you.";
		creature->sendSystemMessage(cloakMessage);

		creature->addPendingTask("forcecloakfade", new ForceCloakFadeTask(creature), (duration + 1) * 1000);

		int cooldownTime = getCooldown();

		if (cooldownTime <= 0)
			cooldownTime = 180000;

		creature->addCooldown("forcecloak", cooldownTime);

		return SUCCESS;
	}

};

#endif //FORCECLOAKCOMMAND_H_
