/// A clock corrected a moment back is not a new day, a wrap past midnight is
/datum/unit_test/midnight_rollover
	var/saved_rollovers
	var/saved_last_timeofday

/datum/unit_test/midnight_rollover/Run()
	saved_rollovers = GLOB.midnight_rollovers
	saved_last_timeofday = GLOB.rollovercheck_last_timeofday

	GLOB.rollovercheck_last_timeofday = world.timeofday + 5
	TEST_ASSERT_EQUAL(update_midnight_rollover(), saved_rollovers, "a half second clock step back counted as midnight")

	GLOB.rollovercheck_last_timeofday = world.timeofday + MIDNIGHT_ROLLOVER - 10
	TEST_ASSERT_EQUAL(update_midnight_rollover(), saved_rollovers + 1, "a wrap past midnight was not counted")

/datum/unit_test/midnight_rollover/Destroy()
	GLOB.midnight_rollovers = saved_rollovers
	GLOB.rollovercheck_last_timeofday = saved_last_timeofday
	return ..()
