param([string]$GodotPath='', [string]$RelayUrl='ws://127.0.0.1:8787/play')
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
if (-not $GodotPath) {$GodotPath=Join-Path $projectRoot '..\..\work\toolchain\godot\Godot_v4.6-stable_win64_console.exe'}
& node --test (Join-Path $projectRoot '..\one-pair-online\test\relay.test.mjs')
if ($LASTEXITCODE -ne 0) {throw 'Relay tests failed'}
foreach($suite in @('shared_boots_suite','audio_loop_suite','ui_suite','facing_suite','pass_through_suite','temple_suite','campaign_mechanics_suite','playful_mechanics_suite','refinement_suite','quality_suite','balance_suite','controls_suite','campaign_catalog_suite')) {
 $suiteArgs=@('--headless','--path',$projectRoot,'--fixed-fps','120','--script',"res://tests/$suite.gd",'--','--test')
 if($suite -in @('audio_loop_suite','ui_suite','facing_suite','pass_through_suite','temple_suite')){$suiteArgs+='--legacy-rooms'}
 & $GodotPath @suiteArgs
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}
foreach($mode in @('--solo','--human')) {
 & $GodotPath --headless --path $projectRoot --fixed-fps 120 --script res://tests/campaign_playthrough.gd -- --test $mode
 if ($LASTEXITCODE -ne 0) {throw "Campaign $mode failed"}
}
foreach($suite in @('online_suite','campaign_online_suite','playful_online_suite','cable_online_suite','balance_online_suite','controls_online_suite')) {
 $suiteArgs=@('--headless','--path',$projectRoot,'--script',"res://tests/$suite.gd",'--','--test','--online-test',"--relay=$RelayUrl")
 if($suite -eq 'online_suite'){$suiteArgs+='--legacy-rooms'}
 & $GodotPath @suiteArgs
 if ($LASTEXITCODE -ne 0) {throw "$suite failed"}
}


