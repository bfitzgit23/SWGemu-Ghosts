/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef REQUESTJEDITRAININGCOMMAND_H_
#define REQUESTJEDITRAININGCOMMAND_H_

#include "server/zone/managers/jedi/JediManager.h"

class RequestJediTrainingCommand : public QueueCommand {
public:

	RequestJediTrainingCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		JediManager::instance()->requestJediTrainingCommand(creature);

		return SUCCESS;
	}

};

#endif //REQUESTJEDITRAININGCOMMAND_H_
