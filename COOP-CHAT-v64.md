# ONE PAIR 0.64 — companion fallback and team chat

Quick Match gives a human partner 20 seconds to join. The client reads incoming
packets before evaluating the timeout, so an accepted real match wins. An empty
search closes its socket and queue membership before starting the existing Mint
companion locally. Cancel clears the deadline. Reconnects to a human room keep
the same partner and never trigger fallback. The AI controls Mint and the player
controls Coral; it is identified in the HUD, startup notice and conversation.

The companion retains the tested campaign controller and physical boot handoffs.
It answers teamwork phrases from current ownership and task state. Wait requests
hold for at most two simulation seconds, only on permanent ground in a room
without active hazards. Lifts, crumbling surfaces and expert escape circuits do
not stop. Arbitrary typed text receives a limited, explicitly AI response rather
than pretending to understand arbitrary instructions or impersonating a person.

The envelope beside DROP opens the sculpted clay chat tray during play. In the
lobby and result menus it appears at the upper right, clear of action buttons.
The tray slides up, rises above an overlay keyboard, accounts for resized windows
without counting the keyboard twice, and collapses secondary buttons when space
is limited. Reduced-motion mode settles immediately. Opening chat releases held
directions and queued jumps; typing movement keys cannot control a friend.
Live rooms continue running while typing. Offline companion rooms pause while
the tray is open, making it possible to coordinate without dying while typing.

Messages support 1–120 Unicode characters. Reactions use existing sculpted art:
wave, hearts, celebration, sparkles, handshake and sleep. Six quick phrases cover
hello, waiting, moving, boot passing, encouragement and retrying. The relay assigns
the sender and monotonically increasing message ID; clients cannot spoof either.
Control characters are removed, arbitrary formatting is rendered literally, and
only allowlisted reaction/phrase IDs pass. The per-player token budget allows
four immediate messages and refills one per 1.5 seconds, surviving reconnection.

Chat belongs only to the two room members and works in lobbies, playing, pauses
and results. The application neither stores nor logs message contents. Each client
keeps at most 40 messages in memory; leaving clears them. Reconnecting preserves
that local conversation but does not replay messages missed while disconnected.
Mute suppresses a partner's future messages and reactions; it does not cancel
the multiplayer room. Sending text waits for the server echo and preserves an
unconfirmed draft on error or timeout.

Client entry points: `scripts/coop_session.gd`, `scripts/team_chat.gd`,
`scripts/campaign_bot.gd`. Server validation: `../one-pair-online/room-chat.mjs`.
Chat is an additive capability on protocol 16; old clients continue to play with
the same room geometry, and old services are detected as lacking chat support.

Checks: `tests/team_chat_suite.gd`, `tests/team_chat_online_suite.gd` and
`tests/match_fallback_timing.gd`, plus the relay tests. Windows simulations and
actual public two-client tests pass. Android IME execution still requires an
Android device. This update does not generate an APK or change existing rooms.
