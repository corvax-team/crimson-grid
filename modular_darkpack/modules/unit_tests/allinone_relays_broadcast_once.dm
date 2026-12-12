/// A message on a channel that several mainframes serve reaches a radio once
/datum/unit_test/allinone_relays_broadcast_once
	var/received = 0

/datum/unit_test/allinone_relays_broadcast_once/Run()
	var/turf/here = run_loc_floor_bottom_left
	allocate(/obj/machinery/telecomms/allinone/public, here)
	allocate(/obj/machinery/telecomms/allinone/public, locate(here.x + 1, here.y, here.z))
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human/consistent, here)
	var/obj/item/radio/speaker_radio = allocate(/obj/item/radio, here)
	var/obj/item/radio/listener_radio = allocate(/obj/item/radio, locate(here.x + 2, here.y, here.z))
	for(var/obj/item/radio/radio as anything in list(speaker_radio, listener_radio))
		radio.set_frequency(FREQ_POLICE)
		radio.set_listening(TRUE)
		radio.subspace_transmission = TRUE
	RegisterSignal(listener_radio, COMSIG_RADIO_RECEIVE_MESSAGE, PROC_REF(count_message))

	speaker_radio.talk_into(speaker, "radio check", language = /datum/language/common)

	TEST_ASSERT_EQUAL(received, 1, "one message arrived [received] times")

/datum/unit_test/allinone_relays_broadcast_once/proc/count_message(datum/source, list/data)
	SIGNAL_HANDLER
	received++
