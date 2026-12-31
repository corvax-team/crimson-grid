/obj/item/gun/ballistic
	/// State in this module's worn_guns.dmi used after sawing the gun off. Null shows the belt holster.
	var/sawn_worn_icon_state

// Submachine guns

/obj/item/gun/ballistic/automatic/darkpack/uzi
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "uzi"

/obj/item/gun/ballistic/automatic/darkpack/mp5
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "mp5"

/obj/item/gun/ballistic/automatic/darkpack/mac10
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "mac10"

/obj/item/gun/ballistic/automatic/darkpack/mac10/super
	worn_icon_state = "mac10_super"

/obj/item/gun/ballistic/automatic/darkpack/mp7
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "mp7"

/obj/item/gun/ballistic/automatic/darkpack/thompson
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "thompson"

/obj/item/gun/ballistic/automatic/darkpack/hk51
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "hk51"

// Sawn-off guns: cut in game and the ready-made subtypes

/obj/item/gun/ballistic/shotgun/vampire
	sawn_worn_icon_state = "pomp_sawn"

/obj/item/gun/ballistic/shotgun/vampire/sawnoff
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "pomp_sawn"

/obj/item/gun/ballistic/shotgun/vampire/doublebarrel
	sawn_worn_icon_state = "dbarrel_sawn"

/obj/item/gun/ballistic/shotgun/vamp_remington
	sawn_worn_icon_state = "1187_sawn"

/obj/item/gun/ballistic/rifle/darkpack/lever
	sawn_worn_icon_state = "lever_sawn"

/obj/item/gun/ballistic/rifle/darkpack/lever/sawnoff
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "lever_sawn"

/obj/item/gun/ballistic/automatic/darkpack/ak74
	sawn_worn_icon_state = "ak74_sawn"

// The state is set in darkpack's guns.dm: that file compiles later and would overwrite it here
/obj/item/gun/ballistic/automatic/darkpack/ak74/sawn
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'

/obj/item/gun/ballistic/automatic/darkpack/musket
	sawn_worn_icon_state = "musket_sawn"

/obj/item/gun/ballistic/automatic/darkpack/musket/sawn
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "musket_sawn"

// Darkpack drew this sprite but never connected it

/obj/item/gun/ballistic/shotgun/toy/crossbow/vampire
	worn_icon = 'modular_darkpack/modules/weapons/icons/worn_guns.dmi'
	worn_icon_state = "crossbow0"

// Melee

/obj/item/melee/vamp/brick
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_melee.dmi'
	worn_icon_state = "red_brick"

/obj/item/melee/baton/security/handtaser
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_melee.dmi'
	worn_icon_state = "handtaser"

// Every klaive uses the state named after its icon_state
/obj/item/occult_artifact/werewolf/klaive
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_melee.dmi'

// Suit storage. Keys and the lockpick subtype use the state named after their icon_state
/obj/item/vamp/keys
	worn_icon = 'modular_corvax/modules/weapons/icons/worn_keys.dmi'
