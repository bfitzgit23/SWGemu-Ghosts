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
#include "server/zone/objects/tangible/components/ArmorColorPalettes.h"

class ColorArmorSuiCallback : public SuiCallback {
public:
	// skillMod doubles as the client's color range, so its value also says whether
	// this is the first window of a two step recolour.
	static const int FIRSTWINDOW = 255;
	static const int SECONDWINDOW = 254;

	ColorArmorSuiCallback(ZoneServer* serv) : SuiCallback(serv) {
	}

	void run(CreatureObject* creature, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		if (!sui->isColorPicker() || cancelPressed)
			return;

		if (!creature->isPlayerCreature())
			return;

		if (args->size() < 1)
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

		if (cBox->getSkillMod() != FIRSTWINDOW)
			return;

		// Ghosts: armor has a second palette slot (primary and secondary). The colour
		// menu only ever opened one of them, so offer the next palette after the first
		// colour is picked - the player can cancel to keep a single colour.
		VectorMap<String, Reference<CustomizationVariable*> > variables;
		ArmorColorPalettes::resolve(armorRehueTano->getObjectTemplate(), variables);

		int palettePosition = -1;

		for (int i = 0; i < variables.size(); ++i) {
			if (variables.elementAt(i).getKey() == palette) {
				palettePosition = i;
				break;
			}
		}

		if (palettePosition < 0 || variables.size() < 2)
			return;

		int nextPosition = palettePosition + 1;

		if (nextPosition >= variables.size())
			nextPosition = 0;

		String nextPalette = variables.elementAt(nextPosition).getKey();

		if (nextPalette == palette)
			return;

		ManagedReference<SuiColorBox*> secondBox = new SuiColorBox(creature, SuiWindowType::COLOR_ARMOR);
		secondBox->setCallback(new ColorArmorSuiCallback(server));
		secondBox->setColorPalette(nextPalette);
		secondBox->setUsingObject(armorRehueTano);
		secondBox->setSkillMod(SECONDWINDOW);

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost != nullptr) {
			ghost->addSuiBox(secondBox);
			creature->sendMessage(secondBox->generateMessage());
		}
	}
};

#endif /* COLORARMORSUICALLBACK_H_ */
