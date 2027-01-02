/**
 * Skin curtain. There is no density check, so it can hang in a window.
 */
/datum/crafting_recipe/tzi_skin_curtain
	name = "Штора из кожи"
	time = 5 SECONDS
	reqs = list(/obj/item/stack/sheet/meat = 10, /obj/item/spine = 1)
	result = /obj/structure/curtain/skin
	category = CAT_TZIMISCE
	crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND

/**
 * Sphincter door.
 */
/datum/crafting_recipe/tzi_sphincter
	name = "Дверь-сфинктер"
	time = 5 SECONDS
	reqs = list(/obj/item/stack/sheet/meat = 10, /obj/item/guts = 1)
	result = /obj/structure/mineral_door/sphincter
	category = CAT_TZIMISCE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND

/**
 * Gut window. Costs as much meat as the flesh wall it stands in for, plus the guts.
 */
/datum/crafting_recipe/tzi_gut_window
	name = "Окно из кишок"
	time = 5 SECONDS
	reqs = list(/obj/item/stack/sheet/meat = 2, /obj/item/guts = 1)
	result = /obj/structure/fleshwall/window
	category = CAT_TZIMISCE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ON_SOLID_GROUND

/**
 * Rib window. Costs as much meat as the flesh wall it stands in for, plus the spine.
 */
/datum/crafting_recipe/tzi_rib_window
	name = "Окно из рёбер"
	time = 5 SECONDS
	reqs = list(/obj/item/stack/sheet/meat = 2, /obj/item/spine = 1)
	result = /obj/structure/fleshwall/window/ribs
	category = CAT_TZIMISCE
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ON_SOLID_GROUND
