/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef BACTAJABCOMMAND_H_
#define BACTAJABCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"

class BactaJabCommand : public QueueCommand {
public:
	BactaJabCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!creature->isPlayerCreature())
			return GENERALERROR;

		int res = doCommonMedicalCommandChecks(creature);

		if (res != SUCCESS)
			return res;

		if (!creature->checkCooldownRecovery("bactajab")) {
			int timeLeft = (creature->getCooldownTime("bactajab")->getMiliTime() / 1000) - System::getTime();
			creature->sendSystemMessage("You must wait " + String::valueOf(timeLeft) + " seconds before using another bacta jab.");
			return GENERALERROR;
		}

		int maxHealth = creature->getMaxHAM(CreatureAttribute::HEALTH);
		int health = creature->getHAM(CreatureAttribute::HEALTH);

		if (health >= maxHealth) {
			creature->sendSystemMessage("You are already at full health.");
			return GENERALERROR;
		}

		int actionCost = 100;

		if (creature->getHAM(CreatureAttribute::ACTION) <= actionCost) {
			creature->sendSystemMessage("You do not have enough action to use a bacta stim.");
			return GENERALERROR;
		}

		int healAmount = Math::max(500, Math::min(2500, maxHealth / 4));

		int healed = creature->healDamage(creature, CreatureAttribute::HEALTH, healAmount);

		creature->inflictDamage(creature, CreatureAttribute::ACTION, actionCost, false, true, false);

		creature->doAnimation("heal_self");
		creature->playEffect("clienteffect/healing_healdamage.cef", "");

		creature->addCooldown("bactajab", getCooldown());

		creature->sendSystemMessage("You jab yourself with a bacta stim, healing " + String::valueOf(healed) + " health.");

		return SUCCESS;
	}
};

#endif //BACTAJABCOMMAND_H_
