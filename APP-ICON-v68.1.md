# ONE PAIR 0.68.1 — character app icon

The launcher icon now shows Mint and Coral together with one golden pair of
boots. The artwork uses the game's sculpted clay materials, expressive faces
and warm lighting against a deep garden-green background. It contains no
small lettering. The original flat boot icon remains in source as a fallback.

## Editable assets

- `artwork/launcher-v1/characters-master.png`: original transparent generated
  artwork, based on the game's existing character sheet. Kept out of exports.
- `assets/branding/app-icon-512.png`: project / desktop icon and final preview.
- `assets/branding/launcher-192.png`: Android legacy launcher tile.
- `assets/branding/launcher-foreground-432.png`: transparent adaptive subject.
- `assets/branding/launcher-background-432.png`: full opaque green backdrop.
- `tools/package_launcher.gd`: reproduces dimensions, layer placement and mask
  previews from the master without redrawing the characters.

The adaptive subject's substantial alpha fits within a 130px radius on the
432px layer, inside the central 66dp safe area. The adaptive layers have no
pre-applied corner masks. The Android launcher chooses its own outer shape.
The legacy preview has rounded corners. Circle, rounded and small-size proofs
are under `work/app-icon-v1` at the project workspace root.

The layer and mask rules follow the official Android documentation:
https://developer.android.com/develop/ui/compose/system/icon_design_adaptive

## Build scope and verification

Android version 0.68.1, code 80, changes the app icon and version metadata.
The companion and all room gameplay remain the 0.68.0 implementation.
The existing application ID and local testing certificate are retained.
The 0.68.0 desktop executable remains the current desktop game preview;
future desktop builds use the new project icon.

The adjacent Android validation report records final package integrity,
signing, launcher image checks and comparison of the companion runtime hashes
with 0.68.0. This icon update does not rerun the complete gameplay campaign.
No Android phone execution was performed for this build.
