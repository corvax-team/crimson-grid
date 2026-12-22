/obj/item/stamp
	name = "rubber stamp"
	desc = "Резиновый штамп для важных документов."
	icon = 'icons/obj/service/bureaucracy.dmi'
	abstract_type = /obj/item/stamp
	worn_icon_state = "nothing"
	inhand_icon_state = "stamp"
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 7
	custom_materials = list(/datum/material/iron=SMALL_MATERIAL_AMOUNT*0.6)
	pressure_resistance = 2
	attack_verb_continuous = list("stamps")
	attack_verb_simple = list("stamp")
	/// Optional override for the paper overlay icon_state (uses icon_state if null)
	var/stamp_overlay

/obj/item/stamp/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] stamps 'VOID' on [user.p_their()] forehead, then promptly falls over, dead."))
	playsound(src, 'sound/items/handling/standard_stamp.ogg', 50, vary = TRUE)
	return OXYLOSS

/obj/item/stamp/get_writing_implement_details()
	var/datum/asset/spritesheet_batched/sheet = get_asset_datum(/datum/asset/spritesheet/simple/stamps)
	return list(
		interaction_mode = MODE_STAMPING,
		stamp_icon_state = stamp_overlay || icon_state,
		stamp_icon = icon,
		stamp_class = sheet.icon_class_name(icon_state)
	)

/obj/item/stamp/law
	name = "law office's rubber stamp"
	icon_state = "stamp-law"
	dye_color = DYE_LAW

/obj/item/stamp/head
	abstract_type = /obj/item/stamp/head

/* // DARKPACK EDIT REMOVAL
/obj/item/stamp/head/Initialize(mapload)
	. = ..()
	// All maps should have at least 1 of each head of staff stamp
	REGISTER_REQUIRED_MAP_ITEM(1, INFINITY)
*/

/obj/item/stamp/head/captain
	name = "captain's rubber stamp"
	icon_state = "stamp-cap"
	dye_color = DYE_CAPTAIN

/obj/item/stamp/head/hop
	name = "head of personnel's rubber stamp"
	icon_state = "stamp-hop"
	dye_color = DYE_HOP

/obj/item/stamp/head/hos
	name = "head of security's rubber stamp"
	icon_state = "stamp-hos"
	dye_color = DYE_HOS

/obj/item/stamp/head/ce
	name = "chief engineer's rubber stamp"
	icon_state = "stamp-ce"
	dye_color = DYE_CE

/obj/item/stamp/head/rd
	name = "research director's rubber stamp"
	icon_state = "stamp-rd"
	dye_color = DYE_RD

/obj/item/stamp/head/cmo
	name = "chief medical officer's rubber stamp"
	icon_state = "stamp-cmo"
	dye_color = DYE_CMO

/obj/item/stamp/head/qm
	name = "quartermaster's rubber stamp"
	icon_state = "stamp-qm"
	dye_color = DYE_QM

/obj/item/stamp/granted
	name = "\improper GRANTED rubber stamp"
	icon_state = "stamp-ok"
	dye_color = DYE_GREEN

/obj/item/stamp/denied
	name = "\improper DENIED rubber stamp"
	icon_state = "stamp-deny"
	dye_color = DYE_REDCOAT

/obj/item/stamp/void
	name = "VOID rubber stamp"
	icon_state = "stamp-void"

/obj/item/stamp/clown
	name = "clown's rubber stamp"
	icon_state = "stamp-clown"
	dye_color = DYE_CLOWN

/obj/item/stamp/clown/Initialize(mapload)
	. = ..()

	AddElement(/datum/element/swabable, CELL_LINE_TABLE_CLOWN, CELL_VIRUS_TABLE_GENERIC, rand(2,3), 0)

/obj/item/stamp/mime
	name = "mime's rubber stamp"
	icon_state = "stamp-mime"
	dye_color = DYE_MIME

/obj/item/stamp/chap
	name = "chaplain's rubber stamp"
	icon_state = "stamp-chap"
	dye_color = DYE_CHAP

/obj/item/stamp/centcom
	name = "CentCom rubber stamp"
	icon_state = "stamp-centcom"
	dye_color = DYE_CENTCOM

/obj/item/stamp/syndicate
	name = "Syndicate rubber stamp"
	icon_state = "stamp-syndicate"
	dye_color = DYE_SYNDICATE

/obj/item/stamp/federal
	name = "Federal Government rubber stamp"
	icon_state = "stamp-federal"
	stamp_overlay = "stamp-cap"
	dye_color = DYE_CAPTAIN

/obj/item/stamp/fbi
	name = "FBI rubber stamp"
	icon_state = "stamp-fbi"
	stamp_overlay = "stamp-law"
	dye_color = DYE_HOS

/obj/item/stamp/pentex
	name = "Pentex Corporation rubber stamp"
	icon_state = "stamp-pentex"
	stamp_overlay = "stamp-centcom"
	dye_color = DYE_GREEN

/obj/item/stamp/police
	name = "Police Department rubber stamp"
	icon_state = "stamp-police"
	stamp_overlay = "stamp-hop"
	dye_color = DYE_LAW

/obj/item/stamp/trans
	name = "Transamerica Tower rubber stamp"
	icon_state = "stamp-trans"
	stamp_overlay = "stamp-hos"
	dye_color = DYE_SYNDICATE

/obj/item/stamp/giovanni
	name = "Giovanni Financial House rubber stamp"
	icon_state = "stamp-giovanni"
	stamp_overlay = "stamp-ce"
	dye_color = DYE_QM

/obj/item/stamp/helios
	name = "Helios Supply Service rubber stamp"
	icon_state = "stamp-helios"
	stamp_overlay = "stamp-pc"
	dye_color = DYE_MIME

/obj/item/stamp/clinic
	name = "San Francisco Clinic rubber stamp"
	icon_state = "stamp-clinic"
	stamp_overlay = "stamp-cmo"
	dye_color = DYE_CMO

/obj/item/stamp/regent
	name = "Chantry Regent's rubber stamp"
	icon_state = "stamp-regent"
	stamp_overlay = "stamp-rd"
	dye_color = DYE_RD

/obj/item/stamp/baron
	name = "Anarch Baron's rubber stamp"
	icon_state = "stamp-baron"
	stamp_overlay = "stamp-ce"
	dye_color = DYE_CE

/obj/item/stamp/triad
	name = "Triad Mountain Master's rubber stamp"
	icon_state = "stamp-triad"
	stamp_overlay = "stamp-hos"
	dye_color = DYE_SYNDICATE

/obj/item/stamp/attack_paw(mob/user, list/modifiers)
	return attack_hand(user, modifiers)
