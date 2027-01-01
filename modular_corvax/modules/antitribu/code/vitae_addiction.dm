/// How long after the last sip the feeding counts as over. A sip takes 3 seconds
#define FEEDING_END_DELAY (5 SECONDS)
/// Difficulty to keep control when an addict tastes vitae
#define CRAVING_DIFFICULTY 6

/datum/storyteller_roll/vitae_addiction
	bumper_text = "пристрастие"
	difficulty = 3
	roll_output_type = ROLL_FLAG_ROLLER

/**
 * The flaw of Assamite antitribu, V20 p.458-459.
 *
 * After feeding on another Kindred the owner rolls Self-Control or Instinct, difficulty 3 + blood points drunk.
 * Failure makes them an addict until the end of the round.
 * An addict rolls again at the first sip of each later feeding on a Kindred and frenzies on a failure.
 */
/datum/component/vitae_addiction
	/// Blood points of vitae drunk in the current feeding
	var/points_drunk = 0
	/// If the owner has already become an addict
	var/addicted = FALSE

/datum/component/vitae_addiction/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/vitae_addiction/RegisterWithParent()
	RegisterSignal(parent, COMSIG_KINDRED_DRANK_VITAE, PROC_REF(on_vitae_drunk))

/datum/component/vitae_addiction/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_KINDRED_DRANK_VITAE)

/datum/component/vitae_addiction/proc/on_vitae_drunk(mob/living/source, mob/living/victim, first_sip)
	SIGNAL_HANDLER

	if(addicted)
		if(first_sip)
			resist_craving(source, victim)
		return

	points_drunk++
	addtimer(CALLBACK(src, PROC_REF(resist_addiction)), FEEDING_END_DELAY, TIMER_UNIQUE|TIMER_OVERRIDE)

/// Roll once the feeding is over
/datum/component/vitae_addiction/proc/resist_addiction()
	var/mob/living/drinker = parent
	var/datum/storyteller_roll/vitae_addiction/roll = new()
	roll.difficulty += points_drunk
	roll.applicable_stats = list(drinker.is_enlightenment() ? STAT_INSTINCT : STAT_SELF_CONTROL)
	points_drunk = 0
	if(roll.st_roll(drinker, drinker) == ROLL_SUCCESS)
		to_chat(drinker, span_notice("Вкус витэ ещё держится на языке, но вы сильнее его."))
		return

	addicted = TRUE
	to_chat(drinker, span_userdanger("Кровь Сородича поёт в ваших жилах. Вам нужно ещё!"))
	drinker.log_message("became addicted to vitae.", LOG_GAME)

/// Roll to keep control with the taste of vitae in the mouth
/datum/component/vitae_addiction/proc/resist_craving(mob/living/drinker, mob/living/victim)
	if(HAS_TRAIT(drinker, TRAIT_IN_FRENZY))
		return

	var/datum/storyteller_roll/frenzy/kindred/roll = new()
	roll.difficulty = CRAVING_DIFFICULTY
	roll.applicable_stats = list(drinker.is_enlightenment() ? STAT_INSTINCT : STAT_SELF_CONTROL)
	if(roll.st_roll(drinker, victim) > 0)
		to_chat(drinker, span_notice("Жажда витэ скручивает вас, но вы держите себя в руках."))
		return

	to_chat(drinker, span_userdanger("Витэ! Выпить всё, до последней капли!"))
	drinker.enter_frenzy_mode(victim, source = "Vitae addiction")

#undef FEEDING_END_DELAY
#undef CRAVING_DIFFICULTY
