/// How many pixels lower each level below is drawn. Has to match the transform of the transparent rendering plate
#define LOWER_LEVEL_PIXEL_SHIFT 20

/obj/projectile
	/// Z level this projectile has to reach. Null on ordinary shots and on shots down after arrival
	var/z_destination
	/// Shots up: tiles it may still fly over the roof. Shots down: tiles it still has to fly past the edge
	var/roof_balance = 0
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
 * Finds the turf the player sees under the crosshair through open space.
 *
 * Lower levels are drawn shifted down, so it may be one tile further up than the open turf.
 * Returns null if there is no level below.
 *
 * Arguments:
 * * above - Open turf under the crosshair, on given_turf's level or below it.
 */
/atom/movable/screen/fullscreen/cursor_catcher/scope/proc/get_shown_turf_below(turf/above)
	var/turf/below = GET_TURF_BELOW(above)
	if(!below)
		return null
	var/shift = (given_turf.z - below.z) * LOWER_LEVEL_PIXEL_SHIFT
	var/shown_y = given_turf.y - round(given_y / ICON_SIZE_Y, 1) + round((given_y + shift) / ICON_SIZE_Y, 1)
	return locate(below.x, shown_y, below.z) || below

/**
 * Decides if the projectile has to change z level on this shot.
 *
 * It changes one level at most. Aimed further up or down, it flies on along the next level.
 *
 * Arguments:
 * * source_turf - Turf the projectile starts from.
 * * target_turf - Turf the projectile is aimed at. May be null.
 */
/obj/projectile/proc/set_z_destination(turf/source_turf, turf/target_turf)
	z_destination = null
	roof_balance = 0
	if(crosses_z_levels && is_multiz_shot(source_turf, target_turf))
		z_destination = source_turf.z + sign(target_turf.z - source_turf.z)

/**
 * Moves the projectile to z_destination if the current tile is open in that direction.
 *
 * Called once on each tile of a shot between levels, the first one included.
 * The upper end of such a shot may be no further from the roof edge than the lower end.
 * The rule counts tiles in flight, so it holds for anyone on the way and not only for the clicked tile.
 * The projectile may hit something or be deleted here.
 *
 * Arguments:
 * * from_muzzle - TRUE on the shooter's own tile, before the projectile has moved.
 *
 * Returns TRUE if the projectile changed level, even if it was deleted right after.
 */
/obj/projectile/proc/cross_z_levels(from_muzzle = FALSE)
	. = FALSE
	if(deletion_queued)
		return
	var/turf/current_turf = loc
	if(z == z_destination)
		// Only shots up get here, shots down lose z_destination on arrival
		roof_balance += current_turf.zPassOut(DOWN) ? 1 : -1
		if(roof_balance <= 0)
			// Gone into the sky. Ends the same way as a projectile out of range
			if(hitscan)
				qdel(src)
			else
				deletion_queued = PROJECTILE_RANGE_DELETE
		return

	var/turf/next_turf
	// Solid floor is the common answer, so the side that has the floor is asked first
	if(z > z_destination)
		if(!current_turf.zPassOut(DOWN))
			roof_balance++
			return
		if(--roof_balance > 0)
			return
		next_turf = GET_TURF_BELOW(current_turf)
		if(!next_turf?.zPassIn(DOWN))
			return
		z_destination = null
	else
		roof_balance++
		next_turf = GET_TURF_ABOVE(current_turf)
		if(!next_turf?.zPassIn(UP) || !current_turf.zPassOut(UP))
			return

	// Anyone straight above or below the shooter is safe unless that tile was aimed at
	var/spare_tile = from_muzzle && get_turf(original) != next_turf
	if(spare_tile)
		for(var/mob/living/bystander in next_turf)
			impacted[WEAKREF(bystander)] = TRUE
	// The tracer has no first point yet. Without the list forceMove() does not try to continue it
	if(from_muzzle)
		beam_points = null

	// Mobs on the new tile are hit from Moved()
	forceMove(next_turf)
	. = TRUE
	if(QDELETED(src) || loc != next_turf)
		return
	// Start a new tracer line, one line can not be drawn over two levels
	if(beam_points)
		create_hitscan_point(broken_segment = TRUE)
	if(deletion_queued || spare_tile)
		return

	// forceMove() does not bump. Border objects cover a side of the tile and not its top
	for(var/obj/obstacle in next_turf)
		if((obstacle.flags_1 & ON_BORDER_1) || !can_hit_target(obstacle, obstacle == original, TRUE))
			continue
		impact(obstacle)
		break

#undef LOWER_LEVEL_PIXEL_SHIFT
