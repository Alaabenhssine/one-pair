param([string]$GodotPath='', [string]$RelayUrl='ws://127.0.0.1:8789/play')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {$GodotPath=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'}
& node --test (Join-Path $projectRoot '..\one-pair-online\test\relay.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Relay tests failed'}
foreach($suite in @('cooperation_suite','quality_suite','refinement_suite','balance_suite','controls_suite','shared_boots_suite','campaign_catalog_suite')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/$suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
foreach($mode in @('--solo','--human')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/campaign_playthrough.gd -- --test $mode
 if ($LASTEXITCODE -ne 0) {throw "Campaign $mode failed"}
}
foreach($suite in @('cooperation_online_suite','controls_online_suite','balance_online_suite')) {
 & $GodotPath --headless --path $projectRoot --script "res://tests/$suite.gd" -- --test --online-test "--relay=$RelayUrl"
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
