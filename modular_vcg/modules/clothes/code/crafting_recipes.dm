
/datum/crafting_recipe/vampclothing
	abstract_type = /datum/crafting_recipe/vampclothing
	name = "You Shouldn't See This"
	tool_behaviors = list(TOOL_KNIFE)
	time = 50 SECONDS
	reqs = list(/obj/item/stack/sheet/cloth = 1)
	result = /obj/item/grenade/pipebomb
	category = CAT_CLOTHING
	skill_dots_minimum = 1
	crafting_flags = CRAFT_SKIP_MATERIALS_PARITY

/datum/crafting_recipe/vampclothing/mabelt
	name = "Пояс для единоборств"
	tool_behaviors = null
	reqs = list(/obj/item/stack/sheet/cloth = 3)
	result = /obj/item/storage/belt/fannypack/mabelt

/datum/crafting_recipe/vampclothing/nippatch
	name = "Накладка на сосок"
	tool_behaviors = list(TOOL_WIRECUTTER)
	reqs = list(/obj/item/stack/cable_coil = 3, /obj/item/clothing/glasses/eyepatch = 1)
	result = /obj/item/clothing/suit/vampire/nippatch

/datum/crafting_recipe/vampclothing/tornshorts
	name = "Рваные шорты"
	reqs = list(/obj/item/clothing/under/vampire/bootcut_jeans = 1)
	result = /obj/item/clothing/under/vampire/cutshorts

/datum/crafting_recipe/vampclothing/sandals
	name = "Сандалии"
	tool_behaviors = list(TOOL_KNIFE, TOOL_WIRECUTTER)
	reqs = list(/obj/item/stack/sheet/mineral/wood = 2, /obj/item/stack/cable_coil = 5)
	result = /obj/item/clothing/shoes/vampire/sandals

/datum/crafting_recipe/vampclothing/mabelt/black
	name = "Чёрный пояс для единоборств"
	tool_behaviors = null
	reqs = list(/obj/item/storage/belt/fannypack/mabelt = 1, /obj/item/toy/crayon/spraycan = 1)
	result = /obj/item/storage/belt/fannypack/mabelt/black

/datum/crafting_recipe/vampclothing/mabelt/green
	name = "Зелёный пояс для единоборств"
	tool_behaviors = null
	reqs = list(/obj/item/storage/belt/fannypack/mabelt = 1, /obj/item/toy/crayon/spraycan = 1)
	result = /obj/item/storage/belt/fannypack/mabelt/green
