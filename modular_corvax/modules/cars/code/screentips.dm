/obj/darkpack_car/Initialize(mapload)
	. = ..()
	register_context()

/obj/darkpack_car/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(user.loc == src)
		return
	var/alt_text = "Заглянуть в машину"
	if(isnull(held_item))
		context[SCREENTIP_CONTEXT_RMB] = "Открыть багажник"
	else if(istype(held_item, /obj/item/vamp/keys/hack))
		if(locked)
			context[SCREENTIP_CONTEXT_LMB] = "Вскрыть замок"
	else if(istype(held_item, /obj/item/vamp/keys))
		context[SCREENTIP_CONTEXT_LMB] = locked ? "Отпереть двери" : "Запереть двери"
		alt_text = atom_storage.locked ? "Отпереть багажник" : "Запереть багажник"
	else if(istype(held_item, /obj/item/gas_can))
		context[SCREENTIP_CONTEXT_LMB] = "Заправить"
	else if(istype(held_item, /obj/item/melee/vamp/tire))
		context[SCREENTIP_CONTEXT_LMB] = "Починить"
	else if(istype(held_item, /obj/item/stack/medical/wrap/sticky_tape/duct))
		context[SCREENTIP_CONTEXT_LMB] = "Замотать топливный шланг"
	else if(held_item.tool_behaviour == TOOL_WIRECUTTER)
		context[SCREENTIP_CONTEXT_LMB] = "Перерезать топливный шланг"
	else if(held_item.tool_behaviour == TOOL_SCREWDRIVER)
		context[SCREENTIP_CONTEXT_LMB] = "Починить электронику"
	// An unclaimed car offers its keys on this click
	context[SCREENTIP_CONTEXT_ALT_LMB] ||= alt_text
	return CONTEXTUAL_SCREENTIP_SET
