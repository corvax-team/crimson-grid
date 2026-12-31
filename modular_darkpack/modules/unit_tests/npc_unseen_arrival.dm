/// The stuck teleport must not drop an NPC onto a turf that a player has on screen
/datum/unit_test/npc_arrival

/datum/unit_test/npc_arrival/Run()
	var/turf/destination = run_loc_floor_bottom_left
	var/mob/living/carbon/human/npc/walkby/walker = allocate(/mob/living/carbon/human/npc/walkby, run_loc_floor_top_right)
	TEST_ASSERT_EQUAL(walker.find_arrival_turf(destination), destination, "nobody is around, the NPC goes straight to its target")

	var/mob/living/carbon/human/consistent/watcher = allocate(/mob/living/carbon/human/consistent, destination)
	watcher.enable_client_mobs_in_contents()
	var/turf/arrival = walker.find_arrival_turf(destination)
	watcher.clear_important_client_contents()
	TEST_ASSERT_NULL(arrival, "a player sees the whole room, the NPC must not appear in it")
