# ONE PAIR 0.66 — companion recovery

The previous companion could lose its steering when the boots changed feet
during a jump. Its old stall timer also restarted without choosing another
route. This update preserves the current landing through an exchange and
plans intermediate footholds after 1.6 seconds without progress toward a goal.

Recovery reads current terrain, solid arches, crates, active gates and vines,
safe landing spans, available springs and purple caps. It executes ordinary
movement, jump, drop and ride inputs. It does not reposition the companion or
give a barefoot friend a normal jump. A bounded route can be replaced if the
next landing remains blocked. The graph also supports the existing flower
transport implementation; an isolated powered-ride fixture verifies that path.

When the friends are apart, the former PASS button becomes CALL BOOTS or CALL
MINT. A call lasts up to 15 seconds. Mint approaches physically; boot delivery
waits until both friends land nearby and the receiver has standing room.
Calling never takes the human's boots automatically. A barefoot companion
that cannot reach a higher landing identifies the required meeting instead.
A deliberate gift is protected briefly, but an unused gift cannot hold up
the player's next turn indefinitely. Non-switch meeting stops use the actual
connected landing and exchange range, rather than an exact hidden coordinate.

Actual partner leaves remain necessary. Lift, carriage, balance-basket and
flower dependencies show contextual footprint markers. Pod gates, crossings,
boots, collisions and room difficulty are not bypassed to make the bot finish.

`scripts/companion_recovery.gd` implements the live planner.
`scripts/campaign_bot.gd` owns calls, task reconciliation and committed jumps.
`scripts/temple_hud.gd` presents the call/nearby-pass states.
Normal play retains at most 24 recovery events in
`user://companion-recovery.json`. They contain room, task, positions, seed IDs
and boot ownership, with no chat, room codes or account tokens. They stay local.

Verification: 120 authored input routes, 1,270 cooperation checks, the complete
Room 11 exploration/return detour, and 14 recovery assertions. The recovery
suite deliberately removes intermediate climb waypoints, changes boots during
flight, requests delivery across landings, checks impossible barefoot calls,
and exercises the powered flower implementation in an isolated fixture.
The packaged game repeats recovery and cooperation checks plus nine complete
room routes. See the adjacent versioned validation JSON for exact results.
These establish tested scenarios; they are not a guarantee for every possible
player sequence or 120 manual playtests. Android execution was not tested.

Current Windows review: `../One-Pair-Coop-v0.66.0/One Pair.exe`.
`Try Room 11 with Mint.cmd` starts a separate preview save with rooms unlocked.
The existing Android APK remains 0.63.0. No APK or server deployment was made.
