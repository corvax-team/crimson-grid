/obj/item/organ/wings/functional/gargoyle
	/// Recoil added to every gun the owner fires in flight, in tiles of camera kick
	var/flight_recoil = 2
	/// Smallest spread added to guns the owner fires in flight. Shells with pellets ignore it
	var/flight_spread_min = 10
	/// Largest spread added to guns the owner fires in flight. Same values as the poor aim quirk
	var/flight_spread_max = 35

/obj/item/organ/wings/functional/gargoyle/on_mob_insert(mob/living/carbon/organ_owner, special, movement_flags)
	. = ..()
	RegisterSignal(organ_owner, COMSIG_MOB_FIRED_GUN, PROC_REF(on_owner_fired_gun))

/obj/item/organ/wings/functional/gargoyle/on_mob_remove(mob/living/carbon/organ_owner, special, movement_flags)
	. = ..()
	UnregisterSignal(organ_owner, COMSIG_MOB_FIRED_GUN)

/**
 * Checks if the owner flies on these wings.
 *
 * wings_open does not tell this, since the wing and flap emotes change it too.
 */
/obj/item/organ/wings/functional/gargoyle/proc/is_flying()
	return owner && HAS_TRAIT_FROM(owner, TRAIT_MOVE_FLOATING, SPECIES_FLIGHT_TRAIT)

/**
 * Makes guns less accurate while the owner is in flight.
 *
 * Arguments:
 * * bonus_spread_values - List with the smallest and the largest spread added to this shot.
 */
/obj/item/organ/wings/functional/gargoyle/proc/on_owner_fired_gun(mob/user, obj/item/gun/gun_fired, target, params, zone_override, list/bonus_spread_values)
	SIGNAL_HANDLER
	if(!is_flying())
		return
	bonus_spread_values[MIN_BONUS_SPREAD_INDEX] += flight_spread_min
	bonus_spread_values[MAX_BONUS_SPREAD_INDEX] += flight_spread_max

/**
 * Returns the recoil added to guns because this mob is in flight.
 *
 * Firearms skill does not reduce it, since there is nothing to brace against in the air.
 */
/mob/living/proc/get_flight_recoil()
	return 0

/mob/living/carbon/human/get_flight_recoil()
	var/obj/item/organ/wings/functional/gargoyle/wings = get_organ_slot(ORGAN_SLOT_EXTERNAL_WINGS)
	return istype(wings) && wings.is_flying() ? wings.flight_recoil : 0
