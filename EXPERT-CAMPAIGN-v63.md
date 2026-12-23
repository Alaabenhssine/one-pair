# ONE PAIR 0.63 — expert cooperation campaign

Rooms **11–120** are replaced: 110 advanced rooms after the unchanged ten-room introduction. The approved garden art, menus, pause screen, character shapes and control layout remain in use.

## What makes the rooms more demanding

Every expert room has six numbered, owner-coloured seed pods, with three jobs for each friend. A pod can require the real partner to hold its matching plate, the correct boot wearer, earlier pods, a completed crossing, a chosen bloom state or a crate in position. A crate cannot replace a partner on a seed plate. The door requires the complete circuit and both friends home.

The first six expert rooms are individual authored benchmarks. The remaining 104 compose three different authored cooperation mechanisms into distinct circuits, with eight height profiles and no duplicate complete layout or route. There are 21 reusable mechanisms, including reciprocal throws, partner-powered flowers, light-only crossings, crate passengers, two-colour pools, changing paths, timed roots, canopy patrols, balance baskets and collapsing stairs with solid waiting pockets. These are different combinations of shared mechanics, not 110 different mechanics.

Later rooms shorten collapsing-stone lifetimes and root openings, and raise the escape pond faster. Numbered pods and matching plates explain each job without displaying a complete solution. Optional mastery stars remain separate from reaching the exit.

## Movement, losses and animation

- Expert flower rides and seesaw throws require directional air control. They no longer guarantee a centred landing. A sculpted leaf marks the destination; a missed landing reaches the existing animated Retry screen.
- Closed roots follow their actual clock. Approaching them no longer opens them automatically. A warning precedes the floor roots growing and becoming dangerous.
- Clearing a section retires its patrol or falling acorns, so old hazards cannot create accidental hits during a later job. A platform shields a character below a falling acorn.
- The roof keeper can be bounced on from above with the boots; a side collision still hurts. Barefoot friends use the sheltered route. The impact compresses the beetle, lifts the boots and produces a small bounded burst.
- A returning boat releases a friend who has stepped onto the bank. Vertical lifts still pick up riders from their boarding floor. Planted foot contacts follow deck motion once, including delayed guest snapshots.
- Every house has a permanent footing, even when a coloured approach is asleep.

Retry resets the room, six-pod circuit, warnings and timing state. Pause freezes hazard time. The bot uses normal movement, jump, drop, ride and handoff inputs; expert rooms do not use teleport recovery.

Expert bot mode does not reveal waypoint arrows or step-by-step route instructions.
Mint coordinates boot handoffs while the player reads the actual garden mechanisms.
The introductory rooms keep their teaching guidance.

## Saves and multiplayer

Save rules version 12 preserves purchases, earned cosmetics, the first ten rooms and previously unlocked access. Scores and completion marks for the rebuilt rooms restart, placing the new journey at Room 11.

Multiplayer protocol 16 isolates these layouts from older clients. Both peers share six-seed progress, plate charge, floor warning deadlines and hazard activation times. The existing Render service is updated from private repository commit `791e5475e9dce9a878d6b7dba729010dee31ab07`.

## Editing and checking

Run `python tools/campaign_expert.py` from this project to regenerate the full expert campaign. Its sources are `campaign_expert_rooms.py`, `campaign_expert_garden.py`, `campaign_expert_stages.py` and `campaign_expert_compiler.py`. `EXPERT-ROOMS-v63.csv` describes each circuit. The original 0.62 seed data is retained for the unchanged introduction and comparison.

Current checks are `expert_rules_suite.gd`, `story_progression_suite.gd`, `boot_motion_suite.gd`, `campaign_playthrough.gd`, `bot_playthrough.gd` and `expert_online_suite.gd`. Full room routes use input only; contract fixtures separately position bodies to test specific rules. `--rush` and `--no-air-steering` are negative controls, not shipping modes. Older room-specific fixtures may describe retired layouts.

Completion tests establish reachability and rule correctness. They do not establish a human difficulty rating, enjoyment or client satisfaction. The Android testing APK is available as `../One-Pair-Android-v0.63.0.apk` (87.0 MB, code 74). Package and exact exported-resource checks ran on Windows; no Android phone was connected for execution testing.
