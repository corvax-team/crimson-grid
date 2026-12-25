// CORVAX MODULE: HUNTERS HUNTED — Hunter types

/datum/subsplat/hunter_type
	abstract_type = /datum/subsplat/hunter_type

	var/icon
	var/list/hunter_numina = list()
	/// Бюджет точек Нумин для этого типа
	var/numina_points = 5

/datum/subsplat/hunter_type/proc/get_available_numina()
	return hunter_numina

/datum/subsplat/hunter_type/agent
	name = "Government Agent"
	icon = "agent"
	ru_name = "Правительственный агент"
	id = HUNTER_TYPE_AGENT
	desc = "Человек в структуре. У него есть прикрытие, приказ и всё, что к нему прилагается: \
		боевая подготовка, доступ к оружию и информации, связи в органах. \
		Взамен — отчётность, ограничения и начальство, которое может решить, что охота — не его дело."
	roleplay_level = "Средний"

	hunter_numina = list()
	numina_points = 0

/datum/subsplat/hunter_type/lonewolf
	name = "Lone Wolf"
	icon = "lone"
	ru_name = "Одиночка"
	id = HUNTER_TYPE_LONE
	desc = "Никто не приказывает и никто не прикроет. Свободный охотник, который сам себе и разведка, и оружие, \
		и совесть. Учится всему, до чего дотянется, но до Истинной Веры обычно не доходит — \
		слишком уж она требует общины и догмы."
	roleplay_level = "Для новичков"
	hunter_numina = list(

	)
	numina_points = 5

/datum/subsplat/hunter_type/leopold
	name = "Leopold Society"
	icon = "leopold"
	ru_name = "Общество Леопольда"
	id = HUNTER_TYPE_LEOPOLD
	desc = "Братство, которое помнит, что охота — это не только клыки и пули. \
		Общество даёт своим членам нечто большее: доктрину, поддержку и Истинную Веру. \
		Взамен требует послушания, отчёта и веры в то, что охота — это призвание, а не работа."
	roleplay_level = "Средний"
	hunter_numina = list(
		/datum/discipline/numina/true_faith,
	)
	numina_points = 5
