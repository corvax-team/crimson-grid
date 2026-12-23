/// How long a failed roll keeps someone out
#define SANCTUARY_RETRY_DELAY (30 MINUTES)

/// Sanctuaries in the world, keyed by the ckey of their creator
GLOBAL_LIST_EMPTY_TYPED(sanctuaries, /datum/sanctuary)

/**
 * Willpower roll to enter a sanctuary. Only the roller sees it.
 */
/datum/storyteller_roll/sanctuary
	bumper_text = "переступить порог"
	applicable_stats = list(STAT_PERMANENT_WILLPOWER)
	difficulty = 9
	roll_output_type = ROLL_FLAG_ROLLER

/**
 * One sanctified place. All its wards share the results of the rolls.
 */
/datum/sanctuary
	/// ckey of the creator, the key of this sanctuary in GLOB.sanctuaries
	var/creator_ckey
	/// Creator as shown to admins
	var/creator_name
	/// Wards of this sanctuary, one for each doorway
	var/list/obj/effect/sanctuary_ward/wards = list()
	/// Weakrefs of the creator and those who tried to enter. They see the wards in any job.
	var/list/known_to = list()
	/// Weakrefs of beings who passed the roll. They can enter until the round ends.
	var/list/admitted = list()
	/// Weakref of a being who failed the roll = world.time of the next try
	var/list/refused_until = list()
	/// Roll made by those who try to enter
	var/datum/storyteller_roll/sanctuary/entry_roll = new
	/// Limits the refusal balloon while a movement key is held
	COOLDOWN_DECLARE(refusal_feedback)

/**
 * Arguments:
 * * creator - Character who sanctified the place.
 */
/datum/sanctuary/New(mob/living/creator)
	known_to += get_key(creator)
	creator_name = key_name(creator)
	creator_ckey = creator.ckey
	// Rejoining gives the merit again. The new sanctuary replaces the old one.
	qdel(GLOB.sanctuaries[creator_ckey])
	GLOB.sanctuaries[creator_ckey] = src

/**
 * Log one prayer with every ward it placed, even when it closed several church doors.
 *
 * Arguments:
 * * creator - Character who finished the prayer.
 */
/datum/sanctuary/proc/log_placement(mob/living/creator)
	var/list/locations = list()
	var/list/jumps = list()
	for(var/obj/effect/sanctuary_ward/ward as anything in wards)
		locations += AREACOORD(ward)
		jumps += ADMIN_VERBOSEJMP(ward)
	var/event = "placed Sanctuary wards at [locations.Join(", ")]."
	creator.log_message(event, LOG_GAME)
	log_admin("[creator_name] [event]")
	message_admins("Святилище: [ADMIN_LOOKUPFLW(creator)]. Освящённые пороги: [jumps.Join(", ")].")

/datum/sanctuary/Destroy()
	GLOB.sanctuaries -= creator_ckey
	QDEL_LIST(wards)
	entry_roll = null
	return ..()

/**
 * Get the key that identifies a being in the lists.
 *
 * The mind stays the same in another form. Mobs without a mind use their body.
 *
 * Arguments:
 * * being - Mob to identify.
 */
/datum/sanctuary/proc/get_key(mob/living/being)
	return WEAKREF(being.mind || being)

/**
 * Roll Willpower for one being, or refuse at once after a recent failure. Return TRUE on success.
 *
 * Arguments:
 * * being - Being that tries to enter.
 */
/datum/sanctuary/proc/test_will(mob/living/being)
	var/datum/weakref/key = get_key(being)
	if(refused_until[key] > world.time)
		if(COOLDOWN_FINISHED(src, refusal_feedback))
			COOLDOWN_START(src, refusal_feedback, 2 SECONDS)
			being.balloon_alert(being, "не пройти!")
		return FALSE

	known_to |= key
	for(var/obj/effect/sanctuary_ward/ward as anything in wards)
		ward.sight.apply_to_new_mob(being)
	if(entry_roll.st_roll(being) == ROLL_SUCCESS)
		refused_until -= key
		admitted += key
		to_chat(being, span_notice("Вы пересилили себя. Порог вас больше не удержит."))
		being.log_message("overcame the sanctuary of [creator_name].", LOG_GAME)
		return TRUE

	refused_until[key] = world.time + SANCTUARY_RETRY_DELAY
	COOLDOWN_START(src, refusal_feedback, 2 SECONDS)
	to_chat(being, span_warning("Вы не можете заставить себя переступить порог."))
	being.log_message("was stopped by the sanctuary of [creator_name].", LOG_GAME)
	return FALSE

#undef SANCTUARY_RETRY_DELAY
