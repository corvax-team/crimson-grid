/proc/get_hunter_type(hunter_type_identifier)
	RETURN_TYPE(/datum/subsplat/hunter_type)

	if (ispath(hunter_type_identifier))
		return GLOB.hunter_types[hunter_type_identifier]
	else if (istext(hunter_type_identifier))
		return GLOB.hunter_types[GLOB.hunter_type_list[hunter_type_identifier]]
	else
		return hunter_type_identifier

/mob/living/carbon/human/proc/set_hunter_type(setting_type, joining_round)
	var/datum/splat/hunter/hunter = get_splat(/datum/splat/hunter)
	if(!hunter)
		return

	var/datum/subsplat/hunter_type/previous_type = hunter.hunter_type
	var/datum/subsplat/hunter_type/new_type = get_hunter_type(setting_type)

	if(previous_type != new_type)
		hunter.clear_numina(src)

	previous_type?.on_lose(src)

	hunter.hunter_type = new_type

	if(!new_type)
		return

	new_type.on_gain(src, hunter, joining_round)

/mob/living/proc/get_hunter_type_current()
	RETURN_TYPE(/datum/subsplat/hunter_type)

	var/datum/splat/hunter/hunter = get_splat(/datum/splat/hunter)
	return hunter?.hunter_type
