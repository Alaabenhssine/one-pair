param([string]$GodotPath='', [string]$NodePath='', [string]$RelayUrl='ws://127.0.0.1:8787/play')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {$GodotPath=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'}
if (-not $NodePath) {$NodePath=(Get-Command node -ErrorAction Stop).Source}
& $NodePath --test (Join-Path $projectRoot '..\one-pair-online\test\relay.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Relay checks failed'}
# Run the relay separately before this test. Never run v19's permanent-boots
# expectations against v22: the user explicitly restored transferable boots.
& $GodotPath --headless --path $projectRoot --script res://tests/online_suite.gd -- --test --online-test "--relay=$RelayUrl"
if ($LASTEXITCODE -ne 0) {throw 'Two-player checks failed'}
foreach($suite in @('shared_boots_suite','audio_loop_suite','ui_suite','facing_suite','pass_through_suite','temple_suite')) {
 & $GodotPath --headless --path $projectRoot --script "res://tests/$suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
