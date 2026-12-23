param(
 [string]$GodotPath='',
 [string]$NodePath='',
 [string]$RelayUrl='ws://127.0.0.1:8787/play',
 [switch]$Routes
)
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {
 $localEngine=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'
 $GodotPath=if(Test-Path -LiteralPath $localEngine){$localEngine}else{(Get-Command godot -ErrorAction Stop).Source}
}
if (-not $NodePath) {$NodePath=(Get-Command node -ErrorAction Stop).Source}
& $NodePath --test (Join-Path $projectRoot '..\one-pair-online\test\relay.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Relay protocol checks failed'}
# Start the service separately before this real-time two-peer check.
& $GodotPath --headless --path $projectRoot --max-fps 120 --script res://tests/online_suite.gd -- --test --online-test "--relay=$RelayUrl"
if ($LASTEXITCODE -ne 0) {throw 'Two-player connection checks failed'}
foreach($suite in @('online_jitter_suite','ui_suite','pass_through_suite','facing_suite','mechanisms_suite','mint_boots_suite','coral_suite','temple_suite','expansion_suite')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/$suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
if ($Routes) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/online_routes_suite.gd -- --test
 if ($LASTEXITCODE -ne 0) {throw 'Co-op campaign routes failed'}
}
