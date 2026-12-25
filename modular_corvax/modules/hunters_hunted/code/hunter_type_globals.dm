GLOBAL_LIST_INIT(hunter_type_list, init_subsplat_list(/datum/subsplat/hunter_type))
GLOBAL_LIST_INIT_TYPED(hunter_types, /datum/subsplat/hunter_type, init_subtypes_w_path_keys(/datum/subsplat/hunter_type, list()))

GLOBAL_LIST_INIT(numina_list, init_numina_list())
GLOBAL_LIST_INIT_TYPED(numina_prototypes, /datum/discipline/numina, init_subtypes_w_path_keys(/datum/discipline/numina, list()))

/proc/init_numina_list()
	var/list/result = list()
	for(var/datum/discipline/numina/numina as anything in valid_subtypesof(/datum/discipline/numina))
		result[numina::id] = numina
	return result

/proc/get_numina(numina_identifier)
	RETURN_TYPE(/datum/discipline/numina)

	if(ispath(numina_identifier))
		return GLOB.numina_prototypes[numina_identifier]
	if(istext(numina_identifier))
		return GLOB.numina_prototypes[GLOB.numina_list[numina_identifier]]
	if(istype(numina_identifier, /datum/discipline/numina))
		return numina_identifier
	return null
