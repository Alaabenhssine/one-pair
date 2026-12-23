# ONE PAIR 0.68.1 — new character app icon

Current Android result: `../One-Pair-Android-v0.68.1.apk` (code 80).
The launcher now features Mint, Coral and the golden pair in the game's clay
style. See **APP-ICON-v68.1.md** for editable artwork, Android layers and checks.
The 0.68.0 gameplay and desktop preview remain unchanged.

---

# ONE PAIR 0.68.0 — live companion decisions

Current Android result: `../One-Pair-Android-v0.68.0.apk` (code 79).
Current desktop preview: `../One-Pair-Coop-v0.68.0/Play Together.cmd`.

Mint checks actual partner readiness, preserves occupied switches, prepares
safe next landings, recognises early arrivals and uses real moving platforms
to recover. Borrowed boots remain with the traveller until the detour is done.
See **COMPANION-DECISIONS-v68.md** and the versioned validation reports for
verification and limits. This is a direct-install testing build; physical
phone execution has not been verified. Paid services still await Play setup.

The sections below describe older versions, not the current build.

---

# ONE PAIR 0.67.0 — cooperation logic and Android test build

Current Android result: `../One-Pair-Android-v0.67.0.apk` (code 78).
Includes the Room 12 final-climb correction, temporary boot borrowing for
stranded helpers, clear-space handoffs, physical jump takeoffs and rechecking
both friends at home. Chat and labelled Quick Match AI fallback are included.

See **COOPERATION-LOGIC-v67.md** and the Android validation report for evidence
and limits. Automated full routes pass for all 120 rooms. This is a testing
release; real purchases and public rankings still require Google Play setup.
No physical Android device execution has been verified for this build.
The last Windows review executable remains 0.66.0.

---

# ONE PAIR 0.66.0 — live companion recovery

Mint retains its landing through a mid-air boot exchange and replans through
real intermediate footholds after a stalled climb. The distant PASS button
now calls Mint over for a physical exchange. Impossible barefoot meetings and
actual mechanism dependencies identify where cooperation is needed.

Current computer build: `../One-Pair-Coop-v0.66.0/Play Together.cmd`.
See **COMPANION-RECOVERY-v66.md** and the versioned validation report for the
120-room route sweep, deliberate interruptions, checks and limitations.
The existing APK remains 0.63.0; no new APK was generated.

---

# ONE PAIR 0.65.0 — cooperation and free boot exchanges

PASS BOOTS now gives or requests the pair in either direction whenever the
friends are within physical reach and the receiver can stand. It does not
depend on a scripted turn. The companion recognises collected player seeds
after you leave their landing, helps with the actual partner plate, signals
needed handoffs and respects deliberate exchanges. Permanent banks take
priority over boats beneath them, and no recovery teleports the companion.

Computer build: `../One-Pair-Coop-v0.65.0/Play Together.cmd`.
`Try Room 11 with Mint.cmd` opens the reported room with a separate preview save.
See **COOPERATION-v65.md** and the adjacent versioned validation report for
the 120-room route sweep, input-only detour and physical rule checks.
The existing APK is still 0.63.0; this request does not produce an APK.

---

# ONE PAIR 0.64.0 — quick matchmaking and team chat

Quick Match searches for a human partner for 20 seconds, then leaves the
queue and starts the existing local Mint companion if nobody was assigned.
The companion is labelled AI. Real matches take priority and late packets
cannot replace an AI game. Private invite rooms retain their existing flow.

Room chat supports 120-character messages, six teamwork phrases and six
sculpted emoji, with mute, unread counts, reconnect support and a keyboard-aware
clay tray. Messages are transient and rendered literally. The AI companion
answers teamwork phrases using the current room and boot ownership; it does
not provide general conversational AI. Short wait commands work only on safe
permanent ground; hazardous sections keep moving.

Computer build: `../One-Pair-Coop-v0.64.0/Play Together.cmd`.
Public chat service is deployed at the existing Render address. Tests include
37 relay checks, 21 exported chat/fallback checks, 19 live public two-client
checks, and a measured 20.042-second empty-search fallback. Actual Android
keyboard execution was not tested. The APK on disk remains 0.63.0.
See **COOP-CHAT-v64.md** for behavior and editing details.

---

# ONE PAIR 0.63.0 — expert cooperation preview

Rooms 11–120 are rebuilt around six-seed partner circuits, physical handoffs,
timed hazards and escape routes. The first ten rooms and approved UI remain.
There are 110 distinct complete layouts and routes, composed from authored
cooperation mechanisms. All 110 complete through input-only two-player routes
and with the shipping Mint bot. Real two-client checks also cover seed plates,
shared hazard timing, losing, retrying and advancing.

Play: `../One-Pair-Expert-v0.63.0/Play Expert Rooms.cmd` (Room 11, separate save).
Android testing APK: `../One-Pair-Android-v0.63.0.apk` (87.0 MB, code 74).
It retains the existing package identity and testing certificate for updates.
Package and exported-resource checks ran on Windows; no Android phone was connected.
See **EXPERT-CAMPAIGN-v63.md** and **EXPERT-ROOMS-v63.csv** for scope and editing.
Automated completion establishes reachability, not a human enjoyment rating.

---

# ONE PAIR 0.62.0 — previous Android release

The first five rooms retain their gentle introduction. Rooms 6–60 now combine
harder physical teamwork, timing and landing challenges with 23 rebuilt shared
routes. Mint and Coral have new reactions to shared successes and close escapes;
small sculpted-star effects and a warm door glow reward progress. Retry is faster.

All 120 rooms completed through input-only routes and with the shipping Mint
bot. The packaged Windows game also passed movement, outcome and live multiplayer
checks. No Android phone was tested. See BUILD-NOTES.md and
STORY-PROGRESSION-v62.md for scope, save migration and validation details.

Play: ../One-Pair-Story-v0.62.0/Play New Story Rooms.cmd (separate preview save).
Android testing APK: ../One-Pair-Android-v0.62.0.apk (79.5 MB, code 73).
The signed package retains the existing app identity and supports ARM64 and ARMv7 phones.
Package/resource checks ran on Windows; no Android phone was connected.

---

# ONE PAIR — 0.50.0 Every room its own idea

**New toys that use the friends' differences.** The boots are heavy and can jump; a barefoot friend is light and rolls.

- **Seesaws:** land hard on one end (a booted hop, or a barefoot friend dropping from above) and the friend on the other end is flung along a dotted arc.
- **Crates:** push them (slowly; they are heavy), climb them, stack them, ride one across a lake, or park one on a switch so nobody has to stay behind. Crates fall off edges and through twig bridges.
- **Twig bridges:** hold a barefoot friend, snap under the boots or a crate, and regrow.
- **Bloom bells:** stepping on a bell swaps the pink and blue blossom platforms.
- **Floods:** taking a seed with a water drop starts the pond rising; climb home before it reaches you.
- **No more forced routine:** most doors now open as soon as both seeds are found; door switches appear only where holding them together is the puzzle. Seed pods (waiting) are gone.
- **60 unique rooms** (`tools/campaign_v50.py` + `tools/campaign_v50_rooms.py`), no mirrored remixes: *One pair*, *Hold for me*, *Up and away*, *Wind and water*, *The wild garden*, *The night garden*. A room checker rejects overlapping objects, floating switches, jumpable bridges, short vines and starts inside hazards.
- **Design:** the in-room hint sits on a soft card clear of the timer; result screens no longer get covered by a toast; room list shows ten rooms per chapter with chapter names; trail items show Mint wearing the trail; the daily room is now one of the campaign rooms.
- **Verified:** all 60 rooms complete with the Mint bot (player as Coral) and with input-only two-player routes (60/60 each). Stars and best scores reset again because the puzzles changed; unlocked rooms stay unlocked.

# ONE PAIR — 0.40.0 One pair, for real

**The boots are physical now.** They only pass between friends standing together (180 px). Every gap, lake, ledge, lift and flower decides who can go where, and when the pair has to meet again.

- **60 new rooms** (`tools/campaign_v40.py` + `tools/campaign_v40_rooms.py`), six chapters of ten: *One pair* (jump vs roll, lakes, caps, leapfrog stairs), *Hold for me* (bridges and vine alcoves), *Lifts and springs*, *Wind and water* (flowers, ferries, hedges), *The wild garden* (crumbling stones, acorns, gusts on the crossings) and *The night garden* (the hardest puzzles with hazards). Rooms 41–60 are harder, mostly mirrored variations of earlier puzzles.
- **Logic rules:** bridges span gaps no jump can clear; vine gates seal roofed alcoves; purple caps bounce barefoot friends only, gold springs need the boots; low roots fit barefoot friends only.
- **Fixes:** a bridge stepped on just before it finished growing no longer fails to latch; the Mint bot judges your steps by their purpose (seed taken, switch held), carries the boots to you when you need them, and recovers if it gets stuck.
- **Design:** new results screen (the card assembles itself, chapter progress bar, teamwork medal), new knockout card (culprit, dizzy stars, a practical tip), and a once-a-day "Garden specials" card (No Ads + two packs) on Home.
- **Verified:** all 60 rooms complete with the in-game Mint bot (player as Coral) and with input-only two-player routes (60/60 each). Par times and pass medals come from those plans. Old stars and best scores reset because the rooms are new; unlocked rooms stay unlocked.

# ONE PAIR — 0.33.0 Firefly missions

Fourteen campaign rooms offer optional firefly rescues. Some trails appear after a crossing latches or both seeds are collected. Rescue the trail and clear the room to bank its first-time bonus. New acorn drops and gusts are placed on routes with space to wait. Purple caps now bounce only when the player taps the action button while standing on one.

Mint keeps the boots until the next task calls for a handoff. The door needs both seeds and a fresh simultaneous switch hold whenever a friend has stepped off.

# ONE PAIR — 0.32.0 Play with Bot

Choose **Play Together → Play with Bot** to play the campaign offline as Coral. Mint moves independently, holds switches and shares the boots. A marker and a short prompt show where Coral can help. Room progress, retries, and the next room work in the same session.

# ONE PAIR — 0.31.0 campaign gameplay

The campaign doors open after both seeds and the shared switch hold. Bridges extend before becoming solid, then latch when a friend uses the deck to reach the far bell while their partner holds the switch. Each room has guarded seeds, with tighter timing and additional hazards in later chapters. A knockout leads to a retry screen in both local and online play. Either online player can restart a failed attempt once both players are connected.

# ONE PAIR — 0.30.0 Quick Match

Play Together offers Quick Match in place of Solo Practice. A player can cancel while waiting. Once two players are available, the game assigns Mint and Coral and starts a room both have unlocked. Create a Private Room and Join Your Friend are available on the same screen.

# ONE PAIR — 0.29.0 mint shop, podium and navigation

Windows preview and source update. No new APK was built for this revision.

- The Little Shop follows the supplied cream/mint reference: outline category icons, alternating cream and mint product cards, soft gold price buttons, a current-look hero and mint No Ads banner. Packs and item/subscription details use the same palette. Existing looks, packs and ownership behavior are preserved.
- Home, Rooms, Shop and Ranks share one cream dock with outlined icons and a mint active circle. Every visible destination has a matching touch target.
- The leaderboard uses naturally proportioned sculpted podiums, framed Mint/Coral/Sprout portraits, a Your Climb card and a Garden Rank progress bar. My Journey shows the player's best earned rooms; tapping Your Climb opens replayable room records. Empty saves show no invented progress. The World preview is explicitly labeled as sample scores, not live players.
- Selecting an earlier unlocked room and choosing Solo Practice now starts that selected room. Home Continue still starts the next unfinished room.
- The user's 0.28.1 campaign/hazards, money-only shop, numeric invite codes and performance changes are preserved.

**Art:** `assets/game/leaderboard-podiums-v35.png` was made with the built-in image-generation tool using the supplied reference. The prompt and source provenance are in `assets/game/leaderboard-podiums-v35-prompts.json`. Godot uses atlas regions at their natural aspect ratio; no stretched podium bitmap or new full-screen image is required. The small shared outline icons are drawn in `scripts/mint_style.gd`.

**Review limits:** Google Play purchases, ads/subscriptions and live global rankings still await account/service configuration. On 2026-11-11, the public Render relay reported protocol 8 and rejected the protocol 10 client; local protocol 10 multiplayer tests passed. The relay needs a separate deployment before this game version can create public online rooms. No Android phone was connected for this visual update, so desktop checks do not establish Android performance.

**Verified on this revision:** 342/342 source assertions across the new UI, shop, leaderboard, services, touch controls and shared-boots suites; 40/40 interaction assertions repeated against the exported Windows build. Phone-layout renders were checked at 432×912 and 360×800 with safe insets and large labels. The earlier review of the unchanged 0.28.1 campaign completed all 60 solo and all 60 delayed-input cooperation routes; these are automated routes, not a claim of exhaustive human playtesting. The player's normal save remains byte-for-byte unchanged.

Open `../OPEN-UPDATED-SHOP.cmd` for the new shop and navigation, or `../PLAY-PILOT-ROOMS.cmd` for the unlocked room preview. Both use separate preview progress.

Previous revision notes follow.

# ONE PAIR — 0.27.0 colourful shop and leaderboard

Windows preview and source only; no APK.

**Money-only shop.** Every look and pack is bought with real money through Google Play.
- The coin prices, the coin wallet and the coin packs are gone.
- Looks you already own still equip for free.
- Coins are still earned in the background, but nothing in the shop uses them.
- The catalogue now has 36 products: 29 looks, 6 packs and the no-ads subscription.

**Shop design** (`scripts/ui_paint.gd` holds the shared drawing kit):
- **Category colours:** each category has its own colour and icon. Boots are sunny orange, Friends coral, Trails violet, Rooms teal and Packs pink.
- **Hero banner:** a sunburst banner shows your current look, with sparkles and a gently bobbing pair.
- **Cards:** tinted by rarity, with star ratings. Epic and legendary cards shimmer, and new looks carry a wobbling NEW sticker.
- **Each card** shows the look on a white pedestal with a gold price button.
- **Packs:** colourful pack cards with value stickers.
- **No ads:** a teal "No ads" banner and full page with a crown, confetti and icon benefits.
- **Item page:** an item page with a stage.

**Leaderboard design:**
- **Header:** a sky-blue header with a trophy and a My Journey / World toggle.
- **Journey card:** progress rings for rooms and leaves around your points, plus your garden rank (Seedling to Grand gardener) with a progress bar to the next rank, and room, leaf and star counters.
- **Best rooms:** shown with gold, silver and bronze medals, leaves, stars and play buttons.
- **World preview:** a confetti podium for the sample teams.

**Checks run:** shop 77/77, services 36/36, collection 41/41, hazards 265, the other suites listed above, and 60/60 solo routes.

# ONE PAIR — 0.26.0 shop update

Windows preview and source only; no APK.

**Shop redesign.** The shop keeps the game's cream panels, ink type and gold buttons.
- **Main page:** a "Your look" stage showing the equipped boots, Coral style and trail, plus a featured Starter pack and a coin wallet.
- **Five tabs:** Boots, Friends, Trails, Rooms and Coins.
- **Item cards:** each card shows a rarity ribbon, a NEW tag, its coin price and its Google Play price.
- **Other pages:** the item page, the Packs page (3 per page) and the "No ads" Quiet garden page were all redesigned to match.

**16 new looks**, for 33 in total:
- 6 dyed boots, recoloured from the classic pair: Bubblegum, Ocean, Lavender, Cherry, Snowdrop and Midnight.
- 6 trails that follow moving friends: Sparkle, Falling leaves, Petals, Bubbles, Hearts and Rainbow. Trails are off in reduced-motion mode.
- 4 room palettes: Cherry blossom, Autumn glow, Snowfall and Candy garden.

**Selling with money and coins:**
- Every look can be bought with coins or with money.
- 6 packs: Starter, Candy shop, Four seasons, Every trail, Orchard and Night garden.
- 3 consumable coin packs: 500, 1,400 and 3,200 coins. Each is verified by the server, granted once per purchase token, then consumed so it can be bought again.
- The Quiet garden no-ads subscription.
- Suggested USD prices for the Play Console are in `scripts/commerce_catalog.gd` (SUGGESTED) and `../one-pair-online/store-catalog.json`. They show greyed in the preview, and real Google Play prices replace them automatically.
- Coins are now called "coins" everywhere.

**Room codes are numbers only:**
- Online invite codes are 6 digits, typed on the phone's number keyboard.
- Shareable room codes are 7 digits, entered on a new number pad.
- Old OP-XXXX codes still open their rooms, and saved bests, saved rooms and leaf rewards migrate to the new codes.

**Checks run:**
- New suite: shop 82/82.
- Updated suites: hazards 265, services 36/36, shared boots 19/19, collection 41/41.
- Unchanged suites still passing: ui, quality, refinement 132/132, balance, controls, cooperation 37/37, catalog, mechanics, facing, pass-through and audio.
- 60/60 solo routes.
- Online cooperation 23/23 and controls 12/12, plus relay and commerce tests 22/22.

**Not done yet:**
- The server, which now accepts the new looks, trails and coin packs, still needs deploying to Render.
- Ads are still not integrated, so the no-ads subscription can't be sold until they are.
- Real purchases need the Play Console setup in STORE-SETUP.md.

# ONE PAIR — 0.25.0 obstacles in every room

Windows preview and source only; no APK. All 60 rooms now have obstacles and collectibles, with difficulty rising by chapter. Rooms 2–7 keep the hand-placed pilot layouts from 0.24.0.

- **Room 1** stays a gentle tutorial with 3 easy fireflies.
- **Rooms 8–60**: `tools/hazard_all.py` places hazards from each room's geometry, keeping clear of every spot the friends must stand on (switches, seeds, home, springs, lifts, ferries, flowers, route stops).
  - **Crumbling bonus branches** with firefly rewards: 38 rooms.
  - **Colour lakes**, each belonging to the friend who has to cross it: 37 rooms.
  - **Falling acorns**: 38 rooms.
  - **Patrolling beetles**: 10 rooms.
  - **Wind gusts**: 7 rooms.
  - **Bounce caps**: 4 rooms.
  - These counts are for all 60 rooms, including the pilot rooms 2–7.
  - **Fireflies**: in every room.
  - Later chapters get more hazards, faster beetles and quicker acorns.
- **Placements removed after testing**: the acorns in rooms 11, 17 and 44, the gusts in room 55, and the beetle, branch and gust in room 59. Each of these broke that room's solution route.
- **Par times**: every room has one, set from the measured route time × 2.5 + 10 s. These are estimates and have not been playtested by people.
- **Star rewards**: each star pays 10 style tokens the first time it is earned. The Rooms page shows your star total out of 180.

**Checks run:**
- 60/60 input-only routes in solo, delayed-input and co-op simulation modes.
- 265 hazard checks, including firefly reachability and par times for all 60 rooms.
- Regression suites: services 36/36, refinement 132/132, cooperation 37/37, ui, quality, balance, controls, campaign catalog and mechanics.
- Online, against the local protocol-10 relay: cooperation 23/23 and controls 12/12. One earlier cooperation run had a single timing failure in room 60 that did not repeat in two reruns.

# ONE PAIR — 0.24.0 obstacle pilot (rooms 2–7)

Windows preview and source only; no APK. Rooms 2–7 gain obstacles, toys and three-star ratings. Rooms 1 and 8–60 are unchanged apart from stars.

**New obstacles** (touching a hazard restarts the room, like falling did):
- **Patrolling beetles** walk back and forth on a ledge (rooms 3, 6, 7).
- **Falling acorns**: a growing shadow and a flashing marker warn you before each one drops (rooms 3, 4, 5).
- **Wind gusts**: a swirl gathers at the source, then the gust shoves friends sideways. Walking into the wind holds you in place (rooms 4, 6).
- **Crumbling branches** shake for 0.6 s, fall, then regrow (rooms 2, 5).
- **Colour lakes**: Mint may only swim in the mint lake and Coral only in the coral lake. The wrong friend splashes and the room restarts (rooms 2, 3, 7; room 7 has both).

**New things to collect and play with**:
- **Golden fireflies** sit on the riskier paths and drift toward a friend who comes close.
- **Purple bounce caps** launch any friend, even a barefoot one, with no JUMP needed.
- **3-star rating**: one star for getting home, one for every leaf and firefly, and one for beating the par time. Rooms without a par time use the low-pass target instead. Stars show on the result screen and on the room cards.

**Animation**: dizzy stars and a short screen shake on a hit, beetle walk cycle, acorn sway and splat, crumbling shake with debris and regrowth sprouts, lake waves with wading ripples, gust streaks with blown leaves, firefly glow and wings with a pop burst, drifting pollen, a squash on the bounce caps, and stars that pop in on the result screen. Reduced-motion mode turns the movement off.

Online protocol is now **10** (rooms 2–7 changed). `../one-pair-online/server.mjs` accepts 10 but is **not deployed to Render**.

Files: `scripts/garden_hazards.gd` (obstacles), `scripts/room_stars.gd` (stars, retry text), `tools/hazard_rooms.py` (room data and routes), `tests/hazards_suite.gd` (48 checks), `tests/hazard_capture.gd` (renders).

Checks run on Linux Godot 4.6: 60/60 input-only routes in solo, delayed-input and co-op simulation modes; 48 hazard checks; services 36/36, refinement 132/132, ui 20/20, campaign catalog, campaign mechanics 35/35; online cooperation 23/23 and controls 12/12 against the local protocol-10 relay; relay tests 21/21. Par times are first estimates and have not been playtested by people.

# ONE PAIR — 0.23.1 preparation preview

Updated 5 November 2026. Windows preview and source only. **No APK was built in this revision**; the existing Android files remain 0.22.0/code 29. Real prices remain unset as requested.

## Leaderboard and navigation update (0.23.1)

The four main pages now share the same Home / Rooms / Shop / Leaderboard navigation, with matching icons, a gold active marker and consistent touch areas. Room pagination sits above this bar. The stretched timber header has been removed from the leaderboard and shop detail pages; garden decorations retain their source proportions.

My Journey reads actual earned room results, leaf totals, fewest passes and co-op times. Results are ordered by leaves, then fewest passes, and each record can be replayed. Longer lists paginate. A new player gets a playable first-room card. Unlocked preview rooms are not counted as earned; only runs completed in that preview session appear, and no preview score is submitted.

World has an illustrated podium and ranking-row **design preview**, explicitly labeled with sample teams and scores. It does not fabricate live players or modify saves. In normal play, sample standings require the Preview action; in the unlocked review build they are shown initially. Actual global standings still use the prepared Play Games adapter and require the Play Console setup described in `STORE-SETUP.md`.

Checks: `tests/leaderboard_suite.gd` (always run with `-- --test`); `tests/leaderboard_visual_review.gd` captures normal, large-label and 360 × 800 safe-inset layouts. Review images are in `../One-Pair-Leaderboard-review/`; files ending `test-fixture` contain isolated test data. To open the unlocked preview directly on this page, launch with `-- --preview-room=1 --preview-page=leaderboard`.

## Earlier changes (0.23.0)

- Five rewritten opening rooms: a growing bridge crossing, a descending root cellar, a two-stop lift handoff, a spring/flower delivery and opposite-bank ferry journeys. Early visits to the grotto, greenhouse and orchard add visual variety. All 60 stable room IDs remain.
- A recovery flower returns missed ferry riders to each bank. The spring and flower in room 5 have separate landing/touch spaces. Passing boots, explicit jumping/riding and non-pushing characters remain.
- Gameplay no longer loads three unused full-screen HUD textures. Hidden worlds stop processing; static scenery retains draw commands; character foot queries and face meshes reuse allocations; menus redraw on changes. Android rendering targets at most 60 FPS while physics remains 120 Hz. Desktop texture memory fell from about 142.5 to 102.5 MiB with the classic outfit. New boots/scarves load only when viewed/equipped. These are desktop measurements, not verified Android FPS.
- The shop has 16 looks: seven boots, four friend styles and five room palettes. Honeybee, Strawberry and Moonflower boots; Bluebell and Rose petal scarves; Peach sunrise and Forest dusk palettes are new. Tokens still work; trying an item does not change saved equipment. Room palettes can preview all 60 rooms.
- Two cosmetic collections, a planned monthly ad-free subscription page, restore handling and genuine Google Play SDK adapters are prepared. Cash prices, subscriptions and ads are disabled. See **STORE-SETUP.md** for remaining account, price, signing, native integration and advertising work.
- Home links to the leaderboard page. It displays actual local journey points; Google global rankings are inactive until configured. Unlocked preview rooms never count as earned scores.

## Run and test

`../PLAY-NEW-LEVELS.ps1` opens Room 2 with a separate unlocked preview save and a local protocol-9 relay. Two Windows previews can join locally. The public Render service was not changed: browser control was stopped before deployment, so new-version online play on different phones is pending deployment. Existing code-29 APKs keep their existing server.

Arrows/A/D move; W/Up jumps; E rides; S/Down drops; Space passes boots; Tab switches the solo-controlled friend. Menu navigation reaches the new shop and leaderboard. The full campaign still requires two partners, their matching seeds and simultaneous distinct final switches.

Use `tools/test-v30.ps1` with a local relay on port 8789. It runs gameplay, recovery, controls, shop/restore, catalogue, save and two-peer tests. Collection clipboard checks run graphically. Route tests drive ordinary movement inputs without teleporting; recovery fixtures deliberately place characters in awkward positions. The final validation report is `../One-Pair-Preview-v30-validation.json`; rendered screens are in `../One-Pair-v30-review/`.

## Local test-save incident

During development, a test set test mode before scene initialization, but initialization replaced the flag. The test consequently changed the desktop `user://one-pair-v1.json` save. This is now fixed: preconfigured test mode is preserved, and the test runner also passes `--test`. The prior desktop save was not backed up and cannot be exactly restored. The separate unlocked preview save remains available. No Android APK or phone save was accessed or modified. This limitation is recorded rather than claiming progress preservation for that desktop test session.

## Earlier release notes (historical)

# ONE PAIR — 0.22.0

Android APK, Windows preview and source updated 4 November 2026. The cleaned APK is **0.22.0 / code 29**, **77.2 MB** (77,171,313 bytes), including the new cooperation layouts and corrected door proportions.

## Cooperation campaign update

Twelve rooms now use different partner jobs and return routes: 8 rooftop relay, 17 hollow-root bargain, 22 balcony switchback, 24 two keyholes, 27 hanging bell orchard, 28 basement delivery, 34 three-sided bargain, 40 downward favors, 47 canopy operators, 55 moonlit locksmiths, 58 midnight windows and 60 garden symphony. The first rooms remain introductions; later tasks alternate who operates and who travels, combine rolling locks with flights, and require reunions above the ground. All 60 rooms and stable save identities remain.

Sixteen rooms contain ordered bells, with 23 dependencies. A later bell stays visibly locked until its prerequisite is answered. One friend must hold its leaf while the other reaches the bell. Solved jobs stay solved so a fall does not erase progress. Room 58 grows two bridges as earlier jobs are completed. The game still requires both seeds, two distinct simultaneous house-switch holders and both friends home.

The doorway keeps its original proportions. Narrow blockers use uniformly scaled carved-stone sections instead of stretching the wide gate artwork. Floating controls and client character artwork are unchanged.

Validation: 322 focused assertions, 60 movement-only solution routes, 60 delayed-jump/imperfect-steering routes, 502 landing/body recovery samples, 240 goal clearances and 466 physical approaches. All 60 rooms rendered and their menu previews were refreshed. Two exported game worlds passed 35 checks against the live service after 15 server scenarios and 23 local multiplayer checks. These are desktop tests, not Android hardware testing. An earlier live boot-transfer interruption did not recur in the passing reruns; its cause is not established. See `validation.json` and `../One-Pair-v29-review`.

Run `../PLAY-NEW-LEVELS.ps1` to start at Room 8 with a separate, fully unlocked preview save. Try rooms 17, 24, 34, 47, 58 and 60 next. Use `tools/test-v29.ps1` with a separately running protocol-8 relay for the current reproducible suite.

Protocol 8 keeps the revised geometry separate from previous clients. Render continues to support protocols 1–7 for their matching versions; the updated APK uses protocol 8. Install 0.22.0 on both phones; old protocol-7 APKs use separate rooms.

## Previous floating controls update (0.21.1)

The approved centre-boots layout is now implemented. Left/right use separate sculpted stone buttons, DROP sits above movement, PASS BOOTS has its own central space, and the golden flower JUMP sits at the right. The cream footer panel is removed. Each world continues naturally behind the controls; the playable area remains 80.36% of the design canvas. The portrait and counters use a compact row without a card. The portrait still switches the Solo friend and stays fixed to the owned character online.

Touch areas follow the rounded controls, leaving transparent corners and gaps inactive. A movement finger can slide out, stop, and return to either direction. Sliding onto an action cannot activate it; actions require a new touch. Independent fingers can move and jump or pass boots together. Press feedback eases in, with immediate feedback in reduced-motion mode. Barefoot JUMP and unavailable DROP are dimmed. A separate sculpted RIDE button appears only in flower rooms. Room guidance remains visible below the top title, away from thumbs.

This revision passed **255 checks**: 61 touch/layout, 20 UI, 37 temple gameplay, 19 boots, 106 recovery and 12 live two-player touch checks. Five portrait sizes with safe insets were checked. Actual renders cover all four environments, both boot states, online Coral, flower-ready controls, pressed controls, large labels and high contrast. These are simulated touch and desktop checks, not physical Android validation.

Protocol 7 and room geometry are unchanged. Version 0.21.1 can play with 0.21.0; no server redeployment was needed. The updated APK is included.

The control atlas was generated with the built-in image tool from the approved mockup. See `assets/game/controls-v28-prompts.json` for the full prompt and saved path. Earlier results: `../One-Pair-Preview-v28-validation.json`; earlier screenshots: `../One-Pair-v28-review`. Use `tools/test-v28.ps1` for the full reproducible suite.

## Worlds and puzzles

The whole campaign now uses four original sculpted environments: woodland workshop, rainwater glasshouse, hanging peach orchard and moonflower grotto. Timber, stone and braided-root platforms replace flat slabs. Flowers, leaf plates, rolling plaques, gates, seed pendants, bells, gondolas and locks use textured artwork with dimensional shading. Pulley wheels turn with travel, flower petals breathe, active routes shimmer lightly, and the doorway wreath blooms when its objectives are ready. Client character artwork, reduced-motion support and the 80.36% playfield remain. The controls are replaced by the floating layout described above.

Nine rooms were rebuilt for different cooperation tasks: **9 The acorn counterweights**, **16 Down the rabbit roots**, **26 The peach post office**, **31 The rainwater balance**, **38 The folded orchard**, **43 The rain bell corridor**, **44 The lantern descent**, **45 The moon clock**, and **50 The greenhouse crossbar**. The campaign remains 60 rooms, retaining earlier rebuilt puzzles and stable room IDs.

Rooms 9, 31 and 45 introduce paired counterweight baskets. Both friends must board opposite baskets. The boots weigh their wearer down and raise the partner; passing boots reverses travel. When a rider leaves, both baskets recover to their central boarding station. Later variants add a higher side objective or an intermediate exit. This reuses synchronized lift height to keep both players attached to opposite-moving decks online.

Other rebuilt rooms start in the treetops and descend, run courier flights powered by the partner, or combine rolling nooks, held gates and reciprocal routes. Tested route fixes include a flower landing outside a low roof, wider descending landings and lower return paths that avoid fragile upper recatches. Springs require a deliberate JUMP; flowers require RIDE. Falling or missing a basket has a recovery route.

## Play

Run `../PLAY-NEW-LEVELS.ps1` to begin at **Room 8** with all 60 rooms unlocked in the separate `user://playful-preview.json` save. Normal progress is untouched. The normal executable opens the standard game.

Arrows/A/D move; W/Up jumps; E rides flowers; S/Down drops; Space passes boots; Tab or the portrait switches Solo friend; Escape pauses. Passing boots keeps the selected Solo character. Online character identity is fixed, independent of boot ownership. A friend under a low ceiling must roll into open space before receiving boots.

## Earlier campaign verification (0.21.0)

All **60/60** rooms passed input-only Solo solution routes and **60/60** passed a second run with delayed jumps and imperfect steering. The quality checks verified 240 body/switch clearances and 472 physical switch approaches. Recovery checks passed 106 assertions including 492 landing/body samples. Counterweights passed 48 checks covering both identities, missing riders, reversals, deck contact and planted-foot anchors. Boot sharing, UI, facing, pass-through and existing mechanics regressions passed.

The relay passed 14 scenarios. The new counterweights passed 18 local two-peer checks. Against live Render, two independent game worlds passed 18 counterweight, 22 campaign and 16 cable-car checks. This covers boot requests, lift contact, returns, linked goals and completion. The earlier campaign evidence is in `../One-Pair-Preview-v27-validation.json`; renders of all 60 rooms are in `../One-Pair-v27-review`. Room geometry is unchanged in 0.21.1.

Automated routes do not cover every possible human action or prove the difficulty is enjoyable. The updated APK has not been tested on a physical Android phone; exact exported resources passed the checks described below.

## Clean Android package (0.22.0)

Install `../One-Pair-Android-Compact.apk`; `../One-Pair-Android.apk` contains the identical build. ARM64 and ARMv7 are included, with Android 7.0 or later as the minimum. The app ID and existing signing certificate are retained for an in-place update. Install this version on both phones for online play.

The package excludes test suites, development tools, old unused artwork, prompt metadata and the superseded renderer. All active non-preview texture payloads are byte-for-byte unchanged from code 28. Sixty room thumbnails were refreshed; characters, controls and environments retain their quality. The 77.2 MB size is only 73,728 bytes above the previous APK; no further artwork quality reduction was applied.

The final APK passed signature, archive integrity, official release-library, provider, launcher and 16 KB alignment checks. Its exact resource pack passed 246 assertions and a fresh 60/60 input-only campaign playthrough, including 35 live two-player checks. All 60 rooms, 28 menu states and eight room pages rendered. These checks ran on Windows from the APK resources without source fallback, not on Android hardware. The previous 60 delayed-input campaign runs remain documented in the preview report. See `../One-Pair-Android-v29-validation.json` and `../One-Pair-Android-v29-review`.

## Art and development

The three new raster atlases were generated with the built-in image tool. Their saved paths, complete prompts and provenance are recorded in `assets/game/garden-v27-prompts.json`. `garden_textures.gd` defines bounded crops and platform slices; `garden_sculpted.gd` draws the replacement mechanisms. Backgrounds are cropped to the playfield aspect rather than stretched.

Godot 4.6 stable. `tools/author_campaign.py`, `tools/quality_rooms.py` and `tools/world_rooms.py` author layouts and input routes. `tools/test-v29.ps1` runs the current reproducible suite against a separately running relay. `tools/build.ps1 -Target Windows` exports the preview. Future Android builds must use the existing build script to retain provider repair, signing and 16KB alignment; the current Android package and export settings are code 29.

## Earlier online compatibility (0.21.1)

Protocol 7 isolates the revised geometry from older clients. Render continues supporting protocols 1–6 in their own rooms. Both players must use compatible gameplay versions; 0.21.0 and 0.21.1 both use protocol 7. No plan or account permissions changed. The existing free service can take time to wake after inactivity. This is invited-friend cooperation, not server-authoritative competitive physics.

Windows uses the existing certificate-validating workstation adapter. Android connects directly to `wss://one-pair-online.onrender.com/play`; the adapter does not host rooms or ship in Android.

## 0.28.0 design pass

- New home, room-clear, share card, daily room, privacy and credits screens (`scripts/menu_art.gd`).
- Floating navigation dock with 3D icons; shop and leaderboard icons upgraded to 3D.
- 3D icons: Microsoft Fluent Emoji 3D, MIT licence (see `assets/icons/LICENSE-fluent-emoji.txt`).
- 0.28.1: menus repaint only on change (smooth on phones); a light effects layer handles twinkles, confetti and the star pop; shop tabs use the game's own art; the room-code keyboard reopens reliably.
