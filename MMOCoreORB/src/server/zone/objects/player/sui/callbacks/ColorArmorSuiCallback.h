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
	// skillMod is the client's colour range, so every window of a recolour sends
	// the same value.
	static const int COLORRANGE = 255;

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

		// Ghosts: armor can carry one to four colour palettes. Offer the next one in
		// order after each colour is picked; the player cancels to stop. Only real
		// colour variables count - the old code walked the whole variable map and
		// could hand the client a body-shape slider, which opened an empty palette.
		Vector<String> palettes;
		ArmorColorPalettes::palettes(armorRehueTano->getObjectTemplate(), palettes);

		int palettePosition = -1;

		for (int i = 0; i < palettes.size(); ++i) {
			if (palettes.get(i) == palette) {
				palettePosition = i;
				break;
			}
		}

		int nextPosition = palettePosition + 1;

		if (palettePosition < 0 || nextPosition >= palettes.size())
			return;

		String nextPalette = palettes.get(nextPosition);

		ManagedReference<SuiColorBox*> secondBox = new SuiColorBox(creature, SuiWindowType::COLOR_ARMOR);
		secondBox->setCallback(new ColorArmorSuiCallback(server));
		secondBox->setColorPalette(nextPalette);
		secondBox->setUsingObject(armorRehueTano);
		secondBox->setSkillMod(COLORRANGE);

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost != nullptr) {
			ghost->addSuiBox(secondBox);
			creature->sendMessage(secondBox->generateMessage());
		}
	}
};

#endif /* COLORARMORSUICALLBACK_H_ */
