## Security fixes

Module ID: SECURITY_FIXES

### Description:

HTML escaping uses BYOND's `html_encode` at presentation boundaries. There is no generic decode-before-encode rule: diagnostic text, SQL messages, poll fields and literal entities remain ordinary text.

| Data contract | Handling |
| --- | --- |
| Individual log messages/headings, forensic records, note edit history | Encode the recorded string without decoding it. Literal `&lt;` must stay literal. Trusted log colour markup is added afterwards. |
| SQL note/message bodies | Store and edit raw text. Encode only the HTML-facing query result or notification. SQL writes, native input defaults and text logs retain the raw value. |
| Poll questions, subtitles, options and rating descriptions | Keep raw text in datums and SQL. Encode at every player/admin HTML output and form field. |
| Atom/item display names, item descriptions and photo metadata | Existing producers, including text inputs, CD labels and Paint exports, already encode these display strings. Decode immediately before encoding at the defensive HTML boundary to preserve their displayed text; never render the decoded intermediate value. |
| Persistent trophy names | The JSON saves `fish.name` and `catcher_name` in their display-encoded form. Normalize that known representation when loading. |
| Camera note title and body | Both callers already use `sanitize` before `display_note`; render those encoded values directly. Use a constant window ID, not the title. |

CD track data remains plain text for React interfaces; labels and examine output encode it separately. The database storage format for notes and polls is unchanged from upstream: no heuristic entity decoding or migration is performed.

Homepage Builder pages are sanitized with DOMPurify and rendered in a sandboxed, opaque-origin iframe. Their CSS cannot cover the game window; they cannot execute scripts, open popups, navigate links or invoke game commands. A Content Security Policy limits media to data URLs and `GLOB.safe_image_hosts`. CSS, audio and video are retained; no additional anti-screamer, animation or autoplay policy is imposed. Page IDs sent to clients are random per-round IDs, not character storage keys or ckeys.

Ticket replies require access to the ticket. Non-admin viewers do not receive staff action logs. Non-staff viewers see the public identity recorded when a staff message was sent, rather than a stealthed administrator's key.

Network device and camera operations are limited to the current network. Record access is enforced on reads and creation. Archive point transfers validate the amount and the eligible recipient. Translation submissions have a per-client cooldown.

Telecomms logging follows tgstation PR #98575. The remaining fixes are local to crimson-grid, based on master `f11135ece3b`. During upstream merges, retain output escaping and authorization checks rather than duplicate them. The geocities storage format is unchanged.

### TG Proc/File Changes:

- `code/__HELPERS/logging/mob.dm`: escape individual log message text before adding trusted presentation markup.
- `code/modules/admin/verbs/individual_logging.dm`: escape entry headings.
- `code/modules/tgui_panel/telemetry.dm`: validate identity field shape and escape administrative output.
- `code/game/machinery/telecomms/machine_interactions.dm`: validated removal and encoded logs.
- `code/controllers/subsystem/persistence/trophy_fishes.dm`: escape loaded names.
- `code/game/world.dm`: redact parsed key parameters and omit authenticated topic arguments from logs.
- `code/modules/admin/poll_management.dm`, `code/modules/mob/dead/new_player/poll.dm`: keep raw poll data and encode it in admin/player HTML views, forms and notifications.
- `code/modules/admin/sql_message_system.dm`, `code/modules/admin/topic.dm`: escape messages and historical edit output.
- `code/modules/admin/view_variables/view_variables.dm`, `code/game/atom/atom_vv.dm`, `code/modules/admin/verbs/hiddenprints.dm`: escape headings.
- `code/modules/photography/photos/photo.dm`: escape photo title/caption and correct the close-window ID.
- `code/modules/tooltip/tooltip.dm`, `code/game/objects/items.dm`: escape item tooltip text, retaining trusted force markup.
- `code/game/machinery/camera/camera_construction.dm`: fixed note window ID.
- `code/modules/tgui/tgui_window.dm`: external links restricted to HTTP(S).
- `modular_darkpack/modules/pc_network/code/cd.dm`: HTML-safe labels and examine output.
- `modular_darkpack/modules/pc_network/code/programs/paint.dm`: escape exported photo metadata.
- `modular_darkpack/modules/pc_network/code/programs/geocities.dm`: public IDs, private ckeys, approved resource hosts and input filtering.
- `modular_darkpack/modules/pc_network/code/programs/object_browser/object_browser.dm`, `security.dm`, `record_keeping.dm`: network and role checks.
- `modular_darkpack/modules/pc_network/code/programs/network_log.dm`: escape device IDs in messages.
- `modular_darkpack/modules/paths/code/thaumaturgy_archives.dm`: finite amounts and eligible human recipients.
- `modular_darkpack/modules/guestbook/code/guestbook.dm`: reject non-mob name lookups.
- `modular_corvax/modules/ticket_manager/code/help_ticket/help_ticket.dm`, `ticket_manager/manager_helpers.dm`, `ticket_manager/manager_topic.dm`: ticket access, data filtering and public staff names.
- `modular_corvax/modules/translations/code/translate_suggest_ru_names.dm`: submission cooldown.
- `tgui/packages/tgui/darkpack_interfaces/WindowsXP/PcGeocities.jsx`, `homepageDocument.ts`, `homepageDocument.test.ts`: isolated page rendering and regression checks.

### Modular Overrides:

- None. Output escaping uses the existing BYOND HTML functions; no custom helper is included.

### Defines:

- None.

### Included files that are not contained in this module:

- None.

### Credits:

- tgstation contributors: telecomms fix in PR #98575.
