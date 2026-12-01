## Umbra falls

Module ID: UMBRA

### Description:

`/turf/open/umbra` drops movables to the level below; a fall counts as 100 levels. After landing, every living mob that fell (including buckled mobs and car riders) gets:

- mortals: death, or a gib with `fall_obliteration_chance` (25%);
- Kindred: torpor, or `death()` with the same chance (elders over 200 years turn to ash).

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
