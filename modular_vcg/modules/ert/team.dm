/datum/ert/darkpack/sad
	leader_role = /datum/antagonist/ert/darkpack/sad/leader
	roles = list(/datum/antagonist/ert/darkpack/sad/medic, /datum/antagonist/ert/darkpack/sad/operative, /datum/antagonist/ert/darkpack/sad/breacher)
	rename_team = "Департамент Особых Расследований"
	mission = "Найдите и ликвидируйте деятельность всех аномальных сущностей."
	polldesc = "спец. группу Правительства США"
	supernatural_aware = TRUE

/datum/ert/darkpack/trans_am
	leader_role = /datum/antagonist/ert/darkpack/trans_am/leader
	roles = list(/datum/antagonist/ert/darkpack/trans_am/sec)
	rename_team = "Группа поддержки TransAM"
	mission = "Прибудьте на подмогу службе безопасности TransAM."
	polldesc = "группу поддержки TransAM"
	supernatural_aware = TRUE
	forced_splat = SPLAT_GHOUL

/datum/ert/darkpack/trans_am/elite
	leader_role = /datum/antagonist/ert/darkpack/trans_am/leader_elite
	roles = list(/datum/antagonist/ert/darkpack/trans_am/sec_elite)
	rename_team = "Группа усиления TransAM"

/datum/ert/darkpack/blackwatch
	leader_role = /datum/antagonist/ert/darkpack/blackwatch/leader
	roles = list(/datum/antagonist/ert/darkpack/blackwatch/pmc)
	rename_team = "ЧВК Blackwatch"
	mission = "Решайте вопросы безопасности и военные задачи нанимателя, будь то Пентекс, TransAM, другая компания или частное лицо."
	polldesc = "отряд ЧВК Blackwatch"

/datum/ert/darkpack/inquisition
	leader_role = /datum/antagonist/ert/darkpack/inquisition/leader
	roles = list(/datum/antagonist/ert/darkpack/inquisition/hunter)
	rename_team = "Ячейка Инквизиции"
	mission = "Помогите местной Инквизиции."
	polldesc = "ячейку Инквизиции"
	supernatural_aware = TRUE
	forced_splat = SPLAT_NONE

/datum/ert/darkpack/inquisition/elite
	leader_role = /datum/antagonist/ert/darkpack/inquisition/leader_reinforcement
	roles = list(/datum/antagonist/ert/darkpack/inquisition/flamethrower, /datum/antagonist/ert/darkpack/inquisition/swordsman, /datum/antagonist/ert/darkpack/inquisition/rifleman)
	rename_team = "Отряд усиления Инквизиции"
	mission = "Найдите и истребите нечисть в этих местах."
	polldesc = "отряд усиления Инквизиции"
