## Umbra falls

Module ID: UMBRA

### Description:

`/turf/open/umbra` (the void around the Umbra towers) lets movables fall to the level below. A fall counts as 100 levels.

The fall damage goes into the legs and is capped by limb damage, so on its own it only broke legs. After landing, every living mob that went down is handled like this: the mob itself, whatever it was buckled to, and anyone riding inside (car passengers).

- A mortal (anyone who is not Kindred) dies. With `fall_obliteration_chance` (25%) the mortal is gibbed instead.
- A Kindred falls into torpor (`DAMAGE_TRAIT`). With the same 25% chance it meets Final Death through `death()`, so the usual age rules apply: elders over 200 years turn to ash, younger ones leave a decayed or normal corpse.
- Mobs already dead or in torpor are skipped, so stacked umbra levels do not roll twice.

Cars (`/obj/darkpack_car`) are anchored, so they never passed `can_z_move()` and drove over the void. They now fall with `force = TRUE`, and their riders get the outcome above.

### TG Proc/File Changes:

- N/A

### Modular Overrides:

- `code/umbra.dm`: `/turf/open/umbra/zPassIn`, `zPassOut`, `Enter`, `Entered`, `initialize_occupant`, `zFall`

### Defines:

- N/A

### Included files that are not contained in this module:

- N/A

### Credits:

- Corvax team
