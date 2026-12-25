/mob/living/proc/get_true_faith_level()
	if(!ishuman(src))
		return 0

	var/mob/living/carbon/human/human = src
	var/datum/splat/hunter/hunter = human.get_splat(/datum/splat/hunter)
	if(!hunter)
		return 0

	var/datum/discipline/numina/true_faith/tf = hunter.get_numina(/datum/discipline/numina/true_faith)
	return tf ? tf.level : 0

/mob/living/proc/has_true_faith(min_level = 1)
	return get_true_faith_level() >= min_level

/proc/get_true_faith_required_minutes(level)
	if(level <= 0)
		return 0
	if(level == 1)
		return 5 * 60
	return (level - 1) * 50 * 60

/proc/get_max_true_faith_level_for_client(client/C)
	if(!C)
		return 5
	var/playtime = C.calc_exp_type(EXP_TYPE_SOCIETY_OF_LEOPOLD)
	if(playtime < 0)
		playtime = 0
	var/max_level = 0
	for(var/lvl in 1 to 5)
		if(playtime >= get_true_faith_required_minutes(lvl))
			max_level = lvl
		else
			break
	return max_level

/datum/storyteller_roll/true_faith
	bumper_text = "истинная вера"
	applicable_stats = list()
	roll_output_type = ROLL_FLAG_ROLLER
	numerical = TRUE

/datum/storyteller_roll/true_faith_resist
	bumper_text = "сопротивление святой благодати"
	applicable_stats = list(STAT_COURAGE)
	roll_output_type = NONE
	numerical = FALSE

/datum/discipline/numina/true_faith
	name = "Истинная Вера"
	id = NUMINA_TRUE_FAITH
	selectable = TRUE
	desc = {"Непоколебимая вера в высшее начало. Её сила защищает от сверхъестественного и позволяет видеть то, что скрыто от глаз обычных смертных.
● Вера: потратьте 1 Волю и пройдите проверку ИВ (сложность = постоянная Воля цели), чтобы прогнать сверхъестественное существо. Прикосновение священного символа наносит вампиру 1 уровень губительных повреждений за каждый успех.
●● Чувство присутствия: в спокойной обстановке (молитва, медитация, чтение) вы ощущаете близость сверхъестественного, не зная, кто это и где именно.
●●● Щит веры: на вас не действуют Доминирование, Помешательство, Сокрытие и иные силы, затуманивающие разум.
●●●● Неприкосновенность: вас нельзя превратить в гуля или связать узами крови; Величие и иные силы, манипулирующие эмоциями, на вас не действуют.
●●●●● Благодать: ваше присутствие внушает нежити ужас и отвращение. Молитва, проповедь или прикосновение могут ввергнуть вампира в Ротшрек."}
	icon_state = "true_faith"
	power_type = /datum/discipline_power/numina/true_faith

/datum/discipline_power/numina/true_faith
	name = "True Faith power"
	desc = "True Faith power desc"


/datum/discipline_power/numina/true_faith/faith
	name = "Вера"
	desc = "Воззовите к своей вере, чтобы прогнать сверхъестественное существо. \
		Потратьте 1 Волю и пройдите проверку Истинной Веры (сложность = постоянная Воля цели). \
		Количество успехов — сколько ходов цель должна убегать. \
		Если успехов нет — существо не убежит, но и напасть не сможет. \
		Прикосновение священного символа к вампиру наносит 1 уровень губительных повреждений за каждый успех."
	level = 1
	check_flags = DISC_CHECK_SPEAK | DISC_CHECK_CAPABLE
	target_type = TARGET_LIVING
	range = 7
	willpower_cost = 1
	cooldown_length = 6 TURNS
	duration_length = 0
	frenzy_usable = FALSE
	var/successes = 0

/mob/living/proc/repel_by_true_faith(mob/living/user, atom/source)
	if(!user || !user.has_true_faith(1))
		return FALSE
	if(!issupernatural(src) && !HAS_TRAIT(src, TRAIT_REPELLED_BY_HOLINESS))
		return FALSE
	if(stat == DEAD)
		return FALSE

	var/difficulty = 5
	if(ishuman(src))
		difficulty = max(1, st_get_stat(STAT_PERMANENT_WILLPOWER))

	var/successes = SSroll.storyteller_roll_datum(
		user,
		src,
		roll_datum = /datum/storyteller_roll/true_faith,
		bonus = user.get_true_faith_level(),
		difficulty = difficulty,
		numerical = TRUE,
	)

	if(successes < 0)
		to_chat(user, span_warning("Ваша вера пошатнулась! [src.declent_ru(NOMINATIVE)] свободен."))
		return FALSE
	if(successes == 0)
		to_chat(user, span_notice("[src.declent_ru(NOMINATIVE)] не убегает, но и напасть не может."))
		Stun(2 SECONDS)
		return TRUE

	to_chat(user, span_notice("Вы изгоняете [src.declent_ru(ACCUSATIVE)]! Успехов: [successes]."))
	to_chat(src, span_phobia("Святая сила заставляет вас бежать!"))
	GLOB.move_manager.move_away(src, user, 10, cached_multiplicative_slowdown, successes * 1 TURNS)
	return TRUE

/mob/living/proc/touch_holy_symbol_damage(mob/living/user)
	if(!user || !user.has_true_faith(1))
		return 0
	if(!issupernatural(src) && !HAS_TRAIT(src, TRAIT_REPELLED_BY_HOLINESS))
		return 0
	if(stat == DEAD)
		return 0

	var/difficulty = 5
	if(ishuman(src))
		difficulty = max(1, st_get_stat(STAT_PERMANENT_WILLPOWER))

	var/successes = SSroll.storyteller_roll_datum(
		user,
		src,
		roll_datum = /datum/storyteller_roll/true_faith,
		bonus = user.get_true_faith_level(),
		difficulty = difficulty,
		numerical = TRUE,
	)

	if(successes > 0)
		apply_damage(successes * LETHAL_TTRPG_DAMAGE, AGGRAVATED, forced = TRUE)
		to_chat(src, span_userdanger("Священный символ обжигает вашу плоть!"))
		return successes
	return 0

/datum/discipline_power/numina/true_faith/faith/pre_activation_checks(mob/living/target)
	if(!issupernatural(target) && !istype(target, /mob/dead))
		to_chat(owner, span_warning("Цель не является сверхъестественным существом."))
		return FALSE

	var/tf_level = owner.get_true_faith_level()
	if(tf_level <= 0)
		to_chat(owner, span_warning("У вас нет Истинной Веры."))
		return FALSE

	var/difficulty = 5
	if(ishuman(target))
		difficulty = max(1, target.st_get_stat(STAT_PERMANENT_WILLPOWER))

	successes = SSroll.storyteller_roll_datum(
		owner,
		target,
		roll_datum = /datum/storyteller_roll/true_faith,
		bonus = tf_level,
		difficulty = difficulty,
		numerical = TRUE,
	)

	if(successes < 0)
		to_chat(owner, span_warning("Ваша вера пошатнулась! Сверхъестественное существо свободно."))
		return FALSE
	if(successes == 0)
		to_chat(owner, span_notice("Сверхъестественное существо не убежит, но и напасть не сможет."))
		return TRUE
	return TRUE

/datum/discipline_power/numina/true_faith/faith/activate(mob/living/target)
	. = ..()
	if(successes == 0)
		target.Stun(1 TURNS)
		return

	to_chat(owner, span_notice("Вы изгоняете [target.declent_ru(ACCUSATIVE)]! Успехов: [successes]."))
	to_chat(target, span_warning("Святая сила заставляет вас бежать!"))
	GLOB.move_manager.move_away(target, owner, 10, target.cached_multiplicative_slowdown, successes * 1 TURNS)

	if(get_dist(owner, target) <= 1)
		target.apply_damage(successes * LETHAL_TTRPG_DAMAGE, AGGRAVATED, forced = TRUE)
		to_chat(target, span_userdanger("Священный символ обжигает вашу плоть!"))

/datum/discipline_power/numina/true_faith/faith/post_gain(post_gain_applied)
	. = ..()
	ADD_TRAIT(owner, TRAIT_TRUE_FAITH, NUMINA_TRAIT)

/datum/discipline_power/numina/true_faith/faith/post_loss()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_TRUE_FAITH, NUMINA_TRAIT)


/datum/discipline_power/numina/true_faith/sense_presence
	name = "Чувство присутствия"
	desc = "В спокойной обстановке (молитва, медитация, чтение) вы можете ощутить близость сверхъестественного существа. \
		Вы не узнаете, кто это и где именно, пока не увидите доказательства."
	level = 2
	check_flags = DISC_CHECK_CONSCIOUS
	target_type = NONE
	willpower_cost = 0
	cooldown_length = 30 SECONDS
	frenzy_usable = FALSE

/datum/discipline_power/numina/true_faith/sense_presence/can_activate_untargeted(alert)
	. = ..()
	if(!.)
		return FALSE
	if(owner.move_intent == MOVE_INTENT_RUN || IS_UNCONSCIOUS_OR_CRIT(owner))
		if(alert)
			to_chat(owner, span_warning("Вы слишком взбудоражены или в движении, чтобы сосредоточиться."))
		return FALSE
	for(var/mob/living/other in oviewers(2, owner))
		if(other != owner && !other.is_blind() && !IS_UNCONSCIOUS_OR_CRIT(other))
			if(alert)
				to_chat(owner, span_warning("Вам нужно уединение, чтобы сосредоточиться."))
			return FALSE
	return TRUE

/datum/discipline_power/numina/true_faith/sense_presence/activate()
	. = ..()
	var/found = FALSE
	for(var/mob/living/other in view(7, owner))
		if(other == owner)
			continue
		if(issupernatural(other))
			found = TRUE
			break
	if(found)
		to_chat(owner, span_warning("Вы ощущаете рядом присутствие чего-то богопротивного..."))
	else
		to_chat(owner, span_notice("Вы не ощущаете поблизости сверхъестественного присутствия."))


/datum/discipline_power/numina/true_faith/mind_shield
	name = "Щит веры"
	desc = "Ваша вера защищает разум. На вас не действуют Доминирование, Помешательство, Сокрытие и иные сверхъестественные силы, затуманивающие разум."
	level = 3
	check_flags = NONE
	willpower_cost = 0
	frenzy_usable = FALSE

/datum/discipline_power/numina/true_faith/mind_shield/post_gain(post_gain_applied)
	. = ..()
	ADD_TRAIT(owner, TRAIT_FAITH_SHIELD, NUMINA_TRAIT)

/datum/discipline_power/numina/true_faith/mind_shield/post_loss()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_FAITH_SHIELD, NUMINA_TRAIT)

/datum/discipline_power/numina/true_faith/mind_shield/can_activate_untargeted(alert)
	. = ..()
	if(alert)
		to_chat(owner, span_danger("[name] — пассивная способность. Она и так действует!"))
	return FALSE


/datum/discipline_power/numina/true_faith/divine_protection
	name = "Неприкосновенность"
	desc = "Вас нельзя превратить в гуля или связать узами крови. Величие и иные силы, манипулирующие эмоциями, на вас не действуют."
	level = 4
	check_flags = NONE
	willpower_cost = 0
	frenzy_usable = FALSE

/datum/discipline_power/numina/true_faith/divine_protection/post_gain(post_gain_applied)
	. = ..()
	ADD_TRAIT(owner, TRAIT_DIVINE_PROTECTION, NUMINA_TRAIT)

/datum/discipline_power/numina/true_faith/divine_protection/post_loss()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_DIVINE_PROTECTION, NUMINA_TRAIT)

/datum/discipline_power/numina/true_faith/divine_protection/can_activate_untargeted(alert)
	. = ..()
	if(alert)
		to_chat(owner, span_danger("[name] — пассивная способность. Она и так действует!"))
	return FALSE


/datum/discipline_power/numina/true_faith/divine_aura
	name = "Благодать"
	desc = "Само ваше присутствие внушает нежити ужас и отвращение. \
		Если вампир услышит вашу молитву или проповедь, он впадает в Ротшрек (проверка Смелости со сложностью 9) и бежит от вас до конца сцены. \
		То же самое происходит при прикосновении к каиниту."
	level = 5
	check_flags = DISC_CHECK_SPEAK | DISC_CHECK_CAPABLE
	target_type = NONE
	range = 8
	willpower_cost = 0
	cooldown_length = 1 SCENES
	duration_length = 0
	frenzy_usable = FALSE

/mob/living/proc/true_faith_flee_from(mob/living/source)
	if(!source)
		return

	if(get_dist(src, source) <= 1)
		Stun(1 TURNS)
		emote("scream")
		to_chat(src, span_userdanger("Святая сила приковывает вас к месту; вы не можете бежать!"))
		return

	GLOB.move_manager.move_away(src, source, 10, cached_multiplicative_slowdown, 10 TURNS)

/mob/living/proc/apply_true_faith_dread(mob/living/source, difficulty = 9)
	if(get_kindred_splat(src))
		trigger_rotschreck(source, difficulty)
		if(src.has_status_effect(/datum/status_effect/frenzy/flee))
			true_faith_flee_from(source)
		return

	var/roll = SSroll.storyteller_roll_datum(
		src,
		source,
		roll_datum = /datum/storyteller_roll/true_faith_resist,
		difficulty = difficulty,
		numerical = TRUE,
	)
	if(roll <= 0)
		enter_frenzy_mode(source, TRUE, "True Faith")
		true_faith_flee_from(source)

/datum/discipline_power/numina/true_faith/divine_aura/activate()
	. = ..()
	owner.say("Во имя Господа, изыди, нечисть!", sanitize = FALSE, spans = list("bold"))

	for(var/mob/living/other in get_hearers_in_view(8, owner))
		if(other == owner || !issupernatural(other))
			continue
		if(HAS_TRAIT(other, TRAIT_DEAF))
			continue
		other.apply_true_faith_dread(owner, 9)

	for(var/mob/living/other in range(1, owner))
		if(other == owner || !issupernatural(other))
			continue
		if(!HAS_TRAIT(other, TRAIT_DEAF))
			continue
		other.apply_true_faith_dread(owner, 9)
