/datum/preference_middleware/numina
	action_delegations = list(
		"set_numina_level" = PROC_REF(set_numina_level),
		"clear_numina_levels" = PROC_REF(clear_numina_levels)
	)

/datum/preference_middleware/numina/get_ui_data(mob/user)
	if(preferences.current_window != PREFERENCE_TAB_CHARACTER_PREFERENCES)
		return list()

	var/list/data = list()
	data["numina_levels"] = list()
	data["available_numina"] = list()
	data["numina_points_available"] = 0
	data["numina_points_spent"] = 0

	var/datum/subsplat/hunter_type/hunter_type = get_hunter_type_of_prefs(preferences)
	if(!hunter_type)
		return data

	for(var/numina_type in hunter_type.hunter_numina)
		if(ispath(numina_type, /datum/discipline/numina))
			data["available_numina"] += "[numina_type]"

	var/points_spent = 0
	for(var/numina_path in preferences.numina_levels)
		var/level = preferences.numina_levels[numina_path]
		data["numina_levels"]["[numina_path]"] = level
		points_spent += level

	data["numina_points_spent"] = points_spent
	data["numina_points_available"] = hunter_type.numina_points

	var/client/C = preferences?.parent
	var/playtime = 0
	if(C)
		playtime = C.calc_exp_type(EXP_TYPE_SOCIETY_OF_LEOPOLD)
		if(playtime < 0)
			playtime = 0
	data["true_faith_playtime_minutes"] = playtime
	var/list/req = list()
	for(var/lvl in 1 to 5)
		req["[lvl]"] = get_true_faith_required_minutes(lvl)
	data["true_faith_required_minutes"] = req

	return data

/datum/preference_middleware/numina/get_constant_data()
	var/list/data = list()
	for(var/numina_type in valid_subtypesof(/datum/discipline/numina))
		var/datum/discipline/numina/numina = new numina_type
		if(!numina.selectable)
			qdel(numina)
			continue
		data["[numina_type]"] = list(
			"name" = numina.name,
			"desc" = numina.desc,
			"max_level" = numina.max_selectable_level || length(numina.all_powers),
			"icon" = initial(numina.icon),
			"icon_state" = numina.icon_state,
		)
		qdel(numina)
	return data

/datum/preference_middleware/numina/proc/set_numina_level(list/params, mob/user)
	SHOULD_NOT_SLEEP(TRUE)

	if(!isnewplayer(user) && ("[user.client.prefs.default_slot]" in user.persistent_client.joined_as_slots))
		to_chat(user, span_warning("Нельзя менять точки Нумин у персонажа, который уже играл в этом раунде."))
		return FALSE

	var/numina_key = params["numina"]
	var/new_level = text2num(params["level"])
	if(!numina_key || isnull(new_level))
		return FALSE

	new_level = round(new_level)
	if(new_level < 0 || new_level > 5)
		return FALSE

	var/datum/subsplat/hunter_type/hunter_type = get_hunter_type_of_prefs(preferences)
	var/numina_type = text2path(numina_key)
	if(!hunter_type || !numina_type)
		return FALSE
	if(!(numina_type in hunter_type.hunter_numina))
		return FALSE

	var/old_level = preferences.numina_levels[numina_key] || 0

	if(numina_type == /datum/discipline/numina/true_faith && new_level > old_level)
		var/required = get_true_faith_required_minutes(new_level)
		var/playtime = 0
		if(user?.client)
			playtime = user.client.calc_exp_type(EXP_TYPE_SOCIETY_OF_LEOPOLD)
			if(playtime < 0)
				playtime = 0
		if(playtime < required)
			to_chat(user, span_warning("Недостаточно времени на ролях Общества Леопольда для этого уровня Истинной Веры. Нужно [required/60] ч, у вас [playtime/60] ч."))
			return FALSE

	var/current_total = 0
	for(var/n in preferences.numina_levels)
		current_total += preferences.numina_levels[n]
	var/new_total = current_total - old_level + new_level

	if(new_level > old_level && new_total > hunter_type.numina_points)
		return FALSE

	preferences.numina_levels[numina_key] = new_level
	preferences.save_character()
	return TRUE

/datum/preference_middleware/numina/proc/clear_numina_levels(list/params, mob/user)
	if(!isnewplayer(user) && ("[user.client.prefs.default_slot]" in user.persistent_client.joined_as_slots))
		to_chat(user, span_warning("Нельзя менять точки Нумин у персонажа, который уже играл в этом раунде."))
		return FALSE
	preferences.numina_levels = list()
	preferences.save_character()
	return TRUE

/datum/preferences/proc/apply_numina_prefs(mob/living/carbon/human/character, datum/splat/hunter/hunter_splat)
	if(!hunter_splat || !character)
		return
	for(var/numina_path in numina_levels)
		var/level = numina_levels[numina_path]
		if(!level)
			continue
		var/numina_type = text2path(numina_path)
		if(!numina_type)
			continue
		if(numina_type == /datum/discipline/numina/true_faith && character.client)
			var/max_level = get_max_true_faith_level_for_client(character.client)
			if(level > max_level)
				level = max_level
				numina_levels[numina_path] = level
				if(level <= 0)
					continue
		character.give_st_numina(numina_type, level)

/proc/get_hunter_type_of_prefs(datum/preferences/prefs)
	if(!ispath(prefs.read_preference(/datum/preference/choiced/splats), /datum/splat/hunter))
		return null
	var/type_id = prefs.read_preference(/datum/preference/choiced/subsplat/hunter_type)
	return get_hunter_type(type_id)
