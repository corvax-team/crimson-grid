/obj/darkpack_car
	/// Lazy list of /datum/car_fault on this car.
	var/list/datum/car_fault/faults
	/// Fuel used per second while the engine runs.
	var/idle_fuel_use = 0.05
	/// Fuel used per pixel driven with the engine on.
	var/driving_fuel_use = 0.002

/obj/darkpack_car/Destroy()
	QDEL_LAZYLIST(faults)
	drop_crates()
	return ..()

/obj/darkpack_car/examine(mob/user)
	. = ..()
	if(user.loc != src && !user.Adjacent(src))
		return
	for(var/datum/car_fault/fault as anything in faults)
		. += span_warning(fault.examine_message)
	if(atom_storage.locked)
		return
	var/list/crate_names = list()
	for(var/obj/structure/closet/crate/crate as anything in get_loaded_crates())
		crate_names += crate.declent_ru(NOMINATIVE)
	if(length(crate_names))
		. += span_notice("Внутри стоит груз: [jointext(crate_names, ", ")].")

/obj/darkpack_car/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	add_fault(severity == EMP_HEAVY ? /datum/car_fault/control_unit : /datum/car_fault/ignition)

// Water washes off everything at WASHABLE_COLOUR_PRIORITY, and rain does it every few seconds.
// Car paint is kept at FIXED_COLOUR_PRIORITY instead.
/obj/darkpack_car/add_atom_colour(coloration, colour_priority)
	return ..(coloration, colour_priority == WASHABLE_COLOUR_PRIORITY ? FIXED_COLOUR_PRIORITY : colour_priority)

/obj/darkpack_car/wash(clean_types)
	. = ..()
	// Only scrubbing takes the paint off, for example with soap or a mop.
	if((clean_types & CLEAN_TYPE_HARD_DECAL) && length(atom_colours) && atom_colours[FIXED_COLOUR_PRIORITY])
		remove_atom_colour(FIXED_COLOUR_PRIORITY)
		. |= COMPONENT_CLEANED|COMPONENT_CLEANED_GAIN_XP

/obj/darkpack_car/atom_fix()
	. = ..()
	if(!broken)
		return
	broken = FALSE
	exploded = FALSE
	color = initial(color)

/**
 * Break a part of the car. Repeating a fault the car already has does not add a second one.
 *
 * Arguments:
 * * fault_type - Type path of the /datum/car_fault to add.
 */
/obj/darkpack_car/proc/add_fault(fault_type)
	var/datum/car_fault/fault = get_fault(fault_type)
	if(fault)
		fault.on_repeated()
		return
	fault = new fault_type(src)
	LAZYADD(faults, fault)
	fault.on_added()

/**
 * Find a fault on this car. Returns null if that part works.
 *
 * Arguments:
 * * fault_type - Type path of the /datum/car_fault to look for.
 */
/obj/darkpack_car/proc/get_fault(fault_type)
	RETURN_TYPE(/datum/car_fault)
	return locate(fault_type) in faults

/**
 * Check why the engine cannot run. Returns the message for the driver, or null if it can.
 */
/obj/darkpack_car/proc/get_start_failure()
	for(var/datum/car_fault/fault as anything in faults)
		if(fault.blocks_engine)
			return fault.start_failure_message
	if(gas <= 0)
		return "Вы поворачиваете ключ, но двигатель не заводится. Похоже, бак пуст."

/**
 * Check whether a fault keeps the headlights off.
 */
/obj/darkpack_car/proc/are_headlights_dead()
	for(var/datum/car_fault/fault as anything in faults)
		if(fault.blocks_headlights)
			return TRUE
	return FALSE

/**
 * Burn fuel for one movement tick.
 *
 * Arguments:
 * * seconds - Length of the tick in seconds.
 */
/obj/darkpack_car/proc/use_fuel(seconds)
	gas = max(0, gas - (idle_fuel_use + abs(speed) * driving_fuel_use) * seconds)
