-- Darth Revan's look using the proven black Sith robe and raised Exar hood.
-- (The Revan-specific robe item cannot be instantiated on this server: its
-- shared_robe_revan.iff client template is not in the server TRE set.)
revan_outfit = {
	{
		{objectTemplate = "object/tangible/wearables/robe/exar_cultist_hood_up.iff", customizationVariables = {}},
		{objectTemplate = "object/tangible/wearables/robe/robe_jedi_black_01.iff", customizationVariables = {}},
	}
}

addOutfitGroup("revan_outfit", revan_outfit)
