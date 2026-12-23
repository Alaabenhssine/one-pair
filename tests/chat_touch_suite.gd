extends SceneTree
## Real touch events for the chat button, including while another finger moves.
var app
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	if ok:passed+=1
	else:failed+=1
	print("PASS " if ok else "FAIL ",text)
func touch(index:int,at:Vector2,down:bool):
	var event=InputEventScreenTouch.new();event.index=index;event.pressed=down
	event.position=root.get_final_transform()*(at+app.position)
	Input.parse_input_event(event);Input.flush_buffered_events()
	await process_frame
func tap(index:int,at:Vector2):
	await touch(index,at,true);await touch(index,at,false)
func middle(control:Control)->Vector2:return control.get_global_rect().get_center()-app.position
func run():
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app)
	app.set_physics_process(false);app.offer_checked=true;app.progress.reduced_motion=true
	app.start_room(0);app.coop.simulation_only=true
	app.coop.slot=1;app.coop.local_character=1;app.coop.token="fixture";app.coop.code="123456";app.coop.active=true
	for i in range(4):await process_frame
	var chat=app.team_chat;var envelope=chat.OPEN_RECT.get_center();var left=Vector2.ZERO
	for h in app.hitboxes:
		if h.id=="left":left=h.rect.get_center()
	check(app.screen=="play" and left!=Vector2.ZERO,"An online match with a move button is showing")
	await tap(0,envelope)
	check(chat.opened,"One finger opens chat")
	await tap(0,middle(chat.close_button))
	check(not chat.opened,"One finger closes chat")
	await touch(0,left,true)
	check(app.pointer_ids.get(0,"")=="left","A held finger moves the player")
	await tap(1,envelope)
	check(chat.opened,"A second finger opens chat while the first is moving")
	chat.sent_at=-100
	chat.notice.text=""
	await tap(1,middle(chat.quick_grid.get_child(0)))
	check(not chat.notice.text.is_empty(),"Quick messages respond while the first finger is still down")
	await tap(1,middle(chat.field))
	check(chat.field.has_focus(),"The text box accepts the second finger")
	await tap(1,middle(chat.close_button))
	check(not chat.opened,"The second finger closes chat")
	await touch(0,left,false)
	check(app.pointer_ids.is_empty(),"Lifting both fingers stops movement")
	await tap(0,envelope)
	check(chat.opened,"The button still works afterwards")
	var toggled=chat.muted
	await tap(0,middle(chat.mute_button))
	check(chat.muted!=toggled,"One tap toggles mute exactly once")
	chat.set_open(false)
	await touch(0,left,true);await touch(0,envelope,false)
	check(app.pointer_ids.is_empty() and not chat.opened,"A move finger lifted over the chat button stops moving")
	await touch(0,envelope,true);await touch(0,left,false)
	check(not chat.opened,"Sliding off the chat button cancels the tap")
	for screen in ["coop_pause","retry","coop_clear","coop_lobby"]:
		app.set_screen(screen);await process_frame
		await tap(0,chat.MENU_RECT.get_center())
		check(chat.opened,"Chat opens on "+screen);chat.set_open(false)
	print("RESULT ",passed,"/",passed+failed," chat touch checks")
	quit(0 if failed==0 else 1)
