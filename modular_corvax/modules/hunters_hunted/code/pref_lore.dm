/datum/splat/hunter/prepare_human_for_preview(mob/living/carbon/human/human)
	human.set_haircolor("#333333", update = FALSE)
	human.set_hairstyle("Short Hair", update = TRUE)
	human.undershirt = "T-Shirt (Black)"
	human.update_body()
	human.equipOutfit(/datum/outfit/job/vampire/inquisitor, TRUE)
	return

/datum/splat/hunter/get_splat_description()
	return "Смертные, которые знают правду о ночи и охотятся на её обитателей. У них нет ни клыков, ни когтей, ни вековой мудрости — только решимость, вера и то, что они успели узнать до того, как столкнулись с невообразимым."

/datum/splat/hunter/get_splat_lore()
	return list(
		"Охотники — не монстры и не сверхъестественные существа. Это люди, чья жизнь переломилась в тот миг, когда они увидели то, чего не должно было быть. Одни идут по этому пути из мести, другие — из веры, третьи — из любопытства, которое однажды перестало быть невинным.",
		"У них нет клыков и когтей. Их оружие — то, что они сумели узнать, и то, что они успели сделать до того, как ночь узнала о них. Настоящий охотник знает, что в Мире Тьмы победа — это не уничтожить чудовище, а дожить до утра и не сойти с ума.",
	)

/datum/splat/hunter/create_pref_unique_perks()
	var/list/to_add = list()

	to_add += list(
		list(
			SPECIES_PERK_TYPE = SPECIES_NEUTRAL_PERK,
			SPECIES_PERK_ICON = FA_ICON_HAND_SPARKLES,
			SPECIES_PERK_NAME = "Нумина",
			SPECIES_PERK_DESC = "Охотники способны овладеть Нуминой — особыми способностями, \
				которые обычному смертному недоступны. Какие именно дары им открываются, \
				зависит от их веры, убеждений и того, с чем они столкнулись.",
		),
	)

	return to_add
