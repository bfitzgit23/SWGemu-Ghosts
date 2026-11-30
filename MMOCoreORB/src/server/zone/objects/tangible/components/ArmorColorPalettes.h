/*
 * ArmorColorPalettes.h
 *
 * Palette lookup shared by the wearable colour menu and the colour callback so
 * both agree on which variables an item actually has.
 */

#ifndef ARMORCOLORPALETTES_H_
#define ARMORCOLORPALETTES_H_

#include "templates/customization/AssetCustomizationManagerTemplate.h"
#include "templates/SharedObjectTemplate.h"

class ArmorColorPalettes {
public:
	static void resolve(SharedObjectTemplate* objectTemplate, VectorMap<String, Reference<CustomizationVariable*> >& variables) {
		if (objectTemplate == nullptr)
			return;

		String appearanceFilename = objectTemplate->getAppearanceFilename();

		if (appearanceFilename.isEmpty())
			return;

		AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, false);

		// Ghosts: the client ships these meshes as .sat stubs, but the customization
		// table is keyed by the original .lmg mesh name. Retry with the mesh name.
		if (variables.isEmpty() && appearanceFilename.endsWith(".sat")) {
			String meshFilename = appearanceFilename;
			meshFilename = meshFilename.replaceAll(".sat", ".lmg");
			AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(meshFilename.hashCode(), variables, false);
		}
	}
};

#endif /* ARMORCOLORPALETTES_H_ */
