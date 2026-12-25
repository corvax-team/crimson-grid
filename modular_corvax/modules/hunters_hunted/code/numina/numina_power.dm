/datum/discipline_power/numina
	vitae_cost = 0
	frenzy_usable = FALSE

/datum/discipline_power/numina/can_afford()
	if(!owner)
		return FALSE
	if(willpower_cost)
		if(owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) < willpower_cost)
			return FALSE
	return TRUE

/datum/discipline_power/numina/spend_resources()
	if(!can_afford())
		return FALSE
	if(willpower_cost)
		owner.st_set_stat(
			STAT_TEMPORARY_WILLPOWER,
			owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) - willpower_cost
		)
	owner.update_action_buttons()
	return TRUE
