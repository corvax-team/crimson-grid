// CORVAX - Card payment terminal.
// Bound to an account by swiping its card and entering the PIN. The holder of the terminal types an amount,
// then the buyer swipes a card: up to $20 works without a PIN a few times in a row, more always asks for it,
// the card's own holder is never asked. The money goes to the bound account.

/// How long the screen shows "paid" or "error"
#define CARD_TERMINAL_SCREEN_TIME (3 SECONDS)
/// Largest amount the terminal takes
#define CARD_TERMINAL_MAX_AMOUNT 10000

/obj/item/card_terminal
	name = "терминал оплаты"
	desc = "Переносной терминал для оплаты банковской картой."
	icon = 'modular_corvax/modules/economy/icons/card_terminal.dmi'
	icon_state = "card_terminal"
	base_icon_state = "card_terminal"
	inhand_icon_state = "card_terminal"
	lefthand_file = 'modular_corvax/modules/economy/icons/card_terminal_lefthand.dmi'
	righthand_file = 'modular_corvax/modules/economy/icons/card_terminal_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	/// Account the money goes to
	var/datum/bank_account/linked_account
	/// Amount waiting to be paid, 0 when none is typed in
	var/pending_amount = 0
	/// A card is being handled (PIN window open), nobody else may swipe
	var/busy = FALSE
	/// "paid", "error" or null for the normal screen: grey when idle, yellow while an amount waits to be paid
	var/screen_state
	/// Small sprite for lying on the floor. On a table, in hands and in bags the big one is used
	var/floor_icon = 'modular_corvax/modules/economy/icons/card_terminal_onfloor.dmi'

/obj/item/card_terminal/Initialize(mapload)
	. = ..()
	update_floor_icon()

/obj/item/card_terminal/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	update_floor_icon()

/// Small sprite on the bare floor, big one on a table or anywhere else
/obj/item/card_terminal/proc/update_floor_icon()
	var/on_floor = isturf(loc) && !(locate(/obj/structure/table) in loc)
	var/new_icon = on_floor ? floor_icon : initial(icon)
	if(icon == new_icon)
		return
	icon = new_icon
	update_appearance()

/obj/item/card_terminal/Destroy(force)
	linked_account = null
	return ..()

/obj/item/card_terminal/examine(mob/user)
	. = ..()
	. += examine_status(user)
	. += span_notice(anchored ? "Прикручен к столу. [EXAMINE_HINT("Гаечный ключ")] — открутить." : "Можно поставить на стол и прикрутить [EXAMINE_HINT("гаечным ключом")].")

/// Examine lines about whom the terminal pays and what is due
/obj/item/card_terminal/proc/examine_status(mob/user)
	. = list()
	if(!linked_account)
		. += span_notice("Терминал не привязан. Проведите по нему своей картой и введите её ПИН-код, чтобы деньги шли на ваш счёт.")
		return
	. += span_notice("Деньги зачисляются на счёт: <b>[linked_account.account_holder]</b>.")
	. += amount_status()
	. += span_notice("Владелец счёта может отвязать терминал, проведя по нему своей картой.")

/obj/item/card_terminal/proc/amount_status()
	if(pending_amount)
		return span_notice("К оплате: <b>[MONEY_SYMBOL][pending_amount]</b>. Чтобы оплатить, проведите по терминалу картой.")
	return span_notice("Сумма не введена. [EXAMINE_HINT(anchored ? "Нажмите на терминал" : "Используйте в руке")], чтобы ввести сумму.")

/// Account the money goes to, null when the terminal is not set up
/obj/item/card_terminal/proc/get_payee()
	return linked_account

/// How the payer's bank text names the payee
/obj/item/card_terminal/proc/payee_name(datum/bank_account/payee)
	return short_holder_name(payee.account_holder)

/obj/item/card_terminal/update_icon_state()
	if(screen_state)
		icon_state = "[base_icon_state]_[screen_state]"
	else if(get_payee() && pending_amount)
		icon_state = "[base_icon_state]_pending"
	else
		icon_state = base_icon_state
	inhand_icon_state = icon_state
	return ..()

/// The screen glows in the dark unless it is grey
/obj/item/card_terminal/proc/screen_lit()
	return icon_state != base_icon_state

/obj/item/card_terminal/update_overlays()
	. = ..()
	if(screen_lit())
		. += emissive_appearance(icon, "[base_icon_state]_glow_[copytext(icon_state, length(base_icon_state) + 2)]", src, alpha = alpha)

/obj/item/card_terminal/worn_overlays(mutable_appearance/standing, isinhands, icon_file, bodyshape = NONE)
	. = ..()
	if(isinhands && screen_lit())
		. += emissive_appearance(icon_file, "[inhand_icon_state]_glow", src, alpha = alpha)

/// Redraws the terminal, and the hand of whoever holds it
/obj/item/card_terminal/proc/update_screen()
	update_appearance(UPDATE_ICON_STATE | UPDATE_OVERLAYS)
	if(ismob(loc))
		var/mob/holder = loc
		holder.update_held_items()

/obj/item/card_terminal/attack_self(mob/user, modifiers)
	. = ..()
	if(.)
		return
	ask_amount(user)
	return TRUE

/// Lets the user type the amount to pay
/obj/item/card_terminal/proc/ask_amount(mob/user)
	if(!get_payee())
		balloon_alert(user, "терминал не привязан!")
		return
	var/amount = tgui_input_number(user, "Сумма к оплате, 0 — сбросить", "Терминал оплаты", pending_amount, CARD_TERMINAL_MAX_AMOUNT, 0)
	if(isnull(amount) || QDELETED(src) || !(user.is_holding(src) || (anchored && user.Adjacent(src))))
		return
	pending_amount = round(amount)
	balloon_alert(user, pending_amount ? "к оплате [MONEY_SYMBOL][pending_amount]" : "сумма сброшена")
	update_screen()

/obj/item/card_terminal/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!is_creditcard(tool))
		return NONE
	if(busy)
		balloon_alert(user, "терминал занят!")
		return ITEM_INTERACT_BLOCKING
	var/obj/item/card/credit/card = tool
	if(!card.registered_account)
		show_error(user, "к карте не привязан счёт!")
		return ITEM_INTERACT_BLOCKING
	INVOKE_ASYNC(src, PROC_REF(handle_card), user, card)
	return ITEM_INTERACT_SUCCESS

/obj/item/card_terminal/proc/handle_card(mob/living/user, obj/item/card/credit/card)
	busy = TRUE
	var/datum/bank_account/account = card.registered_account
	if(!linked_account)
		try_link(user, card, account)
	else if(account == linked_account)
		try_unlink(user, card, account)
	else
		try_pay(user, card, account)
	busy = FALSE

/// The swiping person is the holder of the account (and so knows its PIN)
/obj/item/card_terminal/proc/is_account_holder(mob/living/user, datum/bank_account/account)
	var/mob/living/carbon/human/human_user = user
	return istype(human_user) && human_user.account_id && "[human_user.account_id]" == "[account.account_id]"

/// The card is still in the user's hand and the terminal still in reach, after a window was open
/obj/item/card_terminal/proc/still_there(mob/living/user, obj/item/card/credit/card)
	return !QDELETED(src) && !QDELETED(card) && user.is_holding(card) && user.Adjacent(src)

/obj/item/card_terminal/proc/ask_pin(mob/living/user, datum/bank_account/account, title)
	var/pin = tgui_input_text(user, "Введите ПИН-код карты:", title, max_length = 4)
	return !isnull(pin) && pin == account.bank_pin

/obj/item/card_terminal/proc/try_link(mob/living/user, obj/item/card/credit/card, datum/bank_account/account)
	if(!ask_pin(user, account, "Привязка терминала"))
		if(still_there(user, card))
			show_error(user, "неверный ПИН-код!")
		return
	if(!still_there(user, card) || linked_account)
		return
	linked_account = account
	pending_amount = 0
	show_paid(user, "терминал привязан!")
	to_chat(user, span_notice("Терминал привязан к счёту [account.account_holder]. Деньги за оплату будут приходить на него."))

/obj/item/card_terminal/proc/try_unlink(mob/living/user, obj/item/card/credit/card, datum/bank_account/account)
	if(tgui_alert(user, "Отвязать терминал от счёта [account.account_holder]?", "Терминал оплаты", list("Отвязать", "Отмена")) != "Отвязать")
		return
	if(!is_account_holder(user, account) && !ask_pin(user, account, "Отвязка терминала"))
		if(still_there(user, card))
			show_error(user, "неверный ПИН-код!")
		return
	if(!still_there(user, card) || linked_account != account)
		return
	linked_account = null
	pending_amount = 0
	balloon_alert(user, "терминал отвязан")
	update_screen()

/obj/item/card_terminal/proc/try_pay(mob/living/user, obj/item/card/credit/card, datum/bank_account/account)
	var/amount = pending_amount
	if(!amount)
		show_error(user, "сумма не введена!")
		return
	// The usual card rules: small sums a few times without a PIN, the holder enters it from memory
	if(!account.check_pin(user, amount, card))
		if(still_there(user, card))
			show_error(user, "неверный ПИН-код!")
		return
	if(!still_there(user, card))
		return
	var/datum/bank_account/payee = get_payee()
	if(pending_amount != amount || !payee)
		show_error(user, "сумма изменилась!")
		return
	if(payee == account)
		show_error(user, "нельзя платить себе!")
		return
	if(!account.adjust_money(-amount, "Терминал оплаты: [payee.account_holder]"))
		show_error(user, "недостаточно средств!")
		return
	payee.adjust_money(amount, "Терминал оплаты: от [account.account_holder]")
	pending_amount = 0
	log_econ("[amount] [MONEY_NAME] were paid by [key_name(user)] with [account.account_holder]'s card to [payee.account_holder] through [src] at [AREACOORD(src)].")
	show_paid(user, "оплачено [MONEY_SYMBOL][amount]")
	playsound(src, 'sound/effects/cashregister.ogg', 20, TRUE)
	// Bank texts, if the bank SMS module is in the build. The payer sees whom the money went to
	if(hascall(account, "send_bank_sms"))
		call(account, "send_bank_sms")("Списание [MONEY_SYMBOL][amount]. Получатель: [payee_name(payee)]. [terminal_place()]. Баланс: [MONEY_SYMBOL][account.account_balance]")
	if(!istype(payee, /datum/bank_account/department) && hascall(payee, "sms_deposit"))
		call(payee, "sms_deposit")(amount, src)

/// "Name S." from "Name Surname"
/obj/item/card_terminal/proc/short_holder_name(full_name)
	var/list/parts = splittext(trim(full_name), " ")
	for(var/part in parts.Copy())
		if(!length(part))
			parts -= part
	if(length(parts) < 2)
		return full_name
	return "[parts[1]] [copytext_char(parts[length(parts)], 1, 2)]."

/// "Terminal, Area" for the bank's texts
/obj/item/card_terminal/proc/terminal_place()
	var/area_name = get_area_name(src)
	return area_name ? "[capitalize(name)], [area_name]" : capitalize(name)

/obj/item/card_terminal/proc/show_paid(mob/user, text)
	balloon_alert_to_viewers(text)
	set_screen("paid")

/obj/item/card_terminal/proc/show_error(mob/user, text)
	balloon_alert(user, text)
	playsound(src, 'sound/machines/buzz/buzz-sigh.ogg', 30, TRUE)
	set_screen("error")

/obj/item/card_terminal/proc/set_screen(new_state)
	screen_state = new_state
	update_screen()
	addtimer(CALLBACK(src, PROC_REF(reset_screen)), CARD_TERMINAL_SCREEN_TIME, TIMER_UNIQUE | TIMER_OVERRIDE)

/obj/item/card_terminal/proc/reset_screen()
	screen_state = null
	update_screen()

// The warehouse counter terminal: linked with a multitool to an express supply console,
// pays into the warehouse account the console orders from. Anyone may type the amount.

/obj/item/card_terminal/warehouse
	name = "терминал оплаты склада"
	desc = "Терминал для оплаты картой на стойке склада. Деньги идут на счёт склада, с которого заказывают товар."
	/// Express supply console whose account takes the money
	var/datum/weakref/console_ref

/obj/item/card_terminal/warehouse/proc/get_console()
	var/obj/machinery/computer/cargo/express/console = console_ref?.resolve()
	return QDELETED(console) ? null : console

/obj/item/card_terminal/warehouse/get_payee()
	var/obj/machinery/computer/cargo/express/console = get_console()
	return console ? SSeconomy.get_dep_account(console.cargo_account) : null

/obj/item/card_terminal/warehouse/payee_name(datum/bank_account/payee)
	return "Склад"

/obj/item/card_terminal/warehouse/examine_status(mob/user)
	. = list()
	if(!get_payee())
		. += span_notice("Терминал не подключён к складу. Сохраните экспресс-консоль снабжения в [EXAMINE_HINT("мультитул")], затем примените его к терминалу.")
	else
		. += span_notice("Подключён к складу, деньги идут на счёт склада.")
		. += amount_status()

/obj/item/card_terminal/warehouse/handle_card(mob/living/user, obj/item/card/credit/card)
	busy = TRUE
	if(!get_payee())
		show_error(user, "нет связи со складом!")
	else
		try_pay(user, card, card.registered_account)
	busy = FALSE

/// Screwed down, the amount is typed by clicking the terminal
/obj/item/card_terminal/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(. || !anchored)
		return
	ask_amount(user)
	return TRUE

/// Any terminal can be screwed to a table, so it cannot be carried off
/obj/item/card_terminal/wrench_act(mob/living/user, obj/item/tool)
	if(!anchored && !(isturf(loc) && (locate(/obj/structure/table) in loc)))
		balloon_alert(user, "поставьте на стол!")
		return ITEM_INTERACT_BLOCKING
	balloon_alert(user, anchored ? "откручиваете..." : "прикручиваете...")
	if(!tool.use_tool(src, user, 2 SECONDS, volume = 50))
		return ITEM_INTERACT_BLOCKING
	set_anchored(!anchored)
	balloon_alert(user, anchored ? "прикручено" : "откручено")
	return ITEM_INTERACT_SUCCESS

/obj/item/card_terminal/warehouse/multitool_act(mob/living/user, obj/item/tool)
	var/obj/item/multitool/multitool = tool
	var/obj/machinery/computer/cargo/express/console = istype(multitool) ? multitool.buffer : null
	if(!istype(console) || QDELETED(console))
		balloon_alert(user, "сначала сохраните консоль снабжения!")
		return ITEM_INTERACT_BLOCKING
	console_ref = WEAKREF(console)
	pending_amount = 0
	show_paid(user, "подключено к складу")
	return ITEM_INTERACT_SUCCESS

/// Saves the console in the multitool, to link a warehouse terminal to it
/obj/machinery/computer/cargo/express/multitool_act(mob/living/user, obj/item/tool)
	var/obj/item/multitool/multitool = tool
	if(!istype(multitool))
		return NONE
	multitool.set_buffer(src)
	balloon_alert(user, "консоль сохранена в мультитул")
	return ITEM_INTERACT_SUCCESS

/// At roundstart the warehouse gets a counter terminal with the tools to set it up, on the table nearest to its express console
/obj/machinery/computer/cargo/express/Initialize(mapload)
	. = ..()
	if(mapload)
		spawn_counter_kit()

/obj/machinery/computer/cargo/express/proc/spawn_counter_kit()
	var/turf/spot
	for(var/obj/structure/table/table in view(4, src))
		if(!spot || get_dist(src, table) < get_dist(src, spot))
			spot = get_turf(table)
	spot ||= get_turf(src)
	new /obj/item/card_terminal/warehouse(spot)
	new /obj/item/wrench(spot)
	new /obj/item/multitool(spot)

/// Venues that get one ordinary card terminal at roundstart, on a counter if they have one
GLOBAL_LIST_INIT(card_terminal_venues, list(
	/area/vtm/interior/strip,
	/area/vtm/interior/clinic,
	/area/vtm/interior/anarch,
	/area/vtm/westfield_mall/interior/anarch,
	/area/vtm/interior/shop/oakland/cn_restaurant,
	/area/vtm/interior/shop/sanfran/cn_restaurant,
))

/datum/controller/subsystem/ticker/PostSetup()
	. = ..()
	for(var/venue_type in GLOB.card_terminal_venues)
		spawn_venue_card_terminal(venue_type)

/// Puts a card terminal on a table of the venue: a bar counter first, then any table that is not for surgery or games
/proc/spawn_venue_card_terminal(venue_type)
	var/static/list/counters = typecacheof(list(/obj/structure/table/wood/bar, /obj/structure/table/countertop))
	var/static/list/unfit = typecacheof(list(/obj/structure/table/optable, /obj/structure/table/rolling, /obj/structure/table/wood/billiard, /obj/structure/table/wood/poker))
	var/list/counter_spots = list()
	var/list/table_spots = list()
	for(var/turf/spot as anything in get_area_turfs(venue_type))
		var/obj/structure/table/table = locate() in spot
		if(!table || unfit[table.type])
			continue
		var/list/spots = counters[table.type] ? counter_spots : table_spots
		// Free tables first, so the terminal does not land among other things
		if(locate(/obj/item) in spot)
			spots += spot
		else
			spots.Insert(1, spot)
	var/list/candidates = length(counter_spots) ? counter_spots : table_spots
	if(!length(candidates))
		return
	var/free_count = 0
	for(var/turf/spot as anything in candidates)
		if(locate(/obj/item) in spot)
			break
		free_count++
	var/turf/chosen = free_count ? candidates[rand(1, free_count)] : pick(candidates)
	new /obj/item/card_terminal(chosen)

#undef CARD_TERMINAL_SCREEN_TIME
#undef CARD_TERMINAL_MAX_AMOUNT
