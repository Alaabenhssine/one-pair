extends Node2D
## Original screen artwork is the skin; live game state, touch targets and physics
## are independent. Coordinates share the client's 863 × 1823 design canvas.
const Friend = preload("res://scripts/friend.gd")
const Rooms = preload("res://scripts/levels.gd")
const PhoneLayout = preload("res://scripts/phone_layout.gd")
const Collection = preload("res://scripts/collection.gd")
const CollectionUI = preload("res://scripts/collection_ui.gd")
const MenuMarks = preload("res://scripts/menu_marks.gd")
const Navigation = preload("res://scripts/menu_navigation.gd")
const MenuArt = preload("res://scripts/menu_art.gd")
const RoomOutcome = preload("res://scripts/room_outcome.gd")
const OfferUI = preload("res://scripts/offer_ui.gd")
const MenuStyle = preload("res://scripts/mint_style.gd")
const AccessibilityUI = preload("res://scripts/accessibility_ui.gd")
const SecondaryMenus = preload("res://scripts/secondary_menus.gd")
const ReviewPrompt = preload("res://scripts/review_prompt.gd")
const SETTINGS_ROWS=[["access","Accessibility","wheelchair"],["help","How to play","book"],["records","Personal records","trophy"],["restore","Restore purchases","bags"],["privacy","Privacy","shield"],["credits","Credits","heart"]]
const SETTINGS_AUDIO=[Rect2(390,382,370,116),Rect2(390,498,370,116)]
const SETTINGS_HAPTICS=Rect2(50,614,763,116)
var offer_checked=false
var review_pending=false
var review_open=false
var review_age=0.0
var ad_breaks: Node
var access_switches:Array[float]=[]
var control_preview: Node2D
var coop: Node
var coop_ui
var team_chat
var services:Node
var boutique
const INK = Color("193f38")
const CREAM = Color("f7f4eb")
const MINT = Color("83c5b3")
const GOLD = Color("f3c849")
const MUTED = Color("6a8f83")
const SCREEN_NAMES = ["", "01-launch", "02-home", "03-how-to-play", "04-rooms", "05-first-steps", "06-before-pass", "07-after-pass", "08-blocked-pass", "09-parking-cradle", "10-timed-pass", "11-two-switch-gate", "12-fewer-handoffs", "13-together-home", "14-one-friend-home", "15-room-clear", "16-medal-clear", "17-retry", "18-pause", "19-personal-records", "20-daily-room", "21-daily-archive", "22-enter-code", "23-challenge-preview", "24-share-result", "25-wardrobe", "26-boot-detail", "27-room-theme", "28-cosmetic-bundle", "29-purchase-complete", "30-ad-offer", "31-ad-placement", "32-ad-reward", "33-settings", "34-accessibility", "35-help", "36-offline", "37-ad-unavailable", "38-invalid-code", "39-character-direction", "40-motion-direction"]

var screen: String = "launch"
var last_screen: String = "home"
var level: int = 0
var room: Dictionary
var passes: int = 0
var boots_owner: int = 0
var solo_controlled: int = 0
var bot
var actors: Array = []
var world: Node2D
var gate: StaticBody2D
var gate_open: bool = false
var gate_visual: float = 0.0
var gate_charge: float = 0.0
var pad_owners: Array = []
var collected_keys: Dictionary={}
var transfer_left: float=0.0
var reunion_left: float=0.0
var spring_cooldown: float=0.0
var spring_pulse: float=0.0
var run_seconds: float=0.0
var collected_leaves: Dictionary = {}
var leaf_bursts: Array = []
var pass_requested: bool = false
var room_page=0
var room_page_changed=-1.0
var records_page=0
var clear_auto_left=0.0
var jump_requested: bool = false
var ride_requested: bool = false
var drop_requested: bool = false
var pass_blocked: bool = false
var blocked_reason: String = ""
var home_count: int = 0
var completion_hold: float = 0.0
var run_exists: bool = false
var elapsed: float = 0
var screen_age: float = 0
var menu_fx: Node2D
var toast_text: String = ""
var toast_left: float = 0
var pass_arc: float = 0
var button_down: String = ""
var clay_press_rect=Rect2()
var clay_press_amount=0.0
var clay_settings=[0.0,0.0,0.0]
var clay_offer_exit=-1.0
var pointer_ids: Dictionary = {}
var pointer_origins: Dictionary = {}
var key_direction: float = 0
var hitboxes: Array = []
var textures: Dictionary = {}
var texture_order: Array = []
var plate: Texture2D
var atlas: Texture2D
var blink_atlas: Texture2D
var relief_atlas: Texture2D
var alert_atlas: Texture2D
var cosmetic_atlas: Texture2D
var boutique_atlas:Texture2D
var scarf_atlas:Texture2D
var collection_ui
var run_context: Dictionary = {}
var theme_backdrop: Sprite2D
var return_screens: Dictionary = {}
var hud_mint: Texture2D
var hud_coral: Texture2D
var hud_blocked: Texture2D
var regular: Font
var heading: Font
var body_bold: Font
var effects: AudioStreamPlayer
var music: AudioStreamPlayer
var sounds: Dictionary = {}
var test_mode: bool = false
var capture_mode: bool = false
var preview_room: int = -1
var demo_mode: bool = false
var progress: Dictionary = {"rules_version":12,"expert_unlocked":0,"completed":[], "bests":{}, "stars":{}, "tutorial":false, "music":0.35, "effects":0.65, "haptics":true, "reduced_motion":false, "large_labels":false, "high_contrast":false,"review_last_ask":0.0,"review_done":false,"collection":Collection.defaults()}
var save_path: String = "user://one-pair-v1.json"
var safe_area_override: Rect2 = Rect2()
var fitting_layout: bool = false
var menu_refresh_left=0.0
var last_stars: int = 0
var retry_reason: String = ""
var retry_actor: int = 0
var knockout_left=0.0
var knockout_duration=0.9
const Stars = preload("res://scripts/room_stars.gd")
const BootDyes = preload("res://scripts/boot_dyes.gd")

func _ready() -> void:
	progress.coop_bests={}
	# Avoid rendering 90/120 frames per second on high-refresh phones while
	# retaining the same 120 Hz movement and interpolation used by online play.
	if OS.get_name()=="Android":Engine.max_fps=60
	test_mode = test_mode or "--test" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--preview-room="):preview_room=clampi(int(arg.trim_prefix("--preview-room=")),0,Rooms.COUNT-1)
	capture_mode = "--capture" in OS.get_cmdline_user_args()
	demo_mode = "--demo" in OS.get_cmdline_user_args()
	if preview_room>=0:save_path="user://playful-preview.json"
	elif test_mode or capture_mode or demo_mode: save_path = "user://test-session.json"
	else: load_progress()
	regular = load("res://assets/fonts/Nunito-SemiBold.ttf")
	heading = load("res://assets/fonts/LilitaOne-Regular.ttf")
	body_bold=load("res://assets/fonts/Nunito-ExtraBold.ttf")
	atlas = load("res://assets/game/characters-v3.png")
	blink_atlas = load("res://assets/game/characters-v3-blink.png")
	relief_atlas = load("res://assets/game/characters-v3-relief.png")
	alert_atlas = load("res://assets/game/characters-v4-alert.png")
	cosmetic_atlas = load("res://assets/game/cosmetic-boots-v1.png")
	collection_ui = CollectionUI.new(self)
	coop=preload("res://scripts/coop_session.gd").new();coop.app=self;add_child(coop)
	coop_ui=preload("res://scripts/coop_ui.gd").new(self)
	team_chat=preload("res://scripts/team_chat.gd").new();add_child(team_chat);team_chat.setup(self)
	menu_fx=preload("res://scripts/menu_fx.gd").new();menu_fx.app=self;add_child(menu_fx)
	services=preload("res://scripts/play_services.gd").new();services.app=self;add_child(services)
	boutique=preload("res://scripts/boutique_ui.gd").new(self)
	services.changed.connect(boutique.refresh_pack_purchase)
	ad_breaks=preload("res://scripts/ad_breaks.gd").new();ad_breaks.app=self;add_child(ad_breaks)
	effects = AudioStreamPlayer.new(); add_child(effects)
	music = AudioStreamPlayer.new(); add_child(music)
	make_audio()
	set_screen("launch")
	get_viewport().size_changed.connect(fit_layout)
	fit_layout()
	if capture_mode: run_capture.call_deferred()
	if demo_mode: run_demo.call_deferred()
	if preview_room>=0:open_room_preview.call_deferred()

func open_room_preview() -> void:
	progress.completed=range(Rooms.COUNT-1);progress.tutorial=true
	room_page=int(preview_room/Rooms.PAGE_SIZE)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--preview-page=") and arg.trim_prefix("--preview-page=") in Navigation.PAGES:
			set_screen(arg.trim_prefix("--preview-page="));return
	if "--preview-bot" in OS.get_cmdline_user_args():start_bot_room(preview_room)
	else:start_room(preview_room)

func fit_layout() -> void:
	if fitting_layout: return
	fitting_layout=true
	var physical=Vector2(get_window().size)
	if physical.x>0 and physical.y>0:
		var safe=Rect2(DisplayServer.get_display_safe_area()) if OS.get_name()=="Android" else Rect2(Vector2.ZERO,physical)
		if safe_area_override.has_area(): safe=safe_area_override
		get_window().content_scale_size=PhoneLayout.viewport_size(physical,safe)
		position=PhoneLayout.origin(get_viewport_rect().size,physical,safe)
		pointer_ids.clear(); pointer_origins.clear(); key_direction=0
		if boutique:boutique.cancel_scroll()
		if world: world.reset_physics_interpolation()
	fitting_layout=false

func _exit_tree() -> void:
	if is_instance_valid(music): music.stop();music.stream=null
	if is_instance_valid(effects): effects.stop();effects.stream=null

func load_progress() -> void:
	if not FileAccess.file_exists(save_path): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if data is Dictionary:
		for key in progress:
			if data.has(key) and typeof(data[key])==typeof(progress[key]): progress[key]=data[key]
		# JSON numbers are floats. Settings are accepted only inside valid bounds.
		for key in ["music","effects"]:
			if data.get(key) is float or data.get(key) is int: progress[key]=clampf(float(data[key]),0,1)
		var completed=[]
		for value in progress.completed:
			if (value is int or value is float) and value==int(value) and value>=0 and value<Rooms.COUNT and not int(value) in completed: completed.append(int(value))
		progress.completed=completed
		var bests={}
		for key in progress.bests:
			var value=progress.bests[key]
			if key is String and key.is_valid_int() and str(int(key))==key and int(key)>=0 and int(key)<Rooms.COUNT and (value is int or value is float) and value>=0 and value<=99999: bests[key]=int(value)
		progress.bests=bests
		progress.collection=Collection.clean(data.get("collection",{}))
		# Every chamber has new geometry. Keep purchases, rewards and unlocks;
		# previous pass records are not comparable to these new routes.
		if int(data.get("rules_version",1))<3:
			progress.bests={}
			progress.collection.code_bests={}
			progress.collection.daily_bests={}
		if int(data.get("rules_version",1))<4:
			progress.bests={};progress.coop_bests={};progress.collection.code_bests={}
		if int(data.get("rules_version",1))<5:
			var previous=preload("res://scripts/campaign_v24.gd").PREVIOUS_INDICES
			var migrated_completed=[]
			for index in progress.completed:
				if int(index)>=0 and int(index)<previous.size():migrated_completed.append(previous[int(index)])
			progress.completed=migrated_completed
			for scores in ["bests","coop_bests"]:
				var mapped={}
				for key in progress.get(scores,{}):
					if str(key).is_valid_int() and int(key)>=0 and int(key)<previous.size():mapped[str(previous[int(key)])]=progress[scores][key]
				progress[scores]=mapped
		if int(data.get("rules_version",1))<6:
			# Only the five rewritten opening routes have incomparable records.
			for index in range(1,6):
				progress.bests.erase(str(index));progress.coop_bests.erase(str(index))
				progress.collection.code_bests.erase(Collection.story(index).code)
		if int(data.get("rules_version",1))<7:
			# The pilot rooms 2-7 gained obstacles; their old records are not comparable.
			for index in range(1,7):
				progress.bests.erase(str(index));progress.coop_bests.erase(str(index))
				progress.collection.code_bests.erase(Collection.story(index).code)
		if int(data.get("rules_version",1))<8:
			# 0.40 rebuilt all sixty rooms: unlocked progress stays, but old
			# records, stars and code bests belong to different puzzles.
			progress.bests={};progress.coop_bests={};progress.stars={}
			progress.collection.code_bests={}
		if int(data.get("rules_version",1))<9:
			# 0.50 gave every room its own idea and new toys: unlocks stay,
			# records and stars restart because the puzzles changed again.
			progress.bests={};progress.coop_bests={};progress.stars={}
			progress.collection.code_bests={}
		if int(data.get("rules_version",1))<10:
			for index in range(60,Rooms.COUNT):
				for field in ["bests","coop_bests","stars"]:progress[field].erase(str(index))
				var code=Collection.story(index).code
				progress.collection.code_bests.erase(code)
				progress.collection.leaf_bests.erase(code)
		var stars={}
		for key in progress.get("stars",{}):
			var value=progress.stars[key]
			if key is String and key.is_valid_int() and (value is int or value is float) and value>=0 and value<=3:stars[key]=int(value)
		progress.stars=stars
		if int(data.get("rules_version",1))<11:
			for index in range(5,60):
				for field in ["bests","coop_bests","stars"]:progress[field].erase(str(index))
				var code=Collection.story(index).code
				progress.collection.code_bests.erase(code)
				progress.collection.leaf_bests.erase(code)
		progress.expert_unlocked=clampi(int(data.get("expert_unlocked",0)),0,119)
		if int(data.get("rules_version",1))<12:
			# These are different puzzles. Keep earned cosmetics and access to
			# previously opened rooms; start the new expert journey at room 11.
			for index in progress.completed:progress.expert_unlocked=maxi(progress.expert_unlocked,mini(119,int(index)+1))
			progress.completed=progress.completed.filter(func(index):return int(index)<10)
			for index in range(10,120):
				for field in ["bests","coop_bests","stars"]:progress[field].erase(str(index))
				var code=Collection.story(index).code
				progress.collection.code_bests.erase(code);progress.collection.leaf_bests.erase(code)
		progress.rules_version=12
		var coop_scores={}
		for key in progress.coop_bests:
			var value=progress.coop_bests[key]
			if key is String and key.is_valid_int() and int(key)>=0 and int(key)<Rooms.COUNT and (value is int or value is float) and value>=0 and value<86400:coop_scores[key]=float(value)
		progress.coop_bests=coop_scores
		# Players with a completed run already know the rules, including saves
		# from builds that never opened the guide at launch.
		if not progress.completed.is_empty() or not progress.collection.daily_bests.is_empty() or not progress.collection.code_bests.is_empty():
			progress.tutorial=true

func save_progress() -> void:
	if test_mode or capture_mode or demo_mode: return
	var file = FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if file == null: return
	file.store_string(JSON.stringify(progress)); file.close()
	DirAccess.rename_absolute(save_path+".tmp",save_path)
	if services:services.submit_journey()

func latest_room() -> int:
	for i in range(Rooms.COUNT):
		if not i in progress.completed: return i
	return Rooms.COUNT-1

func unlocked_room() -> int:
	var unlocked=maxi(latest_room(),int(progress.get("expert_unlocked",0)))
	for completed in progress.completed:unlocked=maxi(unlocked,int(completed)+1)
	return mini(unlocked,Rooms.COUNT-1)

func tex(id: int) -> Texture2D:
	if textures.has(id): return textures[id]
	var texture: Texture2D = load("res://assets/screens/"+SCREEN_NAMES[id]+".png")
	textures[id]=texture; texture_order.append(id)
	while texture_order.size()>5: textures.erase(texture_order.pop_front())
	return texture

func set_screen(next: String) -> void:
	# The once-a-day specials card greets the player on their first visit Home.
	if next=="home" and not offer_checked:
		offer_checked=true
		if OfferUI.should_show(self):next="offer";OfferUI.mark_shown(self)
	if boutique:boutique.leave_screen()
	if is_instance_valid(control_preview) and next!="control_preview":
		remove_child(control_preview);control_preview.queue_free();control_preview=null
	if next!="clear":review_open=false
	screen=next; screen_age=0; pointer_ids.clear(); pointer_origins.clear(); button_down=""; key_direction=0
	if team_chat:team_chat.sync_screen()
	clay_press_rect=Rect2();clay_press_amount=0.0;clay_offer_exit=-1.0
	if next=="settings":clay_settings=[float(progress.music),float(progress.effects),1.0 if progress.haptics else 0.0]
	if next=="access":
		access_switches.clear()
		for option in AccessibilityUI.OPTIONS:access_switches.append(float(progress[option[0]]))
	if screen!="play": pass_requested=false;jump_requested=false;drop_requested=false;ride_requested=false
	if world:
		world.visible=screen in ["play","reunion","knockout"]
		world.process_mode=Node.PROCESS_MODE_INHERIT if world.visible else Node.PROCESS_MODE_DISABLED
	for actor in actors: actor.running=screen in ["play","reunion"]
	configure_buttons()
	queue_redraw()

func start_room(index: int, context: Dictionary={}) -> void:
	if world:
		remove_child(world); world.queue_free()
	level=clampi(index,0,Rooms.COUNT-1)
	run_context=Collection.story(level) if context.is_empty() else context.duplicate()
	# Dated challenges keep their original layout; test fixtures can opt in too.
	var legacy=(run_context.get("kind","")=="daily" and not run_context.get("campaign",false)) or (test_mode and "--legacy-rooms" in OS.get_cmdline_user_args())
	room=preload("res://scripts/temple_legacy_rooms.gd").get_room(level) if legacy else preload("res://scripts/temple_rooms.gd").get_room(level)
	Collection.DailyRooms.apply(room,int(run_context.get("variant",-1)))
	clear_auto_left=0;passes=0; boots_owner=room.initial_owner; home_count=0; completion_hold=0; gate_open=false; gate_visual=0
	bot=null
	if not legacy and run_context.get("bot",false) and not (coop and coop.active):
		bot=preload("res://scripts/campaign_bot.gd").new(self)
	solo_controlled=bot.PLAYER if bot else boots_owner
	jump_requested=false;drop_requested=false;ride_requested=false;pass_requested=false; pass_blocked=false; blocked_reason=""; pass_arc=0; toast_left=0
	gate_charge=0;pad_owners=[-1,-1];collected_leaves.clear();leaf_bursts.clear();collected_keys.clear()
	transfer_left=0;reunion_left=0;spring_cooldown=0;spring_pulse=0;run_seconds=0;retry_reason="";knockout_left=0
	world=preload("res://scripts/temple_world.gd").new();world.app=self;world.z_index=5;add_child(world)
	world.build()
	if not room.get("temple",false):plate=load("res://assets/game/temple-background-v09.png")
	run_exists=true;set_screen("play")

func apply_cosmetics() -> void:
	var equipped=progress.collection.equipped.duplicate()
	var own_trail=equipped.get("trail","no-trail")
	var trail_styles=[own_trail,own_trail]
	if coop and coop.active and coop.players.size()==2:
		for player in coop.players:
			if player!=null and int(player.character)==0:equipped.boots=player.get("boots","classic")
			elif player!=null and int(player.character)==1:equipped.friend=player.get("friend","scarf" if player.get("scarf",false) else "bare")
			if player!=null and int(player.character) in [0,1]:trail_styles[int(player.character)]=player.get("trail","no-trail")
		equipped.theme=coop.players[0].get("theme","meadow")
	if world and "trails" in world:world.trails.set_styles(trail_styles)
	for actor in actors:
		actor.dye_art=BootDyes.texture(atlas,equipped.boots)
		actor.boot_art=cosmetic_atlas;actor.boot_style=equipped.boots;actor.scarf=Collection.SCARF_COLORS.has(equipped.friend)
		actor.scarf_style=equipped.friend
		if Friend.SCARF_REGIONS.has(equipped.friend):actor.scarf_variant_art=get_scarf_atlas()
		if Friend.NEW_BOOT_REGIONS.has(equipped.boots):actor.new_boot_art=get_boutique_atlas()
	if is_instance_valid(theme_backdrop):
		theme_backdrop.visible=true if room.get("temple",false) else equipped.theme!="meadow"
		theme_backdrop.material.set_shader_parameter("palette",room.get("biome",0) if not room.has("place") and equipped.theme=="meadow" else Collection.PALETTES.get(equipped.theme,0))

func get_boutique_atlas()->Texture2D:
	if boutique_atlas==null:boutique_atlas=load("res://assets/game/cosmetic-boots-v30.png")
	return boutique_atlas

func get_scarf_atlas()->Texture2D:
	if scarf_atlas==null:scarf_atlas=load("res://assets/game/cosmetic-scarves-v30.png")
	return scarf_atlas

func result_best() -> int:
	if run_context.get("kind","story")=="daily": return int(progress.collection.daily_bests.get(run_context.date,passes))
	if run_context.get("kind","story")=="code": return int(progress.collection.code_bests.get(run_context.code,passes))
	return int(progress.bests.get(str(level),passes))

func make_solid(rect: Rect2) -> StaticBody2D:
	var solid=StaticBody2D.new(); solid.collision_layer=1; solid.collision_mask=2
	var collision=CollisionShape2D.new(); var shape=RectangleShape2D.new()
	shape.size=rect.size; collision.shape=shape; collision.position=rect.get_center()
	solid.add_child(collision); world.add_child(solid)
	return solid

func standing_fits(receiver) -> bool:
	return standing_obstacle(receiver)==""

func standing_obstacle(receiver,at:Vector2=Vector2.INF) -> String:
	# Only solid terrain can prevent unfolding. Friends always pass through.
	var query=PhysicsShapeQueryParameters2D.new()
	var shape=receiver.standing_shape();shape.height-=0.8
	query.shape=shape;query.collision_mask=receiver.terrain_mask
	var origin=receiver.get_parent().to_global(at) if at.is_finite() else receiver.global_position
	query.transform=Transform2D(0,origin-Vector2(0,receiver.standing_height/2.0+0.4))
	for contact in receiver.get_world_2d().direct_space_state.intersect_shape(query):
		var body=contact.collider
		if body is CollisionObject2D:
			var owner=body.shape_owner_get_owner(body.shape_find_owner(contact.shape))
			if owner is CollisionShape2D and owner.one_way_collision:continue
		return "gate" if body==gate else "space"
	return ""

const PASS_RANGE=180.0
func pass_distance() -> float:
	if actors.size()!=2:return INF
	return actors[0].position.distance_to(actors[1].position)
func pass_in_range() -> bool:
	return pass_distance()<=PASS_RANGE

func try_pass() -> bool:
	if coop and coop.active and not coop.is_host():
		coop.request_pass();return false
	if screen!="play" or actors.size()!=2 or transfer_left>0: return false
	var next=1-boots_owner
	# ONE PAIR: the boots are physical. They only change feet when the two
	# friends stand together, so every gap and ledge matters.
	if not pass_in_range():
		blocked_reason="far";pass_blocked=true
		toast("Too far apart. Stand together to pass the boots.")
		play_sound("blocked");return false
	blocked_reason=standing_obstacle(actors[next])
	if blocked_reason!="":
		pass_blocked=true
		toast("Give your friend a little more space, then pass." if blocked_reason=="friend" else "Move clear of the gate, then pass." if blocked_reason=="gate" else "Not enough room to stand. Roll clear first.")
		play_sound("blocked"); return false
	set_boots_owner(next)
	passes+=1
	if coop and coop.active:coop.send_world()
	return true

func set_boots_owner(next: int, animate: bool=true) -> void:
	if actors.size()!=2 or next==boots_owner:return
	actors[boots_owner].apply_role(false,animate)
	actors[next].apply_role(true,animate)
	boots_owner=next;pass_arc=0.32 if animate else 0.0;transfer_left=pass_arc
	if not (coop and coop.active):
		# A handoff changes footwear, not the player being steered. In particular,
		# the sender must remain controllable to roll into a low passage.
		if room.get("mechanic","")!="campaign":solo_controlled=next
		for actor in actors:actor.locally_controlled=true
	if animate:
		actors[next].react("wonder",.52)
		actors[1-next].react("joy",.4)
		play_sound("pass")
		if progress.haptics and OS.get_name()=="Android":Input.vibrate_handheld(18)

func _physics_process(delta: float) -> void:
	if coop:coop.tick(delta)
	if screen=="knockout":
		knockout_left=maxf(0,knockout_left-delta)
		var actor=actors[retry_actor]
		actor.knock_progress=1.0-knockout_left/knockout_duration
		actor.queue_redraw()
		if knockout_left<=0:set_screen("retry")
		return
	if screen in ["play","reunion"]:
		gate_visual=move_toward(gate_visual,1.0 if gate_open else 0.0,delta*(12.0 if progress.reduced_motion else 2.5))
	if screen=="reunion":
		reunion_left=maxf(0,reunion_left-delta)
		if coop and coop.active:
			coop.after_step(delta)
			if reunion_left<=0 and coop.is_host():coop.request_finish()
		elif reunion_left<=0: complete_room()
		return
	if screen=="control_preview" and is_instance_valid(control_preview):
		control_preview.step(delta);return
	if screen!="play" or actors.size()!=2: return
	if team_chat and team_chat.opened:
		team_chat.clear_controls()
		if bot:return # Offline chat can pause its own room; live online rooms keep running.
	if room.get("temple",false):world.step(delta);return
	run_seconds+=delta;transfer_left=maxf(0,transfer_left-delta);spring_cooldown=maxf(0,spring_cooldown-delta);spring_pulse=maxf(0,spring_pulse-delta)
	if pass_requested:
		pass_requested=false; try_pass()
	var direction=key_direction
	for action_name in pointer_ids.values():
		if action_name=="left": direction-=1
		if action_name=="right": direction+=1
	direction=clampf(direction,-1,1)
	var walker=actors[boots_owner]; var roller=actors[1-boots_owner]
	walker.motor=direction; roller.motor=0
	roller.step(delta); walker.step(delta)
	update_gate(delta)
	collect_trail()
	collect_keys()
	for burst in leaf_bursts: burst.age+=delta
	leaf_bursts=leaf_bursts.filter(func(b):return b.age<0.55)
	for actor in actors:
		if actor.position.y>1250: fail_room(actor.identity,"fall"); return
	blocked_reason=standing_obstacle(actors[1-boots_owner]); pass_blocked=blocked_reason!=""
	home_count=0
	for actor in actors:
		var bounds=Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height))
		actor.at_home=room.home.encloses(bounds) and actor.is_on_floor()
		if actor.at_home: home_count+=1
	completion_hold=completion_hold+delta if home_count==2 and (gate==null or gate_open) and collected_keys.size()==room.keys.size() else 0.0
	if completion_hold>=0.35:
		reunion_left=1.15
		for actor in actors:
			actor.celebrating=true;actor.velocity=Vector2.ZERO;actor.motor=0;actor.ground_speed=0
			actor.previous_gait=actor.gait;actor.previous_roll_angle=actor.roll_angle
			actor.old_foot_local=actor.foot_local.duplicate();actor.old_foot_angle=actor.foot_angle.duplicate()
			actor.old_foot_heading=actor.foot_heading.duplicate();actor.old_shadow_local=actor.shadow_local
		set_screen("reunion");play_sound("win")

func update_gate(delta: float=1.0/120.0) -> void:
	if gate==null: return
	pad_owners=[-1,-1]
	for i in range(room.switches.size()):
		var pad: Rect2=room.switches[i]
		for actor in actors:
			var walking=actor.shows_boots
			if not room.pad_roles.is_empty() and ((room.pad_roles[i]=="roller" and walking) or (room.pad_roles[i]=="walker" and not walking)): continue
			if actor.grounded() and absf(actor.position.x-pad.get_center().x)<=pad.size.x*0.40 and absf(actor.position.y-pad.get_center().y)<26*room.scale:
				pad_owners[i]=actor.identity
		if room.get("temple",false) and world and world.toys.crate_on(pad)>=0:pad_owners[i]=9+world.toys.crate_on(pad)
	var together=pad_owners[0]>=0 and pad_owners[1]>=0 and pad_owners[0]!=pad_owners[1]
	# 0.50: rooms without door switches open as soon as both seeds are found.
	if room.switches.is_empty():together=true
	if room.get("temple",false):together=together and world.links_ready()
	if not gate_open:
		var hold=float(room.get("door_hold",0.28))
		gate_charge=minf(hold,gate_charge+delta) if together else 0.0
		var seeds_ready=not room.get("campaign_door",false) or collected_keys.size()==room.keys.size()
		if gate_charge>=hold and seeds_ready:
			gate_open=true;play_sound("pass")
			if room.switches.is_empty():toast("The seed circuit is complete! Meet at the open door." if room.get("expert",false) else "Both seeds found! The door is open.")
			else:toast("Together! Bring both friends home." if collected_keys.size()==room.keys.size() else "Switches held! Find both seeds to open home.")
	if not room.get("campaign_door",false):gate.collision_layer=0 if gate_open or room.get("door_lock",false) else 1

func fail_room(identity: int, reason: String) -> void:
	if screen!="play":return
	if coop and coop.active:coop.report_failure(identity,reason)
	begin_retry(identity,reason)

func begin_retry(identity: int, reason: String) -> void:
	if actors.size()!=2:return
	if screen=="retry":
		retry_actor=clampi(identity,0,1);retry_reason=reason
		queue_redraw()
		return
	if screen=="knockout":
		if identity==retry_actor:return
		actors[retry_actor].knock_progress=-1
	retry_actor=clampi(identity,0,1);retry_reason=reason
	toast_left=0;toast_text=""
	knockout_duration=0.32 if progress.reduced_motion else 0.72
	knockout_left=knockout_duration
	for actor in actors:
		actor.velocity=Vector2.ZERO;actor.motor=0;actor.jump_buffer=0
	actors[retry_actor].knock_progress=0.0
	actors[1-retry_actor].react("close",.8)
	set_screen("knockout");play_sound("blocked")

func collect_trail() -> void:
	for i in range(room.leaves.size()):
		if collected_leaves.has(i): continue
		var leaf: Vector2=room.leaves[i]
		for actor in actors:
			var body=Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height)).grow(12)
			if body.has_point(leaf):
				collected_leaves[i]=true;leaf_bursts.append({"position":leaf,"age":0.0});play_sound("leaf")
				break

func collect_keys() -> void:
	for i in range(room.keys.size()):
		if collected_keys.has(i):continue
		if room.get("campaign_door",false) and not world.hazards.seed_available(i):continue
		if room.get("expert",false) and not world.seals.available(i):continue
		for actor in actors:
			if room.get("temple",false) and room.key_owners[i]!=actor.identity:continue
			var body=Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height)).grow(12)
			if body.has_point(room.keys[i]):
				collected_keys[i]=actor.identity;leaf_bursts.append({"position":room.keys[i],"age":0.0});play_sound("seed")
				break

func next_context() -> Dictionary:
	if run_context.get("kind","story")=="daily":
		for offset in range(1,25):
			var day=int(run_context.day)-offset
			if day<Collection.FIRST_DAY:break
			var candidate=Collection.daily(day)
			if candidate.index!=level and not progress.collection.daily_bests.has(candidate.date): return candidate
		var day=int(run_context.day)-1
		if day>=Collection.FIRST_DAY:return Collection.daily(day)
		return {}
	if level<Rooms.COUNT-1:
		var context=Collection.story(level+1)
		if run_context.get("kind")=="code":context.kind="code"
		if run_context.get("bot",false):context.bot=true
		return context
	return {}

func complete_room() -> void:
	if coop and coop.active:
		if not level in progress.completed:progress.completed.append(level)
		progress.coop_bests[str(level)]=minf(run_seconds,float(progress.coop_bests.get(str(level),INF)))
		Collection.reward(progress.collection,"room:"+str(preload("res://scripts/temple_rooms.gd").stable_id(level)),20)
		progress.collection.leaf_bests[run_context.code]=maxi(collected_leaves.size(),int(progress.collection.leaf_bests.get(run_context.code,0)))
		Stars.record(self)
		for i in range(collected_leaves.size()):Collection.reward(progress.collection,"trail:"+run_context.code+":"+str(i),5)
		clear_auto_left=0;toast_left=0;run_exists=false;save_progress();set_screen("coop_clear");play_sound("win");return
	var already_celebrating=screen=="reunion"
	var award=0
	match run_context.get("kind","story"):
		"daily":
			var key=run_context.date
			progress.collection.daily_bests[key]=mini(passes,int(progress.collection.daily_bests.get(key,99999)))
			award=Collection.reward(progress.collection,"daily:"+key,10)
		"code":
			var key=run_context.code
			progress.collection.code_bests[key]=mini(passes,int(progress.collection.code_bests.get(key,99999)))
			award=Collection.reward(progress.collection,"room:"+str(preload("res://scripts/temple_rooms.gd").stable_id(level)),20)
		_:
			if not level in progress.completed: progress.completed.append(level)
			var key=str(level)
			progress.bests[key]=mini(passes,int(progress.bests.get(key,9999)))
			award=Collection.reward(progress.collection,"room:"+str(preload("res://scripts/temple_rooms.gd").stable_id(level)),20)
	var trail_code=run_context.code
	award+=Stars.record(self)
	progress.collection.leaf_bests[trail_code]=maxi(collected_leaves.size(),int(progress.collection.leaf_bests.get(trail_code,0)))
	for i in range(collected_leaves.size()): award+=Collection.reward(progress.collection,"trail:"+trail_code+":"+str(i),5)
	clear_auto_left=4.0 if already_celebrating and run_context.get("kind","story")=="story" and level<Rooms.COUNT-1 else 0.0
	save_progress(); run_exists=false; set_screen("clear")
	ReviewPrompt.queue(self)
	if not already_celebrating:play_sound("win")
	if award>0: toast("Both home! Room complete.")

func _process(delta: float) -> void:
	var had_toast=toast_left>0
	elapsed+=delta; screen_age+=delta; toast_left=maxf(0,toast_left-delta)
	advance_clay_motion(delta)
	ReviewPrompt.update(self)
	if review_open:
		review_age+=delta
		if review_age<ReviewPrompt.ENTER_TIME+0.6:queue_redraw()
	if coop_ui:coop_ui.update_code_layout(delta)
	if boutique:boutique.advance_scroll(delta)
	if screen=="clear" and clear_auto_left>0:
		clear_auto_left=maxf(0,clear_auto_left-delta)
		if clear_auto_left<=0:action("next")
	if screen in ["play","reunion"]:
		pass_arc=maxf(0,pass_arc-delta)
	if screen=="launch" and screen_age>1.15:
		set_screen("home" if progress.tutorial or capture_mode or demo_mode else "tutorial")
	if screen in ["play","control_preview"] and not test_mode and not demo_mode and not (team_chat and team_chat.opened):
		key_direction=float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	# Gameplay is rendered by its world and HUD. Static menus retain their
	# draw commands until input changes them; online status refreshes at 10 Hz.
	menu_refresh_left-=delta
	if RoomOutcome.motion_active(self,delta):queue_redraw()
	# Only live trail previews in the shop need a repaint every frame.
	if boutique and boutique.handles(screen) and boutique.live_preview():queue_redraw()
	if ((screen.begins_with("coop_") or (screen=="retry" and coop and coop.active)) and menu_refresh_left<=0) or had_toast:
		queue_redraw();menu_refresh_left=0.1

func advance_clay_motion(delta:float) -> void:
	if screen in ["play","reunion","knockout"]:return
	var motion=not progress.reduced_motion
	var pressed=clay_press_rect.has_area() and clay_uses_press_face(button_down)
	var next=move_toward(clay_press_amount,float(pressed and motion),delta*(16.0 if pressed else 10.0))
	if next!=clay_press_amount:
		clay_press_amount=next;queue_redraw()
	if screen=="settings":
		var targets=[float(progress.music),float(progress.effects),1.0 if progress.haptics else 0.0]
		for i in range(targets.size()):
			if is_equal_approx(clay_settings[i],targets[i]):continue
			clay_settings[i]=move_toward(clay_settings[i],targets[i],delta*(6.0 if i==2 else 10.0)) if motion else targets[i]
			queue_redraw()
	if screen=="access":
		for i in range(AccessibilityUI.OPTIONS.size()):
			var target=float(progress[AccessibilityUI.OPTIONS[i][0]])
			if access_switches[i]==target:continue
			access_switches[i]=move_toward(access_switches[i],target,delta*7.5) if motion else target
			queue_redraw()
	if screen=="offer" and clay_offer_exit>=0.0:
		clay_offer_exit+=delta
		if clay_offer_exit>=OfferUI.EXIT_TIME or not motion:set_screen("home")
		else:queue_redraw()
	elif motion and (
		(screen=="offer" and screen_age<OfferUI.ENTER_TIME+0.02)
		or (screen in ["home","coop_home","coop_match","coop_lobby","coop_pause","rooms","daily","archive","code","invalid_code","settings","access","help","tutorial","records","share","journey_complete","privacy","credits","bundle","ad_offer","ad_unavailable","store_unavailable","offline"] and screen_age<MenuStyle.ARRIVAL_TIME)
		or (screen=="rooms" and elapsed-room_page_changed<MenuStyle.ARRIVAL_TIME)
	):
		queue_redraw()

func clay_press_at(rect:Rect2) -> float:
	if progress.reduced_motion or not clay_press_rect.has_area():return 0.0
	return clay_press_amount if clay_press_rect.intersection(rect).get_area()>rect.get_area()*0.76 else 0.0

func clay_uses_press_face(id:String) -> bool:
	if screen in Navigation.PAGES and id in Navigation.PAGES:return true
	if screen=="home":return id in ["continue","daily","wardrobe"]
	if screen=="coop_home":return id in ["online_match","online_create","online_code","online_join","online_paste","play_with_bot"]
	if screen=="coop_match":return id=="online_cancel_match"
	if screen=="coop_lobby":return id in ["online_copy","online_ready","online_start","online_leave"] or id.begins_with("online_choose_")
	if screen in ["coop_pause","coop_clear"]:return id in ["online_ready","online_restart","online_lobby","online_leave"]
	if screen=="offer":return id.begins_with("offer_")
	if screen=="daily":return id in ["home","play_daily","copy_daily","archive","code"]
	if screen=="archive":return id in ["daily","toggle_saved","code"] or id.begins_with("archive_")
	if screen in ["code","invalid_code"]:return id in ["daily","find_code","paste_code"] or id.begins_with("key_")
	if screen=="rooms":return id in ["chapter_previous","chapter_next"] or id.begins_with("room_")
	if screen=="clear" and review_open:return id.begins_with("review_")
	if screen=="clear":return id in ["next","stay_result","restart","share","rooms"]
	if screen=="subscription":return id in ["shop_subscribe","shop_manage","shop_restore"]
	if screen=="wardrobe":return id.begins_with("shop_")
	if screen in ["item","store_packs"]:return id in ["wardrobe","shop_tokens","shop_try","shop_restore"] or id.begins_with("shop_pack_")
	if screen=="pack_detail":return id in ["shop_pack_back","shop_pack_buy","shop_restore"]
	if screen=="leaderboard":return id.begins_with("board_") or id=="shop_rankings"
	if screen=="access":return id in ["preview","settings"]
	if screen=="control_preview":return id in ["preview_back","reset_preview"]
	if screen=="help":return id=="back"
	if screen=="tutorial":return id=="begin"
	if screen=="records":return id in ["back","records_previous","records_next"]
	if screen=="journey_complete":return id in ["rooms","daily"]
	if screen=="share":return id in ["share_back","share_card","copy_code"]
	if screen=="challenge":return id in ["archive","copy_preview","play_preview","save_preview"]
	if screen in ["privacy","credits"]:return id=="settings"
	if screen=="retry":return id in ["restart","leave_retry"]
	if screen in ["bundle","purchase_complete","ad_offer","ad_unavailable","store_unavailable","offline"]:
		return id in ["buy_bundle","request_ad","wardrobe","home","rooms","archive"]
	return false

func _notification(what: int) -> void:
	if test_mode or capture_mode or demo_mode: return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		suspend_run()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST: back()

func suspend_run() -> void:
	if boutique:boutique.cancel_scroll()
	pointer_ids.clear(); pointer_origins.clear(); key_direction=0; pass_requested=false;jump_requested=false;drop_requested=false;ride_requested=false
	if coop and coop.active:
		coop.request_pause();return
	if screen=="play": set_screen("pause")

func toast(message: String) -> void:
	var lines=""; var line=""
	for word in message.split(" "):
		var candidate=line+" "+word if line!="" else word
		if regular.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x>675:
			lines+=line+"\n"; line=word
		else: line=candidate
	toast_text=lines+line; toast_left=3.2
	queue_redraw()

func add_hit(id: String, rect: Rect2) -> void:
	hitboxes.append({"id":id,"rect":rect})

func configure_buttons() -> void:
	queue_redraw()
	hitboxes=[]
	if boutique and boutique.handles(screen):
		if coop_ui:coop_ui.configure()
		boutique.configure();return
	match screen:
		"offer":OfferUI.configure(self)
		"home":
			for id in MenuArt.HOME_HITS: add_hit(id,MenuArt.HOME_HITS[id])
		"rooms":
			add_hit("home",MenuStyle.MENU_BACK); add_hit("wardrobe",Rect2(723,20,120,115))
			for i in range(room_page*Rooms.PAGE_SIZE,mini((room_page+1)*Rooms.PAGE_SIZE,Rooms.COUNT)): add_hit("room_"+str(i),room_card(i))
			add_hit("chapter_previous",Rect2(35,1565,150,85));add_hit("chapter_next",Rect2(678,1565,150,85))
		"play":
			add_hit("restart",Rect2(10,10,88,88));add_hit("pause",Rect2(765,10,88,88))
			var controls=preload("res://scripts/temple_hud.gd").ONLINE_CONTROLS if coop and coop.active else preload("res://scripts/temple_hud.gd").CONTROLS
			for id in controls:add_hit(id,controls[id]);hitboxes[-1].ellipse=true
			if not room.get("flowers",[]).is_empty() or room.get("toys",{}).get("blooms",{}).get("manual",false):
				add_hit("ride",preload("res://scripts/temple_hud.gd").RIDE_CONTROL);hitboxes[-1].ellipse=true
			if not bot and not (coop and coop.active):add_hit("swap_control",preload("res://scripts/temple_hud.gd").SWITCH_CONTROL)
		"control_preview","access":
			AccessibilityUI.configure(self)
		"journey_complete":
			add_hit("rooms",SecondaryMenus.FAVORITE);add_hit("daily",SecondaryMenus.DAILY)
		"tutorial": add_hit("begin",SecondaryMenus.BEGIN)
		"help": add_hit("back",MenuStyle.MENU_BACK);add_hit("back",SecondaryMenus.HELP_BACK)
		"pause":
			add_hit("resume",Rect2(110,910,630,165));add_hit("restart",Rect2(135,1085,590,140))
			add_hit("rooms",Rect2(135,1235,590,140));add_hit("settings",Rect2(135,1385,590,140))
		"clear":
			if ReviewPrompt.configure(self):return
			add_hit("next",RoomOutcome.CLEAR_HITS.next); add_hit("stay_result" if clear_auto_left>0 else "restart",RoomOutcome.CLEAR_HITS.replay)
			add_hit("share",RoomOutcome.CLEAR_HITS.share); add_hit("rooms",RoomOutcome.CLEAR_HITS.rooms)
		"retry":
			add_hit("restart",Stars.RETRY_BUTTON);add_hit("leave_retry",Stars.LEAVE_BUTTON)
		"settings":
			add_hit("back",Rect2(10,10,150,145))
			add_hit("music",SETTINGS_AUDIO[0]);add_hit("effects",SETTINGS_AUDIO[1])
			add_hit("haptics",SETTINGS_HAPTICS)
			for i in range(SETTINGS_ROWS.size()):add_hit(SETTINGS_ROWS[i][0],settings_row(i))
		"records":
			add_hit("back",MenuStyle.MENU_BACK);add_hit("records_previous",SecondaryMenus.RECORD_PREV);add_hit("records_next",SecondaryMenus.RECORD_NEXT)
	if collection_ui: collection_ui.configure()
	if coop_ui:coop_ui.configure()
	if screen in ["home","rooms"]:Navigation.configure(self)

func room_card(i: int) -> Rect2:
	i=posmod(i,Rooms.PAGE_SIZE)
	var row=floori(i/2.0)
	return Rect2(30+(i%2)*410,748+row*162,390,150)

func hit(point: Vector2) -> String:
	for h in hitboxes:
		if not h.rect.has_point(point):continue
		if h.get("ellipse",false) and ((point-h.rect.get_center())/(h.rect.size/2.0)).length_squared()>1.0:continue
		return h.id
	return ""

func _input(event: InputEvent) -> void:
	queue_redraw()
	if team_chat and team_chat.handle_input(event):return
	if screen=="offer" and clay_offer_exit>=0.0:return
	if screen=="offer" and not progress.reduced_motion and screen_age<OfferUI.ENTER_TIME*0.82 and not event is InputEventKey:return
	if coop_ui and coop_ui.handle_input(event):return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE: back()
		elif screen in ["code","invalid_code"]:
			if event.keycode==KEY_ENTER: action("find_code")
			elif event.keycode==KEY_BACKSPACE: action("key_<")
			elif event.ctrl_pressed and event.keycode==KEY_V: action("paste_code")
			elif event.unicode>0:
				var character=String.chr(event.unicode).to_upper()
				if "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".contains(character): action("key_"+character)
		elif event.keycode in [KEY_W,KEY_UP] and screen in ["play","control_preview"]:jump_requested=true
		elif event.keycode==KEY_E and screen=="play":ride_requested=true
		elif event.keycode in [KEY_S,KEY_DOWN] and screen=="play":drop_requested=true
		elif event.keycode==KEY_TAB and screen=="play":action("swap_control")
		elif event.keycode==KEY_SPACE and screen in ["play","control_preview"]:
			pass_requested=true
		elif screen=="retry" and event.keycode in [KEY_R,KEY_SPACE,KEY_ENTER]:action("restart")
		elif event.keycode==KEY_R and (screen=="play" or screen=="pause"): action("restart")
		elif event.keycode==KEY_ENTER and screen=="home": action("continue")
		elif event.keycode==KEY_ENTER and screen=="tutorial": action("begin")
		return
	var index=-1; var pressed=false; var released=false; var at=Vector2.ZERO
	if event is InputEventScreenTouch:
		if event.canceled:
			if boutique and boutique.scroll_pointer==event.index:boutique.cancel_scroll()
			pointer_ids.erase(event.index);pointer_origins.erase(event.index); button_down=""; return
		index=event.index; pressed=event.pressed; released=not event.pressed; at=event.position-position
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		index=100; pressed=event.pressed; released=not event.pressed; at=event.position-position
	elif event is InputEventScreenDrag:
		if boutique and boutique.drag_scroll(event.index,event.position-position):return
		if pointer_ids.get(event.index,"") in ["music","effects"]:
			set_slider(pointer_ids[event.index],event.position.x-position.x); return
		if pointer_ids.has(event.index) and pointer_origins.get(event.index,"") in ["left","right"]:
			var next=hit(event.position-position)
			pointer_ids[event.index]=next if next in ["left","right"] else ""
		return
	elif event is InputEventMouseMotion:
		if boutique and boutique.drag_scroll(100,event.position-position):return
		if pointer_ids.get(100,"") in ["music","effects"]: set_slider(pointer_ids[100],event.position.x-position.x)
		elif pointer_ids.has(100) and pointer_origins.get(100,"") in ["left","right"]:
			var next=hit(event.position-position)
			pointer_ids[100]=next if next in ["left","right"] else ""
		return
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if boutique:boutique.wheel_scroll(event.position-position,-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1,event.factor)
		return
	else: return
	if pressed:
		if boutique and boutique.scrolling() and boutique.scroll_pointer!=-1 and boutique.scroll_pointer!=index and boutique.scroll_view().has_point(at):return
		if boutique:boutique.begin_scroll(index,at)
		var id=hit(at); pointer_ids[index]=id; pointer_origins[index]=id; button_down=id
		if clay_uses_press_face(id):
			clay_press_rect=Rect2()
			clay_press_amount=0.0
			for target in hitboxes:
				if target.id==id and target.rect.has_point(at):
					clay_press_rect=target.rect
					break
		if id=="pass": pass_requested=true
		if id=="jump": jump_requested=true
		if id=="ride": ride_requested=true
		if id=="drop": drop_requested=true
		if id in ["music","effects"]: set_slider(id,at.x)
	if released:
		var old=pointer_ids.get(index,""); pointer_ids.erase(index);pointer_origins.erase(index); button_down=""
		if boutique and boutique.end_scroll(index,at):return
		if old in ["music","effects"]: save_progress()
		elif old!="" and old==hit(at) and not old in ["left","right","pass","jump","drop","ride"]: action(old)

func set_slider(id: String, x: float) -> void:
	queue_redraw()
	var track=SETTINGS_AUDIO[0] if id=="music" else SETTINGS_AUDIO[1]
	progress[id]=clampf((x-track.position.x)/track.size.x,0,1)
	music.volume_db=linear_to_db(float(progress.music)*0.28)

func action(id: String) -> void:
	queue_redraw()
	play_sound("tap")
	if boutique and boutique.action(id):return
	if OfferUI.action(self,id):return
	if ReviewPrompt.action(self,id):return
	if id=="swap_control" and screen=="play" and not bot and not (coop and coop.active):
		solo_controlled=1-solo_controlled;key_direction=0;pointer_ids.clear(); pointer_origins.clear();jump_requested=false;drop_requested=false;ride_requested=false
		for actor in actors:actor.locally_controlled=true;actor.motor=0
		toast("Controlling %s. %s"%["Mint" if solo_controlled==0 else "Coral","Tap JUMP with the boots." if solo_controlled==boots_owner else "Roll freely. Ask for the boots to jump."])
		return
	if coop_ui and coop_ui.action(id):return
	if screen=="retry" and id=="leave_retry":
		if coop and coop.active:coop_ui.action("online_leave")
		else:run_exists=false;set_screen("rooms")
		return
	if screen=="retry" and id=="restart" and coop and coop.active:
		coop.retry_failed_room();return
	if coop and coop.active and id in ["restart","pause","resume","rooms","home"]:
		coop.request_pause();return
	if screen=="clear" and id!="next" and id!="stay_result":clear_auto_left=0
	if id in ["chapter_previous","chapter_next"]:
		room_page=posmod(room_page+(-1 if id=="chapter_previous" else 1),Rooms.PAGE_COUNT)
		room_page_changed=elapsed;configure_buttons();return
	if id in ["records_previous","records_next"]:
		records_page=posmod(records_page+(-1 if id=="records_previous" else 1),Rooms.RECORD_PAGES);configure_buttons();return
	if collection_ui and collection_ui.action(id): return
	if id.begins_with("room_"):
		var i=int(id.trim_prefix("room_"))
		if i>unlocked_room(): toast("Bring both friends home in the previous room first.")
		else: open_online_room(i)
		return
	match id:
		"continue": open_online_room(latest_room())
		"begin":
			if screen!="tutorial":return
			progress.tutorial=true
			save_progress()
			open_online_room(latest_room())
		"restart": start_room(level,run_context)
		"pause": set_screen("pause")
		"resume": set_screen("play")
		"next":
			if screen!="clear" or (ad_breaks and ad_breaks.showing):return
			if ad_breaks:ad_breaks.room_finished(go_next)
			else:go_next()
		"rooms": run_exists=false;room_page=int(latest_room()/Rooms.PAGE_SIZE);set_screen("rooms")
		"stay_result":clear_auto_left=0;configure_buttons()
		"home": set_screen("home")
		"settings":
			if screen not in ["access","privacy","credits"]: last_screen=screen;return_screens.settings=screen
			set_screen("settings")
		"help","access","records": return_screens[id]=screen;set_screen(id)
		"wardrobe": set_screen(id)
		"back": back()
		"music","effects":
			progress[id]=fmod(float(progress[id])+0.25,1.25)
			music.volume_db=linear_to_db(float(progress.music)*0.28); save_progress()
		"haptics","reduced_motion","large_labels","high_contrast":
			progress[id]=not progress[id]
			for actor in actors: actor.reduced_motion=progress.reduced_motion
			save_progress()
		"restore": services.restore();toast(services.message)
		"privacy":
			if ad_breaks and ad_breaks.privacy_options_required():ad_breaks.show_privacy_options();return
			toast("Progress stays on this phone. Online play shares game state. When available, purchases use Google Play and secure verification; rankings use your Play Games profile. Ads between rooms are served by Google AdMob.")
		"credits": toast("ONE PAIR · Mint, Coral, and one very busy pair of boots.")
		"preview","reset_preview":
			if is_instance_valid(control_preview): remove_child(control_preview);control_preview.queue_free()
			control_preview=preload("res://scripts/control_preview.gd").new();control_preview.app=self;add_child(control_preview)
			if return_screens.get("control_preview","")=="item":boutique.apply_trial(control_preview)
			set_screen("control_preview")
		"preview_back":
			var destination=return_screens.get("control_preview","access");return_screens.erase("control_preview");set_screen(destination)
		"share_local":
			DisplayServer.clipboard_set("ONE PAIR · "+Rooms.NAMES[level]+" · Both home in "+str(passes)+" passes.")
			toast("Result copied. Ready to share.")

## Leave the clear screen for the next room (after any ad break).
func go_next() -> void:
	if screen!="clear":return
	var context=next_context()
	if not context.is_empty():start_room(context.index,context)
	elif run_context.get("kind","story")=="story":set_screen("journey_complete")
	else:set_screen("archive" if run_context.get("kind")=="daily" else "rooms")

func open_online_room(index: int) -> void:
	coop.level=index
	set_screen("coop_home")

func start_bot_room(index:int,match_fallback:bool=false) -> void:
	coop.leave()
	index=clampi(index,0,unlocked_room())
	var context=Collection.story(index)
	context.bot=true
	context.match_fallback=match_fallback
	start_room(index,context)
	if team_chat:team_chat.begin_bot(match_fallback)
	if match_fallback:toast("No player available yet. Mint · AI partner is joining you.")

func back() -> void:
	if team_chat and team_chat.opened:team_chat.set_open(false);return
	if screen=="knockout":return
	if review_open:ReviewPrompt.close(self);return
	if screen=="offer":OfferUI.action(self,"offer_close");return
	if screen=="retry":action("leave_retry");return
	if screen=="control_preview":action("preview_back");return
	if screen=="pack_detail":boutique.close_pack();return
	if boutique and boutique.handles(screen):set_screen("home" if screen in ["wardrobe","leaderboard"] else "wardrobe");return
	if screen=="coop_home" and coop_ui.editing_code:coop_ui.close_code();return
	if screen.begins_with("coop_"):
		if screen=="coop_home":coop.leave();set_screen("home")
		elif screen=="coop_match":coop_ui.action("online_cancel_match")
		elif screen=="coop_lobby":coop_ui.action("online_leave")
		return
	if coop and coop.active:coop.request_pause();return
	if collection_ui and collection_ui.back(): return
	match screen:
		"control_preview": set_screen("access")
		"play": set_screen("pause")
		"reunion": pass
		"pause": set_screen("play")
		"tutorial": get_tree().quit()
		"settings","help","records","access": set_screen(return_screens.get(screen,last_screen if last_screen in ["pause","home","rooms"] else "home"))
		"home":
			save_progress()
			get_tree().quit()
		_: set_screen("home")

func full(texture: Texture2D) -> void:
	if texture: draw_texture_rect(texture,Rect2(0,0,863,1823),false)

func skin(texture: Texture2D, source: Rect2, target: Rect2) -> void:
	draw_texture_rect_region(texture,target,source)

func panel(rect: Rect2, color: Color=CREAM, radius: int=28, border: Color=Color.TRANSPARENT) -> void:
	var style=StyleBoxFlat.new(); style.bg_color=color
	style.set_corner_radius_all(radius)
	if border.a>0: style.border_color=border; style.set_border_width_all(3)
	draw_style_box(style,rect)

func label(text: String, rect: Rect2, size: int=32, color: Color=INK, bold: bool=false, centered: bool=false, middle: bool=false, canvas:CanvasItem=self) -> void:
	var font=(heading if size>=40 else body_bold) if bold else regular
	var actual=size + (4 if progress.large_labels else 0)
	var lines=text.split("\n")
	for line in lines:
		while actual>16 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x>rect.size.x: actual-=1
	var baseline=actual
	if middle:baseline=(rect.size.y-font.get_height(actual)-(lines.size()-1)*actual*1.06)/2.0+font.get_ascent(actual)
	for i in range(lines.size()):
		var line=lines[i]
		var width=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x
		var x=rect.position.x+(rect.size.x-width)/2.0 if centered else rect.position.x
		canvas.draw_string(font,Vector2(x,rect.position.y+baseline+i*actual*1.06),line,HORIZONTAL_ALIGNMENT_LEFT,rect.size.x,actual,color)

func _draw() -> void:
	draw_rect(Rect2(-3000,-3000,7000,7000),CREAM)
	if regular==null: return
	if boutique and boutique.handles(screen):boutique.draw();return
	if collection_ui: collection_ui.draw()
	match screen:
		"launch": full(tex(1))
		"home":
			MenuArt.home(self)
		"offer":OfferUI.draw(self)
		"home_legacy":
			full(tex(2))
			collection_ui.wallet()
			panel(Rect2(69,1121,492,179),CREAM,14)
			var current=level if run_exists else latest_room()
			label("ROOM %02d" % (current+1),Rect2(79,1128,470,40),26,MUTED,true)
			label(Rooms.NAMES[current],Rect2(79,1168,480,65),53 if Rooms.NAMES[current].length()<18 else 43,INK,true)
			if progress.completed.size()==Rooms.COUNT and not run_exists:
				panel(Rect2(69,1121,492,135),CREAM,14)
				label("ALL %d TOGETHER"%Rooms.COUNT,Rect2(79,1128,470,40),26,MUTED,true)
				label("Pick your next adventure",Rect2(79,1175,480,70),38,INK,true)
				collection_ui.button("CHOOSE A ROOM",Rect2(40,1340,783,140),true)
			panel(Rect2(76,1238,466,61),CREAM,0)
			MenuMarks.progress_path(self,int(current/10)*10,mini(10,Rooms.COUNT-int(current/10)*10),current,Vector2(98,1267),46,32)
		"rooms": draw_rooms()
		"play","reunion": draw_game()
		"journey_complete": SecondaryMenus.journey_complete(self)
		"control_preview": AccessibilityUI.draw_preview(self)
		"tutorial","help": SecondaryMenus.guide(self,screen=="tutorial")
		"pause": full(tex(18))
		"retry": RoomOutcome.retry(self)
		"clear":
			RoomOutcome.clear(self)
			ReviewPrompt.draw(self)
		"clear_legacy":
			full(tex(15))
			panel(Rect2(78,1008,455,142),CREAM,18)
			label("DAILY • "+run_context.date if run_context.get("kind")=="daily" else "ROOM CODE • "+Collection.pretty(run_context.code) if run_context.get("kind")=="code" else "ROOM %02d"%(level+1),Rect2(87,1011,440,42),29,MUTED,true)
			label(room.name,Rect2(87,1055,440,65),49 if room.name.length()<18 else 40,INK,true)
			panel(Rect2(195,1230,135,82),CREAM,10); panel(Rect2(550,1230,135,82),CREAM,10)
			label(str(passes),Rect2(195,1228,135,85),78,INK,true,true)
			label(str(result_best()),Rect2(550,1228,135,85),78,INK,true,true)
			panel(Rect2(241,1336,503,45),CREAM,10)
			label("Low-pass medal earned!" if passes<=Rooms.TARGETS[level] else "Try %d passes or fewer."%Rooms.TARGETS[level],Rect2(245,1334,498,51),31,INK,true,true)
			panel(Rect2(245,1390,498,49));Stars.draw_clear(self,Rect2(250,1392,488,46))
			panel(Rect2(0,1430,863,393),CREAM,0)
			var next=next_context()
			var caption="NEXT: "+next.get("code","") if run_context.get("kind")=="daily" else "NEXT: "+Rooms.NAMES[next.index] if not next.is_empty() else "OUR JOURNEY TOGETHER" if run_context.get("kind","story")=="story" else "BACK TO ROOMS"
			if run_context.get("kind")=="daily" and next.is_empty():caption="DAILY ARCHIVE"
			if clear_auto_left>0:caption+=" · "+str(ceili(clear_auto_left))
			collection_ui.button(caption,Rect2(40,1455,785,135),true)
			collection_ui.button("STAY ON RESULTS" if clear_auto_left>0 else "REPLAY THIS ROOM",Rect2(45,1603,780,85))
			collection_ui.button("SHARE",Rect2(55,1690,330,105));collection_ui.button("ROOMS",Rect2(455,1690,360,105))
		"settings": draw_settings()
		"access": AccessibilityUI.draw_access(self)
		"records": SecondaryMenus.records(self)
	if coop_ui:coop_ui.draw()
	if screen in ["home","rooms"]:Navigation.draw(self)
	if button_down!="" and not button_down in ["left","right","music","effects"] and not (screen=="control_preview" and AccessibilityUI.CONTROLS.has(button_down)) and (progress.reduced_motion or not clay_uses_press_face(button_down)):
		for h in hitboxes:
			if h.id==button_down: panel(h.rect.grow(-7),Color(0.1,0.24,0.2,0.08),50)
	if toast_left>0 and not (screen in ["play","reunion"] and room.get("temple",false)) and not screen in ["clear","retry","offer","coop_clear"]:
		panel(Rect2(65,1658,733,105),INK,30)
		label(toast_text,Rect2(86,1670,690,88),27,CREAM,false,true)

func draw_game() -> void:
	if room.get("temple",false):return
	full(plate)
	panel(Rect2(0,115,863,345 if level==4 else 300),CREAM,0)
	var context_label="DAILY • "+run_context.get("date","") if run_context.get("kind")=="daily" else "ROOM %02d / 08"%(level+1)
	label(context_label,Rect2(180,122,503,52),27,MUTED,true,true)
	label(room.name,Rect2(45,175,773,113),82,INK,true,true)
	# Draw live role HUD with the exact original illustrated skin and controls.
	var source=tex(6 if boots_owner==0 else 7)
	skin(source,Rect2(0,1185,863,500),Rect2(0,room.hud_y-15,863,500))
	if control_preview.boots_owner==0 and progress.collection.equipped.boots!="classic":
		panel(Rect2(620,room.hud_y+12,180,170),CREAM,15)
		collection_ui.boot(progress.collection.equipped.boots,Rect2(648,room.hud_y+45,78,65))
		collection_ui.boot(progress.collection.equipped.boots,Rect2(691,room.hud_y+70,78,65))
	var count_y=room.hud_y+110
	panel(Rect2(242,count_y,341,63),CREAM,12)
	label(str(passes)+(" pass" if passes==1 else " passes"),Rect2(248,count_y+2,340,58),35,MUTED,true)
	var hint_rect=Rect2(80,300,703,105)
	panel(hint_rect,Color("fbf8ef"),30)
	draw_circle(Vector2(125,350),21,GOLD);label("!",Rect2(109,329,32,42),29,INK,true,true)
	var message=room.hint
	if room.mechanic=="cradle": message="A roller in the cradle.\nBoots on the far button." if not gate_open else "The way is open.\nBring your waiting friend."
	elif room.mechanic=="bounce":message="Catch the bounce.\nPass beyond the arch."
	elif gate: message="Both buttons at once.\nOne friend on each." if not gate_open else "Unlocked together.\nNow bring both friends home."
	elif room.mechanic=="two_routes":
		message="One seed above. One below.\nYou will need both friends."
		if run_context.get("variant",-1)==22:message="Two seeds under the bridge.\nTake turns to reach them."
		if collected_keys.size()==1:message="One seed left to find.\nA roller fits under the bridge." if collected_keys.has(0) or run_context.get("variant",-1)==22 else "One seed still above.\nTake turns to reach it."
		if collected_keys.has(0) and collected_keys.size()==1 and passes==0 and run_context.get("variant",-1)!=22:message="Back left to the lower path.\nPass to send a roller below."
		elif collected_keys.size()==2:message="Both seeds found!\nBring the team home."
	elif pass_blocked:message="Make room to stand.\nRoll past the low arch." if blocked_reason=="space" else "A little space between friends.\nThen pass the boots."
	elif level==0:message="Hold an arrow to move.\nSwitch friends to bring both home."
	elif level in [1,2]:message="Roll beneath the arch.\nPass when your friend is clear."
	label(message,Rect2(162,313,598,82),29,INK,true)
	if screen=="reunion":
		panel(Rect2(190,440,483,100),CREAM,35)
		label("BOTH. HOME.",Rect2(205,452,453,70),52,INK,true,true)
	if pass_blocked:
		skin(tex(8),Rect2(425,1404,420,206),Rect2(425,room.buttons_y-6,420,206))
		if blocked_reason in ["friend","gate"]:
			panel(Rect2(585,room.buttons_y+110,215,45),Color("dbdbd4"),9)
			label("TOO CLOSE" if blocked_reason=="friend" else "GATE IN WAY",Rect2(590,room.buttons_y+112,205,40),26,Color("7b8078"),true,true)
	if pointer_ids.values().has("left"): panel(Rect2(28,room.buttons_y+6,185,183),Color(0.1,0.24,0.2,0.12),96)
	if pointer_ids.values().has("right"): panel(Rect2(225,room.buttons_y+6,185,183),Color(0.1,0.24,0.2,0.12),96)
	if progress.high_contrast:
		draw_arc(Vector2(120,room.buttons_y+98),92,0,TAU,64,INK,5,true)
		draw_arc(Vector2(317,room.buttons_y+98),92,0,TAU,64,INK,5,true)
		panel(Rect2(245,room.hud_y+24,355,77),INK,14)
		label("MINT WALKS" if boots_owner==0 else "CORAL WALKS",Rect2(254,room.hud_y+42,340,60),32,CREAM,true)
	panel(Rect2(205,1740,453,55),CREAM,18)
	label("LEAF TRAIL  %d / 3"%collected_leaves.size(),Rect2(215,1747,433,45),27,MUTED,true,true)

func settings_row(i:int)->Rect2:return Rect2(50,770+i*112,763,112)

func draw_settings() -> void:
	MenuStyle.garden_page(self,1)
	MenuStyle.back(self)
	var heading_plate=Rect2(173,54,520,128)
	heading_plate.position.y+=MenuStyle.arrival(self,24)
	MenuStyle.garden_title(self,"Settings",heading_plate,69)
	MenuStyle.lifted(self,Rect2(31,352,801,1116),MenuStyle.PAPER,44)
	MenuStyle.lifted(self,Rect2(50,382,763,348),MenuStyle.WHITE,31)
	for i in range(2):
		var key=["music","effects"][i]
		var track:Rect2=SETTINGS_AUDIO[i]
		var y=track.get_center().y
		var value=float(progress[key]) if progress.reduced_motion else clay_settings[i]
		var thumb=Vector2(lerpf(track.position.x,track.end.x,value),y)
		MenuStyle.icon_coin(self,["music","speaker"][i],Vector2(102,y),59,[1,6][i])
		label(["Music","Sound effects"][i],Rect2(146,track.position.y,229,track.size.y),32,MenuStyle.INK,true,false,true)
		MenuStyle.recess(self,Rect2(track.position.x-5,y-14,track.size.x+10,28),15)
		if value>0.02:MenuStyle.clay_surface(self,Rect2(track.position.x-5,y-13,thumb.x-track.position.x+13,26),4,11)
		MenuStyle.lifted(self,Rect2(thumb-Vector2(24,24),Vector2(48,48)),MenuStyle.PAPER,23,true)
		draw_line(Vector2(76,track.end.y),Vector2(787,track.end.y),MenuStyle.LINE,2,true)
	MenuStyle.icon_coin(self,"vibrate",Vector2(102,672),59,2)
	label("Haptics",Rect2(146,614,450,116),32,MenuStyle.INK,true,false,true)
	var amount=float(progress.haptics) if progress.reduced_motion else clay_settings[2]
	var switch_rect=Rect2(653,641,127,62)
	MenuStyle.recess(self,switch_rect,32)
	if amount>0.02:MenuStyle.clay_surface(self,switch_rect,4,28,1.0,amount)
	var cap=Vector2(lerpf(684,749,amount),switch_rect.get_center().y-1)
	MenuStyle.lifted(self,Rect2(cap-Vector2(25,25),Vector2(50,50)),MenuStyle.PAPER,24,true)
	MenuStyle.lifted(self,Rect2(50,770,763,672),MenuStyle.WHITE,31)
	for i in range(SETTINGS_ROWS.size()):
		var row=settings_row(i)
		var y=row.get_center().y
		if i>0:draw_line(Vector2(76,row.position.y),Vector2(787,row.position.y),MenuStyle.LINE,2,true)
		if SETTINGS_ROWS[i][2] in MenuStyle.MENU_ICON_NAMES:
			MenuStyle.garden_icon(self,SETTINGS_ROWS[i][2],Vector2(102,y),68)
		else:MenuStyle.icon_coin(self,SETTINGS_ROWS[i][2],Vector2(102,y),57,[1,6,2,3,1,6][i])
		label(SETTINGS_ROWS[i][1],Rect2(146,row.position.y,570,row.size.y),32,MenuStyle.INK,true,false,true)
		MenuStyle.chevron(self,Vector2(766,y),12)

func draw_check(center: Vector2, color: Color) -> void:
	draw_polyline(PackedVector2Array([center+Vector2(-12,0),center+Vector2(-3,9),center+Vector2(14,-11)]),color,7,true)

func draw_rooms() -> void:
	MenuStyle.garden_page(self,1)
	MenuStyle.back(self)
	var shop=MenuStyle.pressed_clay(self,Rect2(723,20,120,115),0,50)
	MenuStyle.garden_icon(self,"bags",shop.get_center(),77)
	MenuStyle.garden_title(self,"%d Little Rooms"%Rooms.COUNT,Rect2(153,151,557,111),62)
	var plate=Rect2(36,305,791,376)
	MenuStyle.clay_surface(self,plate,0,47)
	var stage=Rect2(58,325,747,266)
	var room_index=clampi(latest_room(),room_page*Rooms.PAGE_SIZE,(room_page+1)*Rooms.PAGE_SIZE-1)
	var thumb=collection_ui.thumbnail(room_index)
	MenuStyle.Paint.image(self,thumb,Rect2(Vector2.ZERO,Vector2(thumb.get_size())),stage,34)
	MenuStyle.clay_surface(self,Rect2(83,489,465,79),5,30)
	label(Rooms.CHAPTER_NAMES[room_page],Rect2(104,489,423,79),39,MenuStyle.IVORY_INK,true,false,true)
	MenuStyle.garden_detail(self,8,Vector2(776,570),109)
	var earned=0
	for i in range(room_page*Rooms.PAGE_SIZE,(room_page+1)*Rooms.PAGE_SIZE):
		if i in progress.completed:earned+=1
	label("Chapter %d  ·  %d of %d rooms home"%[room_page+1,earned,Rooms.PAGE_SIZE],Rect2(64,610,735,53),33,MenuStyle.INK,true,true,true)
	var age=minf(screen_age,elapsed-room_page_changed) if room_page_changed>=0.0 else screen_age
	for i in range(room_page*Rooms.PAGE_SIZE,mini((room_page+1)*Rooms.PAGE_SIZE,Rooms.COUNT)):
		var current=i==latest_room()
		var done=i in progress.completed
		var rise=MenuStyle.arrival(self,18,float(i%Rooms.PAGE_SIZE)*0.008,age)
		var rect=MenuStyle.pressed_clay(self,room_card(i),2 if current else 1 if done else 0,35,rise)
		collection_ui.thumb(i,Rect2(rect.position+Vector2(14,14),Vector2(122,122)))
		label("%02d"%(i+1),Rect2(rect.position+Vector2(150,14),Vector2(95,44)),32,MUTED,true)
		if done:Stars.draw_card(self,rect,i)
		var title=Rooms.NAMES[i]
		if title.length()>11:
			var split_at=title.find(" ",int(title.length()/2)-3)
			if split_at>=0:title=title.substr(0,split_at)+"\n"+title.substr(split_at+1)
		label(title,Rect2(rect.position+Vector2(150,52),Vector2(200,58)),25,INK,true)
		var center=rect.position+Vector2(350,36)
		if done:
			MenuMarks.tile(self,center,44)
		elif current:
			MenuMarks.tile(self,center,44,"current")
		else:
			MenuMarks.tile(self,center,44,"locked")
	var leaves=0
	for i in range(Rooms.COUNT): leaves+=int(progress.collection.leaf_bests.get(Collection.story(i).code,0))
	var star_total=0
	for value in progress.stars.values():star_total+=int(value)
	var summary=Rect2(89,692,685,42)
	MenuStyle.clay_surface(self,summary,0,16)
	label("%d / %d home  ·  %d / %d stars  ·  %d leaves"%[progress.completed.size(),Rooms.COUNT,star_total,Rooms.COUNT*3,leaves],summary.grow(-4),24,MenuStyle.INK,true,true,true)
	for side in range(2):
		var target=Rect2(35 if side==0 else 678,1565,150,85)
		var face=MenuStyle.pressed_clay(self,target,0,35)
		MenuStyle.chevron(self,face.get_center(),15,-1.0 if side==0 else 1.0)
	var chapter=Rect2(213,1574,437,68)
	MenuStyle.clay_surface(self,chapter,1,27)
	label("Chapter %d / %d"%[room_page+1,Rooms.PAGE_COUNT],chapter.grow(-10),27,MenuStyle.INK,true,true,true)

func draw_share() -> void:
	panel(Rect2(100,1120,660,250),CREAM,25)
	label(room.name,Rect2(115,1125,630,70),41,INK,true,true)
	label("Both home in "+str(passes)+" passes",Rect2(115,1205,630,70),32,INK,false,true)
	label("Your little victory.",Rect2(115,1280,630,70),27,MUTED,false,true)

func make_tone(notes: Array, duration: float, gain: float=0.15, loop: bool=false) -> AudioStreamWAV:
	var stream=AudioStreamWAV.new(); stream.format=AudioStreamWAV.FORMAT_16_BITS; stream.mix_rate=22050
	var count=int(22050*duration); var data=PackedByteArray(); data.resize(count*2)
	for i in range(count):
		var t=float(i)/22050; var section=min(int(t/duration*notes.size()),notes.size()-1)
		var local=fmod(t,duration/notes.size()); var envelope=sin(minf(1,local/0.02)*PI/2)*exp(-local*5)
		var value=sin(t*float(notes[section])*TAU)*envelope*gain
		data.encode_s16(i*2,int(clampf(value,-1,1)*32000))
	stream.data=data
	if loop:
		# Godot 4.6 decodes the loop endpoint inclusively. The sample count is
		# one past the PCM buffer and crashes Android's audio thread on wrap.
		stream.loop_begin=0; stream.loop_end=count-1; stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	return stream

func make_audio() -> void:
	sounds.tap=make_tone([600.0],0.07,0.08)
	sounds.leaf=make_tone([880.0,1174.66],0.14,0.08)
	sounds.pass=make_tone([440.0,587.33,783.99],0.26,0.10)
	sounds.bounce=make_tone([261.63,523.25,783.99],0.20,0.09)
	sounds.seed=make_tone([659.25,880.0,1318.5],0.28,0.10)
	sounds.blocked=make_tone([220.0,174.0],0.16,0.09)
	sounds.win=make_tone([523.25,659.25,783.99,1046.5],0.65,0.13)
	music.stream=make_tone([261.63,329.63,392.0,329.63,293.66,349.23,440.0,349.23],8,0.11,true)
	music.volume_db=linear_to_db(float(progress.music)*0.28)
	if not test_mode: music.play()

func play_sound(id: String) -> void:
	if effects and sounds.has(id) and progress.effects>0 and not test_mode:
		effects.stream=sounds[id]; effects.volume_db=linear_to_db(float(progress.effects)); effects.play()

func run_capture() -> void:
	await get_tree().create_timer(1.7).timeout
	var dir=ProjectSettings.globalize_path("user://qa-captures-v12")
	DirAccess.make_dir_recursive_absolute(dir)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir+"/home.png")
	start_room(2)
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir+"/gameplay.png")
	pass_requested=true
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir+"/after-pass.png")
	set_screen("rooms")
	await get_tree().create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir+"/rooms.png")
	for page in ["settings","access","records","clear","pause"]:
		set_screen(page)
		await get_tree().create_timer(0.15).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir+"/"+page+".png")
	music.stop();effects.stop();music.stream=null;effects.stream=null
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()

func run_demo() -> void:
	await get_tree().create_timer(1.8).timeout
	start_room(2)
	await get_tree().create_timer(0.5).timeout
	key_direction=1
	await get_tree().create_timer(0.65).timeout
	key_direction=0
	await get_tree().create_timer(0.3).timeout
	pass_requested=true
	await get_tree().create_timer(0.25).timeout
	key_direction=1
	await get_tree().create_timer(0.65).timeout
	key_direction=0
	await get_tree().create_timer(5.4).timeout
	set_screen("rooms")
	await get_tree().create_timer(1.5).timeout
	get_tree().quit()


