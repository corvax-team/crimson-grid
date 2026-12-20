/// Both slot menus must keep the active slot while its character is in the round.
/datum/preferences/proc/can_change_character_slot(mob/user)
	if(isnewplayer(user) || !("[default_slot]" in user.persistent_client.joined_as_slots))
		return TRUE
	if(check_rights_for(user.client, R_ADMIN))
		to_chat(user, span_warning("При смене слота в раунде данные могут сохраниться не у того персонажа."))
		return TRUE
	to_chat(user, span_warning("Пока вы в игре за этого персонажа, менять слот нельзя. Вернитесь в лобби, чтобы выбрать другого."))
	return FALSE

/// Tell the player why a sheet that owes freebie points cannot join. Returns TRUE if it can.
/mob/dead/new_player/proc/check_freebie_debt()
	var/datum/st_stat/freebie/budget = client?.prefs?.preference_storyteller_stats[STAT_FREEBIE_POINTS]
	if(!budget || budget.get_points() >= 0)
		return TRUE
	tgui_alert(src, "Нельзя войти в игру с отрицательным числом свободных пунктов! Исправьте настройки персонажа.", "О нет!")
	return FALSE

/// Older sheets saved the total paid, but not which categories can refund it.
/// Only infer the split if it matches the saved total. Never change scores or available points.
/datum/preferences/proc/restore_refund_categories()
	var/datum/st_stat/freebie/budget = preference_storyteller_stats[STAT_FREEBIE_POINTS]
	if(!budget || budget.freebie_cost_spent <= 0)
		return

	var/list/bought_by_pool = list()
	for(var/stat_type in preference_storyteller_stats)
		var/datum/st_stat/stat = preference_storyteller_stats[stat_type]
		if(stat.type == stat.abstract_type)
			// A category with a recorded cost already uses the new accounting.
			if(stat != budget && stat.freebie_cost_spent)
				return
			continue
		if(!stat.editable)
			continue
		var/bought = stat.get_pure_score() - stat.starting_score
		if(bought > 0)
			bought_by_pool[stat.abstract_type] += bought

	var/total = 0
	for(var/pool_type in bought_by_pool)
		var/datum/st_stat/pool = preference_storyteller_stats[pool_type]
		var/paid_dots = max(0, bought_by_pool[pool_type] - pool.starting_points())
		var/cost = paid_dots * pool.freebie_point_cost
		bought_by_pool[pool_type] = cost
		total += cost

	if(total != budget.freebie_cost_spent)
		return
	for(var/pool_type in bought_by_pool)
		var/datum/st_stat/pool = preference_storyteller_stats[pool_type]
		pool.freebie_cost_spent = bought_by_pool[pool_type]

/// Restore the unspent points of a saved sheet. Category pools cannot be negative.
/datum/st_stat/proc/load_points(amount)
	set_points(amount)

/// An automatically removed flaw can leave a debt. set_points would clear it on every reload.
/datum/st_stat/freebie/load_points(amount)
	points = amount || 0

/// The original category allowance is separate from the saved unspent points.
/datum/st_stat/proc/starting_points()
	return initial(points)
