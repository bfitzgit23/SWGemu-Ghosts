/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef TRANSFERITEMWEAPONCOMMAND_H_
#define TRANSFERITEMWEAPONCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/managers/objectcontroller/ObjectController.h"
#include "server/zone/objects/tangible/weapon/WeaponObject.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/objects/player/sessions/TradeSession.h"

class TransferItemWeaponCommand : public QueueCommand {
public:

	TransferItemWeaponCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		/*
		creature->info("transfer item weapon");

		StringBuffer infoMsg;
		infoMsg << "target: 0x" << hex << target << " arguments" << arguments.toString();
		creature->info(infoMsg.toString());
		*/

		StringTokenizer tokenizer(arguments.toString());

		if (!tokenizer.hasMoreTokens())
			return GENERALERROR;

		uint64 destinationID = tokenizer.getLongToken();
		int transferType = tokenizer.getIntToken(); // I've seen -1 usually.. 4 when equipping most clothes (I think -1 is remove)
		float unknown1 = tokenizer.getFloatToken();
		float unknown2 = tokenizer.getFloatToken();
		float unknown3 = tokenizer.getFloatToken();

		creature->info(true) << "GhostsEquip: transferItemWeapon request from " << creature->getDisplayedName() << " destination=" << destinationID << " type=" << transferType << " item=" << target;
		ManagedReference<TradeSession*> tradeContainer = creature->getActiveSession(SessionFacadeType::TRADE).castTo<TradeSession*>();

		if (tradeContainer != nullptr) {
			server->getZoneServer()->getPlayerManager()->handleAbortTradeMessage(creature);
		}

		ManagedReference<SceneObject*> objectToTransfer = server->getZoneServer()->getObject(target);

		if (objectToTransfer == nullptr) {
			creature->error("objectToTransfer nullptr in transferItemWeapon command");
			return GENERALERROR;
		}

		const String templateName = objectToTransfer->getObjectTemplate() != nullptr ? objectToTransfer->getObjectTemplate()->getTemplateFileName() : String("unknown");

		if (!objectToTransfer->checkContainerPermission(creature, ContainerPermissions::MOVECONTAINER)) {
			creature->error("GhostsEquip: no MOVECONTAINER permission on " + templateName);
			return GENERALERROR;
		}

		ManagedReference<SceneObject*> objectsParent = objectToTransfer->getParent().get();

		if (objectsParent == nullptr) {
			creature->error("GhostsEquip: item " + templateName + " has no parent");
			return GENERALERROR;
		}

		if (!objectsParent->checkContainerPermission(creature, ContainerPermissions::MOVEOUT)) {
			creature->error("GhostsEquip: no MOVEOUT permission from parent of " + templateName);
			return GENERALERROR;
		}

		if (!objectToTransfer->isWeaponObject() && !objectToTransfer->isInstrument() && !objectToTransfer->isFishingPoleObject()) {
			creature->error("objectToTransfer is neither a weapon object nor an instrument/fishing pole in transferItemWeapon");
			return GENERALERROR;
		}

		if (!objectToTransfer->isASubChildOf(creature)) {
			creature->error("GhostsEquip: " + templateName + " is not inside the player");
			return GENERALERROR;
		}

		ManagedReference<SceneObject*> destinationObject = server->getZoneServer()->getObject(destinationID);

		if (destinationObject == nullptr) {
			creature->error("destinationObject nullptr in tansferItemWeapon command");
			return GENERALERROR;
		}

		if (destinationObject != creature) {
			creature->error("destinationObject is not creature in transferItemWeapon command");
			return GENERALERROR;
		}

		if (transferType == 4) {
			ManagedReference<SceneObject*> parent = objectToTransfer->getParent().get();

			if (parent == nullptr) {
				creature->error("objectToTransfer parent is nullptr in transferItemWeapon command");
				return GENERALERROR;
			}

			ZoneServer* zoneServer = server->getZoneServer();
			ObjectController* objectController = zoneServer->getObjectController();

			String errorDescription;
			int transferPreProcess = destinationObject->canAddObject(objectToTransfer, transferType, errorDescription);

			if (transferPreProcess == TransferErrorCode::SLOTOCCUPIED) {
				// Ghosts: a rifle needs both hands, a pistol or a knuckler only the right
				// one. Free every slot the weapon claims, not just the first, and put
				// the occupants back if the weapon still cannot go in.
				int arrangementGroup = transferType - 4;
				const Vector<String>* descriptors = objectToTransfer->getArrangementDescriptorSize() > arrangementGroup ? objectToTransfer->getArrangementDescriptor(arrangementGroup) : nullptr;

				Vector<ManagedReference<SceneObject*>> movedOut;
				bool blocked = false;

				if (descriptors != nullptr) {
					for (int i = 0; i < descriptors->size(); ++i) {
						ManagedReference<SceneObject*> occupant = destinationObject->getSlottedObject(descriptors->get(i));

						if (occupant == nullptr || occupant == objectToTransfer)
							continue;

						if (!objectController->transferObject(occupant, parent, -1, true, true)) {
							blocked = true;
							break;
						}

						movedOut.add(occupant);
					}
				}

				if (blocked) {
					for (int i = 0; i < movedOut.size(); ++i)
						objectController->transferObject(movedOut.get(i), destinationObject, transferType, true);

					creature->error("GhostsEquip: could not move the occupying item out of the way for " + templateName);

					return GENERALERROR;
				}

				if (!objectController->transferObject(objectToTransfer, destinationObject, transferType, true)) {
					for (int i = 0; i < movedOut.size(); ++i)
						objectController->transferObject(movedOut.get(i), destinationObject, transferType, true);

					creature->error("GhostsEquip: swap transfer refused for " + templateName);

					return GENERALERROR;
				}
			} else if (transferPreProcess != 0) {
				creature->error("GhostsEquip: canAddObject refused " + templateName + " code " + String::valueOf(transferPreProcess) + " '" + errorDescription + "'");
				if (errorDescription.length() > 1)
					creature->sendSystemMessage(errorDescription);

				return GENERALERROR;
			} else {
				if (!objectController->transferObject(objectToTransfer, destinationObject, transferType, true))
					return GENERALERROR;
			}

			if (creature == destinationObject) {

				if (objectToTransfer->isWeaponObject()) {
					WeaponObject* weaponObject = cast<WeaponObject*>( objectToTransfer.get());

					creature->setWeapon(weaponObject, true);

					if (creature->isPlayerCreature()) {
						CreatureObject* playerCreature = creature;

						if (weaponObject->isCertifiedFor(playerCreature)) {
							weaponObject->setCertified(true);
						} else {
							playerCreature->sendSystemMessage("@combat_effects:no_proficiency"); //You lack the necessary skills to use this weapon properly. Damage with this weapon will be greatly reduced
							weaponObject->setCertified(false);
						}

						PlayerObject* ghost = playerCreature->getPlayerObject();

						if (creature->hasBuff(STRING_HASHCODE("centerofbeing")))
							creature->removeBuff(STRING_HASHCODE("centerofbeing"));

						ManagedReference<PlayerManager*> playerManager = creature->getZoneServer()->getPlayerManager();
						if (playerManager != nullptr) {
							creature->setLevel(playerManager->calculatePlayerLevel(creature));
						}
					}

				}
			}

		} else {
			creature->error("unknown transferType in transferItemWeapon command");
		}

		return SUCCESS;
	}

};

#endif //TRANSFERITEMWEAPONCOMMAND_H_

