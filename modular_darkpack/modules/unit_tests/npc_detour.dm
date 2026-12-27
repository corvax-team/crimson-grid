/// An NPC that has to step away from its target to get around an obstacle must not walk straight back
/datum/unit_test/npc_detour

/datum/unit_test/npc_detour/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/target = locate(corner.x + 1, corner.y + 4, corner.z)
	for(var/list/blocked in list(list(0, 2), list(1, 2), list(2, 2), list(2, 1)))
		allocate(/obj/structure/hedge, locate(corner.x + blocked[1], corner.y + blocked[2], corner.z))
	var/mob/living/carbon/human/consistent/walker = allocate(/mob/living/carbon/human/consistent, locate(corner.x + 1, corner.y + 1, corner.z))

	var/datum/move_loop/loop = GLOB.move_manager.add_to_loop(walker, SSmovement, /datum/move_loop/has_target/dist_bound/move_to/npc, MOVEMENT_DEFAULT_PRIORITY, NONE, null, 1, INFINITY, target, 0)
	var/list/path = list()
	for(var/i in 1 to 10)
		loop.move()
		path += "[walker.x - corner.x],[walker.y - corner.y]"
		if(walker.loc == target)
			return
	TEST_FAIL("the walker never got around the hedge: [jointext(path, " ")]")
