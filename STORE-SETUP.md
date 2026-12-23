# Google Play preparation — 0.23.0

The preview is usable without a Play Console account. All cash prices are unset. Earned tokens still buy cosmetics. Nothing in this build takes payment, serves advertising or invents global rankings.

## Prepared in this revision

- Sixteen cosmetic looks: seven boots, four friend styles and five room palettes. Seven are new. All are cosmetic; no purchased movement advantage.
- Thirteen individual non-consumable products and two matching collections. The exact IDs and included items are in `../one-pair-online/store-catalog.json`, generated from `scripts/commerce_catalog.gd`.
- `onepair_ad_free`: Quiet garden, a planned monthly subscription. The screen includes recurring-price, cancellation and restore text. It is unavailable while advertising is unintegrated.
- Billing adapter with Google-localized prices, pending/cancel handling, secure server verification before granting, idempotent restores and expiry handling. Refund verification removes store-only ownership without removing token-earned looks or overlapping valid bundles.
- Home leaderboard entry, actual local journey points and a Play Games native leaderboard adapter. Score is 100 per completed room plus its best collected leaves. Purchases do not affect scores.
- Vendored SDKs and licenses: GodotGooglePlayBilling 3.3.0 (Billing 9.1.0), GodotPlayGameServices 3.4.0. Their Android export plugins remain disabled for the unconfigured preview.

## Activation, after an account and prices exist

1. Create the Play Console app and choose the permanent package name before the first store upload. The current direct-install package is `com.onepair.game.prototype`; current APKs use a development certificate. Set up production signing and Play App Signing separately.
2. Create the non-consumable IDs in the catalogue, set real regional prices, activate buy purchase options, and add license testers. Create the three coin packs (`onepair_coins_*`) as consumable one-time products; the app grants coins once per verified purchase token and then consumes it. All other products are non-consumable. Suggested USD prices are listed in `store-catalog.json` (`suggested_price`).
3. On the server only, set `PLAY_STORE_ENABLED=true`, `PLAY_PACKAGE_NAME`, and `PLAY_SERVICE_ACCOUNT_JSON` using secret storage. Grant that service account the required Play purchase verification/acknowledgement permissions. Never place its private key in the APK, source archive or client config. Deploy `commerce.mjs`, `store-catalog.json`, `server.mjs`, and the updated Dockerfile together.
4. Set `services.cfg` store enabled and the deployed HTTPS `/store/verify` URL. Enable `res://addons/GodotGooglePlayBilling/plugin.cfg` in Godot. Install the Android build template, enable Gradle export and produce an internal-track AAB. The simple direct-install template cannot load native billing plugins.
5. For rankings, create a Play Games project, register the package and signing certificate, create a numeric descending leaderboard, add testers, and enter `game_id`/`leaderboard_id`. Enable the Play Games export plugin; enter the same game ID in Android export. Scores are submitted by the authenticated client, not an authoritative anti-cheat service; do not use them for prize competitions.
6. Advertising remains a separate unfinished integration: choose a provider, configure placements/consent as required, and route every ad attempt through `PlayServices.ads_allowed()`. Test its behavior with verified subscriptions before enabling ads or selling Quiet garden. Do not sell an ad-removal subscription in the currently ad-free preview. Then configure an auto-renewing monthly base plan named `monthly`; the UI deliberately rejects trials and complex introductory offers until their disclosures are implemented.
7. Complete store privacy/data declarations for the integrations actually enabled. Test real purchase approval, cancellation, pending payment, restore on another device, refund, renewal, grace period, account hold, expiry, offline startup, sign-in cancellation and score sync through Play's test tracks. Desktop fixtures do not replace these checks.

## Remaining production work

Real Play account, products/prices, signing, credentials, native Gradle builds and phone tests are not completed. No ad provider is connected. Store-only cosmetic revocation occurs when that token is reverified; prompt revoked-purchase reconciliation after a token disappears from Play queries needs durable server entitlement records and refund notifications before commercial release. Ad-free entitlement is reverified on app start/resume, with an in-session limit of 24 hours; implement and test an offline entitlement policy with the chosen advertising integration before sale.

Current server protocol 9 was tested locally. The public Render server remains on protocol 8 because browser deployment was stopped. Old APKs continue using that server. Publish the prepared relay before shipping the new client for online play.

## References used for the implementation

- [Godot billing SDK](https://github.com/godot-sdk-integrations/godot-google-play-billing)
- [Godot Play Games SDK](https://github.com/godot-sdk-integrations/godot-play-game-services)
- [Play Billing integration](https://developer.android.com/google/play/billing/integrate)
- [Purchase verification API](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.productsv2/getproductpurchasev2)
- [Subscription verification API](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2/get)
- [Play Games leaderboards](https://developer.android.com/games/pgs/android/leaderboards)
