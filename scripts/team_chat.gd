extends Control
## Transient room chat. Text is rendered literally; emoji use the game's art.
const Style=preload("res://scripts/mint_style.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const QUICK={"hello":"Hello!", "wait":"Wait here", "go":"Let's go!", "boots":"Pass the boots", "thanks":"Nice teamwork!", "retry":"Let's try again"}
const EMOJI=["wave","hearts","party","sparkles","handshake","zzz"]
const OPEN_RECT=Rect2(248,1542,110,96)
const MENU_RECT=Rect2(735,20,106,96)
const SCREENS=["play","reunion","retry","clear","coop_lobby","coop_pause","coop_clear"]
class ClayButton extends Button:
	var tile=1
	var art_icon=""
	var notification_count=0
	func _draw():
		Style.clay_surface(self,Rect2(Vector2(8,7),size-Vector2(16,16)),tile,24,0.15 if button_pressed else 1.0)
		if not art_icon.is_empty():Paint.emoji(self,art_icon,size/2,minf(size.x,size.y)*0.56,false)
		elif not text.is_empty():
			var font=get_theme_font("font");var points=get_theme_font_size("font_size")
			while points>18 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x>size.x-30:points-=1
			var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
			draw_string(font,Vector2((size.x-width)/2,(size.y-font.get_height(points))/2+font.get_ascent(points)),text,HORIZONTAL_ALIGNMENT_LEFT,-1,points,Style.INK)
		if notification_count>0:
			var at=Vector2(size.x-17,18);draw_circle(at,17,Color("f3c849"))
			draw_string(get_theme_font("font"),at+Vector2(-7,8),str(notification_count),HORIZONTAL_ALIGNMENT_LEFT,-1,23,Style.INK)
class ClayTray extends Control:
	func _draw():Style.clay_surface(self,Rect2(Vector2(10,10),size-Vector2(20,25)),0,47)
var app
var opened=false
var muted=false
var messages=[]
var unread=0
var last_id=0
var sent_at=-100.0
var reply_left=0.0
var reply_signal=""
var keyboard_base=0.0
var keyboard_override=-1.0
var pending_text=""
var pending_left=0.0
var touches={} # Finger index -> chat control it pressed.
var tray:Control
var open_button:Button
var close_button:Button
var mute_button:Button
var field:LineEdit
var log_view:RichTextLabel
var subtitle:Label
var notice:Label
var stack:VBoxContainer
var quick_grid:GridContainer
var reactions:HBoxContainer

func setup(owner):
	app=owner;z_index=100;mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(863,1823)
	open_button=button("",1,func():set_open(not opened));open_button.art_icon="envelope"
	open_button.position=OPEN_RECT.position;open_button.size=OPEN_RECT.size
	open_button.tooltip_text="Messages and emoji"
	tray=ClayTray.new();tray.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(tray);tray.hide()
	stack=VBoxContainer.new();stack.add_theme_constant_override("separation",14);tray.add_child(stack)
	var title_row=HBoxContainer.new();title_row.custom_minimum_size.y=84;stack.add_child(title_row)
	var title=Label.new();title.text="Team chat";title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	font_label(title,44,true);title_row.add_child(title)
	close_button=button("×",0,func():set_open(false),title_row);close_button.custom_minimum_size=Vector2(88,84)
	subtitle=Label.new();font_label(subtitle,27);stack.add_child(subtitle)
	log_view=RichTextLabel.new();log_view.bbcode_enabled=false;log_view.scroll_following=true
	log_view.size_flags_vertical=Control.SIZE_EXPAND_FILL;log_view.custom_minimum_size.y=80
	log_view.add_theme_font_override("normal_font",app.regular);log_view.add_theme_font_size_override("normal_font_size",34)
	log_view.add_theme_color_override("default_color",Style.INK);stack.add_child(log_view)
	quick_grid=GridContainer.new();quick_grid.columns=3;quick_grid.add_theme_constant_override("h_separation",10);quick_grid.add_theme_constant_override("v_separation",7);stack.add_child(quick_grid)
	for key in QUICK:
		var chip=button(QUICK[key],1,func():send_message("quick",key),quick_grid)
		chip.size_flags_horizontal=Control.SIZE_EXPAND_FILL;chip.custom_minimum_size=Vector2(225,76)
		chip.add_theme_font_size_override("font_size",24)
	reactions=HBoxContainer.new();reactions.add_theme_constant_override("separation",12);stack.add_child(reactions)
	for key in EMOJI:
		var reaction=button("",0,func():send_message("emoji",key),reactions);reaction.art_icon=key
		reaction.size_flags_horizontal=Control.SIZE_EXPAND_FILL;reaction.custom_minimum_size=Vector2(92,82);reaction.tooltip_text=key.capitalize()
	var compose=HBoxContainer.new();compose.add_theme_constant_override("separation",12);compose.custom_minimum_size.y=96;stack.add_child(compose)
	field=LineEdit.new();field.max_length=120;field.placeholder_text="Message your partner…";field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	field.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_DEFAULT;field.add_theme_font_override("font",app.regular);field.add_theme_font_size_override("font_size",34)
	field.add_theme_color_override("font_color",Style.INK);field.add_theme_color_override("font_placeholder_color",Style.TEXT_MUTED)
	var inset=StyleBoxFlat.new();inset.bg_color=Color("eee9d8");inset.border_color=Style.MUTED;inset.set_border_width_all(2);inset.set_corner_radius_all(22)
	inset.content_margin_left=18;inset.content_margin_right=18;field.add_theme_stylebox_override("normal",inset);field.add_theme_stylebox_override("focus",inset)
	compose.add_child(field);field.text_submitted.connect(func(_text):send_text())
	field.focus_entered.connect(func():show_keyboard.call_deferred())
	field.gui_input.connect(func(event):
		if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:show_keyboard.call_deferred())
	var send_button=button("Send",2,send_text,compose);send_button.custom_minimum_size=Vector2(134,96)
	var footer=HBoxContainer.new();stack.add_child(footer)
	notice=Label.new();notice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;font_label(notice,24);footer.add_child(notice)
	mute_button=button("Mute partner",0,toggle_mute,footer);mute_button.custom_minimum_size=Vector2(208,70);mute_button.add_theme_font_size_override("font_size",24)
	hide()

func font_label(label:Label,points:int,heading=false):
	label.add_theme_font_override("font",app.heading if heading else app.body_bold);label.add_theme_font_size_override("font_size",points);label.add_theme_color_override("font_color",Style.INK)
func show_keyboard():
	if not opened or not field.has_focus():return
	if not field.is_editing():field.edit()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_show(field.text,field.get_global_rect(),DisplayServer.KEYBOARD_TYPE_DEFAULT,120,field.caret_column,field.caret_column)
func button(caption:String,tile:int,callback:Callable,parent:Node=null)->Button:
	var control=ClayButton.new();control.tile=tile;control.text=caption
	control.add_theme_font_override("font",app.body_bold);control.add_theme_font_size_override("font_size",30)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:control.add_theme_color_override(state,Style.INK)
	for state in ["normal","hover","pressed","focus"]:control.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	(parent if parent else self).add_child(control);control.pressed.connect(callback);return control
func available()->bool:
	return app and app.screen in SCREENS and (app.bot!=null or (not app.coop.token.is_empty() and app.coop.slot>=0))
func button_rect()->Rect2:return OPEN_RECT if app.screen=="play" else MENU_RECT
func is_bot_partner()->bool:return app.bot!=null and app.coop.token.is_empty() and not app.screen.begins_with("coop_")
func can_send()->bool:
	return is_bot_partner() or (app.coop.chat_supported and app.coop.socket!=null and app.coop.socket.get_ready_state()==WebSocketPeer.STATE_OPEN)
func clear_controls():
	app.pointer_ids.clear();app.pointer_origins.clear();app.key_direction=0;app.jump_requested=false;app.drop_requested=false;app.ride_requested=false;app.pass_requested=false;app.button_down=""
func set_open(value:bool):
	opened=value and available();tray.visible=opened
	clear_controls()
	if opened:
		unread=0;keyboard_base=app.get_window().size.y;tray.position.y=1823;layout(1.0)
		refresh_log()
	else:
		field.unedit();field.release_focus()
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()
	queue_redraw()
func sync_screen():
	if opened and (not available() or app.screen in ["reunion","retry","clear","coop_clear"]):set_open(false)
func reset():
	if not is_instance_valid(field):return
	set_open(false);messages.clear();last_id=0;unread=0;muted=false;pending_text="";pending_left=0;reply_left=0;reply_signal="";field.text="";notice.text="";mute_button.text="Mute partner"
func begin_bot(fallback:bool=false):
	reset()
	add_message(0,"text","I'm Mint, your AI partner. Let's share the boots and get home together." if fallback else "I'm Mint, your AI partner. Ready when you are.",true)
func own_character()->int:return 1 if is_bot_partner() else app.coop.local_character
func add_message(character:int,kind:String,value:String,ai=false,own=false):
	var mine=own or (character>=0 and character==own_character())
	if muted and not mine:return
	messages.append({"character":character,"kind":kind,"value":value,"ai":ai,"mine":mine})
	while messages.size()>40:messages.pop_front()
	if not opened and not mine:unread=mini(unread+1,9)
	if opened:refresh_log()
	open_button.queue_redraw();queue_redraw()
func receive(message:Dictionary):
	var id=int(message.get("id",0));var character=int(message.get("character",-1))
	var kind=str(message.get("kind",""));var value=str(message.get("value",""))
	if id<=last_id or character not in [-1,0,1] or kind not in ["text","quick","emoji"]:return
	if (kind=="quick" and not QUICK.has(value)) or (kind=="emoji" and not value in EMOJI) or value.length()>120:return
	last_id=id
	add_message(character,kind,value,false,int(message.get("slot",-2))==app.coop.slot)
	if int(message.get("slot",-2))==app.coop.slot:
		pending_left=0;pending_text="";notice.text="Only your room partner can see this."
func refresh_log():
	log_view.clear()
	if messages.is_empty():log_view.add_text("Say hello, plan your next move, or send a little encouragement.\n")
	for message in messages:
		var identity=int(message.character)
		var name=("Mint" if identity==0 else "Coral" if identity==1 else "Player")
		if message.ai:name+=" · AI partner"
		elif message.mine:name+=" · You"
		log_view.push_color(Color("327d68") if identity==0 else Color("a65045"));log_view.add_text(name+"\n");log_view.pop()
		if message.kind=="emoji":log_view.add_image(Paint.tex3d(message.value),58,58)
		else:log_view.add_text(QUICK.get(message.value,message.value) if message.kind=="quick" else message.value)
		log_view.add_text("\n\n")
func send_text():
	var value=field.text.strip_edges()
	if value.is_empty():return
	if send_message("text",value):field.text=""
func send_message(kind:String,value:String)->bool:
	if not available() or not can_send():notice.text="Chat reconnecting… Try again shortly.";return false
	if Time.get_ticks_msec()/1000.0-sent_at<0.8:notice.text="One moment between messages.";return false
	if (kind=="quick" and not QUICK.has(value)) or (kind=="emoji" and not value in EMOJI) or value.length()>120:return false
	sent_at=Time.get_ticks_msec()/1000.0
	if is_bot_partner():
		add_message(1,kind,value)
		if not muted:
			reply_signal=value if kind=="quick" else "reaction" if kind=="emoji" else "text"
			reply_left=0.65
			if kind=="quick" and value=="wait":app.bot.request_wait()
			elif kind=="quick" and value=="go":app.bot.team_wait_left=0
		notice.text="Mint · AI partner"
	else:
		app.coop.send({"t":"chat","kind":kind,"value":value})
		pending_text=value if kind=="text" else "";pending_left=6.0;notice.text="Sending…"
	return true
func show_error(reason:String):
	notice.text="A little slower — try again in a moment." if reason=="chat_slow" else "Use a message of 1–120 characters."
	if field.text.is_empty() and not pending_text.is_empty():field.text=pending_text
	pending_text="";pending_left=0
func toggle_mute():
	muted=not muted;mute_button.text="Unmute partner" if muted else "Mute partner"
	if muted:reply_left=0
	notice.text="Partner muted." if muted else "Partner unmuted."
func bot_reply():
	if not is_bot_partner() or muted:return
	var text="I'm ready. Let's work through the room together."
	match reply_signal:
		"wait":text="I'll wait briefly on safe ground. Keep moving if the roots wake!" if app.bot.team_wait_left>0 else "This spot isn't safe to stop. I'll keep moving."
		"go":text="On my way. Watch the next landing!"
		"boots":
			text="Tap PASS to take the boots when we're close. Your request comes first." if app.boots_owner==0 else "Tap PASS to give me the boots when we're close. You can ask for them back."
		"thanks","reaction":
			add_message(0,"emoji","hearts" if reply_signal=="thanks" else "handshake",true);return
		"retry":text="Tap Try again when you're ready. We'll start fresh together."
		"text":text="Use the teamwork buttons to ask me to wait or keep going. I'll handle Mint's jobs."
	add_message(0,"text",text,true)
func layout(delta:float):
	var physical=float(app.get_window().size.y)
	var keyboard=keyboard_override if keyboard_override>=0 else float(DisplayServer.virtual_keyboard_get_height()) if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0.0
	if keyboard<=0:keyboard_base=maxf(keyboard_base,physical)
	var resized=maxf(0,keyboard_base-physical)
	var occlusion=maxf(0,keyboard-resized)
	var bottom=minf(1806,(physical-occlusion)*app.get_viewport_rect().size.y/maxf(physical,1)-app.position.y)-16
	var height=minf(1130,maxf(580,bottom-110))
	tray.size=Vector2(807,height);tray.position.x=28
	var top=maxf(12,bottom-height)
	tray.position.y=top if app.progress.reduced_motion else lerpf(tray.position.y,top,1-exp(-delta*23))
	stack.position=Vector2(38,28);stack.size=tray.size-Vector2(76,80)
	subtitle.visible=height>=780
	quick_grid.visible=height>=780;reactions.visible=height>=620
	subtitle.text="Mint · AI partner" if is_bot_partner() else "Your room only · messages disappear when you leave"
func _process(delta):
	visible=available()
	if not visible:
		if opened:set_open(false)
		return
	open_button.visible=not opened;tray.visible=opened
	open_button.position=button_rect().position;open_button.size=button_rect().size
	if open_button.notification_count!=unread:open_button.notification_count=unread;open_button.queue_redraw()
	if opened:layout(delta)
	if reply_left>0:
		reply_left=maxf(0,reply_left-delta)
		if reply_left==0:bot_reply()
	if pending_left>0:
		pending_left=maxf(0,pending_left-delta)
		if pending_left==0:
			notice.text="Message not confirmed. Please try again."
			if field.text.is_empty():field.text=pending_text
			pending_text=""
## The game turns off mouse emulation so several fingers can play at once, and
## Godot's own buttons only understand a mouse. Fingers are matched here instead.
func touch_target(at:Vector2)->Control:
	if not opened:return open_button if button_rect().has_point(at-app.position) else null
	for control in tray.find_children("*","Control",true,false):
		if (control is ClayButton or control==field or control==log_view) and control.is_visible_in_tree() and control.get_global_rect().has_point(at):return control
	return null
func handle_touch(event:InputEvent)->bool:
	if event is InputEventScreenDrag:
		if opened and touches.get(event.index)==log_view:
			var bar=log_view.get_v_scroll_bar();bar.value-=event.relative.y
		return opened or touches.has(event.index)
	if event.pressed:
		var target=touch_target(event.position)
		if target:touches[event.index]=target
		return opened or target!=null
	if not touches.has(event.index):return opened # A move finger lifted here still belongs to the game.
	var target=touches[event.index];touches.erase(event.index)
	if event.canceled or target!=touch_target(event.position):return true
	if target==field:
		if field.has_focus():show_keyboard()
		else:field.grab_focus()
	elif target is ClayButton:target.pressed.emit()
	return true
func handle_input(event:InputEvent)->bool:
	if not available():touches.clear();return false
	if event is InputEventScreenTouch or event is InputEventScreenDrag:return handle_touch(event)
	if not opened:
		return event is InputEventMouseButton and event.pressed and button_rect().has_point(event.position-app.position)
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		set_open(false);app.get_viewport().set_input_as_handled();return true
	if event is InputEventKey:return true
	# Allow Control's GUI dispatch, but prevent the same tap steering a friend.
	return event is InputEventMouseButton or event is InputEventMouseMotion
