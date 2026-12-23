param([string]$GodotPath='', [string]$RelayUrl='ws://127.0.0.1:8789/play')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {$GodotPath=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'}
& node --test (Join-Path $projectRoot '..\one-pair-online\test\*.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Server tests failed'}
foreach($suite in @('services','ui','quality','refinement','balance','controls','shared_boots','cooperation','campaign_catalog','campaign_mechanics','facing','pass_through','audio_loop')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script "res://tests/${suite}_suite.gd" -- --test
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
# Clipboard integration requires a graphical display; keep the window hidden.
$collection=Start-Process -FilePath $GodotPath -ArgumentList @('--path',('"'+$projectRoot+'"'),'--fixed-fps','120','--script','res://tests/collection_suite.gd','--','--test') -WindowStyle Hidden -Wait -PassThru
if ($collection.ExitCode -ne 0) {throw 'Collection UI checks failed'}
foreach($mode in @('--solo','--human')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/campaign_playthrough.gd -- --test $mode
 if ($LASTEXITCODE -ne 0) {throw "Campaign $mode failed"}
}
foreach($suite in @('cooperation_online','controls_online')) {
 & $GodotPath --headless --path $projectRoot --script "res://tests/${suite}_suite.gd" -- --test --online-test "--relay=$RelayUrl"
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
