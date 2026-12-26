#include "EnclaveContainerComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/player/variables/FrsData.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/intangible/tasks/PetControlDeviceStoreTask.h"
#include "server/zone/managers/frs/FrsManager.h"

namespace {
	// GHOSTS-ENCLAVE: FRS rank skills can be granted without FRS seat data
	// (for example a Council Leader promoted by hand).  Return the highest
	// rank held for one enclave side, or -1 if the player has no rank on it.
	int getEnclaveSkillRank(CreatureObject* creature, int enclaveType) {
		if (creature == nullptr)
			return -1;

		static const char* lightSkills[12] = {
			"force_rank_light_novice",
			"force_rank_light_rank_01",
			"force_rank_light_rank_02",
			"force_rank_light_rank_03",
			"force_rank_light_rank_04",
			"force_rank_light_rank_05",
			"force_rank_light_rank_06",
			"force_rank_light_rank_07",
			"force_rank_light_rank_08",
			"force_rank_light_rank_09",
			"force_rank_light_rank_10",
			"force_rank_light_master"
		};

		static const char* darkSkills[12] = {
			"force_rank_dark_novice",
			"force_rank_dark_rank_01",
			"force_rank_dark_rank_02",
			"force_rank_dark_rank_03",
			"force_rank_dark_rank_04",
			"force_rank_dark_rank_05",
			"force_rank_dark_rank_06",
			"force_rank_dark_rank_07",
			"force_rank_dark_rank_08",
			"force_rank_dark_rank_09",
			"force_rank_dark_rank_10",
			"force_rank_dark_master"
		};

		const char** skills = nullptr;

		if (enclaveType == FrsManager::COUNCIL_LIGHT)
			skills = lightSkills;
		else if (enclaveType == FrsManager::COUNCIL_DARK)
			skills = darkSkills;
		else
			return -1;

		for (int i = 11; i >= 0; --i) {
			if (creature->hasSkill(skills[i]))
				return i;
		}

		return -1;
	}
}

bool EnclaveContainerComponent::checkContainerPermission(SceneObject* sceneObject, CreatureObject* creature, uint16 permission) const {
	if (sceneObject->isBuildingObject())
		return checkBuildingPermission(sceneObject, creature, permission);
	else if (sceneObject->isCellObject())
		return checkCellPermission(sceneObject, creature, permission);

	return StructureContainerComponent::checkContainerPermission(sceneObject, creature, permission);
}

bool EnclaveContainerComponent::checkBuildingPermission(SceneObject* sceneObject, CreatureObject* creature, uint16 permission) const {
	if (permission != ContainerPermissions::WALKIN)
		return StructureContainerComponent::checkContainerPermission(sceneObject, creature, permission);

	PlayerObject* ghost = creature->getPlayerObject();

	if (ghost == nullptr)
		return false;

	bool storedPet = false;

	for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
		ManagedReference<AiAgent*> object = ghost->getActivePet(i);

		if (object != nullptr) {
			ManagedReference<PetControlDevice*> pcd = object->getControlDevice().get().castTo<PetControlDevice*>();

			if (pcd == nullptr)
				continue;

			Reference<PetControlDeviceStoreTask*> task = new PetControlDeviceStoreTask(pcd, creature, true);
			task->execute();

			storedPet = true;
		}
	}

	if (storedPet)
		creature->sendSystemMessage("@pvp_rating:enclave_deny_pet_entry"); // As you are not permitted to bring any pets or hirelings into the enclave. They have been returned to your data pad for you.

	if (ghost->hasGodMode())
		return true;

	int enclaveType = 0;

	if (sceneObject->getServerObjectCRC() == STRING_HASHCODE("object/building/yavin/light_enclave.iff"))
		enclaveType = FrsManager::COUNCIL_LIGHT;
	else if (sceneObject->getServerObjectCRC() == STRING_HASHCODE("object/building/yavin/dark_enclave.iff"))
		enclaveType = FrsManager::COUNCIL_DARK;
	else
		return false;

	FrsData* frsData = ghost->getFrsData();

	if (frsData == nullptr)
		return false;

	if (frsData->getCouncilType() == enclaveType)
		return true;

	// GHOSTS-ENCLAVE: a player with rank skills for this enclave side can enter,
	// even when the stored FRS council data is out of date.
	if (getEnclaveSkillRank(creature, enclaveType) >= 0)
		return true;

	creature->sendSystemMessage("@pvp_rating:enclave_deny_entry"); // A strange force repels you and keeps you from entering.

	return false;
}


bool EnclaveContainerComponent::checkCellPermission(SceneObject* sceneObject, CreatureObject* creature, uint16 permission) const {
	if (permission != ContainerPermissions::WALKIN)
		return ContainerComponent::checkContainerPermission(sceneObject, creature, permission);

	if (!creature->isPlayerCreature())
		return false;

	PlayerObject* ghost = creature->getPlayerObject();

	if (ghost == nullptr)
		return false;

	if (ghost->hasGodMode())
		return true;

	int enclaveType = 0;

	ManagedReference<SceneObject*> enclave = sceneObject->getParent().get();

	if (enclave == nullptr)
		return false;

	if (enclave->getServerObjectCRC() == STRING_HASHCODE("object/building/yavin/light_enclave.iff"))
		enclaveType = FrsManager::COUNCIL_LIGHT;
	else if (enclave->getServerObjectCRC() == STRING_HASHCODE("object/building/yavin/dark_enclave.iff"))
		enclaveType = FrsManager::COUNCIL_DARK;
	else
		return false;

	FrsData* frsData = ghost->getFrsData();

	if (frsData == nullptr)
		return false;

	int frsRank = -1;

	if (frsData->getCouncilType() == enclaveType)
		frsRank = frsData->getRank();

	// GHOSTS-ENCLAVE: also honor FRS rank skills for this enclave side.
	int skillRank = getEnclaveSkillRank(creature, enclaveType);

	if (frsRank < 0 && skillRank < 0)
		return false;

	int effectiveRank = (frsRank > skillRank) ? frsRank : skillRank;

	FrsManager* frsManager = creature->getZoneServer() != nullptr ? creature->getZoneServer()->getFrsManager() : nullptr;
	int roomRequirement = frsManager != nullptr ? frsManager->getRoomRequirement(sceneObject->getObjectID()) : 0;

	return effectiveRank >= roomRequirement;
}

int EnclaveContainerComponent::notifyObjectRemoved(SceneObject* sceneObject, SceneObject* object, SceneObject* destination) const {
	CreatureObject* creo = object->asCreatureObject();

	if (creo == nullptr || sceneObject->getObjectID() != FrsManager::ARENA_CELL)
		return ContainerComponent::notifyObjectRemoved(sceneObject, object, destination);

	FrsManager* frsMan = creo->getZoneServer()->getFrsManager();

	if (frsMan->isPlayerFightingInArena(creo->getObjectID())) {
		frsMan->handleLeftArena(creo);
	}

	return ContainerComponent::notifyObjectRemoved(sceneObject, object, destination);
}
