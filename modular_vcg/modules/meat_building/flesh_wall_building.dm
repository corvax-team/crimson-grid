// only Tzi can examine and get info about flesh wall building
/obj/item/stack/sheet/meat/examine(mob/user)
	. = ..()
	var/mob/living/living_user = astype(user)
	if(living_user?.get_discipline(/datum/discipline/vicissitude))
		. += span_cult_italic("Вы можете возвести <b>стену из плоти</b>, нажав <b>правой кнопкой</b> на пустой пол.")

// flesh wall building sounds
/datum/sound_effect/fleshwall_building
	file_paths = list(
		'sound/effects/changeling_absorb/changeling_absorb1.ogg',
		'sound/effects/changeling_absorb/changeling_absorb2.ogg',
		'sound/effects/changeling_absorb/changeling_absorb3.ogg',
		'sound/effects/changeling_absorb/changeling_absorb4.ogg',
		'sound/effects/changeling_absorb/changeling_absorb5.ogg',
		'sound/effects/changeling_absorb/changeling_absorb6.ogg',
	)

// You can build the fleshwall with right click, if you are Tzi
/obj/item/stack/sheet/meat/interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isopenturf(interacting_with))
		return NONE
	var/mob/living/living_user = astype(user)
	var/list/ignore_types_for_building_on = list()
	var/list/phrases_for_flesh_wall_building = list(
		"плоть становится стеной...",
		"преграда из плоти растёт...",
		"кости и мясо срастаются...",
		"стена из плоти поднимается...",
		"вы сплетаете жилы и сухожилия...",
		"вы стягиваете кровавые вены...",
		"рваная плоть обретает форму...",
	)
	ignore_types_for_building_on += /obj/structure
	if(!living_user?.get_discipline(/datum/discipline/vicissitude))
		user.balloon_alert(user, "вы не знаете, что с этим делать!")
		return ITEM_INTERACT_BLOCKING
	var/turf/open/build_on = interacting_with
	if(!user.Adjacent(build_on))
		return ITEM_INTERACT_BLOCKING
	if(isgroundlessturf(build_on))
		user.balloon_alert(user, "здесь не поставить!")
		return ITEM_INTERACT_BLOCKING
	if(build_on.is_blocked_turf(exclude_mobs = TRUE, ignore_atoms = ignore_types_for_building_on))
		user.balloon_alert(user, "место занято!")
		return ITEM_INTERACT_BLOCKING

	var/cost = 2 // Default flesh wall cost
	var/time = 4 SECONDS // build time
	if(get_amount() < cost)
		user.balloon_alert(user, "нужно мяса: [cost]!")
		return ITEM_INTERACT_BLOCKING
	user.balloon_alert(user, pick(phrases_for_flesh_wall_building))
	playsound(get_turf(user), /datum/sound_effect/fleshwall_building, 7, TRUE)
	if(!do_after(user, time, build_on))
		return ITEM_INTERACT_BLOCKING
	if(build_on.is_blocked_turf())
		user.balloon_alert(user, "место занято!")
		return ITEM_INTERACT_BLOCKING
	if(!use(cost))
		user.balloon_alert(user, "не хватает мяса!")
		return ITEM_INTERACT_BLOCKING
	new/obj/structure/fleshwall(build_on)
	user.balloon_alert(user, "стена возведена")
	return ITEM_INTERACT_SUCCESS
