/// Time needed to sanctify a threshold
#define SANCTIFY_TIME (10 SECONDS)

/// Mind of the resident who claimed the key to this door. Null when nobody did.
/obj/structure/vampdoor/var/datum/weakref/resident

/// Private floor tiles and threshold, or null to check the entire area.
/obj/structure/vampdoor/var/list/sanctuary_tiles

/// Split private rooms from shared corridors only in areas used by several tenants.
/area/var/sanctuary_shared_area = FALSE

/area/vtm/interior/apartment
	sanctuary_shared_area = TRUE

/area/vtm/interior/hotel
	sanctuary_shared_area = TRUE

/area/vtm/interior/sewer
	sanctuary_shared_area = TRUE

/// Churches allow wards without a claimable key.
/area/var/sanctuary_church = FALSE
/// Group street entrances into one ward when this church has several public doors.
/area/var/sanctuary_group_entrances = FALSE

/area/vtm/interior/oldchurch
	sanctuary_church = TRUE
	sanctuary_group_entrances = TRUE

/area/vtm/interior/house/sanfran/ut_3
	sanctuary_church = TRUE

/**
 * A merit that lets the character turn one place into a sanctuary.
 */
/datum/quirk/darkpack/inquisition/sanctuary
	name = "Sanctuary"
	ru_name = "Святилище (Общество)"
	desc = "Вы можете освятить старую церковь, свободный дом или жильё Общества Леопольда. Сверхъестественным существам будет трудно переступить освящённый порог. Доступно только Обществу Леопольда."
	icon = FA_ICON_PLACE_OF_WORSHIP
	value = 5
	ttrpg_sources = list(/datum/source_book/vtm20/hunterhunted2)
	/// TRUE once the threshold is sanctified, so a new body does not get the action again
	var/spent = FALSE
	/// Action given to the current holder
	var/datum/action/cooldown/sanctify/sanctify_action

/datum/quirk/darkpack/inquisition/sanctuary/add(client/client_source)
	if(spent)
		return
	sanctify_action = new(src)
	sanctify_action.Grant(quirk_holder)

/datum/quirk/darkpack/inquisition/sanctuary/remove()
	QDEL_NULL(sanctify_action)

/**
 * Take the action away for the rest of the round.
 */
/datum/quirk/darkpack/inquisition/sanctuary/proc/spend()
	spent = TRUE
	QDEL_NULL(sanctify_action)

/**
 * Single-use action that turns a doorway, or the whole old church, into a sanctuary.
 *
 * It is aimed like a Discipline: press the button, then click a door. Right click cancels.
 */
/datum/action/cooldown/sanctify
	name = "Святилище"
	desc = "Освятите дверь старой церкви, свободного дома или жилья Общества Леопольда, создав преграду для сверхъестественных существ."
	button_icon = 'modular_corvax/modules/inquisition_quirks/icons/sanctuary.dmi'
	button_icon_state = "sanctify"
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED
	click_to_activate = TRUE
	active_background_icon_state = "bg_default_on"
	ranged_mousepointer = 'modular_darkpack/modules/deprecated/icons/effects/mouse_pointers/discipline.dmi'

/datum/action/cooldown/sanctify/set_click_ability(mob/on_who)
	SEND_SOUND(on_who, sound('modular_darkpack/modules/deprecated/sounds/highlight.ogg', volume = 50))
	return ..()

/datum/action/cooldown/sanctify/InterceptClickOn(mob/living/clicker, params, atom/target)
	if(LAZYACCESS(params2list(params), RIGHT_CLICK))
		SEND_SOUND(clicker, sound('modular_darkpack/modules/deprecated/sounds/highlight.ogg', volume = 50))
		unset_click_ability(clicker)
		return TRUE
	..()
	// A wrong target keeps the aim, and the click must not open the door instead.
	return TRUE

/datum/action/cooldown/sanctify/Activate(atom/target)
	if(!can_sanctify(target))
		return FALSE
	// The prayer waits, and the click must end first to release the cursor.
	INVOKE_ASYNC(src, PROC_REF(sanctify), target)
	return TRUE

/**
 * Check the door and the distance to it. Tell the owner what is wrong.
 *
 * Arguments:
 * * door - Clicked atom, any type.
 */
/datum/action/cooldown/sanctify/proc/can_sanctify(atom/door)
	if(!istype(door, /obj/structure/vampdoor))
		owner.balloon_alert(owner, "нужна дверь!")
		return FALSE
	var/mob/living/caster = owner
	// The action stays with the body, so check who controls it during a Dominate possession.
	if(caster.get_full_splat() || !is_society_of_leopold_job(caster.mind?.assigned_role))
		owner.balloon_alert(owner, "молитва не помогает!")
		return FALSE
	if(!(door in view(1, owner)))
		owner.balloon_alert(owner, "слишком далеко!")
		return FALSE
	if(!can_use_place(door))
		return FALSE
	if(locate(/obj/effect/sanctuary_ward) in door.loc)
		owner.balloon_alert(owner, "порог уже освящён!")
		return FALSE
	return TRUE

/**
 * Check that the place belongs to the Inquisition or to nobody. Tell the owner if it does not.
 *
 * Arguments:
 * * door - Door of the place.
 */
/datum/action/cooldown/sanctify/proc/can_use_place(obj/structure/vampdoor/door)
	var/area/place = get_area(door)
	if(place.sanctuary_church)
		return TRUE
	// The component is there only until someone takes the key.
	if(door.GetComponent(/datum/component/door_ownership))
		return TRUE
	if(!door.resident)
		owner.balloon_alert(owner, "это место не подходит!")
		return FALSE
	var/datum/mind/resident = door.resident.resolve()
	if(is_society_of_leopold_job(resident?.assigned_role))
		return TRUE
	owner.balloon_alert(owner, "здесь живут чужие!")
	return FALSE

/**
 * Return the warded turfs and their icon directions. Every ward blocks both ways.
 *
 * Arguments:
 * * door - Target door.
 */
/datum/action/cooldown/sanctify/proc/get_thresholds(obj/structure/vampdoor/door)
	var/area/place = get_area(door)
	var/door_street_side = get_street_side(door.loc)
	if(place.sanctuary_group_entrances && door_street_side)
		. = list()
		for(var/turf/doorway as anything in place.get_turfs_by_zlevel(door.z))
			var/street_side = (locate(/obj/structure/vampdoor) in doorway) && get_street_side(doorway)
			if(street_side)
				.[doorway] = street_side
		return
	return list((door.loc) = door_street_side || door.dir)

/**
 * Get the direction from a doorway to the street. Return null for an inner doorway.
 *
 * Arguments:
 * * doorway - Turf with a door.
 */
/datum/action/cooldown/sanctify/proc/get_street_side(turf/doorway)
	for(var/side in GLOB.cardinals)
		var/turf/open/neighbour = get_step(doorway, side)
		if(!istype(neighbour))
			continue
		var/area/neighbour_area = neighbour.loc
		if(neighbour_area.outdoors)
			return side

/// Maximum floor tiles visited on either side, excluding the entrance.
#define SANCTUARY_ROOM_LIMIT 100

/**
 * Cache the footprint only at map load. Taking the key removes the ownership
 * component, so the door itself keeps the result for the rest of the round.
 *
 * Arguments:
 * * payload - Claimable door on the helper's tile.
 */
/obj/effect/mapping_helpers/door/access/claimable/late_payload(obj/structure/vampdoor/payload)
	var/area/place = get_area(payload)
	if(place.sanctuary_shared_area)
		payload.sanctuary_tiles = payload.sanctuary_room()

/**
 * Return the smaller connected side and the threshold. Null means check the whole area.
 * Both searches expand one tile per step, so the first to finish is the smaller room.
 * Do not guess if the sides join, tie, exceed the limit or lack a clear doorway.
 */
/obj/structure/vampdoor/proc/sanctuary_room()
	var/turf/entrance = get_turf(src)
	var/turf/first
	var/turf/second
	for(var/side in GLOB.cardinals)
		var/turf/next = get_step(entrance, side)
		if(!isopenturf(next) || next.loc != entrance.loc)
			continue
		if(!first)
			first = next
		else if(!second && get_step(entrance, REVERSE_DIR(side)) == first)
			second = next
		else
			return null
	if(!second)
		return null

	var/list/left = list((first) = TRUE)
	var/list/right = list((second) = TRUE)
	for(var/index in 1 to SANCTUARY_ROOM_LIMIT)
		if(left && !expand_sanctuary_side(left, entrance, index))
			left = null
		if(right && !expand_sanctuary_side(right, entrance, index))
			right = null
		if(!left && !right)
			return null
		var/left_done = length(left) == index
		var/right_done = length(right) == index
		if(left_done && right_done)
			return null
		if(left_done || right_done)
			var/list/room = left_done ? left : right
			room[entrance] = TRUE
			return room

/**
 * Expand one cardinal step without crossing the entrance. The ordered set doubles
 * as a queue. Return FALSE as soon as the side is known to exceed the limit.
 *
 * Arguments:
 * * tiles - Discovered turfs on this side.
 * * entrance - Doorway shared by both searches.
 * * index - One-based index of the next turf to expand.
 */
/obj/structure/vampdoor/proc/expand_sanctuary_side(list/tiles, turf/entrance, index)
	var/turf/current = tiles[index]
	for(var/side in GLOB.cardinals)
		var/turf/neighbour = get_step(current, side)
		if(!isopenturf(neighbour) || neighbour == entrance || neighbour.loc != entrance.loc || tiles[neighbour])
			continue
		if(length(tiles) == SANCTUARY_ROOM_LIMIT)
			return FALSE
		tiles[neighbour] = TRUE
	return TRUE

#undef SANCTUARY_ROOM_LIMIT

/**
 * Check the final positions of living players, including disconnected bodies.
 * Use the turf even for someone concealed inside a container or in another form.
 *
 * Arguments:
 * * door - Entrance whose area or private room is being sanctified.
 */
/datum/action/cooldown/sanctify/proc/has_outsiders(obj/structure/vampdoor/door)
	var/area/place = get_area(door)
	var/list/room = door.sanctuary_tiles
	// Minds follow transformations and keep disconnected players without scanning city NPCs.
	for(var/datum/mind/player as anything in SSticker.minds)
		var/mob/living/person = player.current
		if(!player.key || !person || person.stat == DEAD)
			continue
		var/turf/position = get_turf(person)
		if(position?.loc != place || (room && !room[position]))
			continue
		// An Embraced member keeps the job, but the ward would lock them in.
		if(person.get_full_splat() || !is_society_of_leopold_job(player.assigned_role))
			return TRUE
	return FALSE

/**
 * Pray over the threshold, then place the wards and spend the merit.
 *
 * Arguments:
 * * door - Door that passed can_sanctify().
 */
/datum/action/cooldown/sanctify/proc/sanctify(obj/structure/vampdoor/door)
	// One key for all doors, or two prayers could run at once and leave two wards.
	if(LAZYACCESS(owner.do_afters, type))
		return
	owner.visible_message(
		span_notice("[capitalize(owner.declent_ru(NOMINATIVE))] начинает читать молитву над порогом."),
		span_notice("Вы начинаете читать молитву над порогом."),
	)
	playsound(owner, 'modular_corvax/modules/inquisition_quirks/sounds/sanctuary_bell.ogg', 40, FALSE)
	// The first target anchors the bar. Keep the door as a target so losing it cancels prayer.
	if(!do_after(owner, SANCTIFY_TIME, list(owner, door), interaction_key = type))
		return
	if(QDELETED(src) || QDELETED(owner) || !can_sanctify(door))
		return
	// Checking sooner would let the caster probe for hidden occupants without praying.
	if(has_outsiders(door))
		to_chat(owner, span_warning("Не удаётся освятить это место. Внутри есть посторонние!"))
		return
	var/datum/sanctuary/sanctuary = new(owner)
	var/list/thresholds = get_thresholds(door)
	for(var/turf/doorway as anything in thresholds)
		// Another inquisitor may already guard one of the doorways.
		if(!(locate(/obj/effect/sanctuary_ward) in doorway))
			new /obj/effect/sanctuary_ward(doorway, thresholds[doorway], sanctuary)
	to_chat(owner, span_notice("Молитва услышана. Теперь это место под защитой."))
	sanctuary.log_placement(owner)
	var/datum/quirk/darkpack/inquisition/sanctuary/merit = target
	merit.spend()

#undef SANCTIFY_TIME
