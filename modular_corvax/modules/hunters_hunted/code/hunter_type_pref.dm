/datum/preference/choiced/subsplat/hunter_type
	savefile_key = "hunter_type"
	main_feature_name = "Тип охотника"
	relevant_inherent_trait = TRAIT_HUNTER_TYPES

/datum/preference/choiced/subsplat/hunter_type/init_possible_values()
	return assoc_to_keys(GLOB.hunter_type_list)

/datum/preference/choiced/subsplat/hunter_type/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/joining_round = !isdummy(target)
	target.set_hunter_type(value, joining_round)
	if(!isdummy(target))
		preferences.apply_numina_prefs(target, target.get_splat(/datum/splat/hunter))

/datum/preference/choiced/subsplat/hunter_type/post_set_preference(mob/user, value)
	var/datum/subsplat/hunter_type/type = get_hunter_type(value)
	type?.show_lore(user)

/datum/preference/choiced/subsplat/hunter_type/icon_for(value)
	var/datum/subsplat/hunter_type/type = get_hunter_type(value)
	if(!type)
		return null
	return uni_icon('modular_corvax/modules/hunters_hunted/icons/hunter_types.dmi', type.icon)
