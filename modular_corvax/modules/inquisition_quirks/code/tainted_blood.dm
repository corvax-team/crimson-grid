/**
 * The holder's blood hurts a Kindred who feeds directly from them.
 */
/datum/quirk/darkpack/inquisition/tainted_blood
	name = "Tainted Blood"
	ru_name = "Испорченная кровь (Общество)"
	desc = "Ваша кровь ядовита для вампиров. Первый же глоток причиняет им боль и вызывает рвоту. Доступно только Обществу Леопольда."
	icon = FA_ICON_DROPLET_SLASH
	value = 3
	ttrpg_sources = list(/datum/source_book/vtm20/hunterhunted2)

/**
 * Reject a Kindred's sip unless the holder has gained a full splat.
 *
 * Arguments:
 * * victim - Character being bitten.
 */
/mob/living/carbon/human/proc/is_tainted_sip(mob/living/victim)
	if(!victim.get_quirk(/datum/quirk/darkpack/inquisition/tainted_blood))
		return FALSE
	return !victim.get_full_splat() && !!get_kindred_splat(src)

/**
 * Apply the cost of a rejected sip without skipping death from blood loss.
 *
 * Arguments:
 * * victim - Character who has already lost the blood point.
 */
/mob/living/carbon/human/proc/suffer_tainted_blood(mob/living/victim)
	if(victim.bloodpool <= 0)
		handle_drink_dry(victim)
	to_chat(src, span_userdanger("Кровь обжигает вам горло!"))
	adjust_brute_loss(10)
