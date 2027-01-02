/mob/living/carbon/human/npc/Hear(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, radio_freq_name, radio_freq_color, list/spans, list/message_mods = list(), message_range = 0, source)
	. = ..()
	if(stat >= SOFT_CRIT)
		return FALSE

	var/dist = get_dist(speaker, src) - message_range
	if(dist > 0 && dist <= EAVESDROP_RANGE && !HAS_TRAIT(src, TRAIT_GOOD_HEARING))
		raw_message = stars(raw_message)
	if(message_range != INFINITY && dist > EAVESDROP_RANGE && !HAS_TRAIT(src, TRAIT_GOOD_HEARING))
		return FALSE

	if(!has_language(message_language))
		return FALSE

	var/treated_message = translate_language(speaker, message_language, raw_message, spans, message_mods)
	var/is_breach = SSmasquerade.is_breaching_phrase(treated_message)
	if(is_breach)
		SEND_SIGNAL(src, COMSIG_SEEN_MASQUERADE_VIOLATION, speaker)
	return TRUE

// CORVAX EDIT REMOVAL - SURVEILLANCE_LOG, nothing calls it. ORIGINAL: /obj/item/smartphone/proc/handle_hearing(datum/source, list/hearing_args)

/obj/item/radio/vampire/talk_into_impl(atom/movable/talking_movable, message, channel, list/spans, datum/language/language, list/message_mods)
	. = ..()
	var/obj/item/smartphone/phone_loc = loc
	if(!istype(phone_loc))
		return
	if(!phone_loc.is_in_call()) // CORVAX EDIT CHANGE - SURVEILLANCE_LOG, phones are no longer violation observers. ORIGINAL: if(!phone_loc.violation_observer)
		return
	// CORVAX EDIT CHANGE START - MASQUERADE_BREACHES. ORIGINAL: SSmasquerade.log_phone_message("[talking_movable.name]: [message]", phone_loc) / var/is_breach = MASQUERADE_FILTER_CHECK(LOWER_TEXT(message)) / if(is_breach) SEND_SIGNAL(phone_loc, COMSIG_SEEN_MASQUERADE_VIOLATION, talking_movable)
	var/is_breach = SSmasquerade.is_breaching_phrase(message)
	SSmasquerade.log_surveillance(message, is_breach ? talking_movable : null, \
		notice = "Вы сболтнули лишнего. Свидетельство о нарушении хранится на аппарате прослушки.", phone = phone_loc, speaker = talking_movable)
	// CORVAX EDIT CHANGE END

// CORVAX EDIT REMOVE - MASQUERADE_BREACHES: the filter macro is gone, #undef MASQUERADE_FILTER_CHECK
