## Paraplegic flaw

Module ID: PARAPLEGIC

### Description:

Enables the tg `/datum/quirk/paraplegic` for mortals only. Ghouls, kinfolk, Kindred and shapeshifters cannot take it. The flaw gives 9 points (12 in tg) and a free wheelchair. The player can choose to have no legs at all.

It cannot be combined with Lame, which would give points for a leg that does not work anyway.

A mortal who is Embraced or ghouled during the round stays paralysed.

### TG Proc/File Changes:

- `code/controllers/subsystem/processing/quirks.dm`: `GLOB.quirk_blacklist`

### Modular Overrides:

- N/A

### Defines:

- N/A

### Included files that are not contained in this module:

- `code/datums/quirks/negative_quirks/paraplegic.dm`: the quirk itself, unchanged.
- `code/modules/client/preferences/paraplegic.dm`: the legs preference, unchanged.

### Credits:

- tgstation for the quirk.
