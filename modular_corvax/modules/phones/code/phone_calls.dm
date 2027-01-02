// Phone calls go through the city's telecommunications mainframe, which passes speech on at once.
// While it is broken or off, the radio's own backup carries the call with a 2 second delay.

/obj/machinery/telecomms/allinone/public/is_freq_listening(datum/signal/signal)
	return ..() || (signal?.frequency >= USABLE_RADIO_FREQUENCY_FOR_PHONE_RANGE && signal.frequency <= MAX_RADIO_FREQUENCY_FOR_PHONE_RANGE)

/// Whether a phone works where this radio is
/obj/item/radio/vampire/proc/has_signal()
	var/turf/our_turf = get_turf(src)
	return our_turf && !SSmapping.level_trait(our_turf.z, ZTRAIT_NO_SIGNAL)

// The mainframe reaches every level, so a level without a signal has to be cut off here
/obj/item/radio/vampire/talk_into_impl(atom/movable/talking_movable, message, channel, list/spans, datum/language/language, list/message_mods)
	if(has_signal())
		return ..()

/obj/item/radio/vampire/can_receive(input_frequency, list/levels)
	return has_signal() && ..(input_frequency, RADIO_NO_Z_LEVEL_RESTRICTION)

// The base proc looks for this level among those the mainframe reached and does not know its "every level" mark,
// so it would repeat each phrase
/obj/item/radio/vampire/backup_transmission(datum/signal/subspace/vocal/signal)
	if(!signal.data["done"])
		return ..()
