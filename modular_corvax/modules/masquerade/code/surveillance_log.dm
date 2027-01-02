/// Lines one page of the log shows
#define SURVEILLANCE_PAGE_LINES 40
/// Lines printed on one sheet
#define SURVEILLANCE_SHEET_LINES 20
/// Most sheets one print job makes
#define SURVEILLANCE_MAX_SHEETS 10
/// Longest search request, in characters
#define SURVEILLANCE_SEARCH_LENGTH 64
/// Time erasing one record takes somebody without any skill
#define SURVEILLANCE_ERASE_MAX (6 SECONDS)
/// Time erasing one record takes the most skilled
#define SURVEILLANCE_ERASE_MIN (2 SECONDS)
/// How often a job checks that its user is still at the window
#define SURVEILLANCE_JOB_CHECK (0.5 SECONDS)
/// How long new lines gather before open windows are updated
#define SURVEILLANCE_UPDATE_DELAY (1 SECONDS)

/// One phone conversation, known to both phones. What was said in it is in the card each machine keeps on it
/datum/surveillance_call
	/// Picks the call out of the log in requests from the window
	var/id
	/// Number the call was made from
	var/caller_number
	/// Number that was called
	var/callee_number
	/// Somebody has hung up
	var/ended = FALSE

/datum/surveillance_call/New(obj/item/smartphone/phone)
	var/static/next_id = 1
	id = next_id++
	var/own_number = phone.sim_card?.phone_number
	caller_number = phone.dialed_number ? own_number : phone.incoming_phone_number
	callee_number = phone.dialed_number || own_number

/obj/item/smartphone
	/// The conversation this phone is in, once something was said in it
	var/datum/surveillance_call/tapped_call

/// The conversation this phone is in, the same datum for both ends
/obj/item/smartphone/proc/get_tapped_call()
	if(!tapped_call)
		var/obj/item/smartphone/other_phone = SSphones.get_phone_from_number(dialed_number || incoming_phone_number)
		tapped_call = other_phone?.tapped_call || new(src)
	return tapped_call

/// The phone has hung up: what it hears next belongs to another conversation
/obj/item/smartphone/proc/forget_tapped_call()
	if(!tapped_call)
		return
	if(!tapped_call.ended)
		tapped_call.ended = TRUE
		for(var/obj/machinery/logging_machine/logging_machine as anything in GLOB.logging_machines)
			logging_machine.log_changed()
	tapped_call = null

/// What one machine holds of a conversation
/datum/surveillance_card
	var/datum/surveillance_call/tapped_call
	/// Everything said and not erased, oldest first. A card without lines leaves the log
	var/list/datum/surveillance_line/lines = list()
	/// How many of the lines prove a breach
	var/flagged = 0

/datum/surveillance_card/New(datum/surveillance_call/tapped_call)
	src.tapped_call = tapped_call

/// One line of the surveillance log. Every machine holds the same datum
/datum/surveillance_line
	/// Picks the line out of the log in requests from the window
	var/id
	/// What was said or filmed, as plain text
	var/text
	/// How the speaker looked to others, as plain text. Null for cameras
	var/speaker_name
	/// City time of the line
	var/time
	/// Conversation the line belongs to. Null for cameras
	var/datum/surveillance_call/tapped_call
	/// Number of the phone the line was said into. Null for cameras
	var/phone_from
	/// Whose breach this line proves. Null when it proves none
	var/datum/weakref/breacher_ref

/**
 * Arguments:
 * * message - The line as the source worded it, may carry HTML.
 * * breacher_ref - Weakref to the breacher when the line recorded a breach.
 * * phone - The phone that overheard the line. Null for cameras.
 * * speaker - Who said it into the phone.
 */
/datum/surveillance_line/New(message, datum/weakref/breacher_ref, obj/item/smartphone/phone, atom/movable/speaker)
	var/static/next_id = 1
	id = next_id++
	text = trim(html_decode(GLOB.html_tags.Replace("[message]", "")))
	if(speaker)
		speaker_name = trim(html_decode(GLOB.html_tags.Replace("[speaker.name]", "")))
	time = server_timestamp("hh:mm", ic_time = TRUE)
	src.breacher_ref = breacher_ref
	if(phone)
		tapped_call = phone.get_tapped_call()
		set_phone(phone)

/// Notes which phone of the call the line was said into
/datum/surveillance_line/proc/set_phone(obj/item/smartphone/phone)
	phone_from = phone.sim_card?.phone_number

/// The line as it is printed, safe for paper
/datum/surveillance_line/proc/print_text()
	return html_encode("[time] [phone_from ? "[phone_from] " : ""][speaker_name ? "[speaker_name]: " : ""][text]")

/// Whether somebody is on the line. Only then is what the phone hears logged
/obj/item/smartphone/proc/is_in_call()
	return current_state == PHONE_IN_CALL && phone_radio.has_signal()

/// Erasing or printing under way. The window draws its progress from this alone
/datum/surveillance_job
	/// Tells the window one job from the next
	var/id
	/// "erase" or "print"
	var/kind
	/// How many records are erased or sheets printed
	var/count
	var/started
	var/duration
	/// Whoever started it: they have to stay at the window
	var/datum/weakref/user_ref
	/// What they sit at
	var/atom/device
	var/cancelled = FALSE

/datum/surveillance_job/New(kind, count, duration, mob/user, atom/device)
	var/static/next_id = 1
	id = next_id++
	src.kind = kind
	src.count = count
	src.duration = duration
	src.device = device
	user_ref = WEAKREF(user)
	started = world.time

/// Whether the user has the window open and is close enough to press its buttons
/datum/surveillance_job/proc/user_present()
	var/mob/user = user_ref.resolve()
	if(!user || QDELETED(device))
		return FALSE
	for(var/datum/tgui/window as anything in device.open_uis)
		if(window.user == user)
			return !window.closing && device.ui_status(user, window.state) == UI_INTERACTIVE
	return FALSE

/// Waits until this moment. Returns FALSE when the user cancels the job or leaves the window
/datum/surveillance_job/proc/wait_until(moment)
	while(world.time < moment)
		sleep(min(SURVEILLANCE_JOB_CHECK, moment - world.time))
		if(cancelled || !user_present())
			return FALSE
	return TRUE

/obj/machinery/logging_machine
	/// Conversations in the order they began: /datum/surveillance_call -> /datum/surveillance_card
	var/list/calls = list()
	/// What cameras saw, oldest first
	var/list/datum/surveillance_line/camera_lines = list()
	/// Grows with every change of the log, so windows know when to rebuild their page
	var/log_version = 0
	/// Somebody is erasing or printing: one job at a time. Null when nobody is
	var/datum/surveillance_job/job
	/// What the machine's own window shows
	var/datum/surveillance_view/view

/obj/machinery/logging_machine/Initialize(mapload)
	. = ..()
	view = new

/obj/machinery/logging_machine/Destroy(force)
	QDEL_NULL(view)
	job = null
	calls = null
	camera_lines = null
	return ..()

/// Files a line under its conversation, or with what cameras saw
/obj/machinery/logging_machine/proc/add_line(datum/surveillance_line/line)
	var/datum/surveillance_call/tapped_call = line.tapped_call
	if(tapped_call)
		var/datum/surveillance_card/card = calls[tapped_call]
		if(!card)
			card = new(tapped_call)
			calls[tapped_call] = card
		card.lines += line
		if(line.breacher_ref)
			card.flagged++
	else
		camera_lines += line
	log_changed()

/// Rebuilds open windows a moment later, so a lively call costs one update a second
/obj/machinery/logging_machine/proc/log_changed()
	log_version++
	addtimer(CALLBACK(SStgui, TYPE_PROC_REF(/datum/controller/subsystem/tgui, update_uis), src), SURVEILLANCE_UPDATE_DELAY, TIMER_UNIQUE)

/obj/machinery/logging_machine/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SurveillanceMachine", capitalize(declent_ru(NOMINATIVE)))
		// The log sends itself when it changes
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/machinery/logging_machine/ui_data(mob/user)
	return view.get_data(src, user)

/obj/machinery/logging_machine/ui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return
	return view.act(action, params, ui.user, src, src)

/// Technology and Intelligence, what counts for working with the log
/obj/machinery/logging_machine/proc/log_skill(mob/living/user)
	return user.st_get_stat(STAT_TECHNOLOGY) + user.st_get_stat(STAT_INTELLIGENCE)

/// Starts showing a job in the windows
/obj/machinery/logging_machine/proc/start_job(kind, count, duration, mob/living/user, atom/device)
	job = new(kind, count, duration, user, device)
	refresh_windows(device)
	return job

/// Stops showing the job
/obj/machinery/logging_machine/proc/finish_job(atom/device)
	job = null
	refresh_windows(device)

/// Shows the job's start or end at once: in the machine's own windows and where it was started
/obj/machinery/logging_machine/proc/refresh_windows(atom/device)
	SStgui.update_uis(src)
	if(device != src && !QDELETED(device))
		SStgui.update_uis(device)

/// Splits lines into records, in their order. A conversation is one record, and so is each line from a camera
/obj/machinery/logging_machine/proc/split_records(list/lines)
	. = list()
	var/list/call_records = list()
	for(var/datum/surveillance_line/line as anything in lines)
		var/list/record = line.tapped_call && call_records[line.tapped_call]
		if(record)
			record += line
			continue
		record = list(line)
		UNTYPED_LIST_ADD(., record)
		if(line.tapped_call)
			call_records[line.tapped_call] = record

/**
 * Erases lines record by record, the latest first, as the window lists them.
 *
 * Arguments:
 * * user - Who erases. Leaving the window stops it, and what is erased by then stays erased.
 * * device - What they sit at: the machine or a computer linked to it.
 * * lines - Lines to erase, oldest first.
 */
/obj/machinery/logging_machine/proc/erase_lines(mob/living/user, atom/device, list/lines)
	if(job || !length(lines))
		return
	var/list/records = split_records(lines)
	var/count = length(records)
	var/record_time = max(SURVEILLANCE_ERASE_MAX - log_skill(user) * 0.5 SECONDS, SURVEILLANCE_ERASE_MIN)
	var/datum/surveillance_job/current = start_job("erase", count, count * record_time, user, device)
	clearing_sound.start()
	for(var/number in 1 to count)
		if(!current.wait_until(current.started + number * record_time))
			if(!QDELETED(device) && !QDELETED(user))
				device.balloon_alert(user, "стирание прервано!")
			break
		if(QDELETED(src))
			return
		erase_record(user, device, records[count - number + 1])
	if(QDELETED(src))
		return
	clearing_sound.stop()
	finish_job(device)

/// Erases one record and ends the breaches it proves
/obj/machinery/logging_machine/proc/erase_record(mob/living/user, atom/device, list/record)
	record = take_lines(record)
	for(var/datum/surveillance_line/line as anything in record)
		var/mob/living/breacher = line.breacher_ref?.resolve()
		if(breacher)
			SSmasquerade.end_breach(src, breacher)
	if(!length(calls) && !length(camera_lines))
		SSmasquerade.end_breaches_witnessed_by(src)
	user.log_message("erased a surveillance record of [length(record)] lines from [src] at [device]", LOG_GAME)
	log_version++
	refresh_windows(device)

/// Takes these lines out of the log. Returns those that were in it
/obj/machinery/logging_machine/proc/take_lines(list/lines)
	var/list/unwanted = list()
	var/list/touched_calls = list()
	var/from_cameras = FALSE
	for(var/datum/surveillance_line/line as anything in lines)
		unwanted[line] = TRUE
		if(line.tapped_call)
			touched_calls[line.tapped_call] = TRUE
		else
			from_cameras = TRUE
	. = list()
	if(from_cameras)
		camera_lines = sift_lines(camera_lines, unwanted, .)
	for(var/datum/surveillance_call/tapped_call as anything in touched_calls)
		var/datum/surveillance_card/card = calls[tapped_call]
		if(!card)
			continue
		card.lines = sift_lines(card.lines, unwanted, .)
		if(!length(card.lines))
			calls -= tapped_call
			continue
		card.flagged = 0
		for(var/datum/surveillance_line/line as anything in card.lines)
			if(line.breacher_ref)
				card.flagged++

/// Returns the lines not in unwanted and puts the others into taken. One pass: list subtraction stalls the server on a long log
/obj/machinery/logging_machine/proc/sift_lines(list/lines, list/unwanted, list/taken)
	var/list/kept = list()
	for(var/datum/surveillance_line/line as anything in lines)
		if(unwanted[line])
			taken += line
		else
			kept += line
	return kept

/**
 * Prints lines sheet by sheet, with a heading over each conversation.
 *
 * Arguments:
 * * user - Who prints.
 * * device - What they sit at: the machine or a computer linked to it.
 * * printer - Prints the sheets and gives the paper for them. Null for the machine, which has its own.
 * * lines - Lines to print, oldest first. Past the largest job only the newest are printed.
 */
/obj/machinery/logging_machine/proc/print_lines(mob/living/user, atom/device, list/lines, obj/machinery/pc_printer/printer)
	if(job || !length(lines))
		return
	lines = lines.Copy(max(1, length(lines) - SURVEILLANCE_SHEET_LINES * SURVEILLANCE_MAX_SHEETS + 1))
	var/sheet_time = max((1.5 - log_skill(user) / 5) SECONDS, 0.1 SECONDS)
	var/sheets = ceil(length(lines) / SURVEILLANCE_SHEET_LINES)
	var/datum/surveillance_job/current = start_job("print", sheets, sheets * sheet_time, user, device)
	for(var/sheet_number in 1 to sheets)
		if(!current.wait_until(current.started + sheet_number * sheet_time) || QDELETED(src))
			break
		var/first = (sheet_number - 1) * SURVEILLANCE_SHEET_LINES + 1
		if(printer)
			var/problem = QDELETED(printer) ? "принтера нет!" : printer.surveillance_block_reason()
			if(problem)
				device.balloon_alert(user, problem)
				break
		var/list/sheet_text = list()
		var/datum/surveillance_call/heading
		for(var/index in first to min(first + SURVEILLANCE_SHEET_LINES - 1, length(lines)))
			var/datum/surveillance_line/line = lines[index]
			if(line.tapped_call != heading)
				heading = line.tapped_call
				if(heading)
					sheet_text += "<b>Звонок [heading.caller_number] - [heading.callee_number]</b>"
			sheet_text += line.print_text()
		var/obj/item/paper/sheet = new(get_turf(printer || device))
		sheet.add_raw_text(sheet_text.Join("<br>"))
		sheet.update_appearance()
		if(printer)
			printer.finish_job(1, "surveillance records")
		else if(COOLDOWN_FINISHED(src, printing_noise))
			playsound(device, 'sound/machines/printer.ogg', 50, TRUE)
			COOLDOWN_START(src, printing_noise, 5 SECONDS)
	if(!QDELETED(src))
		finish_job(device)

/**
 * What a window shows of the surveillance log: the list of calls, one call opened, or what cameras saw.
 *
 * The machine has one, and so has each computer that reads the log. The page is kept until the log
 * or the view changes: a computer asks for it every second.
 */
/datum/surveillance_view
	/// Digits of a phone number, or what was typed when it has none. Only the list of calls is searched
	var/search = ""
	/// List only calls in which somebody gave themselves away
	var/flagged_only = FALSE
	/// Show what cameras saw in place of the calls
	var/cameras = FALSE
	/// The call opened from the list, null while the list itself is shown
	var/datum/surveillance_card/open_card
	var/page = 1
	/// Pages there were at the last build. A window on the last page of a call stays on the last one
	var/pages = 1
	/// The page as last built, and the state of the log it was built from
	var/list/cached_data
	var/cached_version

/// Cards of the calls that pass the search and the filter, the latest first
/datum/surveillance_view/proc/matching_cards(obj/machinery/logging_machine/machine)
	var/list/found = list()
	for(var/index in length(machine.calls) to 1 step -1)
		var/datum/surveillance_call/tapped_call = machine.calls[index]
		if(search && !findtext(tapped_call.caller_number, search) && !findtext(tapped_call.callee_number, search))
			continue
		var/datum/surveillance_card/card = machine.calls[tapped_call]
		if(!flagged_only || card.flagged)
			found += card
	return found

/**
 * Lines to print or erase, oldest first.
 *
 * Arguments:
 * * ids - What is ticked: calls in the list of calls, lines elsewhere. Without any, everything the view has on all pages.
 */
/datum/surveillance_view/proc/requested_lines(obj/machinery/logging_machine/machine, list/ids)
	if(!islist(ids) || !length(ids))
		ids = null
	var/list/found = list()
	if(!open_card && !cameras)
		var/list/cards = matching_cards(machine)
		for(var/index in length(cards) to 1 step -1)
			var/datum/surveillance_card/card = cards[index]
			if(!ids || (card.tapped_call.id in ids))
				found += card.lines
		return found
	for(var/datum/surveillance_line/line as anything in (open_card ? open_card.lines : machine.camera_lines))
		if(!ids || (line.id in ids))
			found += line
	return found

/datum/surveillance_view/proc/get_data(obj/machinery/logging_machine/machine, mob/user)
	if(!cached_data || cached_version != machine.log_version)
		cached_version = machine.log_version
		cached_data = build_data(machine)
	var/datum/surveillance_job/job = machine.job
	cached_data["job"] = job && list(
		"id" = job.id,
		"kind" = job.kind,
		"count" = job.count,
		"duration" = job.duration / (1 SECONDS),
		"elapsed" = (world.time - job.started) / (1 SECONDS),
		"mine" = user && job.user_ref == user.weak_reference,
	)
	return cached_data

/datum/surveillance_view/proc/build_data(obj/machinery/logging_machine/machine)
	if(open_card && !length(open_card.lines)) // Erased
		open_card = null
		page = 1
	var/list/found
	if(open_card)
		found = open_card.lines
	else
		found = cameras ? machine.camera_lines : matching_cards(machine)
	var/count = length(found)
	var/was_last = page >= pages
	pages = max(1, ceil(count / SURVEILLANCE_PAGE_LINES))
	page = (open_card && was_last) ? pages : clamp(page, 1, pages)

	var/list/calls = list()
	var/list/lines = list()
	for(var/index in (page - 1) * SURVEILLANCE_PAGE_LINES + 1 to min(page * SURVEILLANCE_PAGE_LINES, count))
		if(!open_card && !cameras)
			UNTYPED_LIST_ADD(calls, card_data(found[index]))
			continue
		// What cameras saw is kept oldest first and shown newest first; a conversation reads from the top down
		var/datum/surveillance_line/line = found[open_card ? index : count - index + 1]
		UNTYPED_LIST_ADD(lines, list(
			"id" = line.id,
			"time" = line.time,
			"from" = line.phone_from,
			"speaker" = line.speaker_name,
			"text" = line.text,
			"flagged" = !isnull(line.breacher_ref),
		))
	return list(
		"cameras" = cameras,
		"calls" = calls,
		"open_call" = open_card ? card_data(open_card) : null,
		"lines" = lines,
		"found" = count,
		"page" = page,
		"pages" = pages,
		"search" = search,
		"flagged_only" = flagged_only,
	)

/// A call as the window lists it
/datum/surveillance_view/proc/card_data(datum/surveillance_card/card)
	var/datum/surveillance_call/tapped_call = card.tapped_call
	var/datum/surveillance_line/first_line = card.lines[1]
	var/datum/surveillance_line/last_line = card.lines[length(card.lines)]
	return list(
		"id" = tapped_call.id,
		"caller" = tapped_call.caller_number,
		"callee" = tapped_call.callee_number,
		"first_time" = first_line.time,
		"last_time" = last_line.time,
		"live" = !tapped_call.ended,
		"count" = length(card.lines),
		"flagged" = card.flagged > 0,
	)

/**
 * Answers a press in the window. Returns TRUE when the action was the log's.
 *
 * Arguments:
 * * action, params - As the window sent them.
 * * user - Who pressed.
 * * machine - The machine that holds the log.
 * * device - What the user sits at.
 */
/datum/surveillance_view/proc/act(action, list/params, mob/user, obj/machinery/logging_machine/machine, atom/device)
	switch(action)
		if("search")
			var/request = params["search"]
			request = istext(request) ? trim(copytext_char(request, 1, SURVEILLANCE_SEARCH_LENGTH + 1)) : ""
			search = digits_only(request) || request
			page = 1
		if("flagged")
			flagged_only = !flagged_only
			page = 1
		if("cameras")
			cameras = !!params["cameras"]
			open_card = null
			page = 1
		if("open_call")
			open_card = null
			for(var/datum/surveillance_call/tapped_call as anything in machine.calls)
				if(tapped_call.id == params["call"])
					open_card = machine.calls[tapped_call]
					break
			// The end of a conversation is what a listener wants first
			page = open_card ? INFINITY : 1
		if("page")
			var/new_page = params["page"]
			if(!isnum(new_page))
				return FALSE
			page = round(new_page)
		if("cancel")
			if(machine.job?.user_ref.resolve() == user)
				machine.job.cancelled = TRUE
			return TRUE
		if("erase", "print")
			if(!isliving(user))
				return FALSE
			if(machine.job)
				device.balloon_alert(user, "аппарат занят!")
				return TRUE
			var/list/lines = requested_lines(machine, params["ids"])
			if(action == "erase")
				INVOKE_ASYNC(machine, TYPE_PROC_REF(/obj/machinery/logging_machine, erase_lines), user, device, lines)
				return TRUE
			// Computers need a printer, as for everything else they print. The machine prints by itself
			var/obj/machinery/pc_printer/printer
			if(device != machine)
				printer = find_office_printer(device)
				var/problem = printer ? printer.surveillance_block_reason() : "в офисе нет принтера!"
				if(problem)
					device.balloon_alert(user, problem)
					return TRUE
			INVOKE_ASYNC(machine, TYPE_PROC_REF(/obj/machinery/logging_machine, print_lines), user, device, lines, printer)
			return TRUE
		else
			return FALSE
	cached_data = null
	return TRUE

/// The FBI's window into the surveillance machine, wherever that stands. Named after the bureau's real one
/datum/pc_program/wiretap
	name = "Digital Storm"
	icon_state = "headset"
	tgui_id = "PcWiretap"
	var/datum/surveillance_view/view

/datum/pc_program/wiretap/New(obj/machinery/computer/pc/host)
	. = ..()
	view = new

/datum/pc_program/wiretap/Destroy(force)
	QDEL_NULL(view)
	return ..()

/// The machine the program reads. The first one is the one that witnesses breaches
/datum/pc_program/wiretap/proc/get_machine()
	return length(GLOB.logging_machines) ? GLOB.logging_machines[1] : null

/datum/pc_program/wiretap/ui_data(mob/user)
	var/obj/machinery/logging_machine/machine = get_machine()
	return machine ? view.get_data(machine, user) : list("offline" = TRUE)

/datum/pc_program/wiretap/ui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return
	var/obj/machinery/logging_machine/machine = get_machine()
	return machine ? view.act(action, params, ui.user, machine, computer) : FALSE

/// Computers of the FBI office, placed on the maps. The program is on no disk, so it stays there
/obj/machinery/computer/pc/fbi
	name = "FBI computer"
	endpost_admin = TRUE

/obj/machinery/computer/pc/fbi/install_default_programs()
	. = ..()
	installed_programs += new /datum/pc_program/security_camera(src)
	installed_programs += new /datum/pc_program/wiretap(src)

/// Printer of the FBI office. The city shares one network, so on it the office would get everybody's print jobs
/obj/machinery/pc_printer/fbi
	name = "FBI printer"
	desc = "Принтер подключён кабелем к компьютерам этого офиса. В городской сети его нет."
	network_id = PC_NETWORK_OFFLINE
	paper = 30

/obj/machinery/pc_printer/fbi/Initialize(mapload)
	. = ..()
	update_appearance()

/// Why this printer takes no pages right now, or null when it does. What network it is on does not matter
/obj/machinery/pc_printer/proc/surveillance_block_reason()
	if(!is_operational)
		return "принтер не работает!"
	if(locked)
		return "принтер заблокирован!"
	if(!paper)
		return "в принтере нет бумаги!"
	return null

/// The printer in the same office as this device, one that can print if there is any
/proc/find_office_printer(atom/device)
	var/area/office = get_area(device)
	var/obj/machinery/pc_printer/fallback
	for(var/obj/machinery/pc_printer/printer as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/pc_printer))
		if(get_area(printer) != office)
			continue
		if(!printer.surveillance_block_reason())
			return printer
		fallback ||= printer
	return fallback

#undef SURVEILLANCE_PAGE_LINES
#undef SURVEILLANCE_SHEET_LINES
#undef SURVEILLANCE_MAX_SHEETS
#undef SURVEILLANCE_SEARCH_LENGTH
#undef SURVEILLANCE_ERASE_MAX
#undef SURVEILLANCE_ERASE_MIN
#undef SURVEILLANCE_JOB_CHECK
#undef SURVEILLANCE_UPDATE_DELAY
