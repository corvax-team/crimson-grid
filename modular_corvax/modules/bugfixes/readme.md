## Bugfixes

Module ID: ATM_PIN, ROULETTE_CARDS, VITAE_FEEDING_LOCK, SAFE_IMAGE_URLS, ZULO_NONLETHALS (plus untagged one-line fixes listed below)

### Description:

Small fixes to upstream behaviour. Each fix is listed with what it changes.

- **ATM_PIN.** Players can open devtools in any tgui window themselves (`.winset "browser-options=+devtools"`) and send any `act` they like, so the server has to do every check.
  - ATM: `ui_data` sends the balance and holder only after login, and never sends the PIN or account id. `withdraw`, `change_pin` and `deposit` require `logged_in`. A new PIN has to be exactly 4 digits. After 3 wrong PINs the card is pushed back out and has to be swiped again.
  - Vault door: `ui_data` no longer sends `pincode`. After 3 wrong codes the keypad ignores input for 30 seconds.
- **ROULETTE_CARDS.** The tg roulette took `GetID()`, which is null for darkpack debit cards, so nobody could register it or play. It now takes debit cards (`GetCreditCard()`). Registering an owner asks for the PIN. A bet asks for the PIN the same way shops do (`check_pin`). Winnings are paid in dollar stacks instead of poker chips, which have no value here. The state is checked again after the PIN prompt. Slot machines had the same `GetID()` problem with their owner card; they now take debit cards too, and registering an owner asks for the PIN.
- **SAFE_IMAGE_URLS.** Any image link one player sets and another player's client loads hands the viewer's IP to whoever runs that host.
  - Headshot links were checked only for an allowed host name somewhere after `https://`. `https://i.gyazo.com.evil.example/…` and `https://toyhou.se@evil.example/…` both passed, and everyone who opened the examine panel loaded the image from the attacker's server.
  - The phone action `set_background` stored any string with no check. The donator-only custom wallpaper also took any URL. Whoever opened that phone later loaded the image from the attacker's server.
  - `is_safe_image_url()` now accepts only `https://<allowed host>/<path>.<jpg|jpeg|png|webp>`: the exact host, no userinfo, query or quotes.
  - It is applied when a headshot or custom wallpaper is set. The examine panel and the admin preference editor also apply it when they send a headshot, so links saved earlier are dropped.
  - `set_background` accepts only the stock `BG_<n>` keys.
- **VITAE_FEEDING_LOCK.** While one Kindred is feeding a mob vitae (either "Напоить кровью" or "Обучить Дисциплине"), that mob gets `/datum/status_effect/receiving_vitae`. Any other Kindred is refused until the feeding ends. The effect expires on its own one second after the do_after window, so a feeder who disappears cannot block the target. `send_ghoul_vitae_consumption_message()` no longer runtimes on mindless ghouls.
- **Conjured flames** (`/obj/item/lighter/conjured/flame`, Lure of Flames 1 and 2) start lit. Because of that `set_lit()` never runs, and their `heat` stayed 0, so they could not light cigarettes or anything else. They now have lighter heat.
- **Putrefaction** (Thanatosis 2) rolled 1 die: its roll subtype was declared as `/datum/storyteller_roll/putrefaction/putrefaction_roll`, while the power creates `/datum/storyteller_roll/putrefaction`, which had no stats. It now rolls Dexterity + Medicine.
- **Headshots.** The examine panel hid headshots of anyone who was not a Patreon/Twitch donator of the upstream server, and the preference warned about it. Both gates are removed, so headshots show for everyone. Without a database every client counts as a donator, which is why this never showed up locally.
- **ZULO_NONLETHALS.** Zulo form gets `TRAIT_TASER_PEPPER_IMMUNE`. With it the taser's electrodes do not catch (`/datum/status_effect/tased` fails to apply), the hand taser neither stuns nor drains stamina, and pepper spray counts as blocked (`is_pepper_proof()`). Other stun batons are unchanged: Zulo already has `TRAIT_BATON_RESISTANCE`, which only removes their knockdown.

### TG Proc/File Changes:

- `modular_darkpack/modules/economy/code/atm.dm`: vars, `item_interaction`, `ui_data`, `ui_act` (ATM_PIN)
- `modular_darkpack/modules/vaults/code/vaultdoors.dm`: vars, `ui_data` removed, `ui_act` (ATM_PIN)
- `code/game/machinery/roulette_machine.dm`: `var/my_card`, `ui_data`, `ui_act` (unbolting needs the owner card in hand), `item_interaction`, `dispense_prize` (ROULETTE_CARDS)
- `code/game/machinery/slotmachine.dm`: `item_interaction` (ROULETTE_CARDS)
- `modular_darkpack/modules/flavor_text/code/preferences.dm`: `/datum/preference/text/headshot/is_valid` (SAFE_IMAGE_URLS)
- `modular_darkpack/modules/flavor_text/code/examine.dm`: `/datum/examine_panel/ui_data` (SAFE_IMAGE_URLS)
- `modular_darkpack/modules/powers/code/admin_preference_editor.dm`: `ui_data` (SAFE_IMAGE_URLS)
- `modular_darkpack/modules/phones/code/_phone.dm`: `ui_act` `custom_background`, `set_background` (SAFE_IMAGE_URLS)
- `modular_darkpack/modules/powers/code/discipline/vicissitude/zulo.dm`: `inherent_traits` (ZULO_NONLETHALS)
- `code/__DEFINES/~~~corvax/traits/declarations.dm`, `code/_globalvars/traits/_traits.dm`, `code/_globalvars/traits/admin_tooling.dm`: `TRAIT_TASER_PEPPER_IMMUNE` (ZULO_NONLETHALS)
- `modular_darkpack/modules/vampire_the_masquerade/code/kindred/give_vitae.dm`: `Activate`, `teach_discipline` (VITAE_FEEDING_LOCK)
- `modular_darkpack/modules/vitae/code/ghouling.dm`: `send_ghoul_vitae_consumption_message` (VITAE_FEEDING_LOCK)
- `modular_darkpack/modules/powers/code/discipline/thanatosis/thanatosis.dm`: `/datum/storyteller_roll/putrefaction` path
- `modular_vcg/modules/donator/code/prefs_and_client.dm`: removed `/datum/preference/text/headshot/is_valid` and `/datum/examine_panel/ui_data` overrides
- `tgui/packages/tgui/darkpack_interfaces/Atm/types.ts`, `tgui/packages/tgui/interfaces/VaultDoor.jsx`: dropped the fields the server no longer sends

### Modular Overrides:

- `code/conjured_flame_heat.dm`: `/obj/item/lighter/conjured/flame` `heat`
- `code/vitae_feeding_lock.dm`: `/datum/status_effect/receiving_vitae`, `/datum/action/cooldown/mob_cooldown/give_vitae/proc/claim_vitae_target`, `release_vitae_target`
- `code/safe_image_urls.dm`: `GLOB.safe_image_hosts` (Gyazo, Imgur `i.imgur.com`, Catbox, Imgbox, Postimages, toyhou.se, file.garden, file.house), `/proc/is_safe_image_url`
- `code/zulo_nonlethals.dm`: `/datum/status_effect/tased/on_apply`, `/obj/item/melee/baton/security/handtaser/baton_effect`, `get_stun_description`, `/mob/living/carbon/human/is_pepper_proof`

### Defines:

- N/A

### Included files that are not contained in this module:

- N/A

### Credits:

- Corvax team
