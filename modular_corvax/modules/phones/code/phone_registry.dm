// Who a phone number and an EndPost name belong to, and the police search over both.

/// Phone number -> name of whoever the phone was issued to at the start of their shift. Outlives the SIM card
GLOBAL_LIST_EMPTY(phone_number_owners)
/// Compared form of an EndPost name -> phone number last seen behind it. Outlives the post
GLOBAL_LIST_EMPTY(endpost_name_numbers)

/// Longest request to the police search, in characters
#define PHONE_LOOKUP_LENGTH 64
/// How often one person may search
#define PHONE_LOOKUP_COOLDOWN (1 SECONDS)

// Phones bought in the round never get here, so their numbers stay unregistered
/obj/item/smartphone/on_contacts_initialized(datum/source, mob/living/carbon/owner, client/owner_client)
	. = ..()
	if(owner && sim_card?.phone_number)
		GLOB.phone_number_owners[sim_card.phone_number] = owner.real_name

/// Remembers which number an EndPost name is used from. A device without a SIM card changes nothing
/proc/endpost_note_number(username, number)
	if(username && number)
		GLOB.endpost_name_numbers[endpost_username_key(username)] = number

/// Text from a service that is not a real phone, such as the bank. Returns FALSE when the phone does not take it
/obj/item/smartphone/proc/receive_service_text(service_number, service_name, text)
	if(!takes_messages_from(service_number))
		return FALSE
	var/datum/phone_conversation/conversation = get_conversation(service_number)
	if(!conversation)
		conversation = new(service_name, service_number)
		conversations += conversation
	conversation.service_name = service_name
	conversation.add_message(text, FALSE)
	after_text_received(service_name, text)
	return TRUE

/// The SIM card with this number, null when there is none
/proc/find_sim_card(number)
	for(var/obj/item/sim_card/card in SSphones.assigned_phone_numbers)
		if(card.phone_number == number)
			return card

/// What the carrier knows about a number: list("number", "owner", "note"). "owner" is a person's name or null
/proc/phone_number_record(number)
	var/owner = GLOB.phone_number_owners[number]
	if(owner)
		return list("number" = number, "owner" = owner, "note" = null)
	var/obj/item/sim_card/card = find_sim_card(number)
	var/note
	if(!card)
		note = "Такой номер не обслуживается."
	else if(istype(card, /obj/item/sim_card/emergency))
		note = "Экстренные службы."
	else if(istype(card, /obj/item/sim_card/cleaner))
		note = "Клининговая служба."
	else if(istype(card, /obj/item/sim_card/landline))
		note = "Городской таксофон."
	else
		note = "Предоплаченный номер, владелец не указан."
	return list("number" = number, "owner" = null, "note" = note)

/obj/machinery/computer/records/security
	/// Answer to the last phone search: list("query", "by_name", "number", "owner", "note", "crew_ref")
	var/list/phone_lookup

/// The name this person had when the record was made. Officers may have changed the one it shows
/datum/record/crew/proc/registered_name()
	var/datum/record/locked/lockfile = locate(lock_ref) in GLOB.manifest.locked
	return lockfile?.name || name

/obj/machinery/computer/records/security/ui_data(mob/user)
	. = ..()
	if(!.["authenticated"])
		return
	.["phone_lookup"] = phone_lookup
	var/list/numbers_by_owner = list()
	for(var/number in GLOB.phone_number_owners)
		LAZYADD(numbers_by_owner[GLOB.phone_number_owners[number]], number)
	// registered_name() of everybody at once: asking each record would search the whole list for each
	var/list/registered_names = list()
	for(var/datum/record/locked/lockfile as anything in GLOB.manifest.locked)
		registered_names[REF(lockfile)] = lockfile.name
	var/list/records = .["records"]
	for(var/index in 1 to length(records))
		var/list/entry = records[index]
		var/datum/record/crew/record = GLOB.manifest.general[index] // The parent lists them in this order
		var/list/numbers = numbers_by_owner[registered_names[record.lock_ref] || record.name]
		entry["phone"] = numbers?.Join(", ")
		// Would tell an officer, or anybody reading what the window was sent, who is the Prince
		entry -= list("job_icon", "trim")

/obj/machinery/computer/records/security/ui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(. || !authenticated)
		return
	switch(action)
		if("phone_lookup")
			if(!endpost_cooldown_ready(ui.user, "phone_lookup", PHONE_LOOKUP_COOLDOWN))
				return TRUE
			var/query = params["query"]
			if(!istext(query))
				return TRUE
			query = trim(copytext_char(query, 1, PHONE_LOOKUP_LENGTH + 1))
			if(!length(query))
				return TRUE
			phone_lookup = search_phone(query, !!params["by_name"])
			investigate_log("[key_name(ui.user)] looked up the [params["by_name"] ? "EndPost name" : "phone number"] \"[query]\": number [phone_lookup["number"] || "none"], owner [phone_lookup["owner"] || "none"].", INVESTIGATE_RECORDS)
			return TRUE

/**
 * Finds a phone number and its owner.
 *
 * Arguments:
 * * query - A phone number or an EndPost name, as typed.
 * * by_name - TRUE when it is an EndPost name.
 */
/obj/machinery/computer/records/security/proc/search_phone(query, by_name)
	var/number = by_name ? GLOB.endpost_name_numbers[endpost_username_key(query)] : digits_only(query)
	var/list/answer = number ? phone_number_record(number) : list("number" = null, "owner" = null, "note" = by_name ? "Такого ника в EndPost нет." : "Введите номер цифрами.")
	answer["query"] = query
	answer["by_name"] = by_name
	if(answer["owner"])
		for(var/datum/record/crew/record as anything in GLOB.manifest.general)
			if(record.registered_name() == answer["owner"])
				answer["crew_ref"] = REF(record)
				break
	return answer

#undef PHONE_LOOKUP_LENGTH
#undef PHONE_LOOKUP_COOLDOWN
