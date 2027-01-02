
/datum/outfit/job/vampire/hunter/pre_equip(mob/living/carbon/human/H)
	. = ..()
	H.add_traits(list(TRAIT_TRUE_FAITH), JOB_TRAIT)

/datum/antagonist/ert/darkpack/inquisition/hunter
	name = "Терциарий"
	role = "Терциарий"
	bonus_skills = list(
		STAT_FIREARMS = 4,
		STAT_BRAWL = 4,
		STAT_DEXTERITY = 4,
		STAT_STRENGTH = 4,
		STAT_ATHLETICS = 4,
		STAT_MEDICINE = 3,
	)

/datum/antagonist/ert/darkpack/inquisition/leader
	name = "Инквизитор"
	role = "Инквизитор"
	bonus_skills = list(
		STAT_FIREARMS = 5,
		STAT_BRAWL = 5,
		STAT_DEXTERITY = 5,
		STAT_STRENGTH = 5,
		STAT_ALERTNESS = 5,
		STAT_ATHLETICS = 5,
		STAT_MEDICINE = 5,
	)

/datum/antagonist/ert/darkpack/inquisition/rifleman
	name = "Инквизитор-стрелок"
	role = "Инквизитор-стрелок"
	bonus_skills = list(
		STAT_FIREARMS = 5,
		STAT_BRAWL = 4,
		STAT_DEXTERITY = 5,
		STAT_STRENGTH = 4,
		STAT_ALERTNESS = 4,
		STAT_ATHLETICS = 4,
		STAT_MEDICINE = 3,
	)

/datum/antagonist/ert/darkpack/inquisition/swordsman
	martial_art_to_grant = /datum/martial_art/cqc
	name = "Инквизитор-мечник"
	role = "Инквизитор-мечник"
	bonus_skills = list(
		STAT_FIREARMS = 3,
		STAT_BRAWL = 5,
		STAT_DEXTERITY = 5,
		STAT_STRENGTH = 5,
		STAT_ALERTNESS = 4,
		STAT_ATHLETICS = 5,
		STAT_MEDICINE = 3,
	)

/datum/antagonist/ert/darkpack/inquisition/flamethrower
	name = "Инквизитор-огнемётчик"
	role = "Инквизитор-огнемётчик"
	bonus_skills = list(
		STAT_FIREARMS = 5,
		STAT_BRAWL = 4,
		STAT_DEXTERITY = 4,
		STAT_STRENGTH = 5,
		STAT_ALERTNESS = 4,
		STAT_ATHLETICS = 4,
		STAT_MEDICINE = 3,
	)

/datum/antagonist/ert/darkpack/inquisition/leader_reinforcement
	martial_art_to_grant = /datum/martial_art/cqc
	name = "Командир Меча Господня"
	role = "Командир Меча Господня"
	bonus_skills = list(
		STAT_FIREARMS = 5,
		STAT_BRAWL = 5,
		STAT_DEXTERITY = 5,
		STAT_STRENGTH = 5,
		STAT_ALERTNESS = 5,
		STAT_ATHLETICS = 5,
		STAT_MEDICINE = 5,
	)
