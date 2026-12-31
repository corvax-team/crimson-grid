## RED News van

Module ID: RED_NEWS_VAN

### Description:

Adds `/obj/darkpack_car/track/red_news`, the broadcast van of the RED News TV channel. It is a `/obj/darkpack_car/track` subtype with the seats of the other trucks, the trunk of the ambulance (`/datum/storage/car/van`) and the `LOCKACCESS_RED_NEWS` lock, so the keys reporters already spawn with (`/obj/item/vamp/keys/red_news`) open it.

The sprite is its own 96x96 file with 8 directions, drawn in the palette of `modular_darkpack/modules/cars/icons/cars.dmi`. It is kept out of `cars.dmi` to avoid conflicts with upstream. The `empty` state is required: `/obj/darkpack_car/Initialize()` draws the body as an overlay and switches `icon_state` to `empty`.

#### Surveillance van

`/obj/darkpack_car/track/red_news/surveillance` looks and is named the same from outside. It opens with `LOCKACCESS_FEDERAL` keys, has lockpick difficulty 9, twice the integrity of other cars (800) and `reinforced_lock`, so hitting it never opens the lock.

Passengers get the "Прослушка" button. The window needs Technology 3 and is checked on the server; everyone inside hears the result. Only one mode works at a time, both work on the move, and both stop when the van is empty or broken.

- **Calls**: the scan lists calls (`number <-> number`) with at least one phone within 30 tiles, on any floor. The fifth city level of the map file holds places outside the city, so it is reached only from that same level. The van hears a line at the moment the other phone receives it, so it follows any delay, distortion or hold of the call itself, and shows the phone's number as the speaker. The van scans at most once a second, whoever asks and however. The tap is checked every second and drops when the call ends or both phones leave the range. It adds no Masquerade breach: the phones already report to the surveillance machine.
- **Microphone**: a beam 15 tiles long and 3 wide in one of 8 map directions, through walls, on the van's own level. It does not turn with the van. Letters lost: none up to 7 tiles, then evenly more, from about 4% at 8 to 35% at 15. Whispers follow the same rule. Speakers are shown as a man or woman with a number; the number belongs to the voice (`override_voice` or `real_name`), so disguises fool it.
- **Records**: the van writes down every line it plays, with the city time and the same speaker names and lost letters the listeners get. A new record starts with the first line after a tap or microphone turn, and again when a sheet reaches `MAX_PAPER_LENGTH`. A microphone record is named after the direction and the area the van was in when the microphone was pointed. The last 20 records are kept, in memory only. The "Записи" tab shows the text of the chosen record; the choice is shared by everyone at the equipment. The operator prints the open record as a paper into a free hand, at most every 5 seconds; the record stays. As with the tape recorder, lines are written down in plain text whatever the language. The printer is heard only inside.

Both use the van as the speaker in `Hear()`, so the runechat and the name do not give the real speaker away. Text-to-speech uses the real speaker's voice with the radio effect.

### TG Proc/File Changes:

- `code/modules/mob/living/living_say.dm`: `/mob/living/send_speech()` sends `COMSIG_GLOB_LIVING_SPEECH`.
- `code/game/machinery/telecomms/broadcasting.dm`: `/datum/signal/subspace/vocal/broadcast()` sends `COMSIG_RADIO_LINE_DELIVERED`.
- `modular_darkpack/modules/cars/code/car.dm`: `/obj/darkpack_car/attackby()` respects `reinforced_lock`.

### Modular Overrides:

- `code/surveillance_van.dm`: `/obj/darkpack_car/var/reinforced_lock`.

### Defines:

- `code/__DEFINES/~~~corvax/surveillance_van.dm`: `COMSIG_GLOB_LIVING_SPEECH`, `COMSIG_RADIO_LINE_DELIVERED`
- `code/surveillance_van.dm`: `SURVEILLANCE_*`

### Included files that are not contained in this module:

- `modular_corvax/modules/translations/public/ru_names/RED_News_van.toml`: Russian name of the van.
- `tgui/packages/tgui/interfaces/SurveillanceVan.tsx`: window of the surveillance equipment.

### Credits:

- Crimson Grid Corvax
