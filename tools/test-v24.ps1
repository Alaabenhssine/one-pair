param([string]$GodotPath='', [string]$RelayUrl='ws://127.0.0.1:8787/play')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {$GodotPath=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'}
& node --test (Join-Path $projectRoot '..\one-pair-online\test\relay.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Relay checks failed'}
foreach($suite in @('shared_boots_suite','audio_loop_suite','ui_suite','facing_suite','pass_through_suite','temple_suite')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/$suite.gd" -- --test --legacy-rooms
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
foreach($suite in @('campaign_mechanics_suite','playful_mechanics_suite','campaign_catalog_suite','campaign_playthrough')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/$suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
& $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/campaign_playthrough.gd -- --test --solo
if ($LASTEXITCODE -ne 0) {throw 'Solo routes failed'}
# Start the Node relay separately. Real transport tests use real time.
& $GodotPath --headless --path $projectRoot --script res://tests/online_suite.gd -- --test --legacy-rooms --online-test "--relay=$RelayUrl"
if ($LASTEXITCODE -ne 0) {throw 'Two-peer regressions failed'}
& $GodotPath --headless --path $projectRoot --script res://tests/campaign_online_suite.gd -- --test --online-test "--relay=$RelayUrl"
if ($LASTEXITCODE -ne 0) {throw 'New campaign networking failed'}

& $GodotPath --headless --path $projectRoot --script res://tests/playful_online_suite.gd -- --test --online-test "--relay=$RelayUrl"
if ($LASTEXITCODE -ne 0) {throw 'Flower and hedge networking failed'}
