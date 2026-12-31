/obj/projectile
	/// Z level this projectile still has to reach. Null on ordinary shots and after arrival
	var/z_destination
	/// TRUE if the projectile was fired down from too deep on a roof and has to hit its edge
	var/hits_roof_edge = FALSE
	/// Last solid tile passed on the way to the edge. Tracked only while hits_roof_edge is TRUE
	var/turf/roof_edge
	/// If FALSE, the projectile stays on the shooter's level whatever it was aimed at
	var/crosses_z_levels = TRUE

// These drag a line back to the shooter, and a line can not connect two levels
/obj/projectile/hook
	crosses_z_levels = FALSE

/obj/projectile/tentacle
	crosses_z_levels = FALSE

/obj/projectile/tentacle_lash
	crosses_z_levels = FALSE

/obj/projectile/tether
	crosses_z_levels = FALSE

/obj/projectile/energy_net
	crosses_z_levels = FALSE

/obj/projectile/energy/electrode
	crosses_z_levels = FALSE

/obj/projectile/fishing_cast
	crosses_z_levels = FALSE

/obj/projectile/curse_hand
	crosses_z_levels = FALSE

/obj/projectile/magic/aoe/lightning
	crosses_z_levels = FALSE

/**
 * Checks if a shot at the target has to change z level.
 *
 * Returns FALSE on the same level and for levels that are not part of one building stack.
 *
 * Arguments:
 * * shooter - Atom the shot starts from.
 * * target - Atom the shot is aimed at.
 */
/proc/is_multiz_shot(atom/shooter, atom/target)
	var/turf/shooter_turf = get_turf(shooter)
	var/turf/target_turf = get_turf(target)
	if(!shooter_turf || !target_turf || shooter_turf.z == target_turf.z)
		return FALSE
	return (target_turf.z in SSmapping.get_connected_levels(shooter_turf))

/**
 * Checks if the edge of the upper floor covers a shot between two levels.
 *
 * The upper end of the shot may be no further from the edge than the lower end.
 * The rule is the same for shots up and down.
 *
 * Arguments:
 * * first - Turf at one end of the shot.
 * * second - Turf at the other end, on another z level.
 */
/proc/is_covered_by_roof_edge(turf/first, turf/second)
	var/turf/upper = first.z > second.z ? first : second
	var/turf/lower = upper == first ? second : first
	var/distance = get_dist(upper, lower) // Ignores z
	// Both ends count as tiles of the line, so at most half of its tiles may be solid floor
	var/solid_allowed = floor((distance + 1) / 2)
	for(var/i in 0 to solid_allowed)
		var/turf/checked = upper
		if(i)
			checked = locate(upper.x + round((lower.x - upper.x) * i / distance, 1), upper.y + round((lower.y - upper.y) * i / distance, 1), upper.z)
		if(checked.zPassOut(DOWN))
			return FALSE
	return TRUE

/**
 * Checks if the atom is within the area shown on the client's screen, ignoring z.
 *
 * Arguments:
 * * viewer - Client whose screen is checked.
 * * target - Atom to look for.
 */
/proc/is_on_screen_any_z(client/viewer, atom/target)
	var/turf/center = get_turf(viewer.eye)
	var/turf/target_turf = get_turf(target)
	if(!center || !target_turf)
		return FALSE
	var/list/view_size = getviewsize(viewer.view)
	return abs(center.x - target_turf.x) <= view_size[1] / 2 && abs(center.y - target_turf.y) <= view_size[2] / 2

/**
 * Decides if the projectile has to change z level on this shot.
 *
 * A covered shot up stays on the lower level and hits the building.
 * A covered shot down flies to the edge of the roof and hits it.
 *
 * Arguments:
 * * source_turf - Turf the projectile starts from.
 * * target_turf - Turf the projectile is aimed at. May be null.
 */
/obj/projectile/proc/set_z_destination(turf/source_turf, turf/target_turf)
	z_destination = null
	hits_roof_edge = FALSE
	if(!crosses_z_levels || !is_multiz_shot(source_turf, target_turf))
		return
	if(is_covered_by_roof_edge(source_turf, target_turf))
		if(target_turf.z > source_turf.z)
			return
		hits_roof_edge = TRUE
	z_destination = target_turf.z

/**
 * Moves the projectile towards z_destination while the current tile is open in that direction.
 *
 * Called on each new tile until the projectile arrives, so it goes through the first opening.
 * The projectile may hit something or be deleted here.
 *
 * Returns TRUE if the projectile changed level, even if it was deleted right after.
 */
/obj/projectile/proc/cross_z_levels()
	. = FALSE
	while(z != z_destination && !deletion_queued)
		var/turf/current_turf = loc
		var/turf/next_turf
		// Solid floor is the common answer, so the side that has the floor is asked first
		if(z_destination < z)
			if(!current_turf.zPassOut(DOWN))
				if(hits_roof_edge)
					roof_edge = current_turf
				return
			if(hits_roof_edge)
				z_destination = null
				if(roof_edge)
					impact(roof_edge)
				return
			next_turf = GET_TURF_BELOW(current_turf)
			if(!next_turf?.zPassIn(DOWN))
				return
		else
			next_turf = GET_TURF_ABOVE(current_turf)
			if(!next_turf?.zPassIn(UP) || !current_turf.zPassOut(UP))
				return

		// Mobs on the new tile are hit from Moved()
		forceMove(next_turf)
		. = TRUE
		if(QDELETED(src) || loc != next_turf)
			return
		// Start a new tracer line, one line can not be drawn over two levels
		if(beam_points)
			create_hitscan_point(broken_segment = TRUE)

		// forceMove() does not bump. Border objects cover a side of the tile and not its top
		for(var/obj/obstacle in next_turf)
			if((obstacle.flags_1 & ON_BORDER_1) || !can_hit_target(obstacle, obstacle == original, TRUE))
				continue
			impact(obstacle)
			break
		if(QDELETED(src))
			return

	if(z == z_destination)
		z_destination = null
