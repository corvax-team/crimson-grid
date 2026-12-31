## Cars

Module ID: CAR_FAULTS, CAR_CRATES, CAR_CRASHES

### Description:

Broken car parts, their repair, fuel use, crate transport, crash damage and hover tips for `/obj/darkpack_car`.

**Faults** are `/datum/car_fault` datums in the car's `faults` list, one of each type. Any code can break a car with `car.add_fault(type)` and look for a fault with `car.get_fault(type)`. Deleting the fault repairs it. A stopped car keeps rolling and can still steer and brake.

| Fault | Effect | Caused by | Repair |
|---|---|---|---|
| `ignition` | Engine stops and will not start | Light EMP | None, gone after 1 minute. A repeat restarts the timer |
| `control_unit` | Engine stops and will not start, headlights are dead | Heavy EMP | Screwdriver, 15 seconds, Intelligence + Technology, difficulty 6. Can be retried |
| `fuel_line` | Loses 5 fuel per second with the engine on, 1 with it off, plus 20 for each gasoline puddle it leaves | Wirecutters, 8 seconds on a parked car | One piece of duct tape, 10 seconds minus 1.5 per dot of Drive |

Tools work outside combat mode. In combat mode they hit the car as before.

**Fuel.** A running engine uses 0.05 per second plus 0.002 per pixel driven, so a full tank of 1000 lasts more than 10000 tiles at normal driving speed.

**Crates.** `/obj/structure/closet/crate` can be dragged onto a car, 4 seconds per crate. The limit is `crate_capacity` on the car's trunk type, apart from the item slots: 4 for `/datum/storage/car/truck`, 2 for `/datum/storage/car/van`, 0 for the rest. A new car with one of these trunks carries crates without more code. The trunk must be unlocked and the car stopped. Crates that are open, anchored or hold any `/mob/living`, dead or alive, are refused. Alt-click unloads a crate onto the user's own tile, which must be free. A destroyed car drops its crates.

**Crashes.** Crash strength is the speed towards the obstacle divided by 8: 16, 32 and 48 at full speed in gears 1, 2 and 3. Between two cars it is the closing speed divided by 16, and both cars take it once. Everyone inside takes the same damage, minus 8% per dot of the driver's Drive. The car takes the strength divided by `1 + Drive / 2`.

| Hit | People inside, by gear | Car |
|---|---|---|
| Wall, car, huge mob | 16 / 32 / 72 | Full |
| Large mob (werewolf, bear) | 8 / 16 / 24 | Full |
| Person | 0 / 10 / 24 | Full |
| Small animal | 0 | A quarter |

The mob that was hit still takes double strength. Vehicles that throw riders out (`eject_speed_threshold`, the scooter) keep the old rule: full damage by their own speed, no help from Drive. A scooter damages a car it hits, but not the people in it.

**Hover tips.** Pointing at a car shows what a click does with the item in the active hand. Any keys show the lock actions, whether they fit or not, and repair tools show their action whether anything is broken or not, so hovering gives nothing away. No tips from inside the car.

**Paint.** Spray paint on a car survives rain and water. Scrubbing (`CLEAN_TYPE_HARD_DECAL`, such as soap or a mop) still takes it off.

**Fixes.** Repairing a car above 25% integrity clears `broken`, which upstream never did. Damage turns the headlights off with `set_headlight_on(FALSE)`. The upstream `set_light(0)` zeroed `light_range` for good and caused a runtime.

On a merge conflict in an upstream file below, take the upstream side and re-apply the marked lines.

### TG Proc/File Changes:

- `modular_darkpack/modules/cars/code/car.dm`: `item_interaction`, `try_refuel`, `try_repair`, `click_alt`, `examine`, `take_damage`, `atom_break`, `Bump`, `process`, `start_engine`
- `modular_darkpack/modules/cars/code/car_actions.dm`: `/datum/action/darkpack_car/headlight/Trigger`, `/datum/action/darkpack_car/engine/Trigger`

### Modular Overrides:

- `car.dm`: `/obj/darkpack_car/Destroy`, `examine`, `emp_act`, `add_atom_colour`, `wash`, `atom_fix`
- `car_crates.dm`: `/obj/darkpack_car/mouse_drop_receive`, `crate_capacity` on `/datum/storage/car`
- `car_repair.dm`: `/obj/darkpack_car/wirecutter_act`, `screwdriver_act`
- `screentips.dm`: `/obj/darkpack_car/Initialize`, `add_context`

### Defines:

- N/A

### Included files that are not contained in this module:

- N/A

### Credits:

Corvax
