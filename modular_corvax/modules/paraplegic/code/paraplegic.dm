/datum/quirk/paraplegic
	ru_name = "Параплегия"
	value = -9
	darkpack_allowed = TRUE

/**
 * Only offer the flaw to mortals.
 *
 * Arguments:
 * * mob_splat - Splat type path, or SPLAT_NONE for a mortal.
 */
/datum/quirk/paraplegic/is_splat_appropriate(datum/splat/mob_splat)
	return !ispath(mob_splat)

/**
 * Check the actual body too, because its splat can differ from the saved character.
 *
 * Arguments:
 * * new_holder - Character about to receive this quirk.
 * * quirk_transfer - TRUE when moving an existing quirk to another body.
 * * client_source - Client that supplied the quirk, if any.
 * * unique - TRUE runs the one-time setup for a newly gained quirk.
 * * announce - TRUE shows the gain message for a new quirk.
 */
/datum/quirk/paraplegic/add_to_holder(mob/living/new_holder, quirk_transfer = FALSE, client/client_source, unique = TRUE, announce = TRUE)
	if(length(new_holder?.splats))
		return FALSE
	return ..()

/**
 * Show Russian labels for the saved choices.
 */
/datum/preference/choiced/paraplegic/compile_constant_data()
	var/list/data = ..()
	data[CHOICED_PREFERENCE_DISPLAY_NAMES] = list(
		"Default" = "Ноги парализованы",
		"Amputee" = "Ног нет",
	)
	return data
