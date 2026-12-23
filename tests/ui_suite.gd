extends SceneTree
var app
var count=0
var failed=[]
func _initialize():call_deferred("run")
func check(ok: bool, message: String):
	count+=1
	if not ok: failed.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func touch(index: int, at: Vector2, pressed: bool):
	var e=InputEventScreenTouch.new();e.index=index;e.position=at+app.position;e.pressed=pressed;app._input(e)
func tap(at: Vector2):touch(0,at,true);touch(0,at,false)
func swipe(from:Vector2,to:Vector2):
	touch(0,from,true)
	var drag=InputEventScreenDrag.new()
	drag.index=0;drag.position=to+app.position
	app._input(drag)
	touch(0,to,false)
func frames(n: int):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(2)
	app.set_screen("home");tap(app.MenuArt.HOME_HITS.continue.get_center())
	check(app.screen=="coop_home","Play Together opens private online rooms")
	check(app.hit(app.coop_ui.QUICK_MATCH.get_center())=="online_match","Play Together offers Quick Match")
	check(app.hit(app.coop_ui.PRIVATE_ROOM.get_center())=="online_create","The garden door tile creates a private room")
	check(app.hit(app.coop_ui.BOT_ROOM.get_center())=="play_with_bot","The Mint tile opens offline bot play")
	var private_room:Rect2=app.coop_ui.PRIVATE_ROOM
	var join_room:Rect2=app.coop_ui.JOIN_ROOM
	var gutter=Vector2((private_room.end.x+join_room.position.x)*0.5,private_room.get_center().y)
	check(app.hit(gutter)=="","The space between the private room and room code tiles is not tappable")
	tap(app.coop_ui.JOIN_ROOM.get_center())
	await frames(3)
	check(app.coop_ui.code_input.visible and app.coop_ui.code_input.has_focus() and app.hit(app.coop_ui.JOIN_CONFIRM.get_center())=="online_join","Join with code opens the focused numeric input and submit button")
	app.coop_ui.code_input.text="12a345";app.coop_ui.clean_code(app.coop_ui.code_input.text)
	check(app.coop_ui.code_input.text=="12345","Room-code input keeps only digits")
	tap(Vector2(80,77))
	check(app.screen=="coop_home" and not app.coop_ui.code_input.visible,"Back closes the code field before leaving Play Together")
	app.start_room(0)
	await frames(30)
	var x=app.actors[0].position.x;touch(3,preload("res://scripts/temple_hud.gd").CONTROLS.right.get_center(),true);await frames(45)
	check(app.actors[0].position.x>x+20,"Holding a phone touch walks")
	touch(3,preload("res://scripts/temple_hud.gd").CONTROLS.right.get_center(),false);await frames(35)
	check(absf(app.actors[0].velocity.x)<1,"Releasing phone touch brakes")
	tap(Vector2(810,50));check(app.screen=="pause","Pause button matches visible position")
	tap(Vector2(430,990));check(app.screen=="play","Resume button matches visible position")
	app.start_room(2);await frames(30)
	# The boots pass between friends standing together.
	app.actors[0].position=app.actors[1].position+Vector2(-60,0);app.actors[0].reset_physics_interpolation();await frames(10)
	touch(1,preload("res://scripts/temple_hud.gd").CONTROLS.right.get_center(),true);touch(2,preload("res://scripts/temple_hud.gd").CONTROLS.pass.get_center(),true);await frames(2)
	check(app.boots_owner==1 and app.passes==1 and app.pointer_ids.has(1),"Two fingers can move and pass together")
	touch(1,preload("res://scripts/temple_hud.gd").CONTROLS.right.get_center(),false);touch(2,preload("res://scripts/temple_hud.gd").CONTROLS.pass.get_center(),false)
	app.last_screen="pause";app.set_screen("settings");tap(app.SETTINGS_AUDIO[0].get_center())
	check(absf(app.progress.music-0.5)<0.01,"Music slider follows touch position")
	var haptics=app.progress.haptics
	tap(app.SETTINGS_HAPTICS.get_center());check(app.progress.haptics!=haptics,"Haptics row changes the setting")
	tap(app.settings_row(0).get_center());check(app.screen=="access","Accessibility row matches artwork")
	tap(Vector2(730,830));check(app.progress.reduced_motion,"Reduced-motion switch changes actual animation")
	var accessibility=app.AccessibilityUI
	for i in range(accessibility.OPTIONS.size()):
		check(app.hit(accessibility.option(i).get_center())==accessibility.OPTIONS[i][0],"Accessibility row %d matches its switch"%i)
	tap(accessibility.PREVIEW.get_center())
	check(app.screen=="control_preview","Accessibility opens live practice")
	for id in accessibility.CONTROLS:
		check(app.hit(accessibility.CONTROLS[id].get_center())==id,"Practice sculpted "+id+" control has an aligned touch target")
	check(app.hit(Vector2(393,1555))=="","The space between movement and action buttons is clear")
	tap(accessibility.CONTROLS.pass.get_center());await frames(3)
	check(app.control_preview.passes==1 and app.control_preview.boots_owner==1,"Practice pass changes the wearer")
	tap(accessibility.RESET.get_center())
	check(app.control_preview.passes==0 and app.control_preview.boots_owner==0,"Reset restores the practice room")
	tap(accessibility.PREVIEW_BACK.get_center())
	check(app.screen=="access","Practice returns to Accessibility")
	app.set_screen("daily")
	check(app.hit(app.MenuArt.DAILY_HITS.copy_daily.get_center())=="copy_daily" and app.hit(app.MenuArt.DAILY_HITS.archive.get_center())=="archive","Daily room keeps code copying and archive navigation")
	tap(app.MenuArt.DAILY_HITS.code.get_center());check(app.screen=="code","Daily room code button opens the entry page")
	app.set_screen("daily")
	tap(app.MenuArt.DAILY_HITS.play_daily.get_center());await frames(6)
	var today=app.Collection.daily(app.Collection.today())
	check(app.screen=="play" and app.run_context.code==today.code and app.level==today.index,"Play today loads the room shown on the daily card")
	app.set_screen("offer")
	tap(app.OfferUI.HITS.offer_noads.get_center());check(app.screen=="subscription","Garden Specials opens the No Ads plan")
	check(app.hit(app.boutique.SUBSCRIBE.get_center())=="shop_subscribe" and app.hit(app.boutique.MANAGE.get_center())=="shop_manage" and app.hit(app.boutique.RESTORE.get_center())=="shop_restore","No Ads plan actions line up with the new buttons")
	app.set_screen("offer")
	tap(app.OfferUI.HITS.offer_later.get_center());check(app.screen=="home","Maybe later dismisses Garden Specials")
	app.progress.reduced_motion=false
	app.set_screen("offer");app.advance_clay_motion(0.0);app.screen_age=0.42
	tap(app.OfferUI.HITS.offer_later.get_center())
	check(app.screen=="offer" and app.clay_offer_exit>=0.0,"Garden Specials slides out when animations are enabled")
	app.advance_clay_motion(0.18)
	check(app.screen=="home","The popup animation returns to Home")
	app.progress.reduced_motion=true
	app.set_screen("offer")
	var packs=app.OfferUI.featured(app)
	var pack=packs[0]
	for i in range(packs.size()):
		check(app.hit(app.OfferUI.PACK_CARDS[i].get_center())=="offer_pack_"+packs[i],"The offer tile opens its featured pack")
	check(app.hit(Vector2(431,1142))=="","The gap between offer cards is inactive")
	tap(app.OfferUI.PACK_CARDS[1].get_center())
	check(app.screen=="pack_detail" and app.boutique.selected_pack==packs[1],"The rotating offer opens its pack contents directly")
	app.back()
	check(app.screen=="offer","Back from an offer's contents returns to Garden Specials")
	tap(app.OfferUI.HITS.offer_close.get_center());check(app.screen=="home","The popup close button returns to Home")
	app.set_screen("wardrobe");app.action("shop_tab_packs")
	check(app.hit(app.boutique.pack_details_button(app.boutique.card(0)).get_center())=="shop_pack_"+pack,"The pack contents button points to the right product")
	var start:Vector2=app.boutique.pack_details_button(app.boutique.card(0)).get_center()
	var toast_before=app.toast_text
	swipe(start,start-Vector2(0,65))
	check(app.screen=="wardrobe" and app.boutique.scroll_offset()==65 and app.toast_text==toast_before,"Swiping from a details button scrolls without opening the pack")
	swipe(Vector2(421,1320),Vector2(421,1320-app.boutique.PACK_STEP+65))
	var next_pack=app.OfferUI.Catalog.BUNDLES.keys()[1]
	var second_pack:Vector2=app.boutique.pack_details_button(app.boutique.card(1)).get_center()
	check(app.hit(second_pack)=="shop_pack_"+next_pack,"Scrolling aligns the next pack's details button")
	tap(second_pack)
	check(app.screen=="pack_detail" and app.boutique.selected_pack==next_pack and app.services.pending_purchase.is_empty(),"Opening pack contents leaves checkout untouched")
	check(not app.boutique.shelf_frame.is_visible_in_tree(),"Pack details hide the scrolling list")
	check(app.hit(app.boutique.pack_buy_button().get_center())=="","A preview price cannot start a purchase")
	tap(app.MenuStyle.MENU_BACK.get_center())
	check(app.screen=="wardrobe" and app.boutique.scroll_offset()==app.boutique.PACK_STEP,"Returning from details preserves the pack scroll position")
	check(app.hit(app.boutique.no_ads_rect().get_center())=="shop_subscription","The compact Packs tab keeps its No Ads link")
	app.action("shop_tab_trail")
	check(app.boutique.scroll_offset()==0,"Changing shop category starts at the top")
	var wheel=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN;wheel.pressed=true
	wheel.position=Vector2(435,900)+app.position
	app._input(wheel)
	check(app.boutique.scroll_offset()>0,"The mouse wheel scrolls the same catalog")
	app.action("shop_tab_packs")
	swipe(Vector2(421,1330),Vector2(421,875))
	check(app.boutique.shelf_frame.is_visible_in_tree() and app.boutique.scroll_offset()>0,"Scrolled pack cards are visible inside Shop")
	tap(app.Navigation.rect(0).get_center())
	check(app.screen=="home" and not app.boutique.shelf_frame.is_visible_in_tree(),"Going Home hides the scrolling pack layer")
	tap(app.Navigation.rect(2).get_center())
	check(app.screen=="wardrobe" and app.boutique.shelf_frame.is_visible_in_tree(),"Reopening Shop restores its catalog")
	tap(app.MenuStyle.MENU_BACK.get_center())
	check(app.screen=="home" and not app.boutique.shelf_frame.is_visible_in_tree(),"The Shop back button also hides the catalog")
	app.progress.reduced_motion=false;app.set_screen("home")
	var play=app.MenuArt.HOME_HITS.continue
	touch(0,play.get_center(),true);app.advance_clay_motion(0.04)
	check(app.clay_press_at(play)>0.4,"The Play button depresses under touch")
	touch(0,Vector2.ZERO,false);app.advance_clay_motion(0.12)
	check(is_zero_approx(app.clay_press_at(play)),"Releasing the button outside returns its face without opening a menu")
	app.set_screen("rooms")
	for i in range(8):check(app.hit(app.room_card(i).get_center())=="room_"+str(i),"Room card %d has aligned touch target"%(i+1))
	# Exercise persistent data with an isolated save file; never overwrite player data.
	app.save_path="user://ui-test-progress.json";app.test_mode=false
	app.progress.completed=[0,1];app.progress.bests={"0":0,"1":2};app.save_progress()
	app.progress.completed=[];app.progress.bests={};app.load_progress()
	check(app.progress.completed.size()==2 and int(app.progress.bests["1"])==2,"Progress and best counts survive save/reload")
	app.progress.bests["1"]=1;app.save_progress();app.progress.bests={};app.load_progress()
	check(int(app.progress.bests["1"])==1,"Existing save is replaced atomically")
	DirAccess.remove_absolute(app.save_path);app.test_mode=true
	var report={"checks":count,"passed":count-failed.size(),"failures":failed}
	var f=FileAccess.open("user://ui-test-report.json",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",count-failed.size(),"/",count," passed");quit(0 if failed.is_empty() else 1)
