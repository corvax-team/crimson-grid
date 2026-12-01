## Umbra falls

Module ID: UMBRA

### Description:

`/turf/open/umbra` drops movables to the level below; a fall counts as 100 levels. After landing, every living mob that fell (including buckled mobs and car riders) takes `fall_body_damage` (200) brute to the chest, above the 180 defibrillator limit, then rolls one die at difficulty 3 (`/datum/storyteller_roll/umbra_fall`, shown to the roller):

- mortals: death on a success, a gib on a failure or botch (20%);
- Kindred: torpor on a success, `death()` on a failure or botch (elders over 200 years turn to ash). Their body damage is capped so the landing alone never crosses the Final Death threshold.

Mobs already dead or in torpor are skipped. Cars are anchored, so they fall with `force = TRUE`.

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
