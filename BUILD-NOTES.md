# ONE PAIR 0.67.0 — Android test release — 23 November 2026

Android version 0.67.0/code 78 uses the existing local testing certificate and
package ID. This allows an update over the earlier testing APK. The release
export contains ARM64 and ARMv7 engine libraries; development tools, manual
test controllers and test captures are excluded. The export pipeline repairs
the AndroidX provider authority collision before alignment and signing.

The final source completed all 120 automated companion room routes, 12 recorded
stall/helper checks, 14 recovery checks, 1,270 cooperation checks, 12 mode checks,
16 boot checks, 21 chat checks and 12 outcome checks. The wider interrupted
landing fixtures established 102 tested climbs, not 102 full-room completions.
Room 12's actual recorded failure was reproduced with manual input before its
correction. A complete manual replay from room start was interrupted; do not
describe all rooms as manually tested. APK asset and package verification are
recorded in the adjacent versioned validation report. Android execution on a
phone remains unverified. Store services remain disabled pending Play setup.

Editable changes are described in COOPERATION-LOGIC-v67.md. The last Windows
review build remains 0.66.0; no new Windows executable was requested here.

---

# ONE PAIR 0.66.0 — live companion recovery — 20 November 2026

Current Windows build: `../One-Pair-Coop-v0.66.0/One Pair.exe`.
Android metadata is 0.66.0/code 77; the 0.63 APK is unchanged.

Committed air steering survives a handoff. Goal-distance stalls activate a
bounded foothold graph instead of resetting a timer without corrective action.
Calls bring Mint toward the player using the same motor and physical exchange
checks. An unused deliberate gift has a bounded guard, and nonphysical meeting
stops use connected landing areas. Actual partner-mechanism leaves are marked.
See COMPANION-RECOVERY-v66.md for behavior, local diagnostic data and scope.

The 120 positive source routes passed; packaged followups cover nine complete
routes, 14 recovery assertions and 1,270 cooperation checks. Source regression
checks also cover the Room 11 detour, mode lifecycle, boots animation and chat.
These are automated input scenarios and state fixtures, not manual testing of
every player route. No Android phone test or server deployment was performed.

---

# ONE PAIR 0.65.0 — state-based companion cooperation — 20 November 2026

Current source and Windows build: `../One-Pair-Coop-v0.65.0/One Pair.exe`.
Android export metadata is 0.65.0/code 76; no APK was generated for this request.
The 0.63 APK remains unchanged. Room geometry and protocol 16 are unchanged.

Two-way player-requested exchanges replace scripted-turn vetoes. Completed
player seeds reconcile without forcing the former landing coordinate. The
companion helps on actual pod plates, protects deliberate handoff intent,
finishes its landing before automatic delivery, uses solid banks over moving
decks and accepts a collected pod beside a crate without entering the crate.
Recovery uses normal movement throughout the campaign, with no teleport.

The full source sweep completed 119/120 before identifying the crate-blocked
goal in Room 51. After correcting that physical condition, both potentially
affected rooms (15 and 51, from an audit of initial and planned crate positions)
completed, giving a verified route for all 120 rooms. The packaged game also
passed sampled full routes, the complete Room 11 detour without restarting,
1,270 cooperation checks, 12 companion-mode checks, 16 boots checks and 21
chat/fallback checks. See the versioned validation report for exact results.
These are scripted input routes and state fixtures, not 120 manual playtests.

No Android phone was connected. Preview launch at Room 11 with a bot uses a
separate save and does not change the player's normal progress.

---

# ONE PAIR 0.64.0 — Quick Match + team chat — 20 November 2026

Current editable source and Windows build: `../One-Pair-Coop-v0.64.0/One Pair.exe`.
The previous 0.63 APK remains unchanged. Android export settings are prepared
as 0.64.0/code 75, including all six reaction icons and the chat envelope.
No APK was built for this request.

The 20-second empty-search fallback starts a labelled local AI companion.
The existing bot uses normal movement and handoff inputs. Safe, bounded wait
commands and contextual teamwork responses are added; there is no human
impersonation or free-form language model. The 120 rooms remain unchanged.

Room-only text, teamwork phrases and sculpted emoji use an additive chat
capability on protocol 16. The relay authenticates sender identity, limits
message size and frequency, and retains no message history. Mute, unread
counts, reconnect handling, literal-text rendering, keyboard layout and
control-input isolation are implemented in `scripts/team_chat.gd`.

Server tests: 37/37. Exported game: chat/fallback 21/21, boots 16/16 and
outcomes 12/12. Five sampled source bot routes complete. Two actual clients
passed 19/19 through the public Render service, including text, emoji, mute,
reconnect, leaving and late-match exclusion. A separate real-time local search
fell back after 20.042 seconds. Simulated keyboard layouts and rendered
captures were checked on Windows; no Android phone was connected.

Render deploy `dep-dc03rnrm8hqs739evk0g` succeeded at commit
`2e6aabe253bfed14bd92a2573e574b9a7c7792c3`. No hosting plan was changed.
Validation: `../One-Pair-Coop-v0.64.0-validation.json`.

---

# ONE PAIR 0.63.0 — Android testing APK — 20 November 2026

Current APK: `../One-Pair-Android-v0.63.0.apk`, 86,970,609 bytes (87.0 MB),
Android code 74. Includes all 120 rooms and the 110 rebuilt expert circuits.
The previous package identity and local testing certificate are retained.
ARM64 and ARMv7 release libraries, signatures, archive integrity, provider
authorities and package alignment pass. Development files and retired WebP
room thumbnails are excluded. Current PNG thumbnails use the existing lossy
import settings while their editable source images remain intact.

Exact APK resources passed 125 expert-rule checks, 120 current-thumbnail
checks, 16 boot-motion checks, 12 result/retry checks and 13 story/save checks
using Godot on Windows. No Android phone was connected for execution testing.
See `../One-Pair-Android-v0.63.0-validation.json` for package and route results.

---

# ONE PAIR 0.63.0 — expert preview — 20 November 2026

The current Windows preview contains ten unchanged introductory rooms and 110
rebuilt six-seed expert circuits. Source routes pass 110/110 with two-player
inputs and 110/110 with the shipping bot. The permanent-door-footing adjustment
was then replayed across all 13 affected bloom rooms in both modes, with the
first ten rooms also rechecked. Expert rules pass 125/125, story/retry/save
migration 13/13, planted boots 16/16, relay tests 31/31 and actual two-client
multiplayer 12/12 locally and 12/12 through the public Render service.

Negative controls: rushing without hazard waits loses in 9 of 12 sampled rooms;
omitting air steering misses the landing in 2 of 4 sampled rooms. These are
specific input tests, not a human difficulty or enjoyment rating.

All 110 rooms have native visual captures and refreshed room thumbnails.
Render protocol 16 is live at commit 791e5475e9dce9a878d6b7dba729010dee31ab07,
deploy dep-dc01uqojo6nc73eqcet0. Older clients remain isolated by protocol.

Windows preview: ../One-Pair-Expert-v0.63.0/Play Expert Rooms.cmd.
The Android testing APK is now also available as version 0.63.0 (see above).
No Android phone was connected for this update.

The exported Windows resources passed 125 expert-rule checks, 13 story/save
checks, 16 planted-boot checks, 12 result/retry UI checks, nine complete input
routes, four complete bot routes and 12 public two-client multiplayer checks.
The standalone executable also started successfully. Validation and its exact
file hash are in ../One-Pair-Expert-v0.63.0-validation.json.

---

# ONE PAIR 0.62.0 — previous Android release — 19 November 2026

Rooms 1–5 retain their original data and routes. Rooms 6–60 now use strict
physical teamwork rules, with 23 substantially rebuilt shared routes and
56 curated risk/landing changes. See STORY-PROGRESSION-v62.md and the adjacent
room-by-room JSON for the new puzzle intent and difficulty progression.

Character reactions celebrate handoffs, launches, seeds and close escapes.
Bounded sculpted-star effects, route wisps and door light respect pause and
reduced motion. Loss reaches Retry in 0.72 seconds (0.32 with reduced motion),
with one-key keyboard retry. Planted boots and collision bodies are unchanged.
Only rebuilt-room best scores reset; unlocks, cosmetics, tutorial records and
expansion records remain. The preview uses a separate save.

Verification: 120/120 input-only routes and 120/120 routes with the shipping
Mint bot. The room audit found 120 distinct layouts/titles, supported switches
and flowers and clear lift shafts. All 55 changed rooms were visually reviewed
and have fresh thumbnails. The exported Windows pack passed 124 mechanism/touch
checks, 13 story/reaction checks, 16 boot checks, 12 outcome checks, ten sampled
full routes and 15 live public multiplayer checks. Rules passed 24/24, onboarding
passed, and relay tests passed 29/29. No phone was tested. Automated completion
proves a usable route; human enjoyment and difficulty still need playtesting.

Render is live on protocol 15 at commit 9fe8e026190d0ec40cfb1e71fe61181d1fce0e5f,
deploy dep-dbvdhsmc6qcc73avn6m0. Public health and two-world checks passed.
Previous clients remain isolated from the rebuilt story layouts.

Preview: ../One-Pair-Story-v0.62.0/Play New Story Rooms.cmd.
Validation: ../One-Pair-Story-v0.62.0-validation.json.
Android testing APK exported: ../One-Pair-Android-v0.62.0.apk, 79,490,559 bytes,
code 73. Signature v2/v3, archive integrity, 16 KB ZIP/ELF alignment, release native
libraries, unique providers, excluded development files and all 120 thumbnails
passed. APK resources passed 124 mechanism/touch, 13 story/reaction, 16 boot,
12 outcome checks and eight sampled input-only routes on Windows. The package
retains the previous signing certificate for updates. No Android phone was connected.
The exact APK resources also passed 15/15 live public multiplayer checks on Windows.
Android validation: ../One-Pair-Android-v0.62.0-validation.json.

---

# Android testing APK — 19 November 2026

One-Pair-Android-v0.61.0.apk is the current compact testing package: 81,825,037 bytes, version 0.61.0, Android code 72. Includes all 120 rooms and the independent hard campaign. The previous package identity and signing certificate are retained for installation updates. This is a direct-install testing build.

Signature v2/v3, archive integrity, 16 KB ZIP/ELF alignment, release native libraries, unique provider authorities, exclusion of development files and all 120 room preview payloads passed. The exact APK resources passed 124/124 mechanism and touch checks on Windows. No phone was connected for Android execution. A live multiplayer retest from this computer encountered Cloudflare's security challenge (HTTP 403); this does not establish an Android connection result.

APK verification report: ../One-Pair-Android-v0.61.0-validation.json.

---

# ONE PAIR 0.61.0 — independent hard campaign

Rooms 61–120 have been re-authored from independent layouts and job sequences in tools/campaign_hard_*.py. The expansion now has six chapters: Crossed Routes, The Orchard Engine, Rising Waters, The Moonbell Works, The Fragile Canopy and The Garden’s Heart. See HARD-ROOMS-v61.md for the full room list and ARTWORK-v61.md for the new bramble sprite and generation prompt.

New gameplay includes deliberate Ring controls, crate sockets, rooted partner flowers, automatic ferry boarding pauses, and an optional multi-stop lift. New-room bots use actual controls and have no teleport recovery. Seed pickup no longer skips an unfinished landing in the bot plan. Boot handoffs between vertically separated ledges keep the bot on its current landing. Bramble beds have visible textured collision silhouettes. Bell platforms use textured stone and duplicate flower drawing at shared landings is suppressed.

All 60 new rooms were completed through input-only physics runs and with the shipping Mint bot. Across the full campaign, all 120 layouts and all 60 new task sequences are distinct. Old-room regression routes also completed (Room 40 was rechecked after restoring its legacy ferry steering). The exported Windows game passed 124 mechanism and touch checks, eight sampled full routes and 10 live multiplayer checks. Boot animation, room results and onboarding regressions passed. All 60 new thumbnails were rendered from the updated rooms. Time targets derive from verified runs.

The existing Render relay is live on protocol 14 at commit 24f31df49dceeaccec9cc9c6281354a70b05a849, deployment dep-dbuuebtckfvc73aaclb0. Relay tests passed 28/28. Corrected validation accepts crate-held door pads and crate-powered flower masks. Previous protocol rooms remain isolated.

Records for the rebuilt Rooms 61–120 are reset; original records, unlocks and cosmetic ownership remain. The desktop preview opens Chapter 7 using the existing separate preview save. An Android testing APK was exported on 19 November 2026; no Android device was tested. Automated completion proves a usable route, rather than a human difficulty or enjoyment rating.

Windows preview: ../One-Pair-Hard-Rooms-v0.61.0/Play Hard Rooms.cmd. Validation: ../One-Pair-Hard-Rooms-v0.61.0-validation.json.

---

# 0.23.0 / prepared Android code 30 — Windows and source only

No Android export in this revision. Existing APKs and their checksums remain 0.22.0/code 29. Windows is 0.23.0.0. Prices and Play service identifiers are intentionally unset. Native SDKs are vendored; export plugins and Gradle billing/game-services builds remain disabled until account setup. `tools/check_services.gd` prevents a configured-but-incomplete services build. See STORE-SETUP.md.

Protocol 9 was tested locally; it isolates redesigned opening rooms from code-29/protocol-8 rooms. Public deployment is pending because browser control was stopped. The Windows review launcher uses the local relay, not the old public protocol.

The compact resource exclusions are retained. New cosmetic atlases load lazily. No approved base character artwork, level or control was removed. Shop boot previews now preserve their source aspect ratio.

Validation and measurements: ../One-Pair-Preview-v30-validation.json. Android-device performance, native payments and Play Games login have not been tested in this revision. No live purchase or global score is simulated.

## Previous release (historical)

# ONE PAIR 0.22.0 / Android code 29

Clean release APK: 77,171,313 bytes, ARM64 and ARMv7, same package and signing certificate as the previous installation. Both APK filenames contain identical bytes. Windows remains 0.22.0.0.

Includes all 60 rooms, 12 rebuilt layouts, 16 ordered teamwork puzzles and corrected door/gate proportions. Floating controls and character artwork remain. Existing compact exclusions are retained; non-preview textures are unchanged from code 28. No active art or rooms were removed.

The final APK passed signature v2/v3, archive integrity, launcher, unique providers, release-library comparison and 16 KB alignment checks. Its exported resources passed 246 assertions, 60/60 fresh input-only routes, all 60 room renders and 35 live multiplayer checks. Tests used Windows Godot with the APK resource pack and no source fallback. No Android phone was connected.

Protocol 8 is already deployed to Render. Both phones need this gameplay version. Earlier protocols remain available in separate rooms. An earlier preview transfer interruption was not reproduced; the current APK-resource live checks passed.

Use tools/build.ps1 -Target Android to retain provider repair, signing and alignment. See ../One-Pair-Android-v29-validation.json and validation.json. Preview reports remain historical records. Normal Android progress is preserved by an in-place update; the separate Windows preview starts at Room 8 with all rooms unlocked.
