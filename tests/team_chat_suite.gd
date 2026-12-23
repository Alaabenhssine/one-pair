extends SceneTree
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",text)
func run():
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app)
	app.set_process_input(false);app.set_physics_process(false);app.offer_checked=true
	app.progress.completed=range(119);app.open_online_room(11)
	app.coop.search_deadline=app.coop.now()+1;app.set_screen("coop_match")
	check(not app.coop.try_bot_fallback() and app.bot==null,"Search waits the full 20 seconds")
	app.coop.search_deadline=app.coop.now()-1
	check(app.coop.try_bot_fallback() and app.bot!=null and app.screen=="play" and app.level==11,"An empty search starts the selected room with the real companion controller")
	check(not app.coop.active and app.coop.socket==null and app.run_context.match_fallback,"Fallback leaves the online queue and records AI mode")
	check(app.team_chat.messages.size()==1 and app.team_chat.messages[0].ai,"The partner is identified as AI in chat")
	app.team_chat.set_open(true);await process_frame
	check(app.team_chat.opened and app.team_chat.tray.visible,"The clay chat tray opens inside the game")
	var paused_time=app.run_seconds;app._physics_process(1.0/120.0)
	check(app.run_seconds==paused_time,"Offline companion rooms pause while their chat tray is open")
	app.key_direction=1;app.jump_requested=true;app.pointer_ids={3:"left"};app.team_chat.clear_controls()
	check(app.key_direction==0 and not app.jump_requested and app.pointer_ids.is_empty(),"Typing releases held movement and queued jumps")
	var key=InputEventKey.new();key.keycode=KEY_W;key.pressed=true;app._input(key)
	check(not app.jump_requested,"Typing a movement key does not make the character jump")
	app.team_chat.keyboard_override=700;app.team_chat.layout(1.0);await process_frame
	var bottom=app.team_chat.tray.position.y+app.team_chat.tray.size.y
	check(bottom<1200 and app.team_chat.tray.position.y>=0,"The composer moves above an overlaid keyboard")
	app.team_chat.keyboard_override=app.get_window().size.y*.67;app.team_chat.layout(1.0);await process_frame
	check(not app.team_chat.quick_grid.visible and app.team_chat.field.get_global_rect().end.y<=app.team_chat.tray.get_global_rect().end.y,"A tall keyboard collapses secondary actions while keeping the composer inside the tray")
	app.team_chat.keyboard_override=0;app.team_chat.layout(1.0)
	app.team_chat.sent_at=-100
	check(app.team_chat.send_message("quick","boots"),"A teamwork message reaches the AI companion")
	app.team_chat.bot_reply()
	check(app.team_chat.messages.back().ai and app.team_chat.messages.back().value.contains("boots"),"The AI answers using current boot ownership")
	app.team_chat.toggle_mute();var count=app.team_chat.messages.size();app.team_chat.add_message(0,"emoji","hearts",true)
	check(app.team_chat.messages.size()==count,"Mute suppresses partner reactions")
	app.team_chat.toggle_mute();app.team_chat.set_open(false)
	app.fail_room(1,"fall");app.set_screen("retry");app.action("restart")
	check(app.bot and app.run_context.match_fallback and app.team_chat.messages.size()>0,"Retry keeps the companion and room conversation")
	app.start_room(0);app.coop.slot=1;app.coop.local_character=1;app.coop.token="fixture";app.coop.code="123456"
	app.team_chat.reset()
	app.team_chat.receive({"id":1,"slot":0,"character":0,"kind":"text","value":"[b]Wait here[/b]"})
	app.team_chat.receive({"id":1,"slot":0,"character":0,"kind":"text","value":"duplicate"})
	check(app.team_chat.messages.size()==1 and not app.team_chat.log_view.bbcode_enabled,"Received messages are literal text and duplicate IDs are ignored")
	app.team_chat.receive({"id":2,"slot":0,"character":0,"kind":"emoji","value":"unknown"})
	check(app.team_chat.messages.size()==1,"Unsupported reactions are ignored")
	app.set_screen("coop_lobby")
	check(not app.team_chat.button_rect().intersects(Rect2(70,1495,723,135)),"Lobby chat cannot overlap Start together")
	app.bot=preload("res://scripts/campaign_bot.gd").new(app)
	check(not app.team_chat.is_bot_partner(),"A previous offline bot cannot impersonate the new human lobby partner")
	app.bot=null
	app.coop.leave(false)
	check(app.team_chat.messages.is_empty() and not app.team_chat.opened,"Leaving clears messages and closes the keyboard tray")
	app.set_screen("coop_match");app.coop.search_deadline=app.coop.now()-1;app.coop.token="human-matched"
	check(not app.coop.try_bot_fallback(),"An accepted human match wins against the timeout")
	app.coop.leave(false);app.set_screen("coop_match");app.coop.search_deadline=app.coop.now()-1;app.action("online_cancel_match")
	check(not app.coop.try_bot_fallback() and app.screen=="coop_home","Cancel cannot launch a delayed bot game")
	print("RESULT ",passed,"/",passed+failed," team chat and fallback checks")
	quit(0 if failed==0 else 1)
