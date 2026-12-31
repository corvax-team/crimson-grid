/**
 * One broken part of a car. A car holds at most one fault of each type.
 *
 * Add and find faults through the car: add_fault(), get_fault(). Delete the fault to repair it.
 */
/datum/car_fault
	/// Car that has this fault.
	var/obj/darkpack_car/car
	/// If TRUE, the engine stops and cannot start.
	var/blocks_engine = FALSE
	/// If TRUE, the headlights go out and cannot be turned on.
	var/blocks_headlights = FALSE
	/// Shown to everyone inside when the fault appears.
	var/occupant_message
	/// Shown to the driver who tries to start the engine.
	var/start_failure_message
	/// Shown when examining the car up close.
	var/examine_message

/datum/car_fault/New(obj/darkpack_car/car)
	. = ..()
	src.car = car

/datum/car_fault/Destroy()
	if(car)
		LAZYREMOVE(car.faults, src)
		car = null
	return ..()

/**
 * Apply the immediate effects. Runs once, after the car has stored the fault.
 */
/datum/car_fault/proc/on_added()
	if(blocks_engine)
		car.stop_engine()
	if(blocks_headlights)
		car.set_headlight_on(FALSE)
	for(var/mob/living/occupant in car)
		to_chat(occupant, span_warning(occupant_message))

/**
 * Runs instead of on_added() when the car already has this fault.
 */
/datum/car_fault/proc/on_repeated()
	return

/**
 * The engine loses its spark for a while. Goes away without repair.
 */
/datum/car_fault/ignition
	blocks_engine = TRUE
	occupant_message = "Приборная панель гаснет."
	start_failure_message = "Вы поворачиваете ключ, но двигатель не заводится. Приборная панель мигает."
	examine_message = "Лампочки на приборной панели беспорядочно мигают."
	/// Time until the ignition works again.
	var/duration = 1 MINUTES

/datum/car_fault/ignition/on_added()
	. = ..()
	start_recovery()

/datum/car_fault/ignition/on_repeated()
	start_recovery()

/**
 * Start the recovery timer, or restart it if it is already running.
 */
/datum/car_fault/ignition/proc/start_recovery()
	addtimer(CALLBACK(src, PROC_REF(recover)), duration, TIMER_UNIQUE | TIMER_OVERRIDE)

/**
 * Remove the fault once the timer ends.
 */
/datum/car_fault/ignition/proc/recover()
	for(var/mob/living/occupant in car)
		to_chat(occupant, span_notice("Приборная панель загорается."))
	qdel(src)

/**
 * The engine control unit is burnt. Lasts until someone repairs it with a screwdriver.
 */
/datum/car_fault/control_unit
	blocks_engine = TRUE
	blocks_headlights = TRUE
	occupant_message = "Приборная панель гаснет. Вы чувствуете запах горелой проводки."
	start_failure_message = "Вы поворачиваете ключ, но машина не отзывается."
	examine_message = "Вы чувствуете запах горелой проводки из-под капота. Для починки потребуется отвёртка."

/**
 * The fuel line is cut. The tank drains onto the ground until the line is taped.
 */
/datum/car_fault/fuel_line
	occupant_message = "Вы чувствуете запах бензина."
	examine_message = "Вы видите под днищем перерезанный шланг. Для починки потребуется скотч."
	/// Fuel lost per second while the engine runs.
	var/leak_rate = 5
	/// Fuel lost per second while the engine is off and the fuel pump does not work.
	var/engine_off_leak_rate = 1
	/// Extra fuel lost for each new puddle. Limits how many puddles one tank can leave.
	var/puddle_cost = 20

/datum/car_fault/fuel_line/on_added()
	. = ..()
	RegisterSignal(car, COMSIG_MOVABLE_MOVED, PROC_REF(on_car_moved))
	START_PROCESSING(SSprocessing, src)

/datum/car_fault/fuel_line/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/datum/car_fault/fuel_line/process(seconds_per_tick)
	car.gas = max(0, car.gas - (car.on ? leak_rate : engine_off_leak_rate) * seconds_per_tick)
	leave_puddle()

/**
 * Leave a puddle on every tile the car drives over, so the trail can carry fire.
 */
/datum/car_fault/fuel_line/proc/on_car_moved()
	SIGNAL_HANDLER
	leave_puddle()

/**
 * Put a gasoline puddle under the car if there is fuel left and the ground is dry.
 */
/datum/car_fault/fuel_line/proc/leave_puddle()
	if(car.gas <= 0 || car.is_stuck_in_water())
		return
	var/turf/open/ground = car.loc
	if(!istype(ground) || isgroundlessturf(ground) || (locate(/obj/effect/decal/cleanable/gasoline) in ground))
		return
	car.gas = max(0, car.gas - puddle_cost)
	new /obj/effect/decal/cleanable/gasoline(ground)
