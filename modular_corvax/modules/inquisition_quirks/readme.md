## Inquisition quirks

Module ID: INQUISITION_QUIRKS

### Description:

Two merits from The Hunters Hunted II for mortals, ghouls and kinfolk with a Society of Leopold job.

- **Sanctuary** (5 points): a single-use prayer that wards a doorway. Supernatural beings roll Willpower (difficulty 9) to cross it in either direction. A failure keeps them out for 30 minutes, a success lasts until the round ends.
- **Tainted Blood** (5 points): a vampire who bites the holder takes 10 brute damage, vomits and gains no blood. The holder wakes up from the bite.

Wards do not stop teleports, astral projection, other entrances or a mortal possessed by a vampire.

### Mapping:

- Doors with the `door/access/claimable` helper can be sanctified. Churches need `sanctuary_church` on their area instead.
- `sanctuary_group_entrances` makes one prayer close every street door of the area on that level.
- `sanctuary_shared_area` is for hotels, apartments and sewers, where many homes share one area. The smaller side of the door, up to 100 tiles, counts as the home.

### TG Proc/File Changes:

- `code/modules/mob/dead/new_player/new_player.dm`: `get_job_unavailable_error_message()`
- `modular_corvax/modules/jobs/code/job_character_slots.dm`: `get_character_job_unavailability()`
- `modular_darkpack/modules/blood_drinking/code/drinksomeblood.dm`: `drinksomeblood()`
- `modular_darkpack/modules/blood_drinking/code/kiss_status_effect/status_effect_kiss.dm`: `/datum/status_effect/kissed/on_remove()`
- `modular_darkpack/modules/doors/code/components/door_ownership.dm`: `award_key_prompts()`
- `modular_darkpack/modules/powers/code/discipline/protean/mist_form.dm`: `/mob/living/basic/mist/Move()`

### Modular Overrides:

- N/A

### Defines:

- `code/__DEFINES/~~~corvax/jobs.dm`: `JOB_UNAVAILABLE_INQUISITION`

### Included files that are not contained in this module:

- N/A

### Credits:

- Ward icon recoloured from `modular_darkpack/modules/vip_areas/icons/barrier.dmi`.
- Action icon recoloured from `icons/obj/service/hand_of_god_structures.dmi`.
