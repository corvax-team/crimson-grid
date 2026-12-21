/// Both slot menus must keep the active slot while its character is in the round.
/datum/preferences/proc/can_change_character_slot(mob/user)
	if(isnewplayer(user) || !("[default_slot]" in user.persistent_client.joined_as_slots))
		return TRUE
	if(check_rights_for(user.client, R_ADMIN))
		to_chat(user, span_warning("При смене слота в раунде данные могут сохраниться не у того персонажа."))
		return TRUE
	to_chat(user, span_warning("Пока вы в игре за этого персонажа, менять слот нельзя. Вернитесь в лобби, чтобы выбрать другого."))
	return FALSE

/// Why the loaded sheet cannot enter the round, or null if it can.
/// Does not sleep: the roundstart spawn loop calls it for every player.
/datum/preferences/proc/get_join_problem()
	var/datum/st_stat/freebie/budget = preference_storyteller_stats[STAT_FREEBIE_POINTS]
	if(budget && budget.get_points() < 0)
		return "Нельзя войти в игру с отрицательным числом свободных пунктов! Исправьте настройки персонажа."
	return get_discipline_overspend_problem()

/// Why the discipline dots exceed the budget of the sheet, or null. Same rule as the ready button.
/datum/preferences/proc/get_discipline_overspend_problem()
	// Ghouls and diablerists can hold more dots than the editor gives.
	if(!ispath(read_preference(/datum/preference/choiced/splats), /datum/splat/vampire/kindred))
		return null
	if(read_preference(/datum/preference/toggle/diablerist))
		return null
	var/spent = 0
	for(var/discipline in discipline_levels)
		spent += discipline_levels[discipline]
	var/budget = get_discipline_point_budget(read_preference(/datum/preference/numeric/immortal_age))["points"]
	if(spent <= budget)
		return null
	return "На Дисциплины потрачено пунктов: [spent], а вашему персонажу доступно только [budget]! Исправьте настройки персонажа, прежде чем входить в игру."

/// Show why the active sheet cannot join. Returns TRUE if it can.
/mob/dead/new_player/proc/check_sheet_can_join()
	var/problem = client?.prefs?.get_join_problem()
	if(!problem)
		return TRUE
	tgui_alert(src, problem, "О нет!")
	return FALSE

/// Every latejoin path ends here, including the fallback job list that skips the latejoin menu.
/mob/dead/new_player/AttemptLateSpawn(rank)
	if(!check_sheet_can_join())
		return FALSE
	return ..()

/// Send a player whose sheet may not spawn back to the lobby and free the job they held.
/// The round start cannot wait for a window, so the reason goes to chat.
/mob/dead/new_player/proc/reject_spawn(reason)
	SSjob.FreeRole(src)
	mind.set_assigned_role(SSjob.get_job_type(/datum/job/unassigned))
	// Round start lists the player before the body exists. A latejoin entry is from an earlier body.
	if(!mind.late_joiner)
		GLOB.joined_player_list -= ckey
	spawning = FALSE
	unready()
	to_chat(src, span_userdanger(reason))

/datum/preference_middleware/disciplines
	/// Only a change to one of these saved values resets the discipline list.
	var/static/list/reset_preferences = list("splats", "vampire_clan", "generation", "immortal_age")
	/// Value of such a preference before the write in progress. Tells a change from a repeat.
	var/value_before_set

/// Remember the old value. A character already played this round keeps its sheet as it spawned.
/datum/preference_middleware/disciplines/pre_set_preference(mob/user, preference, value)
	if(!(preference in reset_preferences))
		return FALSE
	if(!isnewplayer(user) && ("[preferences.default_slot]" in user.persistent_client.joined_as_slots))
		to_chat(user, span_warning("Этот персонаж уже играл в этом раунде, его сплат, клан, поколение и возраст сейчас менять нельзя."))
		return TRUE
	var/datum/preference/entry = GLOB.preference_entries_by_key[preference]
	value_before_set = preferences.read_preference(entry.type)
	return FALSE

/// Random writes skip the reset above and reroll for every body and preview.
/// The saved clan could then differ from the body, and old dots and quirks would stay.
/datum/preferences/should_randomize(datum/preference/preference, is_antag)
	var/datum/preference_middleware/disciplines/sheet = locate() in middleware
	if(preference.savefile_key in sheet?.reset_preferences)
		return FALSE
	return ..()

/// Reset once after a successful change. Cancelled or repeated choices keep their dots.
/datum/preference_middleware/disciplines/post_set_preference(mob/user, preference, value)
	if(!(preference in reset_preferences))
		return
	var/datum/preference/entry = GLOB.preference_entries_by_key[preference]
	if(preferences.read_preference(entry.type) == value_before_set)
		return
	clear_discipline_levels()

/// Points to add to the balance when a quirk is removed automatically. Flaws have a negative price.
/// Loading passes refund_merits = FALSE: an old save can hold a merit that was never paid for.
/datum/preferences/proc/removed_quirk_cost(quirk_name, refund_merits)
	var/price = SSquirks.quirk_points[quirk_name]
	return refund_merits ? price : min(price, 0)

/// The load filter drops duplicate and conflicting quirks, but the saved balance still counts them.
/// Take back the points of dropped flaws. Dropped merits are not refunded.
/datum/preferences/proc/settle_dropped_quirks(list/dropped)
	var/list/known_quirks = SSquirks.get_quirks()
	var/cost = 0
	var/list/names = list()
	for(var/quirk_name in dropped)
		var/datum/quirk/quirk_type = known_quirks[quirk_name]
		// A quirk deleted from the game has no price to settle.
		if(!quirk_type)
			continue
		cost += removed_quirk_cost(quirk_name, FALSE)
		var/datum/quirk/prototype = SSquirks.quirk_prototypes[quirk_type]
		names |= prototype.get_display_name()
	if(!length(names))
		return
	var/datum/st_stat/freebie/budget = preference_storyteller_stats[STAT_FREEBIE_POINTS]
	budget?.increase_points(cost)
	to_chat(parent, boxed_message(span_greentext("Следующие черты несовместимы с другими чертами персонажа и сняты:\n[names.Join("\n")]")))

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
		// A save older than the category has no pool to refund into.
		if(!pool)
			return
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
