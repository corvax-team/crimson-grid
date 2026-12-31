/// Dots of Technology needed to work the equipment. Listening needs none
#define SURVEILLANCE_SKILL 3
/// How far from the van one of the two phones may be, in tiles
#define SURVEILLANCE_CALL_RANGE 30
/// Shortest time between two scans for calls, shared by everyone in the van
#define SURVEILLANCE_SCAN_COOLDOWN (1 SECONDS)
/// Number of the map level with places outside the city, counted from the first city level
#define SURVEILLANCE_REMOTE_LEVEL 5
/// Length of the microphone beam, in tiles
#define SURVEILLANCE_BEAM_LENGTH 15
/// How far along the beam speech is heard without losses, in tiles
#define SURVEILLANCE_CLEAR_RANGE 7
/// Percent of letters lost at the end of the beam
#define SURVEILLANCE_MAX_LOSS 35
/// Tiles heard on each side of the middle line of the beam
#define SURVEILLANCE_BEAM_SIDE 1
/// How many records the van keeps. The oldest one is erased first
#define SURVEILLANCE_MAX_RECORDS 20
/// Shortest time between two printed records
#define SURVEILLANCE_PRINT_COOLDOWN (5 SECONDS)

/**
 * One sheet of what the surveillance van has heard, ready to be printed.
 */
/datum/surveillance_record
	/// Heading of the printed sheet
	var/title
	/// Short name for the list in the window
	var/label
	/// Sheet number. A long recording goes on in a new record with the next number
	var/sheet = 1
	/// City time of the first line, as text
	var/started
	/// Number the window uses to name this record
	var/id
	/// Text of the sheet, heading included
	var/text

/datum/surveillance_record/New(title, label, sheet, id)
	src.title = title
	src.label = label
	src.sheet = sheet
	src.id = id
	started = server_timestamp("hh:mm", ic_time = TRUE)
	text = "<b>[title]</b><br>[server_timestamp("DD.MM.YYYY", ic_time = TRUE)][sheet > 1 ? ", лист [sheet]" : ""]<br><br>"

/obj/darkpack_car
	/// If TRUE, hitting the car never knocks its lock open
	var/reinforced_lock = FALSE

/**
 * Surveillance van disguised as the RED News van.
 *
 * From outside it differs only by its lock. A passenger works the equipment and everyone inside
 * hears it. It either taps one phone call or listens through walls in one direction, never both.
 */
/obj/darkpack_car/track/red_news/surveillance
	access = LOCKACCESS_FEDERAL
	lockpick_difficulty = 9
	reinforced_lock = TRUE
	max_integrity = 800
	/// Calls found by the last scan: frequency as text = list("label", "phones" = two weakrefs)
	var/list/found_calls = list()
	/// Limits how often the van looks through the phones
	COOLDOWN_DECLARE(scan_cooldown)
	/// Frequency of the tapped call as text, a key of found_calls. Null when no call is tapped
	var/tapped_frequency
	/// The two phone radios the van listens to while a call is tapped
	var/list/tapped_radios = list()
	/// Checks that the tapped call goes on and is still in range
	var/tap_timer
	/// Direction the microphone points in, or NONE when it is off
	var/mic_dir = NONE
	/// Name of the area the van was in when the microphone was pointed
	var/mic_area
	/// Numbers given to voices, so listeners can tell them apart: voice = number
	var/list/voice_numbers = list()
	/// Records kept by the van, the oldest first
	var/list/datum/surveillance_record/records = list()
	/// Record the next line goes to. Null until the first line after the tap or microphone is turned
	var/datum/surveillance_record/current_record
	/// Record open on the screen, shared by everyone at the equipment. Null when none is open
	var/datum/surveillance_record/viewed_record
	/// Number of the last record made
	var/last_record_id = 0
	/// Limits how often the van prints
	COOLDOWN_DECLARE(print_cooldown)

/obj/darkpack_car/track/red_news/surveillance/Destroy()
	stop_listening()
	viewed_record = null
	QDEL_LIST(records)
	return ..()

/obj/darkpack_car/track/red_news/surveillance/atom_break(damage_flag)
	. = ..()
	stop_listening()

/obj/darkpack_car/track/red_news/surveillance/examine(mob/user)
	. = ..()
	if(user.loc == src)
		. += span_notice("Внутри всё заставлено аппаратурой для прослушки.")

/obj/darkpack_car/track/red_news/surveillance/passenger_enter(mob/living/user)
	. = ..()
	if(!.)
		return
	var/datum/action/surveillance_panel/panel = new()
	panel.Grant(user)

/obj/darkpack_car/track/red_news/surveillance/Exited(atom/movable/gone, direction)
	. = ..()
	if(!isliving(gone))
		return
	var/mob/living/rider = gone
	for(var/datum/action/surveillance_panel/panel in rider.actions)
		qdel(panel)
	if(!driver && !length(passengers))
		stop_listening()

/**
 * Whether the mob may work the equipment: a passenger who knows electronics, in a van that is not broken.
 *
 * Arguments:
 * * user - Who wants to use it.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/can_operate(mob/living/user)
	return !broken && (user in passengers) && user.st_get_stat(STAT_TECHNOLOGY) >= SURVEILLANCE_SKILL

/// Turns off both the tap and the microphone.
/obj/darkpack_car/track/red_news/surveillance/proc/stop_listening()
	set_mic_dir(NONE)
	stop_tap()

/**
 * Points the microphone, turning the tap off, or turns it off.
 *
 * Arguments:
 * * new_dir - One of the eight directions, or NONE.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/set_mic_dir(new_dir)
	if(mic_dir == new_dir)
		return
	if(new_dir)
		stop_tap()
		if(!mic_dir)
			RegisterSignal(SSdcs, COMSIG_GLOB_LIVING_SPEECH, PROC_REF(on_speech))
	else
		UnregisterSignal(SSdcs, COMSIG_GLOB_LIVING_SPEECH)
	mic_dir = new_dir
	mic_area = get_area_name(src)
	current_record = null

/**
 * How far along the beam a turf is, in tiles. Returns 0 for a turf outside the beam.
 *
 * Arguments:
 * * target - Turf to check.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/beam_distance(turf/target)
	var/turf/start = get_turf(src)
	if(!start || !target || start.z != target.z)
		return 0
	var/offset_x = target.x - start.x
	var/offset_y = target.y - start.y
	if(mic_dir & WEST)
		offset_x = -offset_x
	if(mic_dir & SOUTH)
		offset_y = -offset_y
	var/forward
	var/aside
	if(ISDIAGONALDIR(mic_dir))
		if(offset_x < 0 || offset_y < 0)
			return 0
		forward = max(offset_x, offset_y)
		aside = abs(offset_x - offset_y)
	else if(mic_dir & (NORTH|SOUTH))
		forward = offset_y
		aside = abs(offset_x)
	else
		forward = offset_x
		aside = abs(offset_y)
	if(forward < 1 || forward > SURVEILLANCE_BEAM_LENGTH || aside > SURVEILLANCE_BEAM_SIDE)
		return 0
	return forward

/**
 * Percent of letters lost at a distance along the beam.
 *
 * Clear while the speaker is on the screen, then grows evenly up to 35 at the end of the beam.
 *
 * Arguments:
 * * distance - Tiles from the van, from 1 to the beam length.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/beam_loss(distance)
	return max(0, distance - SURVEILLANCE_CLEAR_RANGE) * SURVEILLANCE_MAX_LOSS / (SURVEILLANCE_BEAM_LENGTH - SURVEILLANCE_CLEAR_RANGE)

/// Signal proc for [COMSIG_GLOB_LIVING_SPEECH]. Whispers are heard as well as normal speech.
/obj/darkpack_car/track/red_news/surveillance/proc/on_speech(datum/source, mob/living/speaker, list/listening, message_raw, message_language, list/spans, list/message_mods, message_range)
	SIGNAL_HANDLER

	var/distance = beam_distance(get_turf(speaker))
	if(!distance)
		return
	// Whoever hears the speaker with their own ears does not need the line twice
	var/list/already_heard = get_dist(src, speaker) <= message_range ? listening : null
	play_inside(speaker, get_voice_label(speaker), stars(message_raw, beam_loss(distance)), message_language, spans, message_mods, already_heard)

/**
 * Name the van gives to a voice: man or woman and a number that stays the same for that voice.
 *
 * It goes by the voice and not by the person, so a borrowed face or a voice changer fools it.
 *
 * Arguments:
 * * speaker - Who is speaking.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/get_voice_label(mob/living/speaker)
	if(HAS_TRAIT(speaker, TRAIT_UNKNOWN_VOICE))
		return "Неизвестный голос"
	var/voice = REF(speaker)
	if(ishuman(speaker))
		var/mob/living/carbon/human/human_speaker = speaker
		voice = human_speaker.override_voice || human_speaker.real_name
	voice_numbers[voice] ||= length(voice_numbers) + 1
	var/voice_gender = "Неизвестный голос"
	switch(speaker.gender)
		if(MALE)
			voice_gender = "Мужчина"
		if(FEMALE)
			voice_gender = "Женщина"
	return "[voice_gender] #[voice_numbers[voice]]"

/**
 * Lets everyone inside hear a line and records it.
 *
 * The van itself is passed on as the speaker, so neither the name nor the place of the real one leaks.
 *
 * Arguments:
 * * speaker - Who really spoke. Used only for the text-to-speech voice.
 * * label - Name shown to the listeners.
 * * message - The line, already distorted.
 * * message_language - Language typepath of the line.
 * * spans - Spans of the line.
 * * message_mods - Message modifiers of the line.
 * * skipped - Mobs that must not hear it, or null.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/play_inside(atom/movable/speaker, label, message, message_language, list/spans, list/message_mods, list/skipped)
	// Gestures and wordless emotes make no sound
	if(message_mods[MODE_CUSTOM_SAY_ERASE_INPUT] || HAS_TRAIT(speaker, TRAIT_SIGN_LANG))
		return
	record_line(label, message)
	var/list/heard_mods = list()
	heard_mods[MODE_SPEAKER_NAME_OVERRIDE] = label
	heard_mods[MODE_SPEAKER_GENDER_OVERRIDE] = speaker.get_voice_description()
	heard_mods[MODE_TTS_FILTERS] = list(/datum/tts_sound_effect/radio)
	for(var/kept_mod in list(SAY_MOD_VERB, MODE_SING, MODE_CUSTOM_SAY_EMOTE))
		if(message_mods[kept_mod])
			heard_mods[kept_mod] = message_mods[kept_mod]
	for(var/mob/living/rider in src)
		if(rider in skipped)
			continue
		if(rider.Hear(src, message_language, message, null, null, null, spans?.Copy() || list(), heard_mods, INFINITY) & HEAR_HEARD)
			rider.hear_tts(speaker, message_language, message, null, spans, heard_mods, INFINITY)

/**
 * Adds a line to the current record. Starts a record if there is none or the sheet is full.
 *
 * Arguments:
 * * label - Name of the speaker, as the listeners see it.
 * * message - The line, already distorted.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/record_line(label, message)
	// Paper reads these as markup, so lost letters would vanish. It looks for input fields after
	// decoding, so only a space keeps a spoken "\[__]" from becoming one. That pair must go first
	var/static/list/paper_markup = list(
		"\[_" = "\[ _",
		"*" = "&#42;",
		"_" = "&#95;",
		"`" = "&#96;",
		"~" = "&#126;",
		"\[" = "&#91;",
		"\\" = "&#92;",
	)
	for(var/symbol in paper_markup)
		message = replacetext_char(message, symbol, paper_markup[symbol])
	var/line = "\[[server_timestamp("hh:mm:ss", ic_time = TRUE)]\] [label]: [message]<br>"
	if(!current_record)
		if(tapped_frequency)
			var/list/numbers = found_calls[tapped_frequency]["numbers"]
			start_record("Запись телефонного разговора между [numbers[1]] и [numbers[2]]", "[numbers[1]] и [numbers[2]]")
		else
			var/static/list/direction_names = list(
				"[NORTH]" = "север",
				"[SOUTH]" = "юг",
				"[EAST]" = "восток",
				"[WEST]" = "запад",
				"[NORTHEAST]" = "северо-восток",
				"[NORTHWEST]" = "северо-запад",
				"[SOUTHEAST]" = "юго-восток",
				"[SOUTHWEST]" = "юго-запад",
			)
			var/direction_name = direction_names["[mic_dir]"]
			start_record("Запись направленного микрофона, [mic_area], [direction_name]", "[mic_area], [direction_name]")
	else if(length(current_record.text) + length(line) > MAX_PAPER_LENGTH)
		start_record(current_record.title, current_record.label, current_record.sheet + 1)
	current_record.text += line

/**
 * Starts a new record and erases the oldest one if there are too many.
 *
 * Arguments:
 * * title - Heading of the printed sheet.
 * * label - Short name for the list in the window.
 * * sheet - Number of the sheet within one recording.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/start_record(title, label, sheet = 1)
	current_record = new(title, label, sheet, ++last_record_id)
	records += current_record
	if(length(records) > SURVEILLANCE_MAX_RECORDS)
		var/datum/surveillance_record/oldest = records[1]
		records -= oldest
		if(viewed_record == oldest)
			viewed_record = null
		qdel(oldest)

/**
 * Prints a record on a sheet of paper into the hands of a passenger. The record stays in the van.
 *
 * Arguments:
 * * record - What to print.
 * * user - Who gets the sheet. Needs a free hand, or the sheet would fall out of the van.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/print_record(datum/surveillance_record/record, mob/living/user)
	if(!COOLDOWN_FINISHED(src, print_cooldown))
		return
	if(!length(user.get_empty_held_indexes()))
		to_chat(user, span_warning("У вас заняты руки."))
		return
	COOLDOWN_START(src, print_cooldown, SURVEILLANCE_PRINT_COOLDOWN)
	var/obj/item/paper/printed_paper = new(src)
	printed_paper.name = "запись: [record.label]"
	printed_paper.add_raw_text(record.text)
	printed_paper.update_appearance()
	user.put_in_hands(printed_paper)
	user.log_message("printed the record \"[record.title]\" in [src]", LOG_GAME)
	// Only for those inside: a printer heard from the street would give the van away
	for(var/mob/living/rider in src)
		rider.playsound_local(src, 'sound/machines/printer.ogg', 50, TRUE)

/// Number of the level outside the city, or null if the map has none.
/obj/darkpack_car/track/red_news/surveillance/proc/get_remote_level()
	var/list/city_levels = SSmapping.levels_by_trait(ZTRAIT_STATION)
	return length(city_levels) >= SURVEILLANCE_REMOTE_LEVEL ? city_levels[SURVEILLANCE_REMOTE_LEVEL] : null

/**
 * Whether a phone is close enough to be tapped.
 *
 * Floors do not matter inside the city. The level outside it is reached only from that same level.
 *
 * Arguments:
 * * phone - Phone to check.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/phone_in_range(obj/item/smartphone/phone)
	var/turf/van_turf = get_turf(src)
	var/turf/phone_turf = get_turf(phone)
	if(!van_turf || !phone_turf || !is_station_level(phone_turf.z) || !is_station_level(van_turf.z))
		return FALSE
	var/remote_level = get_remote_level()
	if(van_turf.z != phone_turf.z && (van_turf.z == remote_level || phone_turf.z == remote_level))
		return FALSE
	return max(abs(van_turf.x - phone_turf.x), abs(van_turf.y - phone_turf.y)) <= SURVEILLANCE_CALL_RANGE

/**
 * Returns the two phones of a found call, or null if that call is over or both phones are too far.
 *
 * Arguments:
 * * frequency - Key of found_calls.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/get_call_phones(frequency)
	var/list/call_entry = found_calls[frequency]
	if(!call_entry)
		return null
	var/list/phones = list()
	var/in_range = FALSE
	for(var/datum/weakref/phone_ref as anything in call_entry["phones"])
		var/obj/item/smartphone/phone = phone_ref.resolve()
		// Frequencies are reused, so both phones must still be on this one
		if(!phone || "[phone.secure_frequency]" != frequency)
			return null
		phones += phone
		in_range ||= phone_in_range(phone)
	return in_range ? phones : null

/// Fills found_calls anew with the calls that can be tapped from here. The tapped call stays listed.
/// Does nothing during the cooldown, so neither the button nor reopening the window can be spammed.
/obj/darkpack_car/track/red_news/surveillance/proc/scan_calls()
	if(!COOLDOWN_FINISHED(src, scan_cooldown))
		return
	COOLDOWN_START(src, scan_cooldown, SURVEILLANCE_SCAN_COOLDOWN)
	var/list/phones_by_frequency = list()
	for(var/obj/item/smartphone/phone in GLOB.phones_list)
		if(phone.secure_frequency && phone.sim_card)
			LAZYADDASSOCLIST(phones_by_frequency, "[phone.secure_frequency]", phone)
	var/list/tapped_call = tapped_frequency ? found_calls[tapped_frequency] : null
	found_calls = list()
	for(var/frequency in phones_by_frequency)
		var/list/phones = phones_by_frequency[frequency]
		if(length(phones) != 2)
			continue
		var/obj/item/smartphone/first_phone = phones[1]
		var/obj/item/smartphone/second_phone = phones[2]
		if(!phone_in_range(first_phone) && !phone_in_range(second_phone))
			continue
		found_calls[frequency] = list(
			"label" = "[first_phone.sim_card.phone_number] <-> [second_phone.sim_card.phone_number]",
			"numbers" = list(first_phone.sim_card.phone_number, second_phone.sim_card.phone_number),
			"phones" = list(WEAKREF(first_phone), WEAKREF(second_phone)),
		)
	if(tapped_call)
		found_calls[tapped_frequency] = tapped_call

/**
 * Taps a found call, turning the microphone and any other tap off. Returns FALSE if the call is gone.
 *
 * Arguments:
 * * frequency - Key of found_calls.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/start_tap(frequency)
	var/list/phones = get_call_phones(frequency)
	if(!phones)
		found_calls -= frequency
		return FALSE
	stop_listening()
	tapped_frequency = frequency
	for(var/obj/item/smartphone/phone as anything in phones)
		tapped_radios += phone.phone_radio
		RegisterSignal(phone.phone_radio, COMSIG_RADIO_LINE_DELIVERED, PROC_REF(on_line_delivered))
		RegisterSignal(phone.phone_radio, COMSIG_QDELETING, PROC_REF(on_radio_deleted))
	tap_timer = addtimer(CALLBACK(src, PROC_REF(check_tap)), 1 SECONDS, TIMER_LOOP | TIMER_STOPPABLE | TIMER_DELETE_ME)
	return TRUE

/// Leaves the tapped call, if there is one.
/obj/darkpack_car/track/red_news/surveillance/proc/stop_tap()
	if(!tapped_frequency)
		return
	tapped_frequency = null
	current_record = null
	deltimer(tap_timer)
	tap_timer = null
	for(var/obj/item/radio/phone_radio as anything in tapped_radios)
		UnregisterSignal(phone_radio, list(COMSIG_RADIO_LINE_DELIVERED, COMSIG_QDELETING))
	tapped_radios.Cut()

/// Drops the tap once the call has ended or both phones have left the range.
/obj/darkpack_car/track/red_news/surveillance/proc/check_tap()
	if(!tapped_frequency || get_call_phones(tapped_frequency))
		return
	lose_tap()

/// Drops the tap and tells everyone inside.
/obj/darkpack_car/track/red_news/surveillance/proc/lose_tap()
	found_calls -= tapped_frequency
	stop_tap()
	for(var/mob/living/rider in src)
		to_chat(rider, span_notice("Разговор обрывается."))

/// Signal proc for [COMSIG_QDELETING] on a tapped phone radio.
/obj/darkpack_car/track/red_news/surveillance/proc/on_radio_deleted(datum/source)
	SIGNAL_HANDLER

	lose_tap()

/**
 * Signal proc for [COMSIG_RADIO_LINE_DELIVERED] on a tapped phone radio.
 *
 * The van hears the line at the same moment and in the same words as the other phone. If that phone
 * did not get the line, for example while on hold, the van does not hear it either.
 */
/obj/darkpack_car/track/red_news/surveillance/proc/on_line_delivered(obj/item/radio/source, datum/signal/subspace/vocal/signal, message, list/radios)
	SIGNAL_HANDLER

	// The speaking phone is on the same frequency, so it gets its own line back too
	if(!length((radios & tapped_radios) - source))
		return
	var/obj/item/smartphone/phone = source.loc
	if(!istype(phone))
		return
	// The line may take a while to arrive, and the speaker may be gone by then
	var/atom/movable/speaker = QDELETED(signal.virt.source) ? signal.virt : signal.virt.source
	play_inside(speaker, phone.sim_card?.phone_number || "Неизвестный номер", message, signal.language, signal.data["spans"], signal.data["mods"] || list())

/obj/darkpack_car/track/red_news/surveillance/ui_state(mob/user)
	return GLOB.contained_state

/obj/darkpack_car/track/red_news/surveillance/ui_status(mob/user, datum/ui_state/state)
	if(!isliving(user) || !can_operate(user))
		return UI_CLOSE
	return ..()

/obj/darkpack_car/track/red_news/surveillance/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	scan_calls()
	ui = new(user, src, "SurveillanceVan")
	ui.open()

/obj/darkpack_car/track/red_news/surveillance/ui_data(mob/user)
	var/list/data = list()
	data["calls"] = list()
	for(var/frequency in found_calls)
		data["calls"] += list(list("frequency" = frequency, "label" = found_calls[frequency]["label"]))
	data["can_scan"] = COOLDOWN_FINISHED(src, scan_cooldown)
	data["tapped"] = tapped_frequency
	data["mic_dir"] = mic_dir
	data["can_print"] = COOLDOWN_FINISHED(src, print_cooldown)
	data["records"] = list()
	for(var/datum/surveillance_record/record as anything in records)
		data["records"] += list(list(
			"id" = record.id,
			"started" = record.started,
			"label" = record.label,
			"sheet" = record.sheet,
		))
	// Only the open record carries its text, so the window does not get all of them on each update
	data["viewed"] = viewed_record && list("id" = viewed_record.id, "text" = viewed_record.text)
	return data

/obj/darkpack_car/track/red_news/surveillance/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	switch(action)
		if("scan")
			scan_calls()
			return TRUE
		if("tap")
			var/frequency = params["frequency"]
			if(!istext(frequency) || !found_calls[frequency])
				return TRUE
			if(!start_tap(frequency))
				to_chat(user, span_warning("Этот разговор уже закончился."))
				return TRUE
			user.log_message("tapped the call [found_calls[frequency]["label"]] from [src]", LOG_GAME)
			return TRUE
		if("aim")
			var/new_dir = params["dir"]
			if(!(new_dir in GLOB.alldirs))
				return TRUE
			set_mic_dir(new_dir)
			user.log_message("pointed the microphone of [src] [dir2text(new_dir)]", LOG_GAME)
			return TRUE
		if("stop")
			stop_listening()
			return TRUE
		if("view")
			for(var/datum/surveillance_record/record as anything in records)
				if(record.id == params["id"])
					viewed_record = record
					break
			return TRUE
		if("print")
			if(viewed_record)
				print_record(viewed_record, user)
			return TRUE

/**
 * Opens the equipment of the surveillance van.
 *
 * Not a /datum/action/darkpack_car subtype on purpose: the driver of any car gets every one of those.
 */
/datum/action/surveillance_panel
	name = "Прослушка"
	desc = "Сесть за аппаратуру фургона."
	button_icon = 'icons/obj/fluff/general.dmi'
	button_icon_state = "sat_dish"
	check_flags = AB_CHECK_HANDS_BLOCKED | AB_CHECK_CONSCIOUS

/datum/action/surveillance_panel/Trigger(mob/clicker, trigger_flags)
	. = ..()
	if(!.)
		return FALSE
	var/obj/darkpack_car/track/red_news/surveillance/van = owner.loc
	if(!istype(van))
		return FALSE
	if(van.broken)
		to_chat(owner, span_warning("Аппаратура разбита."))
		return FALSE
	if(!van.can_operate(owner))
		to_chat(owner, span_warning("Вы не разбираетесь в этой аппаратуре."))
		return FALSE
	van.ui_interact(owner)
	return TRUE

#undef SURVEILLANCE_SKILL
#undef SURVEILLANCE_CALL_RANGE
#undef SURVEILLANCE_SCAN_COOLDOWN
#undef SURVEILLANCE_REMOTE_LEVEL
#undef SURVEILLANCE_BEAM_LENGTH
#undef SURVEILLANCE_CLEAR_RANGE
#undef SURVEILLANCE_MAX_LOSS
#undef SURVEILLANCE_BEAM_SIDE
#undef SURVEILLANCE_MAX_RECORDS
#undef SURVEILLANCE_PRINT_COOLDOWN
