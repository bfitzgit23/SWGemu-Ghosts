/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef DRAGFROMSHADOWSCOMMAND_H_
#define DRAGFROMSHADOWSCOMMAND_H_

#include "ForcePowersQueueCommand.h"
#include "templates/params/creature/CreatureAttribute.h"

#include <cmath>

class DragFromShadowsCommand : public ForcePowersQueueCommand {
public:

	DragFromShadowsCommand(const String& name, ZoneProcessServer* server)
		: ForcePowersQueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		ManagedReference<SceneObject*> targetObject = server->getZoneServer()->getObject(target);

		if (targetObject == nullptr || !targetObject->isCreatureObject() || targetObject == creature)
			return INVALIDTARGET;

		CreatureObject* targetCreo = cast<CreatureObject*>(targetObject.get());

		if (targetCreo->isDead() || targetCreo->isIncapacitated()) {
			creature->sendSystemMessage("The dead and the unconscious have nothing left to drag from the shadows.");
			return GENERALERROR;
		}

		if (!checkDistance(creature, targetObject, range))
			return TOOFAR;

		if (!CollisionManager::checkLineOfSight(creature, targetObject)) {
			creature->sendSystemMessage("@cbt_spam:los_fail"); //You lost sight of your target.
			return GENERALERROR;
		}

		if (!playerEntryCheck(creature, targetCreo))
			return GENERALERROR;

		if (!targetCreo->isAttackableBy(creature)) {
			creature->sendSystemMessage("You cannot drag that target from the shadows.");
			return GENERALERROR;
		}

		uint64 parentID = creature->getParentID();

		// The pull needs solid ground: no ships, vehicles or mounts, and the target
		// must share the caster's cell or outdoor space.
		if (parentID != 0) {
			ManagedReference<SceneObject*> parent = creature->getParent().get();

			if (parent == nullptr || !parent->isCellObject()) {
				creature->sendSystemMessage("You cannot reach through the shadows from here.");
				return GENERALERROR;
			}
		}

		if (targetCreo->getParentID() != parentID) {
			creature->sendSystemMessage("You must share the same ground as your target to drag it from the shadows.");
			return GENERALERROR;
		}

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		int cost = getFrsModifiedForceCost(creature);

		if (ghost != nullptr && ghost->getForcePower() < cost) {
			creature->sendSystemMessage("@jedi_spam:no_force_power"); //You do not have enough Force Power to peform that action.
			return GENERALERROR;
		}

		if (!creature->checkCooldownRecovery("dragfromshadows")) {
			int timeLeft = (creature->getCooldownTime("dragfromshadows")->getMiliTime() / 1000) - System::getTime();
			String waitMessage = "You must wait " + String::valueOf(timeLeft) + " seconds before reaching into the shadows again.";
			creature->sendSystemMessage(waitMessage);
			return GENERALERROR;
		}

		// Drag the target out of the shadows and drop it at the caster's feet.
		float casterX = creature->getPositionX();
		float casterZ = creature->getPositionZ();
		float casterY = creature->getPositionY();

		float dx = targetCreo->getPositionX() - casterX;
		float dy = targetCreo->getPositionY() - casterY;
		float distance = sqrtf(dx * dx + dy * dy);

		if (distance < 0.01f) {
			dx = 1.0f;
			dy = 0.0f;
			distance = 1.0f;
		}

		float newX = casterX + (dx / distance) * 1.5f;
		float newY = casterY + (dy / distance) * 1.5f;

		// Keep the target on its own ground plane when the two are at very different heights.
		float newZ = targetCreo->getPositionZ();

		if (fabsf(casterZ - newZ) <= 1.5f)
			newZ = casterZ;

		targetCreo->teleport(newX, newZ, newY, parentID);

		targetCreo->setPosture(CreaturePosture::KNOCKEDDOWN, true, true);

		int damage = 150 + System::random(100);

		targetCreo->inflictDamage(creature, CreatureAttribute::HEALTH, damage, true, true, true);

		if (ghost != nullptr)
			ghost->setForcePower(ghost->getForcePower() - cost);

		VisibilityManager::instance()->increaseVisibility(creature, visMod);

		creature->doAnimation("force_push");

		String casterMessage = "You reach through the shadows and drag " + targetCreo->getDisplayedName() + " to your feet.";
		creature->sendSystemMessage(casterMessage);

		String targetMessage = "The shadows lurch around you and drag you to " + creature->getDisplayedName() + ".";
		targetCreo->sendSystemMessage(targetMessage);

		int cooldownTime = getCooldown();

		if (cooldownTime <= 0)
			cooldownTime = 45000;

		creature->addCooldown("dragfromshadows", cooldownTime);

		return SUCCESS;
	}

};

#endif //DRAGFROMSHADOWSCOMMAND_H_
