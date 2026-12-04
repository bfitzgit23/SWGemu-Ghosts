/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef CLOAKCOMMAND_H_
#define CLOAKCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/buffs/ConcealBuff.h"
#include "server/chat/StringIdChatParameter.h"

class CloakCommand : public QueueCommand {
public:
	CloakCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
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

		// Same buff the camouflage AI checks for, so creatures lose track of the
		// player exactly as they do with Conceal and Force Cloak.
		uint32 crc = STRING_HASHCODE("skill_buff_mask_scent");

		if (creature->hasBuff(crc)) {
			creature->sendSystemMessage("You are already concealed.");
			return GENERALERROR;
		}

		if (creature->hasBuff(STRING_HASHCODE("skill_buff_mask_scent_self"))) {
			creature->sendSystemMessage("You cannot cloak while masking your scent.");
			return GENERALERROR;
		}

		int camouflage = creature->getSkillMod("camouflage");

		if (camouflage <= 0) {
			creature->sendSystemMessage("You lack the camouflage skill required to cloak yourself.");
			return GENERALERROR;
		}

		if (!creature->checkCooldownRecovery("cloak")) {
			int timeLeft = (creature->getCooldownTime("cloak")->getMiliTime() / 1000) - System::getTime();
			creature->sendSystemMessage("You must wait " + String::valueOf(timeLeft) + " seconds before pulling your camouflage cloak around yourself again.");
			return GENERALERROR;
		}

		// Same duration and conceal strength Conceal gives a camouflage kit.
		int camoMod = camouflage / 2;
		int duration = 40 * camoMod;

		StringIdChatParameter startStringId("skl_use", "sys_conceal_start"); // You are now concealed from view by complex camouflage.
		StringIdChatParameter endStringId("skl_use", "sys_conceal_stop");	// You are no longer concealed from view.

		String zoneName = zone->getZoneName();

		ManagedReference<ConcealBuff*> buff = new ConcealBuff(creature, creature, crc, duration, zoneName);

		Locker locker(buff, creature);

		buff->addState(CreatureState::MASKSCENT);
		buff->setSkillModifier("private_conceal", camoMod);
		buff->setStartMessage(startStringId);
		buff->setEndMessage(endStringId);

		creature->addBuff(buff);

		creature->doAnimation("heal_self");

		creature->sendSystemMessage("You pull your camouflage cloak around yourself, blending into your surroundings.");

		creature->addCooldown("cloak", getCooldown());

		return SUCCESS;
	}
};

#endif //CLOAKCOMMAND_H_
