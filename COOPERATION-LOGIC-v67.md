# ONE PAIR 0.67 — physical cooperation and final climbs

Room 12's actual local stall record had all six seeds collected, Mint barefoot
on the 610 ledge, and the route expecting Mint at home on the 450 ledge while
Coral kept the boots. Giving Mint the pair made it stand still and return it.
The failure was reproduced on screen with manual key input before correction.

The current Android testing result is `../One-Pair-Android-v0.67.0.apk`, version
code 78. All 120 automated companion routes pass on the final source. Recorded
stall/plate-helper/end-of-route scenarios pass 12 assertions. Interrupted
landing fixtures cover 102 actual climbs. These fixtures do not establish
full-room completion for every possible player sequence. Package checks and
exact APK-resource replays are recorded in the versioned Android validation
report. Phone execution has not been verified; purchases and public rankings
still await the Google Play integration setup.

The controller now separates footwear needed to reach a landing from footwear
needed to work there. Either friend can need the boots after losing height.
A stranded plate helper can borrow them for travel and return them before
holding a leaf that requires a barefoot friend. The actual seed and plate
checks remain authoritative. A safe meeting walk also respects the human's
chosen footwear until an action genuinely requires a different role.

Handoffs look for headroom. Mint rolls out from under an arch to receive the
pair; Coral gets a clear-space marker. Delivery can use a reachable intermediate
landing when the original platform is outside passing range. Earned landings
are preserved where a nearby physical exchange is possible. The end of the
route rechecks both bodies rather than assuming an earlier home visit is final.

The recovery planner includes clear takeoff points beside arches. Its motor
must reach that takeoff before jumping, and landing checks distinguish real
destination platforms from same-height departure platforms. A capsule resting
close to a wall can step back into a conservative safe span and recover.
Human staging at a seesaw or leaf uses the actual end/plate footprint.

Verification distinguishes complete automated input routes, targeted physical
fixtures, and manual visual reproduction. The 102 final-landing perturbations
check arrival on the destination landing and valid pair ownership; they are
not 102 complete room playthroughs. The Room 12 regression checks actual room
completion as well as helper recovery and a route invalidated after completion.
See `../One-Pair-Android-v0.67.0-validation.json` for final package evidence.

The Android build includes the companion recovery, calls and room chat from
0.64–0.66, with the 0.67 cooperation fixes. It retains the existing package ID
and testing certificate so it can update the previous testing APK. Tests and
manual-debug controls are excluded from the installation package.

This remains a direct-install testing build. Automated checks cannot establish
every player sequence, and no Android phone execution was performed for this
export. Paid services remain disabled pending Google Play configuration.
