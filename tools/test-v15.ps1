param([string]$GodotPath='')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {
 $localEngine=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'
 $GodotPath=if(Test-Path -LiteralPath $localEngine){$localEngine}else{(Get-Command godot -ErrorAction Stop).Source}
}
foreach($suite in @('mechanisms_suite','mint_boots_suite','temple_play_suite','temple_suite','expansion_suite','coral_suite','ui_suite')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/$suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
& $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/temple_play_suite.gd -- --test --daily
if ($LASTEXITCODE -ne 0) {throw 'Daily play-throughs failed'}
& $GodotPath --path $projectRoot --fixed-fps 120 --script res://tests/collection_suite.gd -- --test
if ($LASTEXITCODE -ne 0) {throw 'Collection suite failed'}

