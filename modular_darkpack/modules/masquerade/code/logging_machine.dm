/obj/machinery/logging_machine
	name = "surveillance machine"
	desc = "Судя по виду, это устройство хранит самые разные записи. Похоже, оно подключено к городской вышке сотовой связи."
	icon = 'icons/obj/machines/telecomms.dmi'
	icon_state = "relay"
	density = TRUE
	// CORVAX EDIT REMOVAL - SURVEILLANCE_LOG, see calls and camera_lines. ORIGINAL: var/list/saved_logs = list()
	var/datum/looping_sound/logging_machine/clearing_sound
	COOLDOWN_DECLARE(printing_noise)

/obj/machinery/logging_machine/Initialize(mapload)
	. = ..()
	clearing_sound = new(src,  FALSE)
	GLOB.logging_machines += src

	register_context()
	AddElement(/datum/element/contextual_screentip_bare_hands, lmb_text = "Открыть записи") // CORVAX EDIT CHANGE - SURVEILLANCE_LOG. ORIGINAL: AddElement(/datum/element/contextual_screentip_bare_hands, lmb_text = "Распечатать записи", rmb_text = "Стереть записи")

/obj/machinery/logging_machine/Destroy(force)
	GLOB.logging_machines -= src
	QDEL_NULL(clearing_sound)
	return ..()

/obj/machinery/logging_machine/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(!isnull(held_item))
		return
	context[SCREENTIP_CONTEXT_LMB] = "Открыть записи" // CORVAX EDIT CHANGE - SURVEILLANCE_LOG. ORIGINAL: context[SCREENTIP_CONTEXT_LMB] = "Распечатать записи" / context[SCREENTIP_CONTEXT_RMB] = "Стереть записи"
	return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/logging_machine/examine(mob/user)
	. = ..()
	. += span_info("Записи можно прочитать, распечатать или стереть. Вместе с записью снимается и нарушение, которое в неё попало.") // CORVAX EDIT CHANGE - SURVEILLANCE_LOG. ORIGINAL: two lines on the left and right click

// CORVAX EDIT REMOVAL - SURVEILLANCE_LOG. ORIGINAL: attack_hand_secondary(), attack_hand(), do_log_printing(), do_log_clearing(), stop_sound()
