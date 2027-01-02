/// Number and name the sign-in codes come from
#define ENDPOST_SMS_NUMBER "3678"
#define ENDPOST_SMS_NAME "EndPost"
/// How long a sign-in code works
#define ENDPOST_CODE_LIFETIME (5 MINUTES)
/// Wrong codes allowed before a new one is needed
#define ENDPOST_CODE_ATTEMPTS 3
/// How often one person may ask for a code
#define ENDPOST_CODE_COOLDOWN (30 SECONDS)
/// Accounts one computer keeps signed in
#define ENDPOST_MAX_ACCOUNTS 10

/// EndPost programs open on some computer: the feed is sent to them when it changes
GLOBAL_LIST_EMPTY(endpost_programs)

/// EndPost's own account. It has no phone, deletes anything and sees the numbers posts came from
/datum/endpost_admin
	/// Name shown in the feed: admin_01, admin_02 and so on
	var/name
	/// How these names begin. Players cannot register such a name
	var/name_prefix = "admin_"

/datum/endpost_admin/New()
	var/static/count = 0
	count++
	name = "[name_prefix][count < 10 ? "0" : ""][count]"

/// An account signed in on a computer: a phone's or an admin one
/datum/endpost_session
	/// Picks the account out in requests from the window
	var/id
	/// Phone whose account this is, null for an admin account
	var/datum/weakref/phone_ref
	/// The admin account, null for a phone's
	var/datum/endpost_admin/admin

/datum/endpost_session/New(datum/account)
	var/static/next_id = 1
	id = next_id++
	if(istype(account, /datum/endpost_admin))
		admin = account
	else
		phone_ref = WEAKREF(account)

/// The phone or the admin account. Null when the phone is gone
/datum/endpost_session/proc/get_account()
	return admin || phone_ref.resolve()

/// Name the account posts under, null when it has none yet
/datum/endpost_session/proc/get_username()
	if(admin)
		return admin.name
	var/obj/item/smartphone/phone = phone_ref.resolve()
	return phone?.endpost_username

/**
 * EndPost on a computer.
 *
 * Signing in with a code texted to a phone makes the program act for that phone, so the name, posts
 * and likes are the same on both. The phone is the account: nothing about it is copied here.
 * Several accounts can be signed in at once; the program acts for the one picked in the window.
 */
/datum/pc_program/endpost
	name = "EndPost"
	icon_state = "bullhorn"
	tgui_id = "PcEndpost"
	/// Accounts signed in here, in the order they were
	var/list/datum/endpost_session/sessions = list()
	/// The account in use
	var/datum/endpost_session/active
	/// The window asks for a number to sign in one more account
	var/signing_in = FALSE
	/// Phone a code has been sent to
	var/datum/weakref/pending_phone_ref
	/// Number the code was sent to, as shown in the window
	var/pending_number
	var/pending_code
	var/code_expires_at = 0
	var/code_attempts_left = 0
	/// Why the last sign-in step failed
	var/error
	/// This computer's admin account. Made on first use and kept, so its number does not grow with each entry
	var/datum/endpost_admin/admin_account

/datum/pc_program/endpost/Destroy(force)
	GLOB.endpost_programs -= src
	admin_account = null
	active = null
	sessions = null
	return ..()

/datum/pc_program/endpost/on_open()
	GLOB.endpost_programs |= src

/datum/pc_program/endpost/on_close()
	GLOB.endpost_programs -= src

/datum/pc_program/endpost/get_ui_assets()
	return list(get_asset_datum(/datum/asset/simple/endpost_smileys))

/// Account in use: a phone, an admin account, or null when nobody has signed in
/datum/pc_program/endpost/proc/get_account()
	return active?.get_account()

/// Name the account in use posts under, null when it has none
/datum/pc_program/endpost/proc/get_username()
	return active?.get_username()

/// Starts using an account, signing it in first when it is not
/datum/pc_program/endpost/proc/use_account(datum/account)
	active = null
	for(var/datum/endpost_session/session as anything in sessions)
		if(session.get_account() == account)
			active = session
			break
	if(!active)
		active = new(account)
		sessions += active
	forget_code()
	push_feed()

/// Signs an account out. The last of the others takes its place when it was in use
/datum/pc_program/endpost/proc/drop_session(datum/endpost_session/session)
	sessions -= session
	if(active == session)
		active = length(sessions) ? sessions[length(sessions)] : null
		push_feed()

/// The signed-in account the window named, or null
/datum/pc_program/endpost/proc/find_session(id)
	for(var/datum/endpost_session/session as anything in sessions)
		if(session.id == id)
			return session

/datum/pc_program/endpost/ui_data(mob/user)
	var/list/accounts = list()
	var/has_admin = FALSE
	for(var/datum/endpost_session/session as anything in sessions)
		var/obj/item/smartphone/phone = session.get_account()
		if(!phone) // The phone was destroyed
			drop_session(session)
			continue
		if(session.admin)
			has_admin = TRUE
		UNTYPED_LIST_ADD(accounts, list(
			"id" = session.id,
			"name" = session.get_username() || phone.sim_card?.phone_number || "Без имени",
			"admin" = !!session.admin,
		))
	return list(
		"accounts" = accounts,
		"active" = active?.id,
		"username" = get_username(),
		"signing_in" = signing_in || !active,
		"code_sent" = !!pending_code,
		"admin_available" = !has_admin && computer.endpost_admin,
		"can_moderate" = !!active?.admin,
		"pending_number" = pending_number,
		"error" = error,
	)

/datum/pc_program/endpost/ui_act(action, list/params, datum/tgui/ui)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	switch(action)
		// The feed is not in ui_data(), which goes out every second. The window asks for it when it opens
		if("endpost_open")
			push_feed()
			return TRUE

		if("login_number")
			error = send_code(user, params["number"])
			return TRUE

		if("login_code")
			error = check_code(user, params["code"])
			return TRUE

		if("login_start")
			forget_code()
			signing_in = TRUE
			return TRUE

		// Back to the number while waiting for a code, else the form closes
		if("login_cancel")
			var/waiting = !!pending_code
			forget_code()
			signing_in = waiting
			return TRUE

		if("switch_account")
			var/datum/endpost_session/session = find_session(params["account"])
			var/datum/account = session?.get_account()
			if(account)
				use_account(account)
			return TRUE

		// Not "logout": the computer answers that one itself, by signing out of its network
		if("sign_out")
			var/datum/endpost_session/session = find_session(params["account"])
			if(session)
				error = null
				drop_session(session)
			return TRUE

		if("register")
			error = register_name(user, params["username"])
			return TRUE

		if("admin_login")
			if(!computer.endpost_admin)
				return TRUE
			admin_account ||= new
			use_account(admin_account)
			log_phone("[key_name(user)] entered the EndPost admin account [admin_account.name] on [computer] [loc_name(user)]")
			return TRUE
	return endpost_act(action, params, user, computer, get_account(), get_username())

/// Texts a sign-in code to a number. Returns why it could not, or null
/datum/pc_program/endpost/proc/send_code(mob/user, number)
	if(!istext(number))
		return null
	if(length(sessions) >= ENDPOST_MAX_ACCOUNTS)
		return "Слишком много аккаунтов. Выйдите из одного из них."
	number = digits_only(copytext_char(number, 1, MAX_NAME_LEN))
	var/obj/item/smartphone/phone = SSphones.get_phone_from_number(number)
	if(!phone || phone.calls_only)
		return "На этот номер нельзя отправить код."
	if(!endpost_cooldown_ready(user, "login_code", ENDPOST_CODE_COOLDOWN))
		return "Код уже отправлен. Попробуйте чуть позже."
	var/code = "[rand(1000, 9999)]"
	if(!phone.receive_service_text(ENDPOST_SMS_NUMBER, ENDPOST_SMS_NAME, "Код для входа: [code]. Никому его не сообщайте."))
		return "На этот номер нельзя отправить код."
	pending_phone_ref = WEAKREF(phone)
	pending_number = number
	pending_code = code
	code_expires_at = world.time + ENDPOST_CODE_LIFETIME
	code_attempts_left = ENDPOST_CODE_ATTEMPTS
	log_phone("[key_name(user)] asked for an EndPost sign-in code to [number] on [computer] [loc_name(user)]")
	return null

/// Signs in when the code is right. Returns why it could not, or null
/datum/pc_program/endpost/proc/check_code(mob/user, code)
	if(!pending_code)
		return null
	var/obj/item/smartphone/phone = pending_phone_ref?.resolve()
	if(!phone || world.time > code_expires_at)
		forget_code()
		signing_in = TRUE
		return "Код устарел. Запросите новый."
	if(!istext(code) || trim(code) != pending_code)
		code_attempts_left--
		if(code_attempts_left > 0)
			return "Неверный код."
		forget_code()
		signing_in = TRUE
		return "Неверный код. Запросите новый."
	log_phone("[key_name(user)] signed in to EndPost as [phone.endpost_username || "a new user"] with the number [pending_number] on [computer] [loc_name(user)]")
	use_account(phone)
	return null

/// Drops the code that was sent and closes the sign-in form
/datum/pc_program/endpost/proc/forget_code()
	signing_in = FALSE
	pending_phone_ref = null
	pending_number = null
	pending_code = null
	error = null

/// Gives the signed-in phone an EndPost name when it has none. Returns why it could not, or null
/datum/pc_program/endpost/proc/register_name(mob/user, username)
	var/obj/item/smartphone/phone = active?.phone_ref?.resolve()
	if(!phone || phone.endpost_username || !istext(username))
		return null
	return phone.set_endpost_username(user, username, computer)

/// Sends the feed to everybody at this computer
/datum/pc_program/endpost/proc/push_feed()
	for(var/datum/tgui/viewer as anything in computer.open_uis)
		INVOKE_ASYNC(src, PROC_REF(send_feed), viewer)

/// Photos go ahead of the feed naming them, as on phones
/datum/pc_program/endpost/proc/send_feed(datum/tgui/viewer)
	var/mob/user = viewer.user
	if(SSassets.transport.send_assets(user, endpost_photo_assets()))
		user.client?.browse_queue_flush()
	if(QDELETED(src) || QDELETED(viewer) || viewer.closing || !viewer.window)
		return
	viewer.window.send_message("update", list(
		"static_data" = list("endpost_feed" = endpost_feed_data(get_account(), !!active?.admin)),
	))

/obj/machinery/computer/pc
	/// Whether EndPost here offers an admin account
	var/endpost_admin = FALSE

/obj/machinery/computer/pc/debug
	endpost_admin = TRUE

/// Computer of the head of Endron, the company that owns EndPost. Placed on the maps
/obj/machinery/computer/pc/endron_lead
	endpost_admin = TRUE

// Runs before the darkpack Initialize(), which lists each computer's own programs.
// The debug computer installs every program there is, this one included
/obj/machinery/computer/pc/Initialize(mapload)
	. = ..()
	if(!istype(src, /obj/machinery/computer/pc/debug))
		installed_programs += new /datum/pc_program/endpost(src)

#undef ENDPOST_SMS_NUMBER
#undef ENDPOST_SMS_NAME
#undef ENDPOST_CODE_LIFETIME
#undef ENDPOST_CODE_ATTEMPTS
#undef ENDPOST_CODE_COOLDOWN
#undef ENDPOST_MAX_ACCOUNTS
