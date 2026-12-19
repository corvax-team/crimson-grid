/datum/job/vampire/police_lieutenant
	title = JOB_POLICE_LIEUTENANT
	faction = FACTION_CITY
	total_positions = 1
	spawn_positions = 1
	supervisors = "Капитан Станции"
	config_tag = "POLICE_LIEUTENANT"
	outfit = /datum/outfit/job/vampire/police_lieutenant
	job_flags = CITY_JOB_FLAGS
	display_order = JOB_DISPLAY_ORDER_POLICE_LIEUTENANT
	exp_required_type_department = EXP_TYPE_POLICE
	departments_list = list(
		/datum/job_department/police,
	)

	tgui_icon = FA_ICON_USER_SHIELD

	exp_requirements = EXP_REQ_HEAD

	allowed_splats = list(SPLAT_NONE)

	description = "Платят мало, работы по горло, людей не хватает. Сделайте всё, что в ваших силах, чтобы в Сан-Франциско был порядок. Держите подчинённых в строгости."
	minimum_masquerade = 0

/datum/job/vampire/police_lieutenant/after_spawn(mob/living/spawned, client/player_client)
	. = ..()
	spawned.add_mob_memory(/datum/memory/key/police_login)

/datum/outfit/job/vampire/police_lieutenant
	name = JOB_POLICE_LIEUTENANT
	jobtype = /datum/job/vampire/police_lieutenant

	ears = /obj/item/radio/headset/darkpack/police
	uniform = /obj/item/clothing/under/vampire/police
	shoes = /obj/item/clothing/shoes/vampire/jackboots
	suit = /obj/item/clothing/suit/vampire/vest/police/lieutenant
	belt = /obj/item/storage/belt/holster/detective/darkpack/officer
	id = /obj/item/card/police/lieutenant
	l_pocket = /obj/item/smartphone/police_lieutenant
	r_pocket = /obj/item/storage/wallet/darkpack
	backpack_contents = list(
		/obj/item/ammo_box/darkpack/c9mm = 1,
		/obj/item/restraints/handcuffs = 1,
		/obj/item/melee/baton/vamp = 1,
		/obj/item/storage/medkit/darkpack/ifak = 1,
		/obj/item/bodycam_upgrade = 1
	)
	wallet_contents = list(/obj/item/card/credit, /obj/item/vamp/keys/police/secure/lieutenant)

/datum/outfit/job/vampire/police_lieutenant/post_equip(mob/living/carbon/human/H)
	. = ..()
	var/datum/martial_art/martial_art = new /datum/martial_art/cqc
	H.ignores_warrant = TRUE
	martial_art.teach(H)
