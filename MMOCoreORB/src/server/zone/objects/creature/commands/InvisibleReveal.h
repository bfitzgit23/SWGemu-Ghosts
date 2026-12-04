/*
		Copyright <SWGEmu>
	See file COPYING for copying conditions.*/

#ifndef INVISIBLEREVEAL_H_
#define INVISIBLEREVEAL_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/Zone.h"

/**
 * A player who was invisible was removed from nearby observers' views. Once the
 * invisible flag is cleared, send the object to players in range so they get a
 * create packet without forcing a zone reload.
 */
inline void revealInvisiblePlayer(CreatureObject* creature) {
	if (creature == nullptr || creature->isInvisible())
		return;

	Zone* zone = creature->getZone();

	if (zone == nullptr)
		return;

	SortedVector<ManagedReference<TreeEntry*>> players;

	Vector3 worldPosition = creature->getWorldPosition();

	zone->getInRangePlayers(worldPosition.getX(), worldPosition.getZ(), worldPosition.getY(), 120.f, &players);

	for (int i = 0; i < players.size(); ++i) {
		SceneObject* observer = cast<SceneObject*>(players.get(i).get());

		if (observer != nullptr && observer != creature)
			creature->sendTo(observer, false);
	}
}

#endif //INVISIBLEREVEAL_H_
