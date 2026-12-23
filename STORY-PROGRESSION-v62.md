# ONE PAIR 0.62 — the first sixty rooms

Rooms 1–5 retain their original layouts, routes and normal rules. Rooms 6–60
now use the strict physical teamwork rules from the hard campaign. There are
23 substantially re-authored shared routes, plus curated hazards, landings
and timing changes across the other story rooms. Rooms 61–120 retain their
authored layouts. The campaign still has 120 distinct layouts and titles.

## Progression

- 6–10: crates that free a partner's path, reverse seesaw launches, narrower
  leapfrog landings, colour-water stepping stones and the first timed seed.
- 11–20: changing bridge operators, a weight-sensitive twig route that powers
  the boot wearer's return flower, crumbling summit steps and raised exits.
- 21–30: passenger/operator lifts, multi-stop landings, manual bloom bells,
  a crate ride across a colour pond and a summit finish.
- 31–40: reciprocal powered flowers, a partner ferry, rising-water escapes,
  return bloom routes and exposed acorn crossings.
- 41–50: a beetle under a low passage, crumbling stone routes, crate rescues,
  acorn-shadow timing, faster flood preparation and precise split switches.
- 51–60: a seed-triggered escape, bell/drop/boot exchanges, a rescued landing
  and a final shared climb above rising water.

The three-star time targets derive from completed input-only runs, with a
shrinking margin through the story. These are optional mastery targets,
not arbitrary room deadlines. Danger still has a warning and safe waiting
space; failure rebuilds the same puzzle. Crates park in sockets, bells need
a deliberate Ring input, and the bot uses real controls without teleporting
through the revised rooms. Its acorn recovery also handles dropping out of
a threatened column instead of freezing beneath it.

## Character and reward animation

Mint and Coral react to a partner's launch, boot handoff, completed crossing
and collected seed. Close escapes receive a brief reaction and small star
burst; solved routes send sculpted star wisps toward the destination. The
door gets a warm opening glow. These are cosmetic: collision shapes, planted
boots and movement are unchanged. Effects are capped at 48 particles and
five wisps, stop when paused and respect reduced motion.

Loss animation now reaches Retry in 0.72 seconds (0.32 with reduced motion).
Keyboard players can restart with one press of R, Space or Enter. Touch
Retry and online shared retries retain the same room and mode.

## Saves and online compatibility

Only old best scores and stars for rebuilt Rooms 6–60 are reset. Tutorial
records, expansion records, unlocked rooms and cosmetic ownership remain.
The preview uses its own save. The existing Render service supports protocol
15; previous clients remain isolated from these new layouts. Both players
need this game version to play the rebuilt story together.

## Review

Source room audit: 120 unique layouts/titles, supported switches and flowers,
clear lift shafts. All 55 changed rooms have fresh engine-rendered previews.
See `STORY-PROGRESSION-v62.json` for room-by-room design intent and risk changes.
See the adjacent v0.62.0 validation report for final completion, animation,
mechanism, packaged-build and live multiplayer results. Automated completion
establishes a usable physical route; human enjoyment and phone performance
still need playtesting. Windows preview and a signed Android testing APK are available. The APK package
and its exact resources were checked; no physical Android device was connected.
