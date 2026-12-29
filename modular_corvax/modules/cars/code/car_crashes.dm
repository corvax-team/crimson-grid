/// Crash damage of a full speed hit in first gear.
#define CRASH_DAMAGE_FIRST_GEAR 16
/// Crash damage of a full speed hit in second gear.
#define CRASH_DAMAGE_SECOND_GEAR 32
/// Share of crash damage each dot of Drive takes off the people inside.
#define CRASH_PROTECTION_PER_DOT 0.08

/**
 * Find how fast this car and another one approach each other.
 *
 * Call it before either car is stopped by the crash.
 *
 * Arguments:
 * * other - Car that was hit.
 * * bump_dir - Direction from this car to the other one.
 */
/obj/darkpack_car/proc/get_closing_speed(obj/darkpack_car/other, bump_dir)
	. = 0
	for(var/axis in GLOB.cardinals)
		if(bump_dir & axis)
			. = max(., get_speed_towards(axis) - other.get_speed_towards(axis))

/**
 * Get the part of the car's speed that goes in one direction. Negative if it moves the other way.
 *
 * Arguments:
 * * axis - Cardinal direction.
 */
/obj/darkpack_car/proc/get_speed_towards(axis)
	return speed * cos(movement_vector - dir2angle(axis))

/**
 * Damage the car this one ran into and the people in it. Returns the damage left for this car.
 *
 * Each car takes half of the impact, so one head-on crash must be handled only once.
 *
 * Arguments:
 * * other - Car that was hit.
 * * closing_speed - Result of get_closing_speed().
 * * bump_dir - Direction from this car to the other one.
 * * impact_damage - Damage by this car's own speed. Open vehicles take it in full.
 */
/obj/darkpack_car/proc/crash_into_car(obj/darkpack_car/other, closing_speed, bump_dir, impact_damage)
	var/shared_damage = round(closing_speed / 16)
	// The other car was coming at us. Stop it, or it would hit us again on its own move.
	if(other.get_speed_towards(bump_dir) < 0)
		other.speed = 0
		COOLDOWN_START(other, impact_delay, 2 SECONDS)
	// A scooter is too light to hurt people inside a car.
	if(!eject_speed_threshold)
		if(driver)
			for(var/mob/living/victim in other)
				log_combat(driver, victim, "crashed into the car of", src)
		other.hurt_occupants(other.get_occupant_damage(shared_damage))
	other.take_damage(other.get_body_damage(shared_damage))
	return eject_speed_threshold ? impact_damage : shared_damage

/**
 * Get the crash damage for each person inside, before the driver's skill.
 *
 * Arguments:
 * * crash_damage - Strength of the crash.
 * * hit_mob - Mob the car ran over. Null for walls, cars and other solid things.
 */
/obj/darkpack_car/proc/get_occupant_damage(crash_damage, mob/living/hit_mob)
	if(eject_speed_threshold)
		return crash_damage
	if(!hit_mob || hit_mob.mob_size >= MOB_SIZE_HUGE)
		// Grows past second gear, up to one and a half at full speed in third.
		return crash_damage * (1 + clamp((crash_damage - CRASH_DAMAGE_SECOND_GEAR) / 32, 0, 0.5))
	if(hit_mob.mob_size >= MOB_SIZE_LARGE)
		return crash_damage / 2
	if(hit_mob.mob_size <= MOB_SIZE_SMALL)
		return 0
	// A person hardly slows the car. Nothing in first gear, 10 in second and 24 in third.
	var/excess = max(0, crash_damage - CRASH_DAMAGE_FIRST_GEAR)
	return excess * (0.5 + excess / 128)

/**
 * Get the crash damage for the car itself. Drive makes it lower.
 *
 * Arguments:
 * * crash_damage - Strength of the crash.
 * * hit_mob - Mob the car ran over, or null.
 */
/obj/darkpack_car/proc/get_body_damage(crash_damage, mob/living/hit_mob)
	if(hit_mob && hit_mob.mob_size <= MOB_SIZE_SMALL && !eject_speed_threshold)
		crash_damage /= 4
	return round(crash_damage / (1 + get_driver_skill() / 2))

/**
 * Hurt everyone inside. A skilled driver softens the blow, except on open vehicles.
 *
 * Arguments:
 * * damage - Result of get_occupant_damage().
 */
/obj/darkpack_car/proc/hurt_occupants(damage)
	if(!eject_speed_threshold)
		damage *= 1 - get_driver_skill() * CRASH_PROTECTION_PER_DOT
	damage = round(damage)
	if(damage <= 0)
		return
	for(var/mob/living/occupant in src)
		occupant.apply_damage(damage, BRUTE, BODY_ZONE_CHEST)

#undef CRASH_DAMAGE_FIRST_GEAR
#undef CRASH_DAMAGE_SECOND_GEAR
#undef CRASH_PROTECTION_PER_DOT
