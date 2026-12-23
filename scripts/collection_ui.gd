extends RefCounted
const Data = preload("res://scripts/collection.gd")
const MenuArt = preload("res://scripts/menu_art.gd")
const Rooms = preload("res://scripts/levels.gd")
const Friend = preload("res://scripts/friend.gd")
const Style = preload("res://scripts/mint_style.gd")
var app
var archive_page: int = 0
var wardrobe_tab: String = "boots"
var selected: String = "raincloud"
var code_input: String = ""
var preview: Dictionary = {}
var sharing: bool = false
var returned_from: String = "home"
var saved_only: bool = false
var thumbnails: Dictionary = {}
const THUMBNAIL_CACHE_LIMIT=24
var clean_wardrobe: Texture2D = preload("res://assets/game/wardrobe-clean-v1.png")
var scarf_art: Texture2D = preload("res://assets/game/coral-scarf-v1.png")
var theme_preview: Sprite2D
var theme_thumbnails: Array[Sprite2D]=[]
var preview_room: int=2
var purchased_items: Array=[]
var purchased_title: String=""
const THEMES=["meadow","sea-glass","moonlight"]
const WARDROBE_TAB_BAR=Rect2(40,782,783,88)
func wardrobe_tab_rect(index: int)->Rect2:return Rect2(WARDROBE_TAB_BAR.position+Vector2(index*261,0),Vector2(261,88))

func theme_sprite(id: String, rect: Rect2, room_index: int) -> Sprite2D:
	var sprite=Sprite2D.new();sprite.centered=false
	sprite.texture=thumbnail(room_index)
	sprite.region_enabled=false
	var factor=minf(rect.size.x/sprite.texture.get_width(),rect.size.y/sprite.texture.get_height())
	sprite.scale=Vector2.ONE*factor;sprite.position=rect.get_center()-Vector2(sprite.texture.get_size())*factor/2
	if id!="meadow":
		var material=ShaderMaterial.new();material.shader=load("res://scripts/room_theme.gdshader")
		material.set_shader_parameter("palette",Data.PALETTES.get(id,0));sprite.material=material
	app.add_child(sprite);return sprite

func theme_card(i: int) -> Rect2: return Rect2(45+i*261,1100,250,230)

func purchase_done(ids: Array, title: String) -> void:
	purchased_items=ids;purchased_title=title
	app.apply_cosmetics();app.save_progress();go("purchase_complete");app.play_sound("win")

func _init(game): app=game
func data() -> Dictionary: return app.progress.collection
func go(page: String) -> void: app.set_screen(page)
func add(id: String, rect: Rect2) -> void: app.add_hit(id,rect)
func button(text: String, rect: Rect2, gold: bool=false) -> void:
	# Glossy buttons shared by the older menus (archive, codes, online play).
	var Paint=preload("res://scripts/ui_paint.gd")
	if text in ["‹","›"] and rect.size.x<=160:
		if text=="‹" and rect.position.y<200:app.boutique.round_back(rect.get_center());return
		app.boutique.arrow(rect.get_center(),-1 if text=="‹" else 1,true,app.INK);return
	var radius=minf(rect.size.y/2,56)
	if gold:
		Paint.card(app,rect,Color("ffe27a"),Color("f5b528"),radius)
	else:
		Paint.card(app,rect,Color("fffcf4"),Color("f3eee0"),radius,Color.WHITE)
	app.label(text,rect.grow(-12),43 if rect.size.y>110 else 31,app.INK,true,true,true)
func wallet(right: bool=false) -> void:
	app.panel(Rect2(580 if right else 25,20,270 if right else 215,110),app.CREAM,0)
	var rect=Rect2(630 if right else 40,38,195,70)
	app.panel(rect,Color("edf1e4"),35)
	app.skin(app.tex(25),Rect2(42,40,67,67),Rect2(rect.position+Vector2(5,3),Vector2(64,64)))
	app.label(str(data().tokens),Rect2(rect.position+Vector2(67,13),Vector2(105,45)),32,app.INK,true,true)
func tabs_items() -> Array:
	match wardrobe_tab:
		"friend": return ["bare","scarf"]
		"theme": return ["meadow","sea-glass","moonlight"]
	return ["classic","raincloud","confetti","garden"]
func card(i: int) -> Rect2: return Rect2(40+(i%2)*400,880+int(i/2)*280,383,260)
func preview_for_day(day: int) -> void:
	preview=Data.daily(day);go("challenge")
func configure() -> void:
	if is_instance_valid(theme_preview): app.remove_child(theme_preview);theme_preview.queue_free();theme_preview=null
	for sprite in theme_thumbnails:
		if is_instance_valid(sprite): app.remove_child(sprite);sprite.queue_free()
	theme_thumbnails.clear()
	if app.screen=="item" and Data.ITEMS[selected].type=="theme":
		theme_preview=theme_sprite(selected,Rect2(48,410,767,630),preview_room)
		for i in range(3): theme_thumbnails.append(theme_sprite(THEMES[i],Rect2(theme_card(i).position+Vector2(8,8),Vector2(234,154)),preview_room))
	elif app.screen=="purchase_complete" and purchased_items.size()==1 and Data.ITEMS[purchased_items[0]].type=="theme":
		theme_preview=theme_sprite(purchased_items[0],Rect2(75,480,713,590),preview_room)
	elif app.screen=="wardrobe" and wardrobe_tab=="theme":
		for i in range(3): theme_thumbnails.append(theme_sprite(THEMES[i],Rect2(card(i).position+Vector2(12,61),Vector2(359,139)),preview_room))
	match app.screen:
		"daily":
			for id in MenuArt.DAILY_HITS: add(id,MenuArt.DAILY_HITS[id])
		"archive":
			add("daily",Rect2(15,15,135,135));add("toggle_saved",Rect2(715,15,135,135))
			for i in range(5): add("archive_"+str(i),Rect2(40,735+i*175,783,163))
			add("archive_prev",Rect2(40,1635,150,95));add("archive_next",Rect2(673,1635,150,95));add("code",Rect2(210,1635,443,95))
		"code","invalid_code":
			add("daily",Rect2(15,15,135,135));add("find_code",Rect2(40,945,783,140))
			add("paste_code",Rect2(185,1660,493,100))
			# Room codes are numbers only: a phone-style number pad.
			var rows=["123","456","789"," 0<"]
			for row in range(4):
				for col in range(3):
					var key=rows[row][col]
					if key!=" ":add("key_"+key,Rect2(66+col*250,1196+row*112,230,100))
		"challenge":
			add("archive",Rect2(15,15,135,135));add("copy_preview",Rect2(270,70,420,95))
			add("play_preview",Rect2(40,1500,783,130));add("save_preview",Rect2(40,1640,783,100))
		"wardrobe":
			add("home",Rect2(30,1720,245,100));add("rooms",Rect2(305,1720,245,100));add("settings",Rect2(720,15,130,125))
			for i in range(3): add("tab_"+["boots","friend","theme"][i],wardrobe_tab_rect(i))
			for i in range(tabs_items().size()): add("item_"+tabs_items()[i],card(i))
			add("bundle",Rect2(40,1450,783,130));add("ad_offer",Rect2(40,1600,783,100))
		"item":
			add("wardrobe",Rect2(15,15,135,135));add("buy_item",Rect2(40,1570,783,145))
			if Data.ITEMS[selected].type=="theme":
				for i in range(3): add("theme_"+THEMES[i],theme_card(i))
				add("preview_previous",Rect2(40,1335,100,65));add("preview_next",Rect2(723,1335,100,65))
		"bundle":
			add("wardrobe",Rect2(15,15,135,135));add("buy_bundle",Rect2(40,1470,783,145));add("wardrobe",Rect2(40,1660,783,100))
		"purchase_complete":
			add("rooms",Rect2(40,1495,783,140));add("wardrobe",Rect2(40,1650,783,105))
		"ad_offer":
			add("wardrobe",Style.MENU_BACK);add("request_ad",Rect2(50,1480,763,145));add("wardrobe",Rect2(160,1650,543,100))
		"ad_unavailable","store_unavailable":
			add("wardrobe",Rect2(40,1450,783,145));add("home",Rect2(40,1620,783,110))
		"share":
			for id in MenuArt.SHARE_HITS: add(id,MenuArt.SHARE_HITS[id])
		"privacy","credits":
			add("settings",Rect2(15,15,135,135));add("settings",Rect2(40,1560,783,120))
		"offline":
			add("rooms",Rect2(40,1450,783,140));add("archive",Rect2(40,1620,783,110))

func action(id: String) -> bool:
	if id.begins_with("key_"):
		var key=id.substr(4)
		if key=="<": code_input=code_input.left(maxi(0,code_input.length()-1))
		elif code_input.length()<Data.CODE_DIGITS and key.is_valid_int(): code_input+=key
		if app.screen=="invalid_code": go("code")
		return true
	if id.begins_with("tab_"): wardrobe_tab=id.substr(4);app.configure_buttons();return true
	if id.begins_with("theme_"): selected=id.substr(6);app.configure_buttons();return true
	if id.begins_with("item_"): selected=id.substr(5);go("item");return true
	if id.begins_with("archive_") and id not in ["archive_prev","archive_next"]:
		var index=int(id.substr(8))+archive_page*5
		if saved_only:
			if index<data().saved_codes.size(): preview=Data.decode(data().saved_codes[index]);go("challenge")
		else:
			var day=Data.today()-index
			if day>=Data.FIRST_DAY: preview_for_day(day)
		return true
	match id:
		"daily": go("daily")
		"archive": archive_page=0;go("archive")
		"code": code_input="";go("code")
		"play_daily": var d=Data.daily(Data.today());app.start_room(d.index,d)
		"copy_daily": DisplayServer.clipboard_set(Data.daily(Data.today()).code);app.toast("Today's room code copied.")
		"archive_prev": archive_page=maxi(0,archive_page-1)
		"archive_next":
			var count=data().saved_codes.size() if saved_only else Data.today()-Data.FIRST_DAY+1
			if (archive_page+1)*5<count: archive_page+=1
		"toggle_saved": saved_only=not saved_only;archive_page=0
		"paste_code":
			var text=DisplayServer.clipboard_get().strip_edges().to_upper()
			var regex=RegEx.new();regex.compile("[0-9]{3}[ -]?[0-9]{4}|OP-[2-9A-HJ-NP-Z]{4}")
			var found=regex.search(text)
			var decoded=Data.decode(found.get_string()) if found else {}
			code_input=decoded.code if not decoded.is_empty() else ""
			if decoded.is_empty():
				for c in text:
					if c.is_valid_int() and code_input.length()<Data.CODE_DIGITS:code_input+=c
			go("code")
		"find_code":
			preview=Data.decode(code_input)
			go("invalid_code" if preview.is_empty() else "challenge")
		"play_preview":
			if not preview.is_empty():
				var context=preview.duplicate()
				if context.kind=="story": context.kind="code"
				app.start_room(context.index,context)
		"save_preview":
			if not preview.is_empty():
				if preview.code in data().saved_codes: app.toast("Already saved. This room works offline.")
				elif data().saved_codes.size()>=256: app.toast("Your saved collection is full. All daily rooms remain in the archive.")
				else: data().saved_codes.append(preview.code);app.save_progress();app.toast("Saved to your offline collection.")
		"copy_preview": DisplayServer.clipboard_set(preview.get("code",""));app.toast("Room code copied.")
		"preview_previous","preview_next":
			preview_room=posmod(preview_room+(-1 if id=="preview_previous" else 1),Rooms.COUNT);app.configure_buttons()
		"buy_item":
			var result=Data.buy(data(),selected)
			if result=="insufficient": app.toast("Earn coins by bringing both friends home in new rooms.")
			else:
				if result=="purchased": purchase_done([selected],Data.ITEMS[selected].name+" is yours.")
				else:
					app.apply_cosmetics();app.save_progress();app.configure_buttons();app.toast(Data.ITEMS[selected].name+" equipped.")
		"bundle": go("bundle")
		"buy_bundle":
			var result=Data.buy_bundle(data())
			if result=="insufficient": app.toast("You need %d more tokens. Find leaves and finish new rooms."%(Data.bundle_price(data())-data().tokens))
			else: purchase_done(Data.BUNDLE.duplicate(),"Cozy little bundle is yours.")
		"ad_offer": go("ad_offer")
		"request_ad": go("ad_unavailable")
		"share": returned_from=app.screen;go("share")
		"share_back": go("clear" if returned_from=="clear" else "home")
		"copy_code","share_local":
			DisplayServer.clipboard_set(app.run_context.get("code",Data.story(app.level).code));app.toast("Room code copied. Send it to a friend.")
		"share_card": share_card()
		"privacy","credits","offline": go(id)
		_: return false
	return true

func back() -> bool:
	match app.screen:
		"daily": go("home")
		"archive": go("daily")
		"code","invalid_code": go("daily")
		"challenge": go("archive")
		"item","bundle","purchase_complete","ad_offer","ad_unavailable","store_unavailable": go("wardrobe")
		"share": action("share_back")
		"privacy","credits": go("settings")
		_: return false
	return true

func thumbnail(index: int) -> Texture2D:
	thumb_load(index);return thumbnails[index]

func thumb_load(index: int) -> void:
	if not thumbnails.has(index):
		if thumbnails.size()>=THUMBNAIL_CACHE_LIMIT:thumbnails.erase(thumbnails.keys()[0])
		# All current campaign captures use PNG. The former trial WebP files
		# depict retired rooms and must not replace the new expert previews.
		var path="res://assets/game/temple-preview-%02d.png"%[index+1]
		thumbnails[index]=load(path if ResourceLoader.exists(path) else "res://assets/game/temple-background-v09.png")

func thumb(index: int, rect: Rect2) -> void:
	thumb_load(index)
	var texture=thumbnails[index]
	app.panel(rect,Color("eaf0e3"),18)
	var size=Vector2(texture.get_size());var factor=minf(rect.size.x/size.x,rect.size.y/size.y)
	app.skin(texture,Rect2(Vector2.ZERO,size),Rect2(rect.get_center()-size*factor/2,size*factor))

func boot(id: String, rect: Rect2, canvas:CanvasItem=app, align_bottom:bool=false) -> void:
	var Dyes=preload("res://scripts/boot_dyes.gd")
	var source:Rect2
	var artwork:Texture2D
	if Dyes.has(id):
		artwork=Dyes.texture(app.atlas,id)
		source=Dyes.region(id,1)
	else:
		source=Friend.NEW_BOOT_REGIONS[id][1] if Friend.NEW_BOOT_REGIONS.has(id) else Friend.BOOT_REGIONS[1] if id=="classic" else Friend.COSMETIC_REGIONS[id][1]
		artwork=app.get_boutique_atlas() if Friend.NEW_BOOT_REGIONS.has(id) else app.atlas if id=="classic" else app.cosmetic_atlas
	var size=source.size*minf(rect.size.x/source.size.x,rect.size.y/source.size.y)
	var position=rect.get_center()-size/2
	if align_bottom:position.y=rect.end.y-size.y
	canvas.draw_texture_rect_region(artwork,Rect2(position,size),source)

func hero() -> void:
	if data().equipped.boots=="classic" and data().equipped.friend=="bare": return
	var ratio=Vector2(clean_wardrobe.get_size())/Vector2(863,1823)
	app.skin(clean_wardrobe,Rect2(Vector2(0,260)*ratio,Vector2(863,510)*ratio),Rect2(0,260,863,510))
	app.draw_set_transform(Vector2(350,730),0,Vector2(1,0.15));app.draw_circle(Vector2.ZERO,145,Color(0.2,0.2,0.1,0.13));app.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	app.skin(app.atlas,Friend.BODY_REGIONS[0],Rect2(205,315,310,333))
	boot(data().equipped.boots,Rect2(235,625,138,113));boot(data().equipped.boots,Rect2(365,625,138,113))
	app.skin(app.atlas,Friend.BODY_REGIONS[3],Rect2(550,530,218,200))
	if Data.SCARF_COLORS.has(data().equipped.friend): scarf_icon(Rect2(568,692,181,54),data().equipped.friend)

func scarf_icon(rect: Rect2,style:String="scarf",canvas:CanvasItem=app) -> void:
	if Friend.SCARF_REGIONS.has(style):canvas.draw_texture_rect_region(app.get_scarf_atlas(),rect,Friend.SCARF_REGIONS[style])
	else:canvas.draw_texture_rect_region(scarf_art,rect,Rect2(95,402,1108,552))

func draw() -> bool:
	match app.screen:
		"daily": MenuArt.daily(app)
		"daily_legacy":
			app.full(app.tex(20))
			var d=Data.daily(Data.today())
			app.panel(Rect2(220,25,480,95));app.label(Data.date_label(d.day,true),Rect2(225,48,470,55),34,app.INK,true,true)
			thumb(d.index,Rect2(65,385,733,510))
			app.panel(Rect2(65,910,733,165));app.label(Data.room_title(d),Rect2(80,920,703,60),48,app.INK,true,true)
			app.label("24 challenges across eight little rooms",Rect2(85,995,693,50),27,app.MUTED,false,true)
			app.panel(Rect2(690,1168,155,72),app.CREAM,18)
			app.label(Data.pretty(d.code),Rect2(680,1184,160,40),27,app.MUTED,true,true)
			button("ROOM CODE",Rect2(530,1080,290,95))
			app.panel(Rect2(0,1450,863,373),app.CREAM,0)
			button("PLAY TODAY",Rect2(40,1460,783,135),true)
			button("PAST ROOMS",Rect2(40,1610,783,100))
			app.panel(Rect2(100,1740,663,45));app.label("Changes at midnight UTC • Always playable offline",Rect2(105,1740,653,40),24,app.MUTED,false,true)
		"archive": draw_archive()
		"code","invalid_code": draw_code()
		"challenge":
			draw_challenge()
		"wardrobe": draw_wardrobe()
		"item": draw_item()
		"bundle":
			draw_bundle()
		"purchase_complete": draw_purchase()
		"ad_offer":
			store_notice("Garden Reward","Watch an ad to claim the reward.","packs")
			Style.back(app)
			Style.garden_action(app,Rect2(50,1480,763,145),"Watch ad","packs",2)
			Style.action(app,Rect2(160,1650,543,100),"Back to Shop","cream","","",false)
		"ad_unavailable","store_unavailable":
			var shop=app.screen=="store_unavailable"
			store_notice("Shop Is Offline" if shop else "Ad Unavailable","No tokens were spent. You can still play all %d rooms."%Rooms.COUNT,"bags" if shop else "packs")
			Style.garden_action(app,Rect2(40,1450,783,145),"Back to Shop","bags",2)
			Style.garden_action(app,Rect2(40,1620,783,110),"Home","house",1)
		"share": MenuArt.share(app)
		"share_legacy":
			app.full(app.tex(24))
			app.panel(Rect2(100,1035,663,195));app.label(app.room.name,Rect2(110,1042,643,75),46,app.INK,true,true)
			app.label("%d passes • Both home"%app.passes,Rect2(110,1135,643,60),34,app.INK,true,true)
			app.panel(Rect2(90,1220,683,195),Color("dcebdc"),25);app.label("Try my room",Rect2(120,1245,623,45),27,app.MUTED,false,true)
			app.label(Data.pretty(app.run_context.get("code",Data.story(app.level).code)),Rect2(120,1300,623,80),65,app.INK,true,true)
			app.panel(Rect2(0,1425,863,398),app.CREAM,0)
			button("SHARE CARD",Rect2(40,1450,783,140),true);button("COPY CODE",Rect2(40,1620,783,100))
		"privacy","credits": MenuArt.information(app)
		"offline":
			store_notice("Playing Offline","You can play with Mint or open a saved room.","house")
			Style.garden_action(app,Rect2(40,1450,783,140),"Play rooms","house",2)
			Style.garden_action(app,Rect2(40,1620,783,110),"Daily archive","map",1)
		_: return false
	return true

func draw_challenge() -> void:
	Style.garden_page(app,2)
	Style.back(app,Rect2(15,15,135,135))
	if preview.is_empty():return
	var code=Style.pressed_clay(app,Rect2(270,70,420,95),1,36)
	app.label(Data.pretty(preview.code)+" · Copy",code.grow(-15),34,Style.INK,true,true,true)
	Style.garden_title(app,Data.room_title(preview),Rect2(62,235,739,115),58)
	var inset=Rect2(79,425,705,930)
	Style.clay_surface(app,inset.grow(25),0,57)
	var texture=thumbnail(preview.index)
	Style.Paint.image(app,texture,Rect2(Vector2.ZERO,Vector2(texture.get_size())),inset,39)
	Style.garden_detail(app,8,inset.end+Vector2(-33,-8),122)
	Style.garden_action(app,Rect2(40,1500,783,130),"Play room","house",2)
	Style.garden_action(app,Rect2(40,1640,783,100),"Saved offline" if preview.code in data().saved_codes else "Save offline","map",1)

func draw_archive() -> void:
	Style.garden_page(app,2)
	Style.back(app,Rect2(15,15,135,135))
	var toggle=Style.pressed_clay(app,Rect2(715,15,135,135),2 if saved_only else 0,54)
	Style.garden_icon(app,"map",toggle.get_center()+Vector2(0,-13),71)
	app.label("All rooms" if saved_only else "Saved",Rect2(toggle.position+Vector2(8,88),Vector2(119,34)),21,Style.INK,true,true,true)
	Style.garden_title(app,"Saved rooms" if saved_only else "Past rooms",Rect2(155,153,553,112),62)
	var feature=Rect2(60,316,743,345)
	Style.clay_surface(app,feature.grow(10),0,49)
	Style.garden_scene(app,0,feature,40)
	Style.garden_icon(app,"map",Vector2(431,485-Style.arrival(app,32)),293)
	Style.garden_detail(app,8,feature.end+Vector2(-39,-14),126)
	for i in range(5):
		var offset=archive_page*5+i
		var d={}
		if saved_only:
			if offset<data().saved_codes.size(): d=Data.decode(data().saved_codes[offset])
		elif Data.today()-offset>=Data.FIRST_DAY: d=Data.daily(Data.today()-offset)
		if d.is_empty(): continue
		var rect=Style.pressed_clay(app,Rect2(40,735+i*175,783,163),0 if i%2==0 else 1,40,Style.arrival(app,20,i*0.017))
		thumb(d.index,Rect2(205,rect.position.y+15,205,133))
		app.label(Data.date_label(d.day) if d.has("day") else "ROOM\n%02d"%(d.index+1),Rect2(57,rect.position.y+35,136,95),28,app.INK,true,true)
		var title: String=Data.room_title(d)
		var space=title.find(" ")
		if space>=0: title=title.left(space)+"\n"+title.substr(space+1)
		app.label(title,Rect2(435,rect.position.y+33,275,110),34,app.INK,true)
		var won=data().daily_bests.has(d.get("date","")) if d.kind=="daily" else data().code_bests.has(d.code)
		app.MenuMarks.tile(app,Vector2(770,rect.position.y+80),50,"done" if won else "current")
	if saved_only and data().saved_codes.is_empty():
		var empty=Rect2(65,835,733,220)
		Style.clay_surface(app,empty,0,44)
		app.label("Open a room and tap Save offline.",empty.grow(-30),34,Style.INK,false,true,true)
	app.boutique.page_arrow(Rect2(40,1635,150,95),-1,archive_page>0)
	var count=data().saved_codes.size() if saved_only else Data.today()-Data.FIRST_DAY+1
	app.boutique.page_arrow(Rect2(673,1635,150,95),1,(archive_page+1)*5<count)
	Style.garden_action(app,Rect2(210,1635,443,95),"Enter a code","theme",2)
	app.label("Page %d • All included rooms work offline"%(archive_page+1),Rect2(90,1750,683,40),25,app.MUTED,false,true)

func draw_code() -> void:
	Style.garden_page(app,1)
	Style.back(app,Rect2(15,15,135,135))
	Style.garden_title(app,"Enter a Room Code",Rect2(130,155,603,112),57)
	app.coop_ui.mode_icon(2,Vector2(431,438-Style.arrival(app,29)),271)
	var plate=Rect2(55,592,753,320)
	Style.clay_surface(app,plate,0,50)
	Style.recess(app,Rect2(88,636,687,148),30)
	var shown=code_input+"_".repeat(maxi(0,Data.CODE_DIGITS-code_input.length()))
	app.label(shown.left(3)+" "+shown.substr(3),Rect2(80,665,703,115),85,app.INK,true,true)
	app.label("Check all seven digits and try again." if app.screen=="invalid_code" else "Seven digits from a Daily Room or share card.",Rect2(83,806,697,76),29,Color("9c5036") if app.screen=="invalid_code" else Style.TEXT_MUTED,false,true,true)
	Style.garden_action(app,Rect2(40,945,783,140),"Find room","map",2)
	Style.clay_surface(app,Rect2(39,1171,785,467),1,45)
	for h in app.hitboxes:
		if not h.id.begins_with("key_"):continue
		var press:float=app.clay_press_at(h.rect)
		var face:Rect2=h.rect.grow(-6)
		face.position.y+=press*6
		Style.clay_surface(app,face,0,28,1.0-press)
		app.label("⌫" if h.id=="key_<" else h.id.substr(4),face,43,Style.INK,true,true,true)
	Style.action(app,Rect2(185,1660,493,100),"Paste code","cream","","",false)

func draw_wardrobe() -> void:
	app.full(app.tex(25));wallet();hero()
	# Erase the entire baked-in tab strip, including its outer yellow highlight.
	# One shared bar supplies the visible tabs and their matching touch targets.
	app.panel(Rect2(24,774,815,101),app.CREAM,0)
	app.panel(WARDROBE_TAB_BAR,Color("eeece0"),34,Color("dddccc"))
	for i in range(3):
		var slot=["boots","friend","theme"][i]
		var rect=wardrobe_tab_rect(i);var active=wardrobe_tab==slot
		if active:
			app.panel(rect.grow(-4),app.GOLD,30)
			app.draw_line(rect.position+Vector2(32,8),rect.position+Vector2(229,8),Color("ffe798"),2,true)
		var text=["Boots","Friends","Rooms"][i];var size=35 if app.progress.large_labels else 31
		var width=app.body_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var baseline=rect.get_center().y+(app.body_bold.get_ascent(size)-app.body_bold.get_descent(size))/2.0
		app.draw_string(app.body_bold,Vector2(rect.get_center().x-width/2,baseline),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,app.INK if active else Color("657b6c"))
	app.panel(Rect2(30,875,803,570))
	var ids=tabs_items()
	for i in range(ids.size()):
		var id=ids[i];var rect=card(i);var item=Data.ITEMS[id]
		if item.type=="boots":
			app.skin(app.tex(25),rect,rect)
			var outline=StyleBoxFlat.new();outline.bg_color=Color.TRANSPARENT;outline.set_corner_radius_all(30)
			outline.border_color=app.GOLD if data().equipped.boots==id else app.CREAM;outline.set_border_width_all(4)
			if (id=="classic" and data().equipped.boots!=id) or (id!="classic" and data().equipped.boots==id): app.draw_style_box(outline,rect)
			if id in data().owned:
				var status=Rect2(rect.position+Vector2(49,193),Vector2(285,61))
				app.panel(status,app.GOLD if data().equipped.boots==id else Color("edf1e4"),30)
				app.label("EQUIPPED" if data().equipped.boots==id else "OWNED • EQUIP",Rect2(status.position+Vector2(8,12),status.size-Vector2(16,15)),26,app.INK,true,true)
			continue
		app.panel(rect,Color("fbf8ef"),28,app.GOLD if data().equipped[item.type]==id else Color("e8e5d6"))
		app.label(item.name,Rect2(rect.position+Vector2(12,12),Vector2(359,45)),29,app.INK,true,true)
		if item.type=="boots":
			boot(id,Rect2(rect.position+Vector2(65,65),Vector2(142,115)));boot(id,Rect2(rect.position+Vector2(173,72),Vector2(142,115)))
		elif item.type=="friend":
			app.skin(app.atlas,Friend.BODY_REGIONS[3],Rect2(rect.position+Vector2(118,63),Vector2(145,125)))
			if id=="scarf": scarf_icon(Rect2(rect.position+Vector2(132,154),Vector2(117,40)))

		var state="EQUIPPED" if data().equipped[item.type]==id else "OWNED • TAP TO EQUIP" if id in data().owned else "%d TOKENS"%item.price
		app.label(state,Rect2(rect.position+Vector2(15,205),Vector2(353,45)),25,app.INK,true,true)
	# Earned-token route remains fully available when external store/ad providers are absent.
	app.panel(Rect2(0,1440,863,250),app.CREAM,0)
	app.panel(Rect2(40,1450,783,130),Color("edf1e4"),25)
	app.label("Cozy little bundle",Rect2(70,1467,500,50),38,app.INK,true)
	app.label("Raincloud • Sea Glass • tiny scarf",Rect2(70,1520,590,40),25,app.MUTED)
	app.label("VIEW ›",Rect2(655,1490,145,50),28,app.INK,true,true)
	button("Optional ad • 20 coins",Rect2(40,1600,783,100))

func draw_item() -> void:
	var item=Data.ITEMS[selected]
	app.full(app.tex(27 if item.type=="theme" else 26));wallet(true)
	if selected not in ["raincloud","sea-glass"]:
		app.panel(Rect2(0,185,863,260),app.CREAM,0)
		app.label(item.name,Rect2(55,225,753,145),78,app.INK,true,true)
	if item.type=="boots" and selected!="raincloud":
		app.panel(Rect2(0,430,863,1040),app.CREAM,0);boot(selected,Rect2(120,500,350,315));boot(selected,Rect2(385,640,350,315))
		hero_detail()
	elif item.type=="friend":
		app.panel(Rect2(35,430,793,1020));app.skin(app.atlas,Friend.BODY_REGIONS[3],Rect2(200,600,463,430))
		if selected=="scarf": scarf_icon(Rect2(230,955,405,150))
		app.label("A small scarf. A big attitude.",Rect2(80,1250,703,80),39,app.INK,true,true)
	elif item.type=="theme":
		app.panel(Rect2(0,380,863,1120),app.CREAM,0)
		app.panel(Rect2(40,402,783,646),Color("e6e8dc"),16)
		button("‹",Rect2(40,1335,100,65));button("›",Rect2(723,1335,100,65))
		app.label("ROOM %02d  •  %s"%[preview_room+1,Rooms.NAMES[preview_room]],Rect2(70,1048,723,45),27,app.INK,true,true)
		for i in range(3):
			var rect=theme_card(i)
			app.panel(rect,app.GOLD if selected==THEMES[i] else Color("fbf8ef"),15,Color("e3e1d4"))
			app.label(["Warm meadow","Sea Glass","Moonlight"][i],Rect2(rect.position+Vector2(8,177),Vector2(234,40)),28,app.INK,true,true)
		app.label("Browse all %d rooms"%Rooms.COUNT,Rect2(150,1348,563,50),31,app.INK,true,true)
		app.label("Your room style follows you into every level.",Rect2(60,1440,743,45),27,app.MUTED,false,true)
	var equipped=data().equipped[item.type]==selected
	var caption="EQUIPPED" if equipped else "EQUIP" if selected in data().owned else "GET FOR %d TOKENS"%item.price
	app.panel(Rect2(0,1470,863,353),app.CREAM,0)
	button(caption,Rect2(40,1570,783,145),true)
	app.panel(Rect2(90,1740,683,55));app.label("Cosmetic only. Movement stays the same.",Rect2(90,1740,683,50),27,app.MUTED,false,true)

func draw_purchase() -> void:
	Style.garden_page(app,0)
	Style.garden_title(app,"Look Unlocked",Rect2(141,154,581,117),65)
	var stage=Rect2(44,341,775,1015)
	Style.clay_surface(app,stage,0,52)
	app.label(purchased_title,Rect2(77,377,709,81),37,Style.INK,true,true,true)
	if purchased_items.size()==1:
		var id:String=purchased_items[0]
		if Data.ITEMS[id].type!="theme":app.boutique.item_art(id,Rect2(193,552,477,454))
		app.label(Data.ITEMS[id].name,Rect2(75,1117,713,111),47,Style.INK,true,true,true)
	else:Style.garden_icon(app,"packs",Vector2(431,812),420)
	Style.garden_detail(app,8,Vector2(766,1326),110)
	Style.garden_action(app,Rect2(40,1495,783,140),"Let’s play","house",2)
	Style.garden_action(app,Rect2(40,1650,783,105),"Back to Shop","bags",1)

func store_notice(title:String,message:String,icon:String):
	Style.garden_page(app,0)
	Style.garden_title(app,title,Rect2(141,154,581,117),65)
	var card=Rect2(53,486,757,657)
	Style.clay_surface(app,card,0,51)
	Style.garden_icon(app,icon,Vector2(431,744-Style.arrival(app,26)),286)
	app.label(Style.Paint.wrap(app,message,647,33),Rect2(95,926,673,119),33,Style.TEXT_MUTED,false,true,true)
	Style.garden_detail(app,8,card.end+Vector2(-32,-28),119)

func draw_bundle():
	Style.garden_page(app,0)
	Style.back(app,Rect2(15,15,135,135))
	Style.garden_title(app,"Cozy Bundle",Rect2(141,154,581,117),65)
	Style.garden_icon(app,"packs",Vector2(431,443-Style.arrival(app,25)),226)
	for i in range(Data.BUNDLE.size()):
		var id:String=Data.BUNDLE[i]
		var row=Rect2(54,622+i*208,755,181)
		Style.clay_surface(app,row,0 if i%2==0 else 1,40)
		app.boutique.item_art(id,Rect2(76,row.position.y+19,204,143))
		app.label(Data.ITEMS[id].name,Rect2(304,row.position.y,474,181),39,Style.INK,true,false,true)
	var price=Data.bundle_price(data())
	Style.garden_action(app,Rect2(40,1470,783,145),"Equip the bundle" if price==0 else "Get for %d tokens"%price,"packs",2)
	Style.action(app,Rect2(40,1660,783,100),"Back to Shop","cream","","",false)

func hero_detail() -> void:
	app.skin(app.atlas,Friend.BODY_REGIONS[0],Rect2(185,1090,180,200))
	boot(selected,Rect2(200,1285,85,70));boot(selected,Rect2(277,1285,85,70))
	app.skin(app.atlas,Friend.BODY_REGIONS[3],Rect2(530,1200,170,155))
	app.label("A new look for the shared pair.",Rect2(90,1390,683,60),33,app.INK,true,true)

func draw_information() -> void:
	app.panel(Rect2(20,20,823,1783))
	button("‹",Rect2(25,25,120,100))
	app.label("YOUR PROGRESS" if app.screen=="privacy" else "ONE PAIR",Rect2(65,230,733,120),78,app.INK,true,true)
	var text="Progress, best scores and coins\nare saved only on this device.\n\nNo account, analytics or tracking.\nNo network connection is needed.\n\nSharing opens your phone's share menu.\nYou choose whether and where to send it.\n\nUninstalling removes local progress.\nThis edition has no cloud save." if app.screen=="privacy" else "Mint walks. Coral rolls. One pair of friends.\n\nDesign based on the client-supplied\nONE PAIR visual handoff.\n\nBuilt with Godot Engine 4.6.\nNunito and Lilita One typefaces.\nCharacter pieces reconstructed from\nthe supplied screens with built-in imagegen.\n\n%d rooms. Two friends. Both home."%app.Rooms.COUNT
	if app.screen=="privacy":text="Progress and wardrobe rewards stay\non your device. There is no cloud save.\n\nOnline play sends movement, room state,\nchosen looks and room-only messages\nthrough the service to your partner.\nChat clears when you leave. Mute is available.\n\nQuick Match searches for 20 seconds.\nIf nobody joins, Mint is your AI partner.\nRoom codes are private invitations.\n\nUninstalling removes local progress."
	app.label(text,Rect2(85,465,693,1040),34,app.INK,false,true)
	button("BACK TO SETTINGS",Rect2(40,1620,783,130),true)

func share_card() -> void:
	if sharing: return
	sharing=true;app.toast_left=0;app.button_down="";app.queue_redraw()
	await RenderingServer.frame_post_draw
	var capture=app.get_viewport().get_texture().get_image()
	var scale=Vector2(capture.get_size())/app.get_viewport_rect().size
	var card=MenuArt.SHARE_CARD.grow(8)
	var region=Rect2i((app.position+card.position)*scale,card.size*scale)
	var card_image=capture.get_region(region)
	var path=ProjectSettings.globalize_path("user://one-pair-share.png")
	var err=card_image.save_png(path)
	var message="ONE PAIR • %s • Both home in %d passes. Try room %s."%[app.room.name,app.passes,app.run_context.get("code",Data.story(app.level).code)]
	if err!=OK: app.toast("Could not save the card. You can still copy the room code.")
	elif OS.get_name()=="Android" and Engine.has_singleton("AndroidRuntime"):
		var runtime=Engine.get_singleton("AndroidRuntime")
		var activity=runtime.getActivity()
		var share=func():
			var intents=JavaClassWrapper.wrap("android.content.Intent")
			var intent=intents.Intent()
			var provider=JavaClassWrapper.wrap("androidx.core.content.FileProvider")
			var file=JavaClassWrapper.wrap("java.io.File").File(path)
			var uri=provider.getUriForFile(activity,activity.getPackageName()+".fileprovider",file)
			if JavaClassWrapper.get_exception()!=null or uri==null:
				app.call_deferred("toast","Image sharing is unavailable. The room code is ready to copy.")
				return
			intent.setAction(intents.ACTION_SEND);intent.setType("image/png")
			intent.putExtra(intents.EXTRA_STREAM,uri);intent.putExtra(intents.EXTRA_TEXT,message)
			intent.addFlags(intents.FLAG_GRANT_READ_URI_PERMISSION)
			activity.startActivity(intents.createChooser(intent,"Share your little victory"))
			if JavaClassWrapper.get_exception()!=null: app.call_deferred("toast","No sharing app is available. Copy the room code instead.")
		activity.runOnUiThread(runtime.createRunnableFromGodotCallable(share))
	else:
		DisplayServer.clipboard_set(message);app.toast("Card saved. Room code and result copied.")
		if not app.test_mode and not app.capture_mode: OS.shell_show_in_file_manager(path)
	sharing=false

