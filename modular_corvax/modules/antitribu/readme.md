## Antitribu

Module ID: ANTITRIBU

### Description:

Antitribu bloodlines from V20 p.458-466. Each one is a subtype of its clan and inherits everything except clan keys. Do not change `name` of a released bloodline: saves store it.

- `base_clan` makes quirks, blood texts and `disallowed_clans` of jobs treat an antitribu as its clan. `allowed_clans` of jobs compares the exact ID.
- `menu_group` puts a clan on the antitribu tab of the clan picker.
- Banu Haqim antitribu get addicted to vitae instead of the Tremere curse (`vitae_addiction.dm`).
- Ventrue antitribu and City Gangrel are upstream bloodlines, this module only adjusts them.

### TG Proc/File Changes:

- `modular_darkpack/master_files/code/modules/client/preferences_savefile.dm`: `proc/load_preferences`
- `modular_darkpack/modules/blood_drinking/code/drinksomeblood.dm`: `proc/drinksomeblood`
- `modular_darkpack/modules/jobs/code/`: `allowed_clans` of the Sabbat jobs, `primogens/lasombra.dm`, `tower_employee.dm`, `miscelllaneous/priest.dm`
- `modular_darkpack/modules/merits_flaws/code/_darkpack_quirk.dm`: `proc/is_clan_appropriate`
- `modular_darkpack/modules/paths/code/occult_research.dm`: `proc/process_blood_collection`
- `modular_darkpack/modules/powers/code/discipline/daimonion/daimonion.dm`: `proc/baali_get_stolen_disciplines`
- `modular_darkpack/modules/powers/code/discipline/dementation.dm`: clan insight message
- `modular_darkpack/modules/ritual_thaumaturgy/rituals/bloodwalk.dm`: `proc/complete`
- `modular_darkpack/modules/vampire_the_masquerade/code/vampire_clan/clan_pref.dm`: `proc/icon_for`
- `modular_darkpack/modules/vampire_the_masquerade/code/vampire_clan/clans/ventrue.dm`: antitribu enabled again
- `tgui/packages/tgui/interfaces/PreferencesMenu/`: `MainPage.tsx`, `base.tsx`

### Modular Overrides:

- N/A

### Defines:

- `code/__DEFINES/~~~corvax/signals_kindred.dm`: `COMSIG_KINDRED_DRANK_VITAE`
- `code/__DEFINES/~~~corvax/vampire_clan.dm`: `VAMPIRE_CLAN_*`

### Included files that are not contained in this module:

- `tgui/packages/tgui/corvax/ChoiceGroups.tsx`

### Credits:

- Icons drawn after the White Wolf antitribu symbols, ring from upstream's `ventrue_antitribu`.
- `vitae_addiction.dmi`: frame from upstream's `screen_alert.dmi`.
