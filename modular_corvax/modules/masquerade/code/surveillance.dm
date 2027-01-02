// The surveillance machine witnesses what phones overhear and body cameras film.

/obj/machinery/logging_machine
	/// Last breacher recorded, so both phones of one call give one breach
	var/datum/weakref/last_breacher_ref
	var/last_breach_time

/// Records a breach with the machine as witness. Returns TRUE if one was recorded
/obj/machinery/logging_machine/proc/record_breach(mob/living/breacher)
	var/datum/weakref/breacher_ref = WEAKREF(breacher)
	if(last_breacher_ref == breacher_ref && last_breach_time == world.time)
		return FALSE
	last_breacher_ref = breacher_ref
	last_breach_time = world.time
	return on_observed_violation(src, breacher) || FALSE

/**
 * Logs a line on every surveillance machine; the first machine records the breach, if any.
 * Returns TRUE if a breach was recorded.
 *
 * * breacher - Who gave themselves away in the line. Named in the record only when a breach was recorded
 * * breach_only - Log nothing without a breach, for sources that repeat themselves
 * * notice - Told to the breacher when a breach is recorded: what gave them away and how to undo it
 * * phone - The phone that overheard the line. Null for cameras
 * * speaker - Who said it into the phone. Their name is kept apart from the message
 */
/datum/controller/subsystem/masquerade/proc/log_surveillance(message, atom/movable/breacher, breach_only = FALSE, notice, obj/item/smartphone/phone, atom/movable/speaker)
	var/static/last_phrase
	var/static/datum/surveillance_line/last_line
	var/phrase = "[world.time] [REF(speaker)] [message]"
	// Both phones of a call hear a phrase said next to them. One line is enough, and it belongs to the speaker's own phone
	if(phone && phrase == last_phrase && last_line.tapped_call == phone.get_tapped_call())
		if(get(phone, /mob) == speaker)
			last_line.set_phone(phone)
		return FALSE
	var/obj/machinery/logging_machine/witness = length(GLOB.logging_machines) ? GLOB.logging_machines[1] : null
	var/datum/weakref/breacher_ref
	if(witness && isliving(breacher) && witness.record_breach(breacher))
		breacher_ref = WEAKREF(breacher)
		if(notice)
			to_chat(breacher, span_danger(notice))
	else if(breach_only)
		return FALSE
	var/datum/surveillance_line/line = new(message, breacher_ref, phone, speaker)
	if(phone)
		last_phrase = phrase
		last_line = line
	for(var/obj/machinery/logging_machine/logging_machine as anything in GLOB.logging_machines)
		logging_machine.add_line(line)
	return !isnull(breacher_ref)
