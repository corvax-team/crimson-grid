## Character sheets

Module ID: CHARACTER_SHEET

### Description:

Each new slot starts with its own scores. Loading a sheet keeps its saved balances, including extra points. Older sheets only recorded total freebie spending. Category refunds are inferred only if the costs match that total; the remaining points are not recalculated from scores.

A freebie debt left by an automatically removed flaw is kept across reloads. Latejoin and the roundstart ready button refuse such a sheet until the player lowers stats, removes a merit or resets stats.

Stats use category points first. Quirks and stats share the same freebie balance. Changing species, splat, clan or disciplines can remove incompatible quirks. Only the cost of the removed traits changes the balance. Removing a flaw manually requires enough unspent points to cover it. A manual stat reset starts with the default pools and keeps the selected traits.

The OOC slot selector refreshes the open sheet. Only disciplines already listed on the active sheet can be assigned dots. A zero-dot entry can represent a taught discipline. Existing disciplines and scores are not reset. No offline migration is required.

### TG Proc/File Changes:

- `code/controllers/subsystem/processing/quirks.dm`: filter duplicate and conflicting traits by name.
- `code/modules/client/preferences/middleware/quirks.dm`: validate selections before changing the balance and refresh compatibility.
- `code/modules/client/preferences.dm`: slot changes and trait validation.
- `code/modules/client/preferences_savefile.dm`: initialize new slots and restore refund categories without changing saved budgets.
- `modular_vcg/modules/lobby_join_stuff/code/change_character_slot.dm`: OOC slot selection.
- `modular_darkpack/modules/powers/code/discipline_pref_middleware.dm`: active sheet check.
- `modular_darkpack/modules/storyteller_stats/code/stat_pref_middleware.dm` and `_st_stats.dm`: purchases, refunds and resets.
- `modular_darkpack/modules/storyteller_stats/code/mob_affecting_adjustments/mob_procs.dm`: copy preferences to the live body.
- `code/modules/lobby_menu/lobby_menu.dm` and `code/modules/mob/dead/new_player/latejoin_menu.dm`: shared freebie debt check.
- `tgstation.dme`: module includes.

### Modular Overrides:

- `code/character_sheet.dm`: slot checks, category spending and freebie balance.
- `code/stat_copy.dm`: live stat copies, including the morality path.

### Defines:

N/A

### Included files that are not contained in this module:

N/A

### Credits:

Corvax. Quirk compatibility and selection changes adapted from the Numina branch.
