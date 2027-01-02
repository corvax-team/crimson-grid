// V20 p.458-463 and p.466. Disciplines and the clan flaw come from the parent clan, except where noted.

/// Tab of these bloodlines in the character menu
#define MENU_GROUP "Антитрибу"

// The bloodline itself is upstream code, see ventrue.dm
/datum/subsplat/vampire_clan/ventrue/antitribu
	base_clan = /datum/subsplat/vampire_clan/ventrue
	menu_group = MENU_GROUP

/datum/subsplat/vampire_clan/banu_haqim/antitribu
	name = "Banu Haqim antitribu"
	ru_name = "Бану Хаким-антитрибу"
	id = VAMPIRE_CLAN_BANU_HAQIM_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/banu_haqim
	menu_group = MENU_GROUP
	desc = "Когда проклятие Тремер превратило кровь Сородичей в яд для Бану Хаким, на некоторых оно не подействовало. Часть из них отреклась от клана и ушла в Шабаш. Их прозвали Ангелами Каина: своего предтечу Хакима они считают таким же нечистым, как всех остальных, и почитают вместо него Каина. Это первоклассные охотники и убийцы со строгим кодексом чести, одни из самых фанатичных каинитов секты."
	icon = "banu_haqim_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	curse = "Пристрастие к крови Сородичей."
	subsplat_keys = null

// The Tremere curse in drinksomeblood() checks the clan ID, so it does not burn this bloodline
/datum/subsplat/vampire_clan/banu_haqim/antitribu/on_gain(mob/living/carbon/human/gaining_mob, datum/splat/gaining_splat, joining_round)
	. = ..()
	gaining_mob.AddComponent(/datum/component/vitae_addiction)

/datum/subsplat/vampire_clan/banu_haqim/antitribu/on_lose(mob/living/carbon/human/losing_mob)
	. = ..()
	qdel(losing_mob.GetComponent(/datum/component/vitae_addiction))

/datum/subsplat/vampire_clan/brujah/antitribu
	name = "Brujah antitribu"
	ru_name = "Бруха-антитрибу"
	id = VAMPIRE_CLAN_BRUJAH_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/brujah
	menu_group = MENU_GROUP
	desc = "Бруха-антитрибу, вероятно, стояли у самых истоков Шабаша: молодые Бруха первыми порвали со своими старейшинами во время Восстания анархов. Их прозвали Громилами: они так же гневливы и переменчивы, как их сородичи из Камарильи, но не притворяются, что кому-то под силу их контролировать. Всё, что им нужно, они просто берут. Это одна из самых многочисленных и ревностных линий крови Шабаша. Своего буйного нрава они не стыдятся, а наслаждаются им."
	icon = "brujah_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	// Clan keys open the havens of the Camarilla clan
	subsplat_keys = null

// Upstream bloodline, in the Sabbat antitribu section of the book (V20 p.462). Upstream sets the icon state, so our file uses the same state name
/datum/subsplat/vampire_clan/gangrel/city
	menu_group = MENU_GROUP
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'

/// Opposes the Sabbat, so the Sabbat jobs stay closed to it. Some live under the protection of the Camarilla
/datum/subsplat/vampire_clan/lasombra/antitribu
	name = "Lasombra antitribu"
	ru_name = "Ласомбра-антитрибу"
	id = VAMPIRE_CLAN_LASOMBRA_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/lasombra
	menu_group = MENU_GROUP
	desc = "Ласомбра-антитрибу - отступники клана, который правит Шабашем. Одни отказались вступать в секту ещё при её зарождении, другие ушли позже из-за разногласий. Их называют Магистрами, как весь клан до Восстания анархов. Магистров осталось очень мало, и они стараются не привлекать к себе внимания: Шабаш не прощает предателей и порой штурмует города Камарильи ради одного из них. Сами они уверены, что сторону выбрали верно, а ошибся остальной клан."
	icon = "lasombra_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	subsplat_keys = null

// Shadow summons spare the faction of the Lasombra clan ID
/datum/subsplat/vampire_clan/lasombra/antitribu/on_gain(mob/living/carbon/human/gaining_mob, datum/splat/gaining_splat, joining_round)
	. = ..()
	gaining_mob.add_faction(VAMPIRE_CLAN_LASOMBRA)

/datum/subsplat/vampire_clan/lasombra/antitribu/on_lose(mob/living/carbon/human/losing_mob)
	. = ..()
	losing_mob.remove_faction(VAMPIRE_CLAN_LASOMBRA)

/datum/subsplat/vampire_clan/malkavian/antitribu
	name = "Malkavian antitribu"
	ru_name = "Малкавиан-антитрибу"
	id = VAMPIRE_CLAN_MALKAVIAN_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/malkavian
	menu_group = MENU_GROUP
	desc = "Многие подозревают, что малкавиане Шабаша ещё безумнее своих сородичей из Камарильи, и в целом это правда. Их прозвали Фриками. Им мало доводить других до белого каления: они хотят одарить безумием всех вокруг. Самых кровожадных держат взаперти и выпускают, чтобы вселить ужас в врагов. Остальные возглавляют Боевые походы, проводят обряды и пророчат будущее по внутренностям жертв."
	icon = "malkavian_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	subsplat_keys = null

/datum/subsplat/vampire_clan/nosferatu/antitribu
	name = "Nosferatu antitribu"
	ru_name = "Носферату-антитрибу"
	id = VAMPIRE_CLAN_NOSFERATU_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/nosferatu
	menu_group = MENU_GROUP
	desc = "Носферату-антитрибу мало чем отличаются от сородичей из Камарильи: живут под землёй, не попадаются на глаза и обмениваются сведениями с помощью крыс. Их прозвали Тараканами. Они заметно менее жестоки, чем остальные каиниты Шабаша: с первой ночи они знают, что значит быть чудовищем, и не доказывают этого злодеяниями. Если Таракан решится на насилие, у него будет весомый повод. Ходят слухи, что предтечи своего клана они боятся сильнее, чем все остальные в Шабаше."
	icon = "nosferatu_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	subsplat_keys = null

/// Antitribu of the Followers of Set, V20 p.463
/datum/subsplat/vampire_clan/setite/serpents_of_the_light
	name = "Serpents of the Light"
	ru_name = "Змеи Света"
	id = VAMPIRE_CLAN_SERPENTS_OF_THE_LIGHT
	base_clan = /datum/subsplat/vampire_clan/setite
	menu_group = MENU_GROUP
	desc = "Змеи Света - антитрибу Последователей Сета, еретики, которые отказались почитать основателя клана как бога. Они жили на Гаити и изучали вуду, пока в 1970-х их не заметил Шабаш. В секте их прозвали Кобрами. Своего они добиваются как все сетиты: через секс, наркотики и чужие пороки. Некоторые подозревают, что раскол - лишь прикрытие для долгой игры старейшин клана."
	icon = "serpents_of_the_light"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	subsplat_keys = null

// The Serpents lived in Haiti until the 1970s
/datum/subsplat/vampire_clan/setite/serpents_of_the_light/on_join_round(mob/living/carbon/human/joining)
	. = ..()
	joining.grant_language(/datum/language/french)

/datum/subsplat/vampire_clan/toreador/antitribu
	name = "Toreador antitribu"
	ru_name = "Тореадор-антитрибу"
	id = VAMPIRE_CLAN_TOREADOR_ANTITRIBU
	base_clan = /datum/subsplat/vampire_clan/toreador
	menu_group = MENU_GROUP
	desc = "Тореадоры-антитрибу так же одержимы прекрасным, как их сородичи из Камарильи, но в своей секте их уважают гораздо больше: во многом именно они создали обряды и философию Шабаша. Их прозвали Извращенцами: они не ограничивают себя ничем и прибегают к самым жестоким и кровавым формам искусства, вплоть до откровенных пыток. Тело любого Сородича для них - поле для творческих экспериментов. Между собой они умеют переговариваться тайным языком тела, незаметным для посторонних."
	icon = "toreador_antitribu"
	icon_file = 'modular_corvax/modules/antitribu/icons/antitribu_clans_ring.dmi'
	subsplat_keys = null

#undef MENU_GROUP
