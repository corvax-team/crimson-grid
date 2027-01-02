## Masquerade

Module ID: MASQUERADE_BREACHES, SURVEILLANCE_LOG

### Description:

Corvax changes to who witnesses a Masquerade breach and how a breach ends (`code/breach_tracking.dm`, `code/player_witness.dm`, `code/ert_deployment.dm`), and to the surveillance machine in the police station.

#### Surveillance machine

- Logs phone calls and what cameras film (`code/surveillance.dm`). A line that gives away a supernatural speaker records a breach with the machine as its witness; erasing the line ends the breach. Cameras record no breach of their own, so without a machine they catch nobody.
- The window (`code/surveillance_log.dm`, `SurveillanceMachine.tsx`) lists conversations and camera records, searches by phone number, prints and erases. It is sent only when the log changes.
- A record is one conversation or one camera line. Erasing takes 6 seconds a record, less half a second for each point of Technology and Intelligence, 2 at least. Records go one at a time; leaving the window stops the job and what is erased stays erased.

#### FBI program

- `/obj/machinery/computer/pc/fbi` shows the same log in the Digital Storm program. It prints only on a working printer in the same area.
- `/obj/machinery/pc_printer/fbi` is off the public network, which would send it the whole city's print jobs.

### TG Proc/File Changes:

- `modular_darkpack/modules/masquerade/code/logging_machine.dm`: the click handlers and the printing and clearing procs are gone, hints name the window (SURVEILLANCE_LOG)
- `modular_darkpack/modules/masquerade/code/word_checker.dm`: calls are logged by call state and name the phone; the unused `handle_hearing()` is gone (SURVEILLANCE_LOG)
- `modular_darkpack/modules/phones/code/phone_procs.dm`: hanging up ends the logged conversation (SURVEILLANCE_LOG)
- `modular_darkpack/master_files/code/game/machinery/camera/camera.dm`: cameras report to the machine (MASQUERADE_BREACHES)
- `modular_darkpack/modules/masquerade/code/components/violation_observer.dm`: observers are told the reason (MASQUERADE_BREACHES)
- `_maps/map_files/Vampire/oakland/bomby_oakland.dmm`, `_maps/map_files/Vampire/san_fangsisco/sanfangsisco.dmm`: the computer of the FBI office is `/obj/machinery/computer/pc/fbi`, a printer by it

### Modular Overrides:

- N/A

### Defines:

- `code/surveillance_log.dm`: `SURVEILLANCE_*`

### Included files that are not contained in this module:

- `tgui/packages/tgui/darkpack_interfaces/SurveillanceMachine.tsx`
- `tgui/packages/tgui/darkpack_interfaces/WindowsXP/PcWiretap.tsx`, and marked lines in `index.jsx`

### Credits:

- Corvax team
