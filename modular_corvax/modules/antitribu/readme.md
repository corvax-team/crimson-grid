## Antitribu

Module ID: ANTITRIBU

### Description:

Bloodlines from V20 p.458-463: Assamite (Banu Haqim), Brujah, Malkavian, Nosferatu, Toreador and Ventrue antitribu of the Sabbat, and the Serpents of the Light (antitribu of the Followers of Set). Also Lasombra antitribu (V20 p.466), who oppose the Sabbat.

Each one is a subtype of its clan, so `is_clan()`, traits, Disciplines, the clan flaw, the clan body and `roleplay_level` come from the parent. Clan keys are removed.

- Ventrue antitribu is upstream code (`ventrue.dm`), including its icon. This module only sets its `base_clan`.
- The others live in `code/clans.dm` and use `icons/antitribu_clans_ring.dmi`.
- City Gangrel are an upstream bloodline from the same section of the book (V20 p.462-463). This module only gives them our icon and the antitribu tab; the save key, ID, Disciplines and jobs are upstream's. Our icon state is named `city_gangrel` to match upstream's `icon`.
- Banu Haqim antitribu are immune to the Tremere curse. `code/vitae_addiction.dm` holds their flaw: feeding on a Kindred can make them an addict (V20 p.458-459). Only blood drunk with a bite counts, same as the curse of the clan.
- Malkavian antitribu differ from Malkavians only in name, icon, keys and jobs: the Disciplines are the same in the book (V20 p.65, p.460). Regular Malkavians keep their Sabbat jobs, so old characters are not affected.
- Serpents of the Light know French on top of the Arabic of the clan: they come from Haiti (V20 p.463).
- Lasombra antitribu also join the faction of the Lasombra clan ID, so that shadow summons do not attack them.
- `name` is the key stored in character saves. Do not rename a released bloodline.

The clan picker in the character menu shows them on their own tab: `menu_group` of the clan, sent as `groups` by `code/clan_groups.dm` and drawn by `tgui/packages/tgui/corvax/ChoiceGroups.tsx`. A search looks through all tabs. Icons of a picker with tabs are as large as in the button of the chosen clan (scale 1.3, other pickers use 0.8).

Code that compares clan IDs does not see the parent clan. `base_clan` covers that:

- Quirk clan lists count an antitribu as its clan (`is_in_clan_list()`).
- Blood shows the parent clan, so it does not give away a Sabbat member: Ventrue blood sense, the blood walk ritual, occult research. The ritual now finds the clan by name, which also fixes clans whose name differs from their ID (City Gangrel, Banu Haqim Warrior and others).
- A job closed to a clan is closed to its antitribu too (`disallowed_clans`, for example the Red News reporter for Nosferatu).
- `allowed_clans` of a job compares the exact ID on purpose. Antitribu may take the three Sabbat jobs and jobs with no clan list; Camarilla and Anarch jobs stay closed. Lasombra antitribu are the opposite: no Sabbat jobs, but Priest, Tower Employee (V20 p.466: some are protected by the Camarilla) and Primogen Lasombra (that job is currently disabled by its `job_flags`).

Owner decisions that differ from the book:

- Toreador antitribu keep the build's Toreador flaw (double Humanity change), not the urge to cause pain (V20 p.462).
- Ventrue antitribu keep the build's blood quality rule, not a chosen kind of prey (V20 p.57).
- Banu Haqim antitribu addicts roll when they start to drink from a Kindred, not each time one is near (V20 p.459). The addiction lasts until the end of the round.
- Tremere antitribu are not in the game: they burned before the time of the setting (V20 p.462).
- Nosferatu antitribu do not have their Appearance set to zero (V20 p.67), same as the clan.

`icons/antitribu_clans_ring.dmi` also holds icons for bloodlines that are not in the game.

### TG Proc/File Changes:

- `modular_darkpack/master_files/code/modules/client/preferences_savefile.dm`: `proc/load_preferences`; saves made while Ventrue antitribu was disabled hold a null whitelist key, which now gets its default again
- `modular_darkpack/modules/blood_drinking/code/drinksomeblood.dm`: `proc/drinksomeblood` sends `COMSIG_KINDRED_DRANK_VITAE`
- `modular_darkpack/modules/jobs/code/camarilla/primogens/lasombra.dm`, `camarilla/tower_employee.dm`, `miscelllaneous/priest.dm`: `allowed_clans`
- `modular_darkpack/modules/jobs/code/sabbat/ductus.dm`, `pack.dm`, `priest.dm`: `allowed_clans`
- `modular_darkpack/modules/merits_flaws/code/_darkpack_quirk.dm`: `proc/is_clan_appropriate`
- `modular_darkpack/modules/paths/code/occult_research.dm`: blood collection message
- `modular_darkpack/modules/powers/code/discipline/daimonion/daimonion.dm`: `proc/baali_get_stolen_disciplines` counts the signature Discipline of the parent clan as the antitribu's own
- `modular_darkpack/modules/powers/code/discipline/dementation.dm`: the clan insight message shows the Russian clan name; reading a mind does reveal an antitribu, unlike reading blood
- `modular_darkpack/modules/ritual_thaumaturgy/rituals/bloodwalk.dm`: `proc/complete`
- `modular_darkpack/modules/vampire_the_masquerade/code/vampire_clan/clan_pref.dm`: `proc/icon_for`
- `modular_darkpack/modules/vampire_the_masquerade/code/vampire_clan/clans/ventrue.dm`: the upstream antitribu block is enabled again; on a conflict take upstream's version and keep `ru_name`, the translated `desc` and our `roleplay_level` (same as Ventrue)

### Modular Overrides:

- `modular_corvax/modules/antitribu/code/clan_groups.dm`: `/datum/preference/choiced/subsplat/vampire_clan/compile_constant_data()`
- `modular_corvax/modules/jobs/code/job_character_slots.dm`: the `disallowed_clans` check
- `modular_corvax/modules/splats/code/examine_text.dm`: `proc/get_ventrue_blood_sense_text`

### TGUI:

- `tgui/packages/tgui/corvax/ChoiceGroups.tsx`
- `tgui/packages/tgui/interfaces/PreferencesMenu/CharacterPreferences/MainPage.tsx`: `ChoicedSelection()`
- `tgui/packages/tgui/interfaces/PreferencesMenu/preferences/features/base.tsx`: `FeatureChoicedServerData`

### Defines:

- `code/__DEFINES/~~~corvax/signals_kindred.dm`: `COMSIG_KINDRED_DRANK_VITAE`
- `code/__DEFINES/~~~corvax/vampire_clan.dm`: `VAMPIRE_CLAN_BANU_HAQIM_ANTITRIBU`, `VAMPIRE_CLAN_LASOMBRA_ANTITRIBU`, `VAMPIRE_CLAN_BRUJAH_ANTITRIBU`, `VAMPIRE_CLAN_MALKAVIAN_ANTITRIBU`, `VAMPIRE_CLAN_NOSFERATU_ANTITRIBU`, `VAMPIRE_CLAN_SERPENTS_OF_THE_LIGHT`, `VAMPIRE_CLAN_TOREADOR_ANTITRIBU`

### Included files that are not contained in this module:

- N/A

### Credits:

- Icons drawn after the White Wolf antitribu symbols; the ring is taken from upstream's `ventrue_antitribu` icon.
