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
#include "templates/params/PaletteColorCustomizationVariable.h"

class ArmorColorPalettes {
public:
	static void resolve(SharedObjectTemplate* objectTemplate, VectorMap<String, Reference<CustomizationVariable*> >& variables) {
		if (objectTemplate == nullptr)
			return;

		String appearanceFilename = objectTemplate->getAppearanceFilename();

		if (appearanceFilename.isEmpty())
			return;

		// The shared blend sliders are body-shape sliders, not colours. Keeping them
		// out of the map means nobody can pick one and open an empty colour box.
		AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, true);

		// Ghosts: the client ships these meshes as .sat stubs, but the customization
		// table is keyed by the original .lmg mesh name. Retry with the mesh name.
		if (variables.isEmpty() && appearanceFilename.endsWith(".sat")) {
			String meshFilename = appearanceFilename;
			meshFilename = meshFilename.replaceAll(".sat", ".lmg");
			AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(meshFilename.hashCode(), variables, true);
		}
	}

	// Colour variables only, in the map's (alphabetical) order. The client's colour
	// box shows an empty palette for any variable that is not a
	// PaletteColorCustomizationVariable, so the menu and the callback must only ever
	// pass names collected here.
	static void palettes(SharedObjectTemplate* objectTemplate, Vector<String>& names) {
		VectorMap<String, Reference<CustomizationVariable*> > variables;

		resolve(objectTemplate, variables);

		for (int i = 0; i < variables.size(); ++i) {
			Reference<CustomizationVariable*> variable = variables.elementAt(i).getValue();

			if (variable == nullptr)
				continue;

			if (dynamic_cast<PaletteColorCustomizationVariable*>(variable.get()) == nullptr)
				continue;

			names.add(variables.elementAt(i).getKey());
		}
	}
};

#endif /* ARMORCOLORPALETTES_H_ */
