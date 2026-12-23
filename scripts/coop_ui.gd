extends RefCounted
const Style=preload("res://scripts/mint_style.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const MODE_ICONS=preload("res://assets/game/play-together-icons.png")
const BACK=Style.MENU_BACK
var app
var code_input: LineEdit
var editing_code=false
var join_top=518.0
var join_compact=0.0
var join_scale=1.0
var join_window_height=0.0
const CARDS=[Rect2(45,465,371,420),Rect2(447,465,371,420)]
const QUICK_MATCH=Rect2(55,735,753,202)
const PRIVATE_ROOM=Rect2(55,982,357,341)
const JOIN_ROOM=Rect2(451,982,357,341)
const BOT_ROOM=Rect2(55,1368,753,174)
const JOIN_CONFIRM=Rect2(145,1006,573,110)
const JOIN_PASTE=Rect2(267,1136,329,82)
const JOIN_TOP=518.0
const COPY_CODE=Rect2(562,232,191,70)
const CANCEL_MATCH=Rect2(145,1355,573,110)
func _init(owner):
	app=owner
	code_input=LineEdit.new();code_input.z_index=1
	code_input.max_length=6;code_input.caret_blink=true;code_input.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER;code_input.placeholder_text="6-DIGIT CODE";code_input.alignment=HORIZONTAL_ALIGNMENT_CENTER
	code_input.add_theme_font_override("font",app.body_bold);code_input.add_theme_font_size_override("font_size",44)
	code_input.add_theme_color_override("font_color",app.INK);code_input.add_theme_color_override("font_placeholder_color",app.MUTED)
	code_input.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	code_input.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	code_input.text_changed.connect(clean_code)
	code_input.text_submitted.connect(func(_value):action("online_join"))
	app.add_child(code_input);code_input.visible=false
func code_digits(value:String)->String:
	var clean=""
	for character in value:
		if not "0123456789".contains(character):continue
		clean+=character
		if clean.length()==6:break
	return clean

func clean_code(value: String):
	var clean=code_digits(value)
	if clean!=value:
		var caret=code_input.caret_column;code_input.text=clean;code_input.caret_column=mini(caret,clean.length())
func focus_code():
	# Android only raises the keyboard when editing *starts*. If the player
	# dismissed it with Back, the field is still focused and a second tap did
	# nothing, so restart editing and ask for the number pad explicitly.
	var was_editing=editing_code
	editing_code=true
	if not was_editing:
		join_top=JOIN_TOP;join_compact=0.0;join_scale=1.0
		join_window_height=app.get_window().size.y
		app.configure_buttons()
	code_input.grab_focus()
	if code_input.is_editing():code_input.unedit()
	code_input.edit();code_input.caret_column=code_input.text.length()
	show_keyboard.call_deferred()
	app.queue_redraw()
func show_keyboard():
	if not editing_code or not code_input.visible or not code_input.is_inside_tree():return
	if not code_input.has_focus():code_input.grab_focus()
	if not code_input.is_editing():code_input.edit()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_show(code_input.text,code_input.get_global_rect(),DisplayServer.KEYBOARD_TYPE_NUMBER,6,code_input.caret_column,code_input.caret_column)
func close_code():
	editing_code=false;code_input.unedit();code_input.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()
	app.configure_buttons();app.queue_redraw()

func join_rect(rect:Rect2,compact_y:float,compact_height:float)->Rect2:
	var offset=lerpf(rect.position.y-JOIN_TOP,compact_y,join_compact)
	var height=lerpf(rect.size.y,compact_height,join_compact)
	return Rect2(431.5+(rect.position.x-431.5)*join_scale,join_top+offset*join_scale,rect.size.x*join_scale,height*join_scale)

func join_confirm()->Rect2:return join_rect(JOIN_CONFIRM,381,102)
func join_paste()->Rect2:return join_rect(JOIN_PASTE,503,78)

func update_code_layout(delta:float,keyboard_pixels:float=-1.0):
	if not editing_code or app.screen!="coop_home":return
	if keyboard_pixels<0:
		keyboard_pixels=DisplayServer.virtual_keyboard_get_height() if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0.0
	var physical_y=float(app.get_window().size.y)
	if physical_y<=0:return
	if keyboard_pixels<=0:join_window_height=maxf(join_window_height,physical_y)
	# Some IMEs overlay the game and others shrink its window. Count occlusion once.
	var resized=maxf(0.0,join_window_height-physical_y)
	var occlusion=maxf(0.0,keyboard_pixels-resized)
	var visible_bottom=minf(1823.0,(physical_y-occlusion)*app.get_viewport_rect().size.y/physical_y-app.position.y)
	var keyboard=keyboard_pixels>0
	var top_limit=145.0 if visible_bottom>=765.0 else 116.0
	var available=maxf(0.0,visible_bottom-top_limit-26.0)
	var target_scale=clampf(available/641.0,0.25,1.0) if keyboard else 1.0
	var target_top=minf(JOIN_TOP,top_limit+(available-641*target_scale)*0.5) if keyboard else JOIN_TOP
	var blend=1.0 if app.progress.reduced_motion else 1.0-exp(-delta*20.0)
	var old=Vector3(join_top,join_compact,join_scale)
	var target=Vector3(target_top,1.0 if keyboard else 0.0,target_scale)
	var next=old.lerp(target,blend)
	if next.distance_to(target)<0.05:next=target
	if next==old:return
	join_top=next.x;join_compact=next.y;join_scale=next.z
	app.configure_buttons()

func position_code_field():
	var field=join_rect(Rect2(145,866,573,100),251,96)
	var font_size=roundi((48 if app.progress.large_labels else 44)*join_scale)
	if font_size!=code_input.get_theme_font_size("font_size"):code_input.add_theme_font_size_override("font_size",font_size)
	code_input.position=field.position
	code_input.size=field.size
func handle_input(event: InputEvent)->bool:
	if app.screen!="coop_home":return false
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and editing_code:
		close_code();app.get_viewport().set_input_as_handled();return true
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT:return false
		# A slightly larger target so a thumb on the edge still opens the keyboard.
		if code_input.visible and code_input.get_rect().grow(18).has_point(event.position-app.position):
			focus_code();app.get_viewport().set_input_as_handled();return true
	return false
func configure():
	if app.screen!="coop_home" and (editing_code or code_input.has_focus()):
		editing_code=false;code_input.unedit();code_input.release_focus()
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()
	code_input.visible=app.screen=="coop_home" and editing_code
	match app.screen:
		"coop_home":
			app.add_hit("online_back",BACK)
			if editing_code:
				position_code_field()
				app.add_hit("online_join",join_confirm().grow(8*join_scale))
				app.add_hit("online_paste",join_paste().grow(12*join_scale));return
			app.add_hit("online_match",QUICK_MATCH)
			app.add_hit("online_create",PRIVATE_ROOM)
			app.add_hit("online_code",JOIN_ROOM)
			app.add_hit("play_with_bot",BOT_ROOM)
		"coop_match":
			app.add_hit("online_cancel_match",Rect2(20,20,120,115))
			app.add_hit("online_cancel_match",CANCEL_MATCH)
		"coop_lobby":
			app.add_hit("online_leave",Rect2(20,20,120,115))
			if not app.coop.quick_match:app.add_hit("online_copy",COPY_CODE.grow_individual(8,18,8,18))
			for i in range(2):app.add_hit("online_choose_"+str(i),CARDS[i])
			if app.coop.is_host() and not app.coop.quick_match:
				app.add_hit("online_previous",Rect2(60,1060,110,95));app.add_hit("online_next_room",Rect2(693,1060,110,95))
			app.add_hit("online_ready",Rect2(70,1350,723,115))
			if app.coop.is_host():app.add_hit("online_start",Rect2(70,1495,723,135))
		"coop_pause":
			app.add_hit("online_ready",Rect2(70,1030,723,135))
			if app.coop.is_host():app.add_hit("online_restart",Rect2(70,1210,723,110))
			app.add_hit("online_leave",Rect2(145,1450,573,110))
		"coop_clear":
			var hits:Dictionary=app.RoomOutcome.ONLINE_HITS
			app.add_hit("online_ready",hits.online_ready)
			var can_choose=app.coop.is_host() and not app.coop.quick_match
			if can_choose:app.add_hit("online_lobby",hits.online_lobby)
			app.add_hit("online_leave",hits.online_leave if can_choose else app.RoomOutcome.ONLINE_LEAVE)
func action(id: String)->bool:
	var net=app.coop
	match id:
		"play_with_bot":app.start_bot_room(net.level)
		"online_match":net.find_partner()
		"online_cancel_match":net.leave();app.set_screen("coop_home")
		"online_create":close_code();net.connect_room()
		"online_code":focus_code()
		"online_paste":code_input.text=code_digits(DisplayServer.clipboard_get());focus_code()
		"online_join":
			var value=code_input.text.strip_edges().to_upper()
			if value.length()!=6:net.status="Enter the six-digit code your friend shared.";focus_code()
			else:close_code();net.connect_room(value)
		"online_back":
			if editing_code:close_code()
			else:net.leave();app.set_screen("home")
		"online_leave":net.leave();app.run_exists=false;app.set_screen("coop_home")
		"online_copy":DisplayServer.clipboard_set(net.code);app.toast("Room code copied. Share it with your friend.")
		"online_previous":net.select_level(net.level-1)
		"online_next_room":net.select_level(net.level+1)
		"online_ready":
			# Online co-op ad break: when a player readies up for the next
			# room, a due ad plays first and they are marked ready after it.
			var ads=app.ad_breaks
			if app.screen=="coop_clear" and ads and not net.my_ready():
				if ads.showing:return true
				ads.room_finished(func():
					net.last_heard=net.now()
					if app.screen=="coop_clear" and not net.my_ready():net.ready_up())
			else:net.ready_up()
		"online_start":
			if net.both_ready():net.send({"t":"start"})
			else:net.status="Both friends must choose a character and be ready."
		"online_restart":net.send({"t":"restart"})
		"online_lobby":net.send({"t":"lobby"})
		_:
			if id.begins_with("online_choose_"):net.choose(int(id.trim_prefix("online_choose_")))
			else:return false
	return true
func button(text: String,rect: Rect2,gold: bool=false):app.collection_ui.button(text,rect,gold)
func label(text: String,y: float,size: int=36,color: Color=Color("193f38")):
	app.label(text,Rect2(55,y,753,150),size,color,true,true)
func portraits(y: float):
	for i in range(2):
		var rect=Rect2(115+i*380,y,253,280)
		portrait(i,rect)
func portrait(character: int,rect: Rect2):
	if character==0:
		var style=app.progress.collection.equipped.boots
		for player in app.coop.players:
			if player!=null and player.character==0:style=player.get("boots","classic")
		var scale=rect.size.y/280.0
		for offset in [-32,32]:app.collection_ui.boot(style,Rect2(Vector2(rect.get_center().x+(offset-40)*scale,rect.end.y-64*scale),Vector2(80,64)*scale))
		app.skin(app.atlas,app.Friend.BODY_REGIONS[0],Rect2(Vector2(rect.get_center().x-106*scale,rect.position.y),Vector2(212,235)*scale))
	else:
		var side=minf(rect.size.x,rect.size.y)
		app.skin(app.atlas,app.Friend.BODY_REGIONS[3],Rect2(Vector2(rect.get_center().x-side/2,rect.end.y-side),Vector2(side,side)))

func mode_icon(index:int,at:Vector2,size:float):
	var source=Rect2((index%2)*192,(index/2)*192,192,192)
	app.skin(MODE_ICONS,source,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size))

func wide_mode(hit_rect:Rect2,tile:int,index:int,title:String,description:String,entry:float):
	var face=Style.pressed_clay(app,hit_rect,tile,51,entry)
	var at=Vector2(face.position.x+115,face.get_center().y-3)
	var size=162.0 if index==0 else 131.0
	Style.ground_shadow(app,at+Vector2(0,size*0.43),size*0.68)
	mode_icon(index,at,size)
	var text_x=face.position.x+226
	var text_width=face.end.x-text_x-78
	app.label(title,Rect2(text_x,face.get_center().y-62,text_width,66),52 if index==0 else 43,Style.INK,true,false,true)
	app.label(description,Rect2(text_x,face.get_center().y+9,text_width,45),29,Style.INK,false,false,true)
	Style.chevron(app,Vector2(face.end.x-47,face.get_center().y),14)

func garden_tile(hit_rect:Rect2,tile:int,index:int,title:String,description:String,entry:float):
	var face=Style.pressed_clay(app,hit_rect,tile,46,entry)
	var at=Vector2(face.get_center().x,face.position.y+109)
	Style.ground_shadow(app,at+Vector2(0,75),116,0.13)
	mode_icon(index,at,170)
	var left=face.position.x+17
	var width=face.size.x-34
	app.label(title,Rect2(left,face.position.y+199,width,50),35,Style.INK,true,true,true)
	app.label(description,Rect2(left,face.position.y+250,width,40),26,Style.TEXT_MUTED,false,true,true)
	Style.chevron(app,Vector2(at.x,face.end.y-26),10)

func draw_code_entry():
	Style.clay_surface(app,join_rect(Rect2(55,JOIN_TOP,753,787),0,641),0,54*join_scale)
	var art=join_rect(Rect2(335,561,193,172),24,101)
	Style.ground_shadow(app,Vector2(431,art.end.y-7*join_scale),art.size.y*0.70,0.15)
	mode_icon(2,art.get_center(),art.size.y)
	app.label("Join with code",join_rect(Rect2(85,741,693,80),131,67),roundi(lerpf(60,52,join_compact)*join_scale),Style.INK,true,true,true)
	app.label("Enter the six-digit room code.",join_rect(Rect2(85,814,693,46),192,41),roundi(31*join_scale),Style.TEXT_MUTED,false,true,true)
	var field=code_input.get_rect().grow(3)
	Style.recess(app,field,roundi(28*join_scale))
	Paint.outline(app,field.grow(-2),26*join_scale,Color("548773") if code_input.has_focus() else Color("c3b795"),3)
	join_button(join_confirm(),"Join your friend",2)
	join_button(join_paste(),"Paste code",1)
	app.label(app.coop.status,join_rect(Rect2(87,1233,689,49),591,34),roundi(26*join_scale),Style.INK,false,true,true)

func join_button(rect:Rect2,title:String,tile:int):
	var face=Style.pressed_clay(app,rect,tile,41*join_scale)
	app.label(title,face.grow(-13*join_scale),roundi((34 if tile==2 else 29)*join_scale),Style.INK,true,true,true)
	if tile==2:Style.chevron(app,face.get_center()+Vector2(face.size.x*0.5-31*join_scale,0),12*join_scale)

func draw_play_together():
	Style.garden_page(app,1)
	Style.back(app,BACK)
	if editing_code:
		draw_code_entry()
		return

	Style.garden_title(app,"Play Together",Rect2(148,151,567,117),68)

	var motion=not app.progress.reduced_motion
	var arrival=app.MenuArt.ease_out(app.screen_age/0.38) if motion else 1.0
	Garden.platform(app,Rect2(94,661,675,55),0)
	Style.garden_detail(app,8,Vector2(108,666),97)
	Style.garden_detail(app,8,Vector2(767,674),111)
	for index in range(2):
		var at=Vector2(279+303*index,663)
		Style.ground_shadow(app,at,155)
		var slide=Vector2(-29 if index==0 else 29,-28)*(1.0-arrival)
		portrait(index,Rect2(at+Vector2(-137,-323)+slide,Vector2(274,323)))

	var entry=20.0*(1.0-arrival)
	var net=app.coop
	var creating=net.deadline>0 and net.pending.get("t")=="create"
	var joining=net.deadline>0 and net.pending.get("t")=="join"
	wide_mode(QUICK_MATCH,2,0,"Quick Match","Find a partner online",entry)
	garden_tile(PRIVATE_ROOM,1,1,"Create private room","Connecting…" if creating else "Invite a friend",entry*1.4)
	garden_tile(JOIN_ROOM,0,2,"Join with code","Connecting…" if joining else "Use a friend's code",entry*1.4)
	wide_mode(BOT_ROOM,1,3,"Play with Bot","Offline with Mint",entry*1.8)

func draw():
	var net=app.coop
	# The home PLAY TOGETHER button is drawn by menu_art.gd.
	if app.screen=="home":return
	if not app.screen.begins_with("coop_"):return
	if app.screen=="coop_clear":
		app.RoomOutcome.clear(app)
		return
	if app.screen=="coop_home":
		draw_play_together()
		if not editing_code and not net.status.is_empty():
			var status=Rect2(66,1602,731,88)
			Style.clay_surface(app,status,0,33)
			app.label(net.status,status.grow(-18),26,Style.INK,false,true,true)
		return
	Style.garden_page(app,1)
	if app.screen in ["coop_match","coop_lobby"]:Style.back(app,BACK)
	match app.screen:
		"coop_match":
			Style.garden_title(app,"Finding a partner",Rect2(121,177,621,110),58)
			Garden.platform(app,Rect2(83,733,697,55),0)
			Style.garden_detail(app,8,Vector2(748,744),114)
			portraits(450+Style.arrival(app,28))
			var search=Rect2(55,833,753,445)
			Style.clay_surface(app,search,0,55)
			mode_icon(0,Vector2(431,960),180)
			app.label(net.status,Rect2(86,1066,691,74),37,Style.INK,true,true,true)
			app.label("No partner? Mint · AI partner joins in %ds."%ceili(net.search_remaining()),Rect2(86,1152,691,69),30,Style.TEXT_MUTED,false,true,true)
			Style.action(app,CANCEL_MATCH,"Cancel search","mint","","",false)
			return
		"coop_lobby":
			Style.garden_title(app,"Your pair",Rect2(183,83,497,109),66)
			Style.clay_surface(app,Rect2(65,205,730,125),0,41)
			if net.quick_match:
				app.label("QUICK MATCH",Rect2(90,220,683,90),45,app.INK,true,true)
			else:
				app.label(net.code,Rect2(101,205,422,125),67,app.INK,true,true,true)
				var copy=Style.pressed_clay(app,COPY_CODE,1,29)
				Style.outline_icon(app,"copy",copy.position+Vector2(37,copy.size.y/2),33)
				app.label("Copy code",Rect2(copy.position+Vector2(63,0),Vector2(copy.size.x-75,copy.size.y)),26,Style.INK,true,false,true)
				var invitation=Rect2(102,358,659,58)
				Style.clay_surface(app,invitation,1,23)
				app.label("Share this code privately with your friend.",invitation.grow(-7),27,Style.INK,false,true,true)
			for character in range(2):
				var card=CARDS[character];var holder=-1
				for i in range(net.players.size()):
					if net.players[i]!=null and int(net.players[i].character)==character:holder=i
				card=Style.pressed_clay(app,card,2 if holder==net.slot and holder>=0 else 1 if character==0 else 3,47,Style.arrival(app,26,character*0.04))
				portrait(character,Rect2(card.position+Vector2(65,25),Vector2(240,270)))
				app.label("MINT" if character==0 else "CORAL",Rect2(card.position+Vector2(20,302),Vector2(331,65)),43,app.INK,true,true)
				app.label("YOU" if holder==net.slot and holder>=0 else "YOUR FRIEND" if holder>=0 else "CHOOSE",Rect2(card.position+Vector2(20,365),Vector2(331,45)),26,app.MUTED,true,true)
			Style.clay_surface(app,Rect2(52,930,759,378),0,46)
			app.label("Share the boots. Wear them to walk and jump.",Rect2(80,948,703,57),28,Style.TEXT_MUTED,false,true,true)
			if net.is_host() and not net.quick_match:button("‹",Rect2(60,1060,110,95));button("›",Rect2(693,1060,110,95))
			app.label("ROOM %02d\n%s"%[net.level+1,app.Rooms.NAMES[net.level]],Rect2(180,1035,503,135),35,app.INK,true,true)
			var summary="Waiting for your friend to join…"
			if net.players.size()==2 and net.players[1]!=null:summary="Choose different characters, then ready up."
			if net.both_ready():summary="Both ready. Let's go together."
			label(summary,1210,29,app.MUTED)
			var ready=net.slot>=0 and net.players.size()==2 and net.players[net.slot]!=null and net.players[net.slot].ready
			Style.action(app,Rect2(70,1350,723,115),"Ready" if ready else "I’m ready","mint","","",false)
			if net.is_host():Style.garden_action(app,Rect2(70,1495,723,135),"Start together","house",2)
			else:
				var notice=Rect2(92,1547,679,72)
				Style.clay_surface(app,notice,0,28)
				app.label("Your friend will start when you're both ready.",notice.grow(-13),28,Style.TEXT_MUTED,false,true,true)
		"coop_pause":
			Style.garden_title(app,"Room Paused",Rect2(147,175,569,114),64)
			Garden.platform(app,Rect2(83,735,697,53),0)
			portraits(455-Style.arrival(app,26))
			Style.clay_surface(app,Rect2(51,824,761,166),0,46)
			var connection=net.pause_reason=="connection" or net.players.any(func(p):return p==null or not p.connected)
			app.label("Reconnecting to your friend…" if connection else "The game is paused for both of you.",Rect2(75,841,713,58),34,Style.INK,true,true,true)
			app.label("Continue when both players are ready.",Rect2(75,910,713,54),28,Style.TEXT_MUTED,false,true,true)
			var ready=net.slot>=0 and net.players.size()==2 and net.players[net.slot]!=null and net.players[net.slot].ready
			Style.garden_action(app,Rect2(70,1030,723,135),"Waiting for your friend" if ready else "Ready to continue","house",2)
			if net.is_host():Style.action(app,Rect2(70,1210,723,110),"Restart this room","cream")
			Style.action(app,Rect2(145,1450,573,110),"Leave room","mint","","",false)
	if not net.status.is_empty():
		var status_y=1680 if app.screen=="coop_pause" else 1740
		var status=Rect2(55,status_y,753,70)
		Style.clay_surface(app,status,0,28)
		app.label(net.status,status.grow(-12),25,Style.INK,false,true,true)
