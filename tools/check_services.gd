extends SceneTree
func _initialize():
 var settings=ConfigFile.new();settings.load("res://services.cfg")
 var exports=ConfigFile.new();exports.load("res://export_presets.cfg")
 var errors=[]
 var billing=bool(settings.get_value("store","enabled",false))
 var games=bool(settings.get_value("games","enabled",false))
 var plugins=ProjectSettings.get_setting("editor_plugins/enabled",PackedStringArray())
 if billing or games:
  if not exports.get_value("preset.0.options","gradle_build/use_gradle_build",false):errors.append("Google services require an Android Gradle build.")
  if not FileAccess.file_exists("res://android/build/build.gradle"):errors.append("Install the Godot Android build template first.")
 if billing:
  if not str(settings.get_value("store","verification_url","")).begins_with("https://"):errors.append("Billing needs the HTTPS verification service.")
  if not "res://addons/GodotGooglePlayBilling/plugin.cfg" in plugins:errors.append("Enable the Google Play Billing export plugin.")
 if games:
  if str(settings.get_value("games","game_id","")).is_empty() or str(settings.get_value("games","leaderboard_id","")).is_empty():errors.append("Play Games needs the project and leaderboard IDs.")
  if str(exports.get_value("preset.0.options","godot_play_game_services/game_id",""))!=str(settings.get_value("games","game_id","")):errors.append("The Android export and service game IDs must match.")
  if not "res://addons/GodotPlayGameServices/plugin.cfg" in plugins:errors.append("Enable the Play Games export plugin.")
 if bool(settings.get_value("ads","enabled",false)):
  if not exports.get_value("preset.0.options","gradle_build/use_gradle_build",false):errors.append("AdMob requires an Android Gradle build.")
  if not FileAccess.file_exists("res://android/build/build.gradle"):errors.append("Install the Godot Android build template first.")
  if not "res://addons/admob/plugin.cfg" in plugins:errors.append("Enable the AdMob plugin.")
  if not bool(settings.get_value("ads","use_test_ads",true)):
   if str(settings.get_value("ads","android_interstitial_id","")).is_empty():errors.append("Set [ads] android_interstitial_id to your AdMob ad unit.")
   if str(ProjectSettings.get_setting("admob/general/android/app_id","ca-app-pub-3940256099942544~3347511713")).begins_with("ca-app-pub-3940256099942544"):errors.append("Live ads need your own AdMob App ID (Project Settings > AdMob).")
 for message in errors:printerr(message)
 print("SERVICES: ","preview configuration verified; paid services disabled" if errors.is_empty() and not billing and not games else "ready for native integration tests" if errors.is_empty() else "configuration incomplete")
 quit(0 if errors.is_empty() else 1)
