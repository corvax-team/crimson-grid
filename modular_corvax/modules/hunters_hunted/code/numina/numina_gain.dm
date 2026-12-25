/datum/splat/hunter/proc/get_numina(numina_type)
	RETURN_TYPE(/datum/discipline/numina)

	if(!powers)
		return null
	for(var/datum/action/discipline/action as anything in powers)
		if(!action.discipline)
			continue
		if(!istype(action.discipline, numina_type))
			continue
		return action.discipline
	return null

/datum/splat/hunter/proc/clear_numina(mob/living/owner_mob)
	if(!powers)
		return
	for(var/datum/action/discipline/action in powers.Copy())
		if(!action.discipline || !istype(action.discipline, /datum/discipline/numina))
			continue
		action.Remove(owner_mob || owner)
		qdel(action)
		powers -= action

/mob/living/carbon/human/proc/give_st_numina(numina_type, level = 1)
	var/datum/splat/hunter/hunter = get_splat(/datum/splat/hunter)
	if(!hunter || !hunter.hunter_type)
		return

	var/datum/discipline/numina/numina_path
	if(ispath(numina_type))
		numina_path = numina_type
	else if(istext(numina_type))
		numina_path = text2path(numina_type)
	if(!numina_path)
		return

	if(!(numina_path in hunter.hunter_type.hunter_numina))
		return

	var/datum/discipline/numina/existing = hunter.get_numina(numina_path)
	if(existing)
		existing.set_level(level)
		return

	var/datum/discipline/numina/numina = new numina_path(level)
	numina.owner = src

	var/datum/action/discipline/numina/action = new numina.action_type(src, numina)
	action.discipline = numina
	action.Grant(src)

	LAZYADD(hunter.powers, action)

/mob/living/carbon/human/proc/change_st_numina_level(numina_type, level = 1)
	var/datum/splat/hunter/hunter = get_splat(/datum/splat/hunter)
	if(!hunter)
		return FALSE
	var/datum/discipline/numina/numina = hunter.get_numina(numina_type)
	if(!numina)
		return FALSE
	numina.set_level(level)
	return TRUE
