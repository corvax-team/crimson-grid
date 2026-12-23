## Inquisition quirks

Module ID: INQUISITION_QUIRKS

### Description:

Merits and flaws from The Hunters Hunted II for members of the Society of Leopold.

`/datum/quirk/darkpack/inquisition` allows mortals, ghouls and kinfolk. The job must belong to the Society and allow the character's splat. Only Novice currently accepts ghouls and kinfolk. Both merits stop working if the holder gains a full splat, even if a half splat remains.

**Tainted Blood** (3 points, 5 in the book, because a bite puts the victim to sleep here) poisons Kindred who bite the holder directly. A completed sip costs the victim one blood point and the usual blood volume. Losing the last point is still fatal. The vampire takes 10 brute damage, vomits and must bite again. The rejected sip gives no blood, healing, reagents or feeding mood bonus. It does not stack with Ventrue rejection.

**Sanctuary** (5 points) gives one single-use action that closes a doorway with a ward.

- The action is aimed like a Discipline: press the button, click a visible door one tile away (including diagonals), right click to cancel targeting. The caster prays for 10 seconds without moving, with the progress bar above their head.
- A single bell toll sounds near the caster at the start of the prayer and rings out for six seconds.
- Wards block both entry and exit. The same roll covers both directions, regardless of where the caster stood.
- Whoever controls the body must hold a Society job, so a vampire possessing an inquisitor cannot use the action.
- Only after the prayer finishes, check for living players outside the Society. A member who gained a full splat counts as an outsider. A single outsider prevents placement without spending the merit. Hidden, unconscious and disconnected players count, including those inside containers. Ordinary NPCs, ghosts and corpses do not.
- Allowed places:
  - the old church, `/area/vtm/interior/oldchurch`. A prayer at any street door closes all street doors on that level. An inner door is closed alone;
  - the underground church, `/area/vtm/interior/house/sanfran/ut_3`, one door;
  - any door with a claimable key (`/obj/effect/mapping_helpers/door/access/claimable`), hotel rooms and apartments included, if nobody has taken the key or if a member of the Society of Leopold did.
- The wards are on the turfs, so they still work when a door is broken.
- A supernatural being who walks into a ward rolls permanent Willpower, difficulty 9. Only the roller sees the dice. The result counts for the whole `/datum/sanctuary`, so all doors of the church share it. Success opens the sanctuary for them until the round ends. A failure or a botch keeps them out for 30 minutes, then they can roll again.
- Bumping into a closed door is not an attempt to enter.
- Every being with a splat counts, ghouls and kinfolk included, as well as shapeshifted forms and the Animalism rat. Corpses do not.
- Ghouls and kinfolk with a Society of Leopold job enter freely, because novices can be either. They cannot bring others in.
- Riders and people in closets are checked too. A mortal of the Inquisition can pull or carry anyone in.
- Ghosts always see the ward, and an admin ghost sees the creator on examine. The creator, every member of the Society of Leopold and everyone who tried to enter see it as well.
- Each prayer that succeeds creates one entry in the admin log with the creator's key, character name and all newly warded locations. The admin chat has a jump link for each location. Each roll is logged separately.
- One sanctuary per ckey. Sanctifying again after rejoining removes the old one.
- A home stays a sanctuary if a stranger takes the key later.

Not covered: other entrances of the same building, teleports, mobs that phase through walls, and a mortal body possessed by a vampire.

### Mapping sanctuary boundaries

- Give each building its own area instance. The check covers all floors of that area. Set `sanctuary_church` on church areas and `sanctuary_group_entrances` to link their street doors on the same level. The underground chapel has its own area.
- Hotels, apartments and sewers use `sanctuary_shared_area`. Other shared area types can opt in. No door markers are needed beyond the existing claimable key helper.
- At map load each claimable door in a shared area checks two opposite sides. The smaller side must be the private room, connected by cardinal steps within that area, with the entrance as its only link to the corridor. Internal doors and furniture do not split it. Each search keeps at most 100 tiles, excluding the entrance.
- The door caches the smaller room and its threshold. Equal sides, connected sides, two oversized spaces or unclear entrances use the whole area. Taking a key, moving through the door or praying never recalculates the floor plan. Later changes to walls do not change the footprint.

The job check comes from the `numina-review` branch. When that branch is merged, remove its copies of `/datum/quirk/darkpack/inquisition`, `numina_inquisition_job()`, `slot_has_inquisition_quirk()` and `JOB_UNAVAILABLE_INQUISITION`, and add the Numina class checks to the base type here.

### TG Proc/File Changes:

- `code/modules/mob/dead/new_player/new_player.dm`: `get_job_unavailable_error_message()` - job message.
- `modular_corvax/modules/jobs/code/job_character_slots.dm`: `get_character_job_unavailability()` - job check.
- `modular_darkpack/modules/blood_drinking/code/drinksomeblood.dm`: `drinksomeblood()` - reject tainted blood after a completed sip.
- `modular_darkpack/modules/doors/code/components/door_ownership.dm`: `award_key_prompts()` - remembers who claimed the door.
- `modular_darkpack/modules/powers/code/discipline/protean/mist_form.dm`: `/mob/living/basic/mist/Move()` - the mist moves itself through doors and must ask the ward first.

### Modular Overrides:

- N/A

### Defines:

- `code/__DEFINES/~~~corvax/jobs.dm`: `JOB_UNAVAILABLE_INQUISITION`.

### Included files that are not contained in this module:

- N/A

### Credits:

- Ward icon recoloured from `modular_darkpack/modules/vip_areas/icons/barrier.dmi`.
- Action icon recoloured from the `ward` state of `icons/obj/service/hand_of_god_structures.dmi`.
- Sanctuary bell generated with ElevenLabs and processed with chapel reverb.
