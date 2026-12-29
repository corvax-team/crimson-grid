/// Time to load or unload one crate.
#define CRATE_MOVE_TIME (4 SECONDS)

/datum/storage/car
	/// How many crates fit in the car next to the items in the trunk.
	var/crate_capacity = 0

/datum/storage/car/truck
	crate_capacity = 4

/datum/storage/car/van
	crate_capacity = 2

/**
 * List the crates loaded in this car. They lie in the car itself, not in the trunk with the items.
 */
/obj/darkpack_car/proc/get_loaded_crates()
	RETURN_TYPE(/list)
	. = list()
	for(var/obj/structure/closet/crate/crate in src)
		. += crate

/obj/darkpack_car/mouse_drop_receive(atom/dropped, mob/user, params)
	. = ..()
	if(istype(dropped, /obj/structure/closet/crate) && isliving(user))
		load_crate(user, dropped)

/**
 * Check that someone can still carry a crate to this car.
 *
 * Arguments:
 * * user - Mob carrying the crate.
 * * crate - Crate they are loading.
 */
/obj/darkpack_car/proc/can_reach_crate(mob/living/user, obj/structure/closet/crate/crate)
	return can_be_worked_on(user) && isturf(crate.loc) && user.Adjacent(crate) && user.Adjacent(src)

/**
 * Find out why a crate cannot be loaded. Returns the message for the player, or null if it can.
 *
 * Arguments:
 * * crate - Crate to load.
 */
/obj/darkpack_car/proc/get_crate_load_failure(obj/structure/closet/crate/crate)
	var/datum/storage/car/trunk_storage = atom_storage
	if(!trunk_storage.crate_capacity)
		return "Сюда это не влезет."
	if(trunk_storage.locked)
		return "Багажник заперт."
	if(length(get_loaded_crates()) >= trunk_storage.crate_capacity)
		return "Места больше нет."
	if(crate.anchored)
		return "Не сдвинуть с места."
	if(crate.opened)
		return "Сначала нужно закрыть крышку."
	// The message must not reveal that someone hides inside.
	if(locate(/mob/living) in crate.get_all_contents())
		return "Слишком тяжело, не поднять."

/**
 * Load a crate into the car.
 *
 * Arguments:
 * * user - Mob loading the crate.
 * * crate - Crate next to them.
 */
/obj/darkpack_car/proc/load_crate(mob/living/user, obj/structure/closet/crate/crate)
	if(!can_reach_crate(user, crate) || !user.can_perform_action(src, NEED_DEXTERITY | NEED_HANDS))
		return
	var/failure = get_crate_load_failure(crate)
	if(failure)
		to_chat(user, span_warning(failure))
		return
	user.visible_message(span_notice("[capitalize(user.declent_ru(NOMINATIVE))] грузит [crate.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."), \
		span_notice("Вы грузите [crate.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]..."))
	// Keyed by the car, so one person moves one crate at a time.
	if(!do_after(user, CRATE_MOVE_TIME, crate, extra_checks = CALLBACK(src, PROC_REF(can_reach_crate), user, crate), interaction_key = src))
		return
	// The trunk may have been locked or filled, and the crate opened, during the loading.
	failure = get_crate_load_failure(crate)
	if(failure)
		to_chat(user, span_warning(failure))
		return
	crate.pulledby?.stop_pulling()
	crate.forceMove(src)
	playsound(src, 'modular_darkpack/master_files/sounds/effects/door/door.ogg', 50, TRUE)
	user.log_message("loaded [crate] into [src]", LOG_GAME)

/**
 * Let someone pick a loaded crate and put it on the ground where they stand.
 *
 * Arguments:
 * * user - Mob unloading the crate.
 */
/obj/darkpack_car/proc/unload_crate(mob/living/user)
	if(!can_unload_crate(user) || !user.can_perform_action(src, NEED_DEXTERITY | NEED_HANDS))
		return
	var/list/choices = list()
	var/list/crates_by_name = list()
	var/list/used_names = list()
	for(var/obj/structure/closet/crate/loaded as anything in get_loaded_crates())
		var/crate_name = avoid_assoc_duplicate_keys(capitalize(loaded.declent_ru(NOMINATIVE)), used_names)
		choices[crate_name] = image(icon = loaded.icon, icon_state = loaded.icon_state)
		crates_by_name[crate_name] = loaded
	var/pick = show_radial_menu(user, src, choices, custom_check = CALLBACK(src, PROC_REF(can_unload_crate), user), require_near = TRUE)
	if(!pick)
		return
	var/obj/structure/closet/crate/crate = crates_by_name[pick]
	if(!can_unload_crate(user, crate))
		return
	var/turf/ground = get_turf(user)
	if(ground.is_blocked_turf(exclude_mobs = TRUE))
		to_chat(user, span_warning("Здесь некуда поставить груз."))
		return
	user.visible_message(span_notice("[capitalize(user.declent_ru(NOMINATIVE))] выгружает [crate.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."), \
		span_notice("Вы выгружаете [crate.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]..."))
	if(!do_after(user, CRATE_MOVE_TIME, src, extra_checks = CALLBACK(src, PROC_REF(can_unload_crate), user, crate), interaction_key = src))
		return
	if(ground.is_blocked_turf(exclude_mobs = TRUE))
		to_chat(user, span_warning("Здесь некуда поставить груз."))
		return
	crate.forceMove(ground)
	playsound(src, 'modular_darkpack/master_files/sounds/effects/door/door.ogg', 50, TRUE)
	user.log_message("unloaded [crate] from [src]", LOG_GAME)

/**
 * Check that someone outside can take crates out of the unlocked trunk.
 *
 * Arguments:
 * * user - Mob unloading the car.
 * * crate - Crate that must still be loaded. Null skips this check.
 */
/obj/darkpack_car/proc/can_unload_crate(mob/living/user, obj/structure/closet/crate/crate)
	if(crate && (QDELETED(crate) || crate.loc != src))
		return FALSE
	if(atom_storage.locked)
		to_chat(user, span_warning("Багажник заперт."))
		return FALSE
	return can_be_worked_on(user) && user.Adjacent(src)

/**
 * Leave all loaded crates where the car stands.
 */
/obj/darkpack_car/proc/drop_crates()
	var/turf/ground = drop_location()
	if(!ground)
		return
	for(var/obj/structure/closet/crate/crate as anything in get_loaded_crates())
		crate.forceMove(ground)

#undef CRATE_MOVE_TIME
