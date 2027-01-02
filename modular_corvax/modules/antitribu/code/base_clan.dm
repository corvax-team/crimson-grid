/datum/subsplat/vampire_clan
	/// Icon file of `icon`. A bloodline from another module points it at its own file
	var/icon_file = 'modular_darkpack/modules/vampire_the_masquerade/icons/vampire_clans.dmi'
	/// Type of the clan this bloodline counts as in clan rules. Null if it has rules of its own
	var/base_clan

/**
 * Get the clan whose blood and clan rules this bloodline shares.
 *
 * Returns the clan itself if it has no base clan.
 */
/datum/subsplat/vampire_clan/proc/get_base_clan()
	RETURN_TYPE(/datum/subsplat/vampire_clan)
	return base_clan ? GLOB.vampire_clans[base_clan] : src

/**
 * Check a clan list, counting a bloodline as its base clan too.
 *
 * Lists of clans allowed in a job do not use this: a job open to a clan is not open to its antitribu.
 *
 * Arguments:
 * * clan_ids - List of clan IDs (VAMPIRE_CLAN_* defines).
 */
/datum/subsplat/vampire_clan/proc/is_in_clan_list(list/clan_ids)
	return (id in clan_ids) || (get_base_clan().id in clan_ids)
