/datum/splat/hunter
	name = "Hunter"
	ru_name = "Охотник"
	id = SPLAT_HUNTER
	desc = "Смертный, узревший ночь и объявивший ей войну."

	half_splat = TRUE
	can_frenzy = FALSE
	splat_priority = SPLAT_PRIO_HUNTER

	splat_traits = list(TRAIT_HUNTER_TYPES)

	incompatible_splats = list()

	var/datum/subsplat/hunter_type/hunter_type

/datum/splat/hunter/get_features()
	var/list/features = ..().Copy()
	features |= "hunter_type"
	return features
