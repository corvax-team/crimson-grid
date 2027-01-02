/// Which saved character joins as this job right now.
/// At roundstart that is the character set for the job; once the round is running, joining always uses the active character.
/datum/preferences/proc/get_job_character_slot(job_title)
	if(SSticker.current_state >= GAME_STATE_PLAYING)
		return default_slot
	return get_roundstart_job_character_slot(job_title)

/// Which saved character the job is set up for at roundstart: the one assigned to it, or the active character.
/// The jobs page of the character menu always shows this, whatever the round state: it configures the next roundstart, not latejoin.
/datum/preferences/proc/get_roundstart_job_character_slot(job_title)
	var/assigned_slot = LAZYACCESS(job_assigned_profiles, job_title)
	if(has_character_in_slot(assigned_slot))
		return assigned_slot
	return default_slot

/// Whether the slot holds a saved character.
/datum/preferences/proc/has_character_in_slot(slot)
	if(!isnum(slot) || slot < 1 || slot > max_save_slots)
		return FALSE
	return slot == default_slot || !isnull(savefile.get_entry("character[slot]"))

/// Reads a character preference of any saved slot without loading it. Missing values fall back to the default, nothing is written.
/datum/preferences/proc/read_slot_preference(slot, preference_type)
	if(slot == default_slot)
		return read_preference(preference_type)
	var/datum/preference/preference_entry = GLOB.preference_entries[preference_type]
	var/value = preference_entry.read(savefile.get_entry("character[slot]"), src)
	return isnull(value) ? preference_entry.create_informed_default_value(src) : value

/**
 * Check the job restrictions that depend on the character rather than the player: age, splat, and the splat's own limits.
 *
 * Player-level checks (bans, playtime, account age) stay in SSjob.check_job_eligibility.
 * Returns JOB_AVAILABLE or the first JOB_UNAVAILABLE_* code.
 */
/datum/preferences/proc/get_character_job_unavailability(datum/job/job, slot)
	var/list/failures = get_character_job_failures(job, slot)
	return length(failures) ? failures[failures[1]] : JOB_AVAILABLE

/**
 * Get every job restriction the character fails.
 *
 * Returns a list of JOB_RESTRICTION_* key => JOB_UNAVAILABLE_* code, or null if the character fits.
 */
/datum/preferences/proc/get_character_job_failures(datum/job/job, slot)
	var/list/failures
	if(isnum(job.required_character_age) && job.required_character_age > read_slot_preference(slot, /datum/preference/numeric/age))
		LAZYSET(failures, JOB_RESTRICTION_CHARACTER_AGE, JOB_UNAVAILABLE_AGE)

	var/splat_pref = read_slot_preference(slot, /datum/preference/choiced/splats)
	var/splat_id = splat_pref
	if(ispath(splat_pref))
		var/datum/splat/splat = GLOB.splat_prototypes[splat_pref]
		splat_id = splat.id

	// The limits of another splat say nothing about this character, so a wrong splat ends the check
	if(job.allowed_splats && !(splat_id in job.allowed_splats))
		LAZYSET(failures, JOB_RESTRICTION_SPLAT, JOB_UNAVAILABLE_SPLAT)
		return failures
	if(job.splat_slots && (job.splat_slots[splat_id] == 0))
		LAZYSET(failures, JOB_RESTRICTION_SPLAT_SLOTS, JOB_UNAVAILABLE_SPLAT_SLOTS)
	// CORVAX EDIT ADD START - INQUISITION_QUIRKS
	if(!is_society_of_leopold_job(job) && slot_has_inquisition_quirk(slot))
		LAZYSET(failures, JOB_RESTRICTION_INQUISITION, JOB_UNAVAILABLE_INQUISITION)
	// CORVAX EDIT ADD END

	switch(splat_id)
		if(SPLAT_KINDRED)
			return add_kindred_job_failures(job, slot, failures)
		if(SPLAT_GAROU)
			return add_garou_job_failures(job, slot, failures)
	return failures

/datum/preferences/proc/add_kindred_job_failures(datum/job/job, slot, list/failures)
	var/immortal_age = read_slot_preference(slot, /datum/preference/numeric/immortal_age)
	if(immortal_age < job.minimum_immortal_age)
		LAZYSET(failures, JOB_RESTRICTION_IMMORTAL_AGE, JOB_UNAVAILABLE_KINDRED_AGE_MIN)
	else if(CONFIG_GET(flag/max_gen_limits) && !isnull(job.maximum_immortal_age) && immortal_age > job.maximum_immortal_age)
		LAZYSET(failures, JOB_RESTRICTION_IMMORTAL_AGE, JOB_UNAVAILABLE_KINDRED_AGE_MAX)

	var/generation = read_slot_preference(slot, /datum/preference/numeric/generation)
	if(generation > job.minimal_generation)
		LAZYSET(failures, JOB_RESTRICTION_GENERATION, JOB_UNAVAILABLE_KINDRED_GENERATION_MIN)
	else if(CONFIG_GET(flag/max_gen_limits) && generation < job.maximal_generation)
		LAZYSET(failures, JOB_RESTRICTION_GENERATION, JOB_UNAVAILABLE_KINDRED_GENERATION_MAX)

	var/datum/subsplat/vampire_clan/clan = get_vampire_clan(read_slot_preference(slot, /datum/preference/choiced/subsplat/vampire_clan))
	if(job.allowed_clans && !(clan.id in job.allowed_clans))
		LAZYSET(failures, JOB_RESTRICTION_CLAN, JOB_UNAVAILABLE_KINDRED_CLAN)
	if(job.disallowed_clans && clan.is_in_clan_list(job.disallowed_clans))
		LAZYSET(failures, JOB_RESTRICTION_BANNED_CLAN, JOB_UNAVAILABLE_KINDRED_CLAN)
	return failures

/// Garou breeds allowed to take this job; any breed when unset
/datum/job/var/list/allowed_breeds

/datum/preferences/proc/add_garou_job_failures(datum/job/job, slot, list/failures)
	var/datum/subsplat/werewolf/auspice/auspice = get_fera_auspice(read_slot_preference(slot, /datum/preference/choiced/subsplat/fera_auspice/garou))
	if(job.allowed_auspice && !(auspice.name in job.allowed_auspice))
		LAZYSET(failures, JOB_RESTRICTION_AUSPICE, JOB_UNAVAILABLE_FERA_AUSPICE)
	if(job.disallowed_auspice && (auspice.name in job.disallowed_auspice))
		LAZYSET(failures, JOB_RESTRICTION_BANNED_AUSPICE, JOB_UNAVAILABLE_FERA_AUSPICE)

	var/datum/subsplat/werewolf/tribe/tribe = get_fera_tribe(read_slot_preference(slot, /datum/preference/choiced/subsplat/fera_tribe/garou))
	if(job.allowed_tribes && !(tribe.name in job.allowed_tribes))
		LAZYSET(failures, JOB_RESTRICTION_TRIBE, JOB_UNAVAILABLE_FERA_TRIBE)
	if(job.disallowed_tribes && (tribe.name in job.disallowed_tribes))
		LAZYSET(failures, JOB_RESTRICTION_BANNED_TRIBE, JOB_UNAVAILABLE_FERA_TRIBE)

	var/datum/subsplat/werewolf/breed_form/breed = get_fera_breed_form(read_slot_preference(slot, /datum/preference/choiced/subsplat/fera_breed/garou))
	if(job.allowed_breeds && !(breed.name in job.allowed_breeds))
		LAZYSET(failures, JOB_RESTRICTION_BREED, JOB_UNAVAILABLE_FERA_BREED)
	return failures

/**
 * Get the tooltip lines that keep the active character out of a job in the latejoin menu.
 *
 * Arguments:
 * * job - The job the player cannot take.
 * * unavailability - JOB_UNAVAILABLE_* code of that job. Playtime and account age are known only from it.
 */
/datum/preferences/proc/get_violated_job_restrictions(datum/job/job, unavailability)
	var/list/violations = assoc_to_keys(get_character_job_failures(job, default_slot))
	switch(unavailability)
		if(JOB_UNAVAILABLE_PLAYTIME)
			violations += JOB_RESTRICTION_PLAYTIME
		if(JOB_UNAVAILABLE_ACCOUNTAGE)
			violations += JOB_RESTRICTION_ACCOUNT_AGE
	return violations

/// An assignment is refused unless the character in that slot may take the job.
/datum/preference_middleware/jobs/set_job_to_profile(list/params, mob/user)
	var/profile_slot = params["profile"]
	if(isnum(profile_slot) && profile_slot != -1)
		var/datum/job/job = SSjob.get_job(params["job"])
		if(isnull(job) || !preferences.has_character_in_slot(profile_slot))
			return FALSE
		if(preferences.get_character_job_unavailability(job, profile_slot) != JOB_AVAILABLE)
			return FALSE
	return ..()

/datum/preference_middleware/jobs/get_ui_data(mob/user)
	. = ..()
	var/list/character_slots = list()
	for(var/slot in 1 to preferences.max_save_slots)
		if(preferences.has_character_in_slot(slot))
			character_slots += slot

	// Job title => why the character who would join cannot take it.
	var/list/job_unavailable = list()
	// Job title => JOB_RESTRICTION_* keys that character fails, painted red in the job tooltip.
	var/list/job_violations = list()
	// Job title => slots whose characters cannot take it, greyed out in the slot dropdown.
	var/list/job_unavailable_slots = list()
	for(var/datum/job/job as anything in SSjob.joinable_occupations)
		var/join_slot = preferences.get_roundstart_job_character_slot(job.title)
		var/list/unavailable_slots = list()
		for(var/slot in character_slots)
			var/list/failures = preferences.get_character_job_failures(job, slot)
			if(!length(failures))
				continue
			unavailable_slots += slot
			if(slot == join_slot)
				job_unavailable[job.title] = get_job_unavailable_error_message(failures[failures[1]], job.title)
				job_violations[job.title] = assoc_to_keys(failures)
		if(length(unavailable_slots))
			job_unavailable_slots[job.title] = unavailable_slots

	.["job_unavailable"] = job_unavailable
	.["job_violations"] = job_violations
	.["job_unavailable_slots"] = job_unavailable_slots
