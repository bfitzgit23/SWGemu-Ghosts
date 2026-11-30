/*
 * ColorArmorSuiCallback.h
 *
 *  Created on: 2/4/2013
 *      Author: bluree
 *		Credits: TA & Valk
 */

#ifndef COLORARMORSUICALLBACK_H_
#define COLORARMORSUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/player/sui/colorbox/SuiColorBox.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "templates/customization/AssetCustomizationManagerTemplate.h"
#include "templates/SharedObjectTemplate.h"


class ColorArmorSuiCallback : public SuiCallback {
public:
	ColorArmorSuiCallback(ZoneServer* serv) : SuiCallback(serv) {
	}

	void run(CreatureObject* creature, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		if (!sui->isColorPicker() || cancelPressed)
			return;

		if (!creature->isPlayerCreature())
			return;

		SuiColorBox* cBox = cast<SuiColorBox*>(sui);

		int index = Integer::valueOf(args->get(0).toString());

		String palette = cBox->getColorPalette();

		ManagedReference<SceneObject*> armorRehue = cBox->getUsingObject().get();

		if (armorRehue == nullptr)
			return;

		ManagedReference<TangibleObject*> armorRehueTano = armorRehue->asTangibleObject();

		if (armorRehueTano == nullptr)
			return;

		{
			Locker locker(armorRehueTano, creature);

			armorRehueTano->setCustomizationVariable(palette, index, true);
		}

		// Ghosts: armor has two palette slots (primary and secondary). The colour
		// window only ever edited one of them, so after the last palette is set ask
		// for the other one too - the player can cancel to keep a single colour.
		String nextPalette;

		String appearanceFilename = armorRehueTano->getObjectTemplate()->getAppearanceFilename();

		if (!appearanceFilename.isEmpty()) {
			VectorMap<String, Reference<CustomizationVariable*> > variables;
			AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, false);

			if (variables.isEmpty() && appearanceFilename.endsWith(".sat")) {
				String meshFilename = appearanceFilename.replaceAll(".sat", ".lmg");
				AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(meshFilename.hashCode(), variables, false);
			}

			int palettePosition = -1;

			for (int i = 0; i < variables.size(); ++i) {
				if (variables.elementAt(i).getKey() == palette) {
					palettePosition = i;
					break;
				}
			}

			if (variables.size() > 1 && palettePosition == variables.size() - 1)
				nextPalette = variables.elementAt(0).getKey();
		}

		if (nextPalette.isEmpty())
			return;

		ManagedReference<SuiColorBox*> secondBox = new SuiColorBox(creature, SuiWindowType::COLOR_ARMOR);
		secondBox->setCallback(new ColorArmorSuiCallback(server));
		secondBox->setColorPalette(nextPalette);
		secondBox->setUsingObject(armorRehueTano);
		secondBox->setSkillMod(255);

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost != nullptr) {
			ghost->addSuiBox(secondBox);
			creature->sendMessage(secondBox->generateMessage());
		}
	}
};

#endif /* COLORARMORSUICALLBACK_H_ */
