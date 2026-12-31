/// Time to cut the fuel line under a car.
#define FUEL_LINE_CUT_TIME (8 SECONDS)
/// Time to tape the fuel line with no Drive dots.
#define FUEL_LINE_REPAIR_TIME (10 SECONDS)
/// Time each dot of Drive takes off taping. Five dots leave 2.5 seconds.
#define FUEL_LINE_REPAIR_TIME_PER_DOT (1.5 SECONDS)
/// Time for one attempt to repair the control unit.
#define CONTROL_UNIT_REPAIR_TIME (15 SECONDS)

/datum/storyteller_roll/car_electronics
	bumper_text = "ремонт электроники"
	applicable_stats = list(STAT_INTELLIGENCE, STAT_TECHNOLOGY)
	difficulty = 6

/**
 * Check that someone outside can work on the car. Also stops the work if the car starts rolling.
 *
 * Arguments:
 * * user - Mob working on the car.
 */
/obj/darkpack_car/proc/can_be_worked_on(mob/living/user)
	return !speed && isturf(user.loc)

/obj/darkpack_car/wirecutter_act(mob/living/user, obj/item/tool)
	if(!can_be_worked_on(user))
		return ITEM_INTERACT_BLOCKING
	if(get_fault(/datum/car_fault/fuel_line))
		to_chat(user, span_warning("Топливный шланг уже перерезан."))
		return ITEM_INTERACT_BLOCKING
	user.visible_message(span_warning("[capitalize(user.declent_ru(NOMINATIVE))] лезет с инструментом под днище [declent_ru(GENITIVE)]!"), \
		span_notice("Вы лезете под днище [declent_ru(GENITIVE)] к топливному шлангу..."))
	if(!do_after(user, FUEL_LINE_CUT_TIME * tool.toolspeed, src, extra_checks = CALLBACK(src, PROC_REF(can_be_worked_on), user)))
		return ITEM_INTERACT_BLOCKING
	if(get_fault(/datum/car_fault/fuel_line))
		return ITEM_INTERACT_BLOCKING
	tool.play_tool_sound(src)
	add_fault(/datum/car_fault/fuel_line)
	to_chat(user, span_notice("Вы перерезаете топливный шланг."))
	log_combat(user, src, "cut the fuel line of", tool, "driver: [driver ? key_name(driver) : "nobody"]")
	return ITEM_INTERACT_SUCCESS

/obj/darkpack_car/screwdriver_act(mob/living/user, obj/item/tool)
	if(!can_be_worked_on(user))
		return ITEM_INTERACT_BLOCKING
	if(!get_fault(/datum/car_fault/control_unit))
		to_chat(user, span_notice("Электроника цела, чинить нечего."))
		return ITEM_INTERACT_BLOCKING
	user.visible_message(span_notice("[capitalize(user.declent_ru(NOMINATIVE))] копается в проводке [declent_ru(GENITIVE)]."), \
		span_notice("Вы разбираете сгоревший блок управления..."))
	tool.play_tool_sound(src)
	if(!do_after(user, CONTROL_UNIT_REPAIR_TIME * tool.toolspeed, src, extra_checks = CALLBACK(src, PROC_REF(can_be_worked_on), user)))
		return ITEM_INTERACT_BLOCKING
	if(!get_fault(/datum/car_fault/control_unit))
		return ITEM_INTERACT_BLOCKING
	var/datum/storyteller_roll/car_electronics/repair_roll = new()
	if(repair_roll.st_roll(user, src, using_item = tool) != ROLL_SUCCESS)
		to_chat(user, span_warning("Блок управления так и не ожил."))
		return ITEM_INTERACT_BLOCKING
	// Someone else may have finished the repair during the roll.
	var/datum/car_fault/fault = get_fault(/datum/car_fault/control_unit)
	if(!fault)
		return ITEM_INTERACT_BLOCKING
	qdel(fault)
	tool.play_tool_sound(src)
	to_chat(user, span_notice("Блок управления снова работает."))
	user.log_message("repaired the control unit of [src]", LOG_GAME)
	return ITEM_INTERACT_SUCCESS

/**
 * Tape a cut fuel line. Each dot of Drive makes it faster.
 *
 * Arguments:
 * * user - Mob doing the repair.
 * * tape - Duct tape in their hand. One piece is used on success.
 */
/obj/darkpack_car/proc/try_tape_fuel_line(mob/living/user, obj/item/stack/tape)
	if(!can_be_worked_on(user))
		return FALSE
	if(!get_fault(/datum/car_fault/fuel_line))
		to_chat(user, span_notice("Топливный шланг цел."))
		return FALSE
	user.visible_message(span_notice("[capitalize(user.declent_ru(NOMINATIVE))] лезет со скотчем под днище [declent_ru(GENITIVE)]."), \
		span_notice("Вы заматываете топливный шланг скотчем..."))
	playsound(src, 'sound/items/duct_tape/duct_tape_rip.ogg', 50, TRUE)
	var/repair_time = FUEL_LINE_REPAIR_TIME - clamp(user.st_get_stat(STAT_DRIVE), 0, 5) * FUEL_LINE_REPAIR_TIME_PER_DOT
	if(!do_after(user, repair_time, src, extra_checks = CALLBACK(src, PROC_REF(can_be_worked_on), user)))
		return FALSE
	var/datum/car_fault/fault = get_fault(/datum/car_fault/fuel_line)
	if(!fault || !tape.use(1))
		return FALSE
	qdel(fault)
	playsound(src, 'sound/items/duct_tape/duct_tape_snap.ogg', 50, TRUE)
	to_chat(user, span_notice("Шланг больше не течёт."))
	user.log_message("taped the fuel line of [src]", LOG_GAME)
	return TRUE

#undef FUEL_LINE_CUT_TIME
#undef FUEL_LINE_REPAIR_TIME
#undef FUEL_LINE_REPAIR_TIME_PER_DOT
#undef CONTROL_UNIT_REPAIR_TIME
