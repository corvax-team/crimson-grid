/**
 * Broadcast van of the RED News TV channel.
 *
 * Opens with the keys every RED News reporter spawns with.
 */
/obj/darkpack_car/track/red_news
	name = "RED News van"
	desc = "Чёрный фургон телеканала RED News со спутниковой тарелкой на крыше."
	icon = 'modular_corvax/modules/red_news_van/icons/red_news_van.dmi'
	icon_state = "rednews"
	access = LOCKACCESS_RED_NEWS
	car_storage_type = /datum/storage/car/van
