/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef INVISIBLECOMMAND_H_
#define INVISIBLECOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/buffs/ConcealBuff.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/buffs/Buff.h"
#include "server/chat/StringIdChatParameter.h"
#include "InvisibleReveal.h"
#include "engine/engine.h"

class InvisibleExpireTask : public Task {
	ManagedReference<CreatureObject*> player;
	uint32 buffCRC;

public:
	InvisibleExpireTask(CreatureObject* creature, uint32 crc) : player(creature), buffCRC(crc) {
	}

	void run() {
		Locker locker(player);

		if (!player->isOnline())
			return;

		bool wasInvisible = player->isInvisible();

		if (player->hasBuff(buffCRC))
			player->removeBuff(buffCRC);

		uint32 markerCRC = STRING_HASHCODE("skill_buff_invisible");

		if (player->hasBuff(markerCRC))
			player->removeBuff(markerCRC);

		if (!wasInvisible)
			return;

		player->setInvisible(false);
		revealInvisiblePlayer(player);

		player->sendSystemMessage("You are no longer invisible.");
	}
};

class InvisibleCommand : public QueueCommand {
public:
	InvisibleCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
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

		uint32 crc = STRING_HASHCODE("skill_buff_mask_scent");
		uint32 markerCRC = STRING_HASHCODE("skill_buff_invisible");

		// Casting again drops the cloak early, even while its cooldown is running.
		if (creature->hasBuff(markerCRC)) {
			bool wasInvisible = creature->isInvisible();

			creature->removeBuff(markerCRC);

			if (creature->hasBuff(crc))
				creature->removeBuff(crc);

			creature->removePendingTask("invisibleexpire");
			creature->setInvisible(false);

			if (wasInvisible)
				revealInvisiblePlayer(creature);

			creature->sendSystemMessage("You become visible.");

			return SUCCESS;
		}

		if (creature->hasBuff(crc) || creature->isInvisible()) {
			creature->sendSystemMessage("You are already concealed.");
			return GENERALERROR;
		}

		if (!creature->checkCooldownRecovery("invisible")) {
			int timeLeft = (creature->getCooldownTime("invisible")->getMiliTime() / 1000) - System::getTime();
			creature->sendSystemMessage("You must wait " + String::valueOf(timeLeft) + " seconds before fading from sight again.");
			return GENERALERROR;
		}

		int duration = 60;

		StringIdChatParameter startStringId("skl_use", "sys_conceal_start");
		StringIdChatParameter endStringId("skl_use", "sys_conceal_stop");

		String zoneName = zone->getZoneName();

		ManagedReference<ConcealBuff*> buff = new ConcealBuff(creature, creature, crc, duration, zoneName);

		Locker locker(buff, creature);

		buff->addState(CreatureState::MASKSCENT);
		buff->setSkillModifier("private_conceal", 50);
		buff->setStartMessage(startStringId);
		buff->setEndMessage(endStringId);

		creature->addBuff(buff);

		// Marker buff so a combat action can end the cloak without touching a
		// Conceal cast by another player.
		ManagedReference<Buff*> marker = new Buff(creature, markerCRC, duration + 10, BuffType::SKILL);

		creature->addBuff(marker);

		// setInvisible keeps the player out of new observers' views and makes
		// creatures unable to aggro or attack; switching zones makes every
		// current observer drop the object and re-add it through sendTo. This
		// is required even in combat: without it the player would stay visible
		// but unattackable until the cloak broke.
		creature->setInvisible(true);
		creature->switchZone(zoneName, creature->getPositionX(), creature->getPositionZ(), creature->getPositionY(), creature->getParentID(), false);

		Reference<Task*> task = new InvisibleExpireTask(creature, crc);
		creature->addPendingTask("invisibleexpire", task, duration * 1000);

		creature->addCooldown("invisible", getCooldown());

		creature->sendSystemMessage("You fade from sight.");

		return SUCCESS;
	}
};

#endif //INVISIBLECOMMAND_H_
