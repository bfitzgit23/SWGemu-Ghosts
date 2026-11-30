/*
 * TravelTerminalImplementation.cpp
 *
 *  Created on: 31/05/2010
 *      Author: victor
 *  Updated on: Thu Oct 13 08:34:42 PDT 2011 by lordkator - use getPlanetTravelPoint() instead of trying to resolve here
 */

#include "server/zone/objects/tangible/terminal/travel/TravelTerminal.h"
#include "server/zone/Zone.h"
#include "server/zone/managers/planet/PlanetManager.h"
#include "server/zone/packets/player/EnterTicketPurchaseModeMessage.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/region/CityRegion.h"

int TravelTerminalImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	if (selectedID != 20)
		return 0;

	PlanetTravelPoint* ptp = resolveTravelPointFor(player);

	// Complain loudly if we failed to find a travel point for this terminal
	if (ptp == nullptr) {
		error("TravelTerminalImplementation::handleObjectMenuSelect(" + String::valueOf(getObjectID()) + ") Could not determine related PlanetTravelPoint");
		return 0;
	}

	EnterTicketPurchaseModeMessage* etpm = new EnterTicketPurchaseModeMessage(ptp);
	player->sendMessage(etpm);

	return 0;
}

PlanetTravelPoint* TravelTerminalImplementation::resolveTravelPoint() {
	return resolveTravelPointFor(nullptr);
}

PlanetTravelPoint* TravelTerminalImplementation::resolveTravelPointFor(CreatureObject* player) {
	Zone* zone = getZone();

	if (zone == nullptr)
		return nullptr;

	ManagedReference<PlanetManager*> planetManager = zone->getPlanetManager();

	if (planetManager == nullptr)
		return nullptr;

	ManagedReference<SceneObject*> rootParent = getRootParent();

	String rootTemplate = "null";

	if (rootParent != nullptr && rootParent->getObjectTemplate() != nullptr)
		rootTemplate = rootParent->getObjectTemplate()->getFullTemplateString();

	// Child objects of a structure do not always resolve a city region on their
	// own: prefer the city of the building this terminal belongs to, then the
	// terminal's own, then the city of the player using it.
	ManagedReference<CityRegion*> cityRegion = nullptr;

	if (rootParent != nullptr)
		cityRegion = rootParent->getCityRegion().get();

	if (cityRegion == nullptr)
		cityRegion = getCityRegion().get();

	if (cityRegion == nullptr && player != nullptr)
		cityRegion = player->getCityRegion().get();

	PlanetTravelPoint* ptp = nullptr;

	if (cityRegion != nullptr && !cityRegion->isClientRegion()) {
		const String& cityName = cityRegion->getCityRegionName();

		ptp = planetManager->getPlanetTravelPoint(cityName);

		if (ptp == nullptr) {
			// Player-city shuttle points are only registered when the city shuttle
			// is scheduled, five minutes after boot. Register the city's point from
			// the shuttleport building right away so the terminal never falls back
			// to a static outpost somewhere else on the planet.
			Vector3 position = (rootParent != nullptr) ? rootParent->getWorldPosition() : getWorldPosition();

			PlanetTravelPoint* cityPoint = new PlanetTravelPoint(zone->getZoneName(), cityName, position, position, nullptr, 6.f);
			cityPoint->setInterplanetary(true);

			planetManager->addPlayerCityTravelPoint(cityPoint);

			ptp = cityPoint;

			info(true) << "TRAVELDBG registered missing player-city travel point '" << cityName << "' in zone "
				<< zone->getZoneName() << " at " << position.toString();
		}
	}

	// A travel terminal inside a starport must resolve to an interplanetary
	// travel point. Using the unrestricted nearest-point lookup here can bind
	// the terminal to a nearby shuttleport after shuttle positions are updated.
	if (ptp == nullptr && rootTemplate.contains("starport"))
		ptp = planetManager->getNearestPlanetTravelPoint(_this.getReferenceUnsafeStaticCast(), 16000.f, true);

	// A terminal standing right next to a travel point (city shuttleport, NPC
	// shuttleport platform) belongs to that point; the wide search below is only
	// a fallback for terminals placed away from any known point.
	if (ptp == nullptr)
		ptp = planetManager->getNearestPlanetTravelPoint(_this.getReferenceUnsafeStaticCast(), 64.f);

	if (ptp == nullptr)
		ptp = planetManager->getNearestPlanetTravelPoint(_this.getReferenceUnsafeStaticCast());

	planetTravelPoint = ptp;

	if (ptp == nullptr) {
		error("TravelTerminalImplementation::resolveTravelPoint(" + String::valueOf(getObjectID()) + ") Could not determine related PlanetTravelPoint");
	} else {
		info(true) << "TRAVELDBG terminal " << getObjectID() << " pos=" << getWorldPosition().toString()
			<< " root=" << rootTemplate
			<< " city=" << ((cityRegion != nullptr) ? cityRegion->getCityRegionName() : String("null"))
			<< " resolved='" << ptp->getPointName() << "' zone=" << zone->getZoneName()
			<< " at " << ptp->getDeparturePosition().toString();
	}

	return ptp;
}

void TravelTerminalImplementation::notifyInsertToZone(Zone* zone) {
	TerminalImplementation::notifyInsertToZone(zone);
}
