## Economy

Module ID: ECONOMY

### Description:

Pawnshop and black market economy: payout formula, city-wide demand per category, sale prices, and which items can be sold.

**Payout.** One sale pays `cost * clamp(0.4 + 0.15 * successes, 0.25, 1) * demand` per unit (a stack sells per sheet). Successes come from the Charisma + Finance roll, difficulty 6, as before. The old formula paid `cost * successes`, so anything bought in a shop for less than `cost * 4` could be resold at a profit; the cap at `1 * cost` removes that for any stats. Street sales to NPCs (`drug_dealing.dm`) use the same multiplier, times the NPC's `drug_price`, without demand: NPCs already limit purchases per person.

**Demand.** `/datum/sale_demand`, one per `object_category`, shared by the whole city. Each unit sold lowers it by `drop_per_unit`, it climbs back to 1 over `recovery_time`, and never goes below `floor`. It is updated lazily on read, no subsystem. Parameters per category are in `GLOB.sale_demand_params`; defaults are 0.05 per unit, 15 minutes, floor 0.2. The city takes about `1 / (recovery_time in minutes * drop_per_unit)` units per minute at full price; sell faster and the price falls to the floor. When a sale takes demand below 0.5, the pawnbroker (if present) says so once.

| Category | Drop per unit | Recovery | Floor |
|---|---|---|---|
| fish | 0.01 | 15 min | 0.2 |
| organ, gun | 0.1 | 15 min | 0.2 |
| art | 0.05 | 20 min | 0.3 |
| documents, trophy, regalia | 0.05 | 15 min | 0.3 |
| meth, cocaine, weed | 0.03 | 15 min | 0.2 |
| clothing categories | 0.02 | 15 min | 0.2 |
| anything else | 0.05 | 15 min | 0.2 |

**Appraisal.** With Finance 3+, examining a sellable item shows its base price (as before) and, when demand is below 0.9 or 0.5, a line saying it sells worse than usual or barely at all.

**Prices.** All sale prices this module sets live in `sale_prices.dm`: `build_sale_price_overrides()` maps item types to `cost` and is applied in `RegisterWithParent()` of `/datum/component/selling`, so it overrides whatever cost the upstream `AddComponent` passed. Rules:

- Goods sold in any shop: `cost` is at most half of their lowest shop price. The unit test `sale_below_shop_price` checks every product of every `/obj/structure/retail`, contents included.
- Loot and catch: about twice the pre-patch upstream cost, since the payout no longer multiplies by successes.

**New sellables** (`build_added_sellables()`):

- Firearms sold in the gun, police and black market shops: black market only (`illegal`), category `gun`. Guns taken from NPCs sell too: their prices are pinned to the cheapest shop (an NPC deagle is the best at about 230), and the shared gun demand caps a killing spree.
- Busts and the golden violin: pawnshop, category `art`.
- Coins from fishing (gold 80, silver 40, iron 10) and doubloons (half the antique shop price): pawnshop, category `coin`.
- Musical instruments (half the music store price), cameras, binoculars, laptops, broadcast cameras: pawnshop, categories `instrument` and `electronics`.
- Skull helmet from blood pools: it already sold as headwear, now for 100. The Book of Nod and the Revelations of the Dark Mother: pawnshop, category `books`; reading them only makes the reader say a quote.
- Paintings: pawnshop, category `art`, only canvases loaded from persistent paintings (`painting_metadata.loaded_from_json`). Blank canvases cost 10-30 in the art store.

**Routine jobs**, tuned to about 3000 an hour of steady work:

- Cargo: a box handed in pays `CARGO_BOX_REWARD` (8, upstream 5). Pick-up and hand-in are about 16 tiles apart; at the run delay of 0.2 s a tile that is 5-7 boxes a minute.
- Postal: the courier hands the letter to the addressee through the regular give action. When the addressee takes it, the courier gets a receipt (the upstream `/obj/item/mark`, "квитанция о доставке") made out to them. The letter machine pays `POSTAL_DELIVERY_REWARD` (300, upstream 30) for a receipt only to the courier named on it, at most once per `POSTAL_DELIVERY_COOLDOWN` (5 minutes) per person; a receipt handed in early is kept. A letter dropped and picked up gives no receipt. The bare mark an opened letter used to drop is deleted, so the addressee no longer holds the courier's pay. Letters are never addressed to the person who takes them from the machine, and one person gets a letter at most once per `POSTAL_LETTER_COOLDOWN` (3 minutes), so taking letters until one names someone nearby does not pay.

**Hunting.** A dead deer (150), goose (40) or rabbit (30) dragged onto a black market counter sells whole, category `game` (0.05 per carcass, 15 minutes, floor 0.2). Prices are in `GLOB.carcass_prices`. `SSwildlife` remembers where the map placed these animals and every 3 minutes puts back one animal of each kind that is below its mapped count, on a spawn point with no player within 9 tiles. On San Fangsisco that is 17 deer, 8 rabbits and 8 geese, most of them in the Pacific Heights forest.

**Timber.** Wood logs from felled trees sell at the pawnshop for 15, category `timber` (0.01 per log, 15 minutes, floor 0.2); a pile on the floor sells in one drag like any category. Logs are not sold anywhere, so they cannot be bought and resold; cut into planks they fetch about the same, with more work. Felled trees leave no stump and do not grow back: the forest can be cut down for good. Stumps placed by the map stay.

On a merge conflict in an upstream file listed below, keep the upstream side and re-apply the one marked line. Price changes never go into upstream files: put them in `sale_prices.dm`.

### TG Proc/File Changes:

- `modular_darkpack/modules/economy/code/selling/lombard.dm`: `/obj/lombard/proc/calculate_sale_price` returns `negotiate_sale_price()` on its first line; `mouse_drop_receive` hands carcasses to `try_sell_carcass()`; two refusal strings translated
- `modular_vcg/modules/drug_dealing/code/drug_dealing.dm`: `/mob/living/carbon/human/npc/proc/handle_drug_sale` uses `sale_multiplier()`; `display_darkpack_examine_text` strings translated
- `modular_darkpack/modules/postal/code/postal.dm`: `/obj/lettermachine/attack_hand` puts the letter in the buyer's hand; `/obj/lettermachine/item_interaction` pays through `pay_delivery(user, tool)`; `/obj/item/letter/Initialize` skips `usr` when picking the addressee
- `modular_darkpack/modules/cargo/code/box_move.dm`: `/obj/structure/cargo_put/item_interaction` pays `CARGO_BOX_REWARD`
- `modular_darkpack/modules/unit_tests/_darkpack_unit_tests.dm`: includes `sale_below_shop_price.dm`

Earlier corvax price edits in these files were reverted to upstream values; the values now live in `sale_prices.dm`:
`code/game/objects/items/secret_documents.dm`, `code/modules/clothing/head/crown.dm`, `code/modules/reagents/reagent_containers/cups/drinks.dm`, `code/game/objects/items/stacks/sheets/sheet_types.dm`, `modular_darkpack/modules/city_time/code/wrist_watch.dm`, `modular_darkpack/modules/masquerade/code/masquerade_contract.dm`, `modular_darkpack/modules/fishing/code/fishing.dm`, `modular_darkpack/modules/weapons/code/melee.dm`, `modular_darkpack/modules/drugs/code/meth/baggie.dm`, `modular_darkpack/master_files/code/modules/surgery/bodyparts/organs/internal/*.dm`.

### Modular Overrides:

- `sale_appraisal.dm`: `/datum/component/selling/RegisterWithParent`, `UnregisterFromParent`
- `delivery_pay.dm`: `/obj/lettermachine/Initialize`, `/obj/item/mark/Initialize`, `/obj/item/mark/examine`, `/obj/item/letter/on_offer_taken`, `/obj/item/letter/equipped`
- `sale_prices.dm`: `/obj/item/Initialize` adds a selling component to the types listed in `build_added_sellables()`; new type `/datum/component/selling/painting`
- `timber.dm`: `/obj/structure/flora/tree/stump/Initialize`
- `wildlife_respawn.dm`: `/mob/living/basic/Initialize` registers mapped game animals; new subsystem `SSwildlife`

### Defines:

- `code/__DEFINES/~~~corvax/economy.dm`: `SALE_MULT_BASE`, `SALE_MULT_PER_SUCCESS`, `SALE_MULT_MIN`, `SALE_MULT_MAX`, `SALE_DEMAND_LOW`, `SALE_DEMAND_REDUCED`, `POSTAL_DELIVERY_REWARD`, `POSTAL_DELIVERY_COOLDOWN`, `CARGO_BOX_REWARD`

### Included files that are not contained in this module:

- `code/__DEFINES/~~~corvax/economy.dm`
- `modular_darkpack/modules/unit_tests/sale_below_shop_price.dm`

### Credits:

Corvax team
