// CORVAX EDIT CHANGE - MASQUERADE_BREACHES: the camera is no witness itself, the surveillance machine is.
// ORIGINAL: /obj/machinery/camera/on_observed_violation(atom/source, atom/movable/player_breacher), a breach of its own and SSmasquerade.log_phone_message()
/obj/machinery/camera/on_observed_violation(atom/source, atom/movable/player_breacher, reason)
	if(!can_use() || !isliving(player_breacher))
		return FALSE
	var/place = "[get_area_name(src)][c_tag ? " ([c_tag])" : ""]"
	. = SSmasquerade.log_surveillance("Камера, [place]: [player_breacher.declent_ru(NOMINATIVE)] [reason || MASQUERADE_DEFAULT_VIOLATION_REASON].", player_breacher, breach_only = TRUE, \
		notice = "Ваше нарушение попало на камеру. Свидетельство о нарушении хранится на аппарате прослушки.")
	if(.)
		do_alert_animation()
