/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef BHSHIELDCOMMAND_H_
#define BHSHIELDCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/buffs/Buff.h"

class BhShieldCommand : public QueueCommand {
public:
	BhShieldCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		uint32 crc = STRING_HASHCODE("skill_buff_bh_shield");

		if (creature->hasBuff(crc)) {
			creature->removeBuff(crc);
			creature->sendSystemMessage("You lower your protective field.");
			return SUCCESS;
		}

		int actionCost = 150;

		if (creature->getHAM(CreatureAttribute::ACTION) <= actionCost) {
			creature->sendSystemMessage("You do not have enough action to raise your protective field.");
			return GENERALERROR;
		}

		// The field soaks a flat amount from every incoming hit. Buff skill mods
		// are capped at -125 by SkillModManager; combat clamps damage to a
		// minimum of 1, so this cannot turn damage into healing.
		ManagedReference<Buff*> buff = new Buff(creature, crc, 1800.0f, BuffType::SKILL);

		Locker locker(buff);

		buff->setSkillModifier("private_damage_susceptibility", -125);

		creature->addBuff(buff);

		creature->inflictDamage(creature, CreatureAttribute::ACTION, actionCost, false, true, false);

		creature->sendSystemMessage("You raise a protective field around yourself that absorbs incoming damage.");

		return SUCCESS;
	}
};

#endif //BHSHIELDCOMMAND_H_
