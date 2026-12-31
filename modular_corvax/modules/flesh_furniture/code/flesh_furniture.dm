/**
 * Curtain sewn from human skin, with a spine for a rod.
 */
/obj/structure/curtain/skin
	name = "skin curtain"
	desc = "Человечья кожа, грубо сшитая в штору."
	icon = 'modular_corvax/modules/flesh_furniture/icons/flesh_furniture.dmi'
	icon_state = "skin-open"
	icon_type = "skin"
	color = null
	alpha = 255
	opaque_closed = TRUE
	custom_materials = list(/datum/material/meat = SHEET_MATERIAL_AMOUNT * 10)

/**
 * Give back what the curtain was made of instead of cloth and plastic.
 *
 * Arguments:
 * * disassembled - Not used, the skin is the same whether the curtain was cut down or torn down.
 */
/obj/structure/curtain/skin/atom_deconstruct(disassembled = TRUE)
	new /obj/item/stack/sheet/meat(loc, 10)
	new /obj/item/spine(loc)

/**
 * Ring of muscle that stands in for a door in a flesh wall.
 *
 * Only holders of Vicissitude can open and close it. Others have to break it, and it is as tough
 * as the wall around it.
 */
/obj/structure/mineral_door/sphincter
	name = "sphincter door"
	desc = "Кольцо живых мышц."
	icon = 'modular_corvax/modules/flesh_furniture/icons/flesh_furniture.dmi'
	icon_state = "sphincter"
	// Same layer as the flesh wall, so the flaps frame whoever stands in the opening
	layer = ABOVE_MOB_LAYER
	max_integrity = 100
	armor_type = /datum/armor/obj_structure
	// Meat material effects make an object edible, a click would bite the door instead of opening it
	material_flags = NONE
	openSound = 'modular_darkpack/modules/powers/sounds/vicissitude.ogg'
	closeSound = 'modular_darkpack/modules/powers/sounds/vicissitude.ogg'
	sheetType = /obj/item/stack/sheet/meat
	/// Keeps the refusal from repeating on every step into the closed door
	COOLDOWN_DECLARE(clench_cooldown)
	/// Flesh wall drawn around the flaps
	var/obj/effect/overlay/sphincter_frame/frame

/**
 * Put the wall around the flaps.
 */
/obj/structure/mineral_door/sphincter/Initialize(mapload)
	. = ..()
	frame = new()
	vis_contents += frame

/**
 * Delete the wall around the flaps together with the door.
 */
/obj/structure/mineral_door/sphincter/Destroy()
	QDEL_NULL(frame)
	return ..()

/**
 * Keep the flaps above mobs, the parent moves an open door below them.
 */
/obj/structure/mineral_door/sphincter/Open()
	. = ..()
	layer = initial(layer)

/**
 * Obey Vicissitude holders and clench for every other player.
 *
 * Runs on a click and on every step into the closed door.
 *
 * Arguments:
 * * user - Whoever clicked or bumped the door. Anything but a living player is ignored.
 */
/obj/structure/mineral_door/sphincter/TryToSwitchState(atom/user)
	var/mob/living/living_user = astype(user)
	if(!living_user?.client)
		return
	if(living_user.get_discipline(/datum/discipline/vicissitude))
		return ..()
	if(isSwitchingStates || !COOLDOWN_FINISHED(src, clench_cooldown))
		return
	COOLDOWN_START(src, clench_cooldown, 2 SECONDS)
	playsound(src, 'sound/effects/blob/attackblob.ogg', 40, TRUE)
	// The clench is drawn for a closed ring only
	if(!door_opened)
		flick("[initial(icon_state)]clench", src)
	balloon_alert(living_user, "не слушается!")

/**
 * A wrench does nothing. A loose door could be dragged aside, and anyone would get through.
 *
 * Arguments:
 * * user - Mob holding the tool.
 * * tool - The wrench.
 */
/obj/structure/mineral_door/sphincter/wrench_act(mob/living/user, obj/item/tool)
	return NONE

/**
 * A welder does not take the ring apart.
 *
 * Arguments:
 * * user - Mob holding the tool.
 * * I - The welder.
 */
/obj/structure/mineral_door/sphincter/welder_act(mob/living/user, obj/item/I)
	return NONE

/**
 * Flesh can't be mined, so a pickaxe only works as a weapon.
 *
 * Arguments:
 * * user - Mob holding the tool.
 * * I - The held item.
 */
/obj/structure/mineral_door/sphincter/pickaxe_door(mob/living/user, obj/item/I)
	return FALSE

/**
 * Flesh wall around the flaps of a sphincter door.
 *
 * It is an object and not an overlay of the door. An overlay restarts its animation every time the
 * door changes its icon, and falls out of step with the walls next to it.
 */
/obj/effect/overlay/sphincter_frame
	icon = 'modular_corvax/modules/flesh_furniture/icons/flesh_furniture.dmi'
	icon_state = "sphincter_frame"
	anchored = TRUE
	vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_LAYER | VIS_INHERIT_ID

/**
 * Piece of flesh wall that can be seen through, framed by a loop of intestine.
 */
/obj/structure/fleshwall/window
	name = "gut window"
	desc = "Петля кишки и тонкая плёнка."
	icon = 'modular_corvax/modules/flesh_furniture/icons/flesh_furniture.dmi'
	icon_state = "window_gut"
	// Same layer as glass windows. An open curtain on the same tile would be hidden at the wall's layer
	layer = ABOVE_OBJ_LAYER
	opacity = FALSE

/**
 * Flesh window with a spine and ribs for a lattice.
 */
/obj/structure/fleshwall/window/ribs
	name = "rib window"
	desc = "Хребет с рёбрами, между которыми натянута тонкая кожа."
	icon_state = "window_ribs"
