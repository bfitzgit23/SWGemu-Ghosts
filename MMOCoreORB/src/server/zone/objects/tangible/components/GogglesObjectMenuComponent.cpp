/*
 * LightsaberObjectMenuComponent.cpp
 *
 *  Created on: 3/11/2012
 *      Author: kyle
 */

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/sui/colorbox/SuiColorBox.h"
#include "GogglesObjectMenuComponent.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/player/sui/callbacks/ColorGogglesSuiCallback.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/tangible/components/ArmorColorPalettes.h"
#include "templates/customization/AssetCustomizationManagerTemplate.h"

void GogglesObjectMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {

	if (!sceneObject->isTangibleObject())
		return;

	TangibleObjectMenuComponent::fillObjectMenuResponse(sceneObject, menuResponse, player);

	if (sceneObject->isASubChildOf(player)) {
		menuResponse->addRadialMenuItem(81, 3, "@sui:color_lens");

		if (sceneObject->getObjectTemplate()->getFullTemplateString() == "object/tangible/wearables/goggles/goggles_s01.iff")
			menuResponse->addRadialMenuItem(82, 3, "@sui:color_frame");
	}
}

int GogglesObjectMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* player, byte selectedID) const {
	if (!sceneObject->isTangibleObject())
		return 0;

	if (!sceneObject->isASubChildOf(player))
		return 0;

	if (selectedID == 81 || selectedID == 82) {

		ManagedReference<SceneObject*> parent = sceneObject->getParent().get();
		if (parent != nullptr && parent->isPlayerCreature()) {
			player->sendSystemMessage("@error_message:equipped_goggles");
			return 0;
		}

		// Handle color change.

		ZoneServer* server = player->getZoneServer();

		if (server != nullptr) {

			// Colour variables only: a body-shape slider or a mesh without customization
			// data would open an empty colour box and make the goggles look uncolour-able.
			Vector<String> palettes;
			ArmorColorPalettes::palettes(sceneObject->getObjectTemplate(), palettes);

			if (palettes.isEmpty()) {
				player->sendSystemMessage("These goggles cannot be recolored.");
				return 0;
			}

			// The Sui Box.
			ManagedReference<SuiColorBox*> cbox = new SuiColorBox(player, SuiWindowType::COLOR_GOGGLES);
			cbox->setCallback(new ColorGogglesSuiCallback(server));

			if (selectedID == 81 && palettes.size() > 1)
				cbox->setColorPalette(palettes.get(1));
			else
				cbox->setColorPalette(palettes.get(0));

			cbox->setUsingObject(sceneObject);

			// Add to player.
			ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
			ghost->addSuiBox(cbox);
			player->sendMessage(cbox->generateMessage());
		}

	}


	return TangibleObjectMenuComponent::handleObjectMenuSelect(sceneObject, player, selectedID);
}
