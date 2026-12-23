extends SceneTree
const Data=preload("res://scripts/collection.gd")
var app
var count=0
var failed=[]
func _initialize(): call_deferred("run")
func check(ok: bool, message: String):
	count+=1
	if not ok: failed.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n): await physics_frame
func tap_id(id: String):
	for h in app.hitboxes:
		if h.id==id:
			for down in [true,false]:
				var e=InputEventScreenTouch.new();e.index=0;e.pressed=down;e.position=h.rect.get_center()+app.position
				app._input(e)
			return
	check(false,"Missing target "+id)
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(2)
	var round_trips=true
	for payload in [1,2,3,4,5,6,7,8,307,308,309,310,311,312,313,1000,12345,32767]:
		var parsed=Data.decode(Data.encode(payload))
		if parsed.is_empty() or parsed.code!=Data.encode(payload): round_trips=false
	check(round_trips,"Campaign and daily code identities survive encode/decode including range edges")
	var rejected=true
	for code in ["","OP-","OP-1234","OP-AAAAA","https://x","OP-💛💛💛💛","123456","12345678","-123456",Data.encode(61),Data.encode(299)]:
		if not Data.decode(code).is_empty(): rejected=false
	check(rejected,"Malformed, reserved and prelaunch codes are rejected")
	var code=Data.story(2).code
	var typed=Data.decode("  "+code.to_lower()+"\n")
	check(not typed.is_empty() and typed.index==2,"Codes tolerate case and surrounding whitespace")
	var distinct={}
	for day in range(291,299): distinct[Data.daily(day).index]=true
	check(distinct.size()==8 and Data.daily(297)==Data.daily(297),"Daily rotation visits all eight tested rooms deterministically")
	check(Data.date(291)=="2026-10-19" and Data.date(297)=="2026-10-25","UTC calendar identity matches actual dates")
	app.action("daily");tap_id("play_daily")
	check(app.screen=="play" and app.run_context.kind=="daily","Daily play button starts the dated room")
	var context=app.run_context.duplicate();app.action("restart")
	check(app.run_context==context,"Retry preserves daily identity")
	app.passes=5;app.complete_room()
	check(app.progress.completed.is_empty() and app.progress.collection.daily_bests[context.date]==5,"Daily completion records separately from campaign unlocks")
	var wallet=app.progress.collection.tokens
	app.start_room(context.index,context);app.passes=3;app.complete_room()
	check(app.progress.collection.tokens==wallet and app.result_best()==3,"Daily replay improves best without duplicating tokens")
	tap_id("next");check(app.screen=="play" and app.run_context.date!=context.date and app.level!=context.index,"Daily result starts a different dated room")
	app.action("archive")
	tap_id("archive_0");check(app.screen=="challenge" and app.collection_ui.preview.code==context.code,"Archive opens correct dated challenge")
	tap_id("save_preview");tap_id("save_preview")
	check(app.progress.collection.saved_codes.size()==1,"Saving an offline room is idempotent")
	app.action("archive");tap_id("toggle_saved");tap_id("archive_0")
	check(app.screen=="challenge" and app.collection_ui.preview.code==context.code,"Saved collection opens its exact room")
	app.action("code")
	for c in code: tap_id("key_"+c)
	tap_id("find_code");tap_id("play_preview")
	check(app.screen=="play" and app.level==2 and app.run_context.kind=="code","Phone keyboard enters a code and starts its room")
	app.passes=2;app.complete_room()
	check(app.progress.completed.is_empty() and app.progress.collection.code_bests[code]==2,"Code result does not bypass campaign progression")
	var tokens=app.progress.collection.tokens
	app.start_room(2);app.passes=1;app.complete_room()
	check(app.progress.completed.has(2) and app.progress.collection.tokens==tokens,"Campaign and code clears cannot claim the same room reward twice")
	app.action("share");tap_id("copy_code")
	check(DisplayServer.clipboard_get()==code,"Sharing copies the actual room code")
	app.action("share_back");check(app.screen=="clear","Share closes back to result")
	app.action("code");app.collection_ui.code_input="0000";tap_id("find_code")
	check(app.screen=="invalid_code","Invalid code presents a recoverable error")
	tap_id("key_<");check(app.screen=="code" and app.collection_ui.code_input=="000","Editing an invalid code clears its error state")
	app.progress.collection=Data.defaults();app.action("wardrobe");tap_id("shop_item_raincloud")
	tap_id("shop_tokens")
	check(app.progress.collection.tokens==240 and not "raincloud" in app.progress.collection.owned,"Looks are never bought with coins (Google Play only)")
	check(app.screen=="item","Buying stays on the item page")
	app.progress.collection.owned.append("raincloud");tap_id("shop_tokens")
	check(app.progress.collection.equipped.boots=="raincloud" and app.toast_text.contains("equipped"),"An owned look equips with a confirmation")
	tap_id("shop_tokens")
	check(app.progress.collection.tokens==240,"Equipping an owned cosmetic never charges")
	app.action("wardrobe");tap_id("shop_tab_theme");app.progress.collection.owned.append("sea-glass");app.configure_buttons();tap_id("shop_item_sea-glass");tap_id("shop_tokens")
	check(app.progress.collection.equipped.theme=="sea-glass","An owned room palette equips")
	app.start_room(0);await frames(20)
	check(app.actors[0].boot_style=="raincloud" and app.actors[1].boot_style=="raincloud" and app.theme_backdrop.visible,"Cosmetics reach both characters and gameplay backdrop")
	app.progress.collection.tokens=0
	var standing=app.actors[0].standing_height
	Data.buy(app.progress.collection,"classic");app.apply_cosmetics()
	check(app.actors[0].standing_height==standing,"Equipping boots leaves physics dimensions unchanged")
	check(Data.buy_bundle(app.progress.collection)=="insufficient" and not "scarf" in app.progress.collection.owned,"An unaffordable legacy token bundle leaves ownership unchanged")
	check(Data.bundle_price(app.progress.collection)==120,"Legacy bundle prices only its unowned scarf")
	Data.reward(app.progress.collection,"bundle-test",120);Data.buy_bundle(app.progress.collection)
	check(app.progress.collection.tokens==0 and app.progress.collection.equipped.friend=="scarf","Legacy earned-token bundle equips its three items atomically")
	Data.buy_bundle(app.progress.collection);check(app.progress.collection.tokens==0,"Equipping a complete legacy bundle charges no additional tokens")
	app.action("wardrobe");tap_id("shop_tab_theme");tap_id("shop_item_moonlight")
	check(app.boutique.selected=="moonlight","Room-theme cards select the actual style")
	var original_preview=app.collection_ui.preview_room
	for i in range(app.Rooms.COUNT): tap_id("shop_room_next")
	check(app.collection_ui.preview_room==original_preview,"Room-theme preview browses and wraps all sixty rooms")
	app.back();check(app.screen=="wardrobe","Theme detail returns to wardrobe")
	app.start_room(0);app.action("pause");app.action("settings");app.action("help");app.back()
	check(app.screen=="settings","Help returns to the settings it came from")
	app.back();check(app.screen=="pause" and app.run_exists,"Settings returns to the preserved paused run")
	var positions=[app.actors[0].position,app.actors[1].position]
	app.action("settings");app.action("access");app.action("preview");await frames(30)
	var practice_start=app.control_preview.actors[0].position.x
	app.pointer_ids[5]="right";await frames(70);app.pointer_ids.clear()
	check(app.control_preview.actors[0].position.x>practice_start+30,"Controls preview responds to held movement")
	app.pass_requested=true;await frames(2)
	check(app.control_preview.passes==1,"Controls preview performs a real role transfer")
	app.back();app.back();app.back()
	check(app.screen=="pause" and positions==[app.actors[0].position,app.actors[1].position],"Leaving practice restores the untouched paused game")
	app.save_path="user://collection-test-save.json";app.test_mode=false;app.save_progress()
	var snapshot=app.progress.collection.duplicate(true);app.progress.collection=Data.defaults();app.load_progress()
	check(app.progress.collection==snapshot,"Wallet, ownership, equipment and records survive save/reload")
	DirAccess.remove_absolute(app.save_path);app.test_mode=true
	var clean=Data.clean({"tokens":-10,"owned":["made-up",null,"raincloud"],"equipped":{"boots":"moonlight","theme":"made-up"},"daily_bests":{"bad":0},"code_bests":{code:3,"bad":9},"saved_codes":[code,code,"bad"]})
	check(clean.tokens==0 and clean.equipped.boots=="classic" and clean.saved_codes.size()==1 and clean.code_bests.size()==1,"Corrupt collection fields are rejected without losing valid saved content")
	var report={"checks":count,"passed":count-failed.size(),"failures":failed}
	var f=FileAccess.open("res://../../work/collection-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",count-failed.size(),"/",count," passed");quit(0 if failed.is_empty() else 1)

