/*
 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */


#ifndef FORCEMEDITATETASK_H_
#define FORCEMEDITATETASK_H_

#include "engine/engine.h"
#include "server/chat/StringIdChatParameter.h"
#include "server/zone/managers/stringid/StringIdManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "templates/params/creature/CreatureAttribute.h"

class ForceMeditateTask: public Task {
	ManagedReference<CreatureObject*> player;
	String moodString;

public:
	ForceMeditateTask(CreatureObject* pl) {
		player = pl;
	}

	void setMoodString(const String& ms) {
		moodString = ms;
	}

	String getMoodString() {
		return moodString;
	}

	void healWounds() {
		Vector<uint8> woundedPools;

		// Collect every pool that still has wounds.
		for (uint8 i = 0; i < 9; ++i) {
			if (player->getWounds(i) > 0)
				woundedPools.add(i);
		}

		if (woundedPools.size() <= 0)
			return;

		int heal = 20 + System::random(10);

		// Mend a random wounded pool, capped at the wounds it has.
		uint8 pool = woundedPools.get(System::random(woundedPools.size() - 1));

		heal = Math::min(player->getWounds(pool), heal);

		player->healWound(player, pool, heal, true, false);

		StringIdChatParameter healParams("teraskasi", "prose_curewound");
		healParams.setTO(CreatureAttribute::getName(pool));
		healParams.setDI(heal);
		player->sendSystemMessage(healParams);
	}

	void healBattleFatigue() {
		int shockWounds = player->getShockWounds();

		if (shockWounds <= 0)
			return;

		int heal = Math::min(shockWounds, (int) (10 + System::random(5)));

		player->addShockWounds(-heal, true, false);

		String statStr = StringIdManager::instance()->getStringId(String("@jedi_spam:battle_fatigue").hashCode()).toString();

		StringIdChatParameter fatigueParams("jedi_spam", "heal_self");
		fatigueParams.setTO(statStr);
		fatigueParams.setDI(heal);
		player->sendSystemMessage(fatigueParams);
	}

	void run() {
		Locker playerLocker(player);

		try {
			Reference<ForceMeditateTask*> fmeditateTask = player->getPendingTask("forcemeditate").castTo<ForceMeditateTask*>();

			if (!player->isMeditating())
				return;

			// Force meditation mends the body as well as the spirit:
			// wounds and battle fatigue heal each tick, like Teras Kasi meditation.
			healWounds();
			healBattleFatigue();

			if (fmeditateTask != nullptr)
				fmeditateTask->reschedule(5000);

		} catch (Exception& e) {
			player->error("unreported exception caught in ForceMeditateTask::activate");
		}
	}

};

#endif /* FORCEMEDITATETASK_H_ */
