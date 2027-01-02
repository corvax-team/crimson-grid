/datum/subsplat/vampire_clan
	/// Tab of the clan picker in the character menu. Null puts the clan on the main tab
	var/menu_group

/datum/preference/choiced/subsplat/vampire_clan/compile_constant_data()
	var/list/data = ..()
	var/list/groups = list()
	for(var/clan_name in data["choices"])
		var/menu_group = get_vampire_clan(clan_name).menu_group
		if(menu_group)
			groups[clan_name] = menu_group
	data["groups"] = groups
	return data
