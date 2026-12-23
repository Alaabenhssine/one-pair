extends RefCounted
## The little shop: sculpted displays and a preview of the equipped looks.
## Google Play supplies live prices when connected. Owned looks equip for free.
const Data=preload("res://scripts/collection.gd")
const Catalog=preload("res://scripts/commerce_catalog.gd")
const Art=preload("res://scripts/garden_textures.gd")
const Navigation=preload("res://scripts/menu_navigation.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const Style=preload("res://scripts/mint_style.gd")
const TrailArt=preload("res://scripts/shop_trail_art.gd")
const PackArt=preload("res://scripts/shop_pack_art.gd")
var app
var leaderboard
var tab="boots"
var selected="honeybee"
var selected_pack="onepair_starter_pack"
var pack_return="wardrobe"
var preview:Sprite2D
var shelf_frame:Control
var shelf:Node2D
var shop_scroll=0.0
var packs_scroll=0.0
var scroll_pointer=-1
var scroll_start=Vector2.ZERO
var scroll_last=Vector2.ZERO
var scroll_dragged=false
var scroll_velocity=0.0
var scroll_time=0
var changed_at=-1.0
const TABS=["boots","friend","trail","theme","packs"]
const TAB_NAMES=["Boots","Friends","Trails","Rooms","Packs"]
const RARITY_INK={"starter":Color("7a7363"),"common":Color("3f7a33"),"rare":Color("2f6f9e"),"epic":Color("6c46b3"),"legendary":Color("a56300")}
const RARITY_STARS={"starter":0,"common":1,"rare":2,"epic":3,"legendary":4}
const THEME_TINTS={"meadow":Color.WHITE,"sea-glass":Color(0.82,1,1),"moonlight":Color(0.72,0.70,1),"peach-glow":Color(1,0.83,0.70),"forest-dusk":Color(0.67,0.90,0.75),"cherry-blossom":Color(1,0.80,0.88),"autumn":Color(1,0.78,0.55),"snowfall":Color(0.90,0.95,1.05),"candy":Color(0.82,0.86,1.05)}
const BLURBS={"boots":"Whoever wears the boots shows them off.","friend":"Coral's own little style.","trail":"Follows both friends as they move.","theme":"Gives every room a new mood."}
const PAGES=["wardrobe","item","store_packs","pack_detail","subscription","leaderboard"]
const SHOP_VIEW=Rect2(0,672,863,835)
const PACKS_VIEW=Rect2(0,222,863,1334)
const PACK_HEIGHT=450.0
const PACK_STEP=482.0
const PACK_ITEM_SIZE=Vector2(371,265)
const PACK_ITEM_STEP=290.0
const PACK_ITEMS_TOP=563.0
const PACK_ITEM_TYPES={"boots":"Boots","friend":"Scarf","trail":"Trail","theme":"Room look"}
const GRID_STEP=371.0
const TRAIL_STEP=279.0
const RESTORE_PACKS=Rect2(136,1581,591,106)

func _init(owner):
	app=owner;leaderboard=preload("res://scripts/leaderboard_ui.gd").new(owner)
	shelf_frame=Control.new()
	shelf_frame.name="ShopShelf"
	shelf_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shelf_frame.clip_contents=true
	shelf=Node2D.new()
	shelf.draw.connect(draw_shelf)
	shelf_frame.add_child(shelf)
	shelf_frame.hide()
	app.add_child(shelf_frame)
func handles(screen:String)->bool:return screen in PAGES
func coll()->Dictionary:return app.progress.collection
func ids()->Array:
	if tab=="packs":return Catalog.BUNDLES.keys()
	var result=[]
	for id in Data.ITEMS:
		if Data.ITEMS[id].type==tab and Data.ITEMS[id].price>0 or (Data.ITEMS[id].type==tab and id in coll().owned):result.append(id)
	return result
func scroll_view()->Rect2:
	return PACKS_VIEW if app.screen=="store_packs" else SHOP_VIEW
func scrolling()->bool:
	return app.screen in ["wardrobe","store_packs"]
func list_ids()->Array:
	return Catalog.BUNDLES.keys() if app.screen=="store_packs" else ids()
func scroll_offset()->float:
	return packs_scroll if app.screen=="store_packs" else shop_scroll
func max_scroll()->float:
	var count=list_ids().size()
	var height=ceili(count/2.0)*GRID_STEP
	if app.screen=="store_packs" or tab=="packs":height=count*PACK_STEP
	elif tab=="trail":height=count*TRAIL_STEP
	return maxf(0.0,height+10-scroll_view().size.y)
func card(index:int)->Rect2:
	var y=scroll_view().position.y+13-scroll_offset()
	if app.screen=="store_packs" or tab=="packs":return Rect2(42,y+index*PACK_STEP,779,PACK_HEIGHT)
	if tab=="trail":return Rect2(42,y+index*TRAIL_STEP,779,251)
	return Rect2(42+(index%2)*402,y+floori(index/2.0)*GRID_STEP,377,340)
func pack_details_button(rect:Rect2)->Rect2:return Rect2(rect.position.x+355,rect.end.y-100,rect.size.x-383,76)
const SUBSCRIBE=Rect2(87,899,689,100)
const MANAGE=Rect2(60,1125,355,100)
const RESTORE=Rect2(448,1125,355,100)
func tab_rect(i:int)->Rect2:return Rect2(41+i*158,516,149,138)
func tab_center(i:int)->Vector2:return tab_rect(i).get_center()
func no_ads_rect()->Rect2:return Rect2(42,1522,779,130)
func entry_age()->float:return minf(app.screen_age,app.elapsed-changed_at) if changed_at>=0.0 else app.screen_age
func add(id:String,rect:Rect2):app.add_hit(id,rect)
func cleanup():
	if is_instance_valid(preview):app.remove_child(preview);preview.queue_free();preview=null

func leave_screen():
	cleanup()
	cancel_scroll()
	shelf_frame.hide()

func cancel_scroll():
	scroll_pointer=-1
	scroll_dragged=false
	scroll_velocity=0.0

func set_scroll(value:float):
	var offset=clampf(value,0.0,max_scroll())
	if is_equal_approx(offset,scroll_offset()):return
	if app.screen=="store_packs":packs_scroll=offset
	else:shop_scroll=offset
	app.configure_buttons()

func show_pack(index:int):
	packs_scroll=clampf(index*PACK_STEP,0.0,maxf(0.0,Catalog.BUNDLES.size()*PACK_STEP+10-PACKS_VIEW.size.y))

func open_pack(id:String)->bool:
	if not Catalog.BUNDLES.has(id):return false
	selected_pack=id
	pack_return=app.screen
	app.set_screen("pack_detail")
	return true

func close_pack():
	app.set_screen(pack_return)

func refresh_pack_purchase():
	if app.screen=="pack_detail":app.configure_buttons()

func begin_scroll(pointer:int,at:Vector2):
	if not scrolling() or scroll_pointer!=-1 or not scroll_view().has_point(at):return
	scroll_pointer=pointer
	scroll_start=at
	scroll_last=at
	scroll_dragged=false
	scroll_velocity=0.0
	scroll_time=Time.get_ticks_msec()

func drag_scroll(pointer:int,at:Vector2)->bool:
	if pointer!=scroll_pointer:return false
	if not scroll_dragged:
		if absf(at.y-scroll_start.y)<17.0:return true
		scroll_dragged=true
		app.button_down=""
		app.clay_press_amount=0.0
		app.clay_press_rect=Rect2()
	var now=Time.get_ticks_msec()
	var movement=scroll_last.y-at.y
	var seconds=clampf((now-scroll_time)/1000.0,0.016,0.10)
	scroll_velocity=lerpf(scroll_velocity,clampf(movement/seconds,-3400.0,3400.0),0.65)
	scroll_last=at
	scroll_time=now
	set_scroll(scroll_offset()+movement)
	return true

func end_scroll(pointer:int,at:Vector2)->bool:
	if pointer!=scroll_pointer:return false
	var dragged=scroll_dragged or absf(at.y-scroll_start.y)>=17.0
	if not scroll_dragged or Time.get_ticks_msec()-scroll_time>100 or app.progress.reduced_motion:
		scroll_velocity=0.0
	scroll_pointer=-1
	scroll_dragged=false
	return dragged

func wheel_scroll(at:Vector2,direction:int,factor:float):
	if not scrolling() or not scroll_view().has_point(at):return
	cancel_scroll()
	set_scroll(scroll_offset()+direction*228.0*maxf(factor,1.0))

func advance_scroll(delta:float):
	if not scrolling() or scroll_pointer!=-1 or is_zero_approx(scroll_velocity):return
	if app.progress.reduced_motion:
		scroll_velocity=0.0
		return
	var previous=scroll_offset()
	set_scroll(previous+scroll_velocity*delta)
	scroll_velocity=move_toward(scroll_velocity,0.0,6700.0*delta)
	if is_equal_approx(previous,scroll_offset()):scroll_velocity=0.0

func configure_shelf():
	shelf_frame.visible=scrolling()
	if not shelf_frame.visible:return
	var view=scroll_view()
	shelf_frame.position=view.position
	shelf_frame.size=view.size
	var items=list_ids()
	var bundles=app.screen=="store_packs" or tab=="packs"
	for i in range(items.size()):
		var rect=card(i)
		var target=(pack_details_button(rect) if bundles else rect).intersection(view)
		if target.size.y>=44:
			add(("shop_pack_" if bundles else "shop_item_")+items[i],target)
	shelf.queue_redraw()

func configure():
	cleanup()
	configure_shelf()
	match app.screen:
		"wardrobe":
			add("home",Style.MENU_BACK)
			for i in range(TABS.size()):
				add("shop_tab_"+TABS[i],tab_rect(i))
			add("shop_subscription",no_ads_rect())
			Navigation.configure(app)
		"item":
			add("wardrobe",Style.MENU_BACK)
			var type=Data.ITEMS[selected].type
			add("shop_tokens",Rect2(60,1250,743,130))
			if type in ["boots","friend","trail"]:add("shop_try",Rect2(160,1400,543,92))
			if type=="theme":
				preview=app.collection_ui.theme_sprite(selected,Rect2(160,330,543,500),app.collection_ui.preview_room)
				if preview.material:preview.material.set_shader_parameter("palette",Data.PALETTES[selected])
				add("shop_room_previous",Rect2(160,850,110,70));add("shop_room_next",Rect2(593,850,110,70))
		"store_packs":
			add("wardrobe",Style.MENU_BACK)
			add("shop_restore",RESTORE_PACKS)
		"pack_detail":
			add("shop_pack_back",Style.MENU_BACK)
			add("shop_restore",pack_restore_button())
			if app.services.can_buy(selected_pack):
				add("shop_pack_buy",pack_buy_button())
		"subscription":
			add("wardrobe",Style.MENU_BACK);add("shop_subscribe",SUBSCRIBE)
			add("shop_manage",MANAGE);add("shop_restore",RESTORE)
		"leaderboard":
			leaderboard.configure()

func action(id:String)->bool:
	if id.begins_with("board_"):return leaderboard.action(id)
	if id.begins_with("shop_tab_"):
		var new_tab=id.trim_prefix("shop_tab_")
		if new_tab!=tab:
			cancel_scroll()
			tab=new_tab;shop_scroll=0.0;changed_at=app.elapsed;app.configure_buttons()
		return true
	if id.begins_with("shop_item_"):selected=id.trim_prefix("shop_item_");app.set_screen("item");return true
	if app.screen=="pack_detail":
		match id:
			"shop_pack_back":close_pack();return true
			"shop_pack_buy":
				if app.services.can_buy(selected_pack):app.services.buy(selected_pack)
				return true
	if id.begins_with("shop_pack_") and scrolling():
		return open_pack(id.trim_prefix("shop_pack_"))
	match id:
		"shop_room_previous","shop_room_next":
			app.collection_ui.preview_room=posmod(app.collection_ui.preview_room+(-1 if id=="shop_room_previous" else 1),app.Rooms.COUNT);app.configure_buttons()
		"shop_packs":tab="packs";shop_scroll=0.0;app.set_screen("wardrobe")
		"shop_subscription":app.set_screen("subscription")
		"shop_tokens","shop_cash":
			# Owned looks equip for free; anything else is bought through Google Play.
			if selected in coll().owned:
				if Data.buy(coll(),selected) in ["equipped","purchased"]:app.apply_cosmetics();app.save_progress();app.toast(Data.ITEMS[selected].name+" equipped.")
			else:app.services.buy(Catalog.product_for(selected))
		"shop_subscribe":app.services.buy(Catalog.SUBSCRIPTION)
		"shop_manage":app.services.manage_subscription()
		"shop_restore":app.services.restore()
		"shop_rankings":app.services.show_leaderboard()
		"leaderboard":app.set_screen("leaderboard")
		"shop_try":
			var type=Data.ITEMS[selected].type
			if not type in ["boots","friend","trail"]:return true
			app.return_screens.control_preview="item";app.action("preview")
		_:return false
	app.queue_redraw();return true

func apply_trial(practice):
	var type=Data.ITEMS[selected].type
	if type=="trail":
		practice.trails.set_styles([selected,selected])
		return
	for actor in practice.actors:
		if type=="boots":
			actor.boot_style=selected
			actor.new_boot_art=app.get_boutique_atlas()
			actor.dye_art=app.BootDyes.texture(app.atlas,selected)
		elif type=="friend":
			actor.scarf=Data.SCARF_COLORS.has(selected)
			actor.scarf_style=selected
			if app.Friend.SCARF_REGIONS.has(selected):actor.scarf_variant_art=app.get_scarf_atlas()

# ------------------------------------------------------------------ shared pieces
## Decorations are drawn in a fixed pose so pages stay still between taps;
## only live trail previews need a running clock (see live_preview()).
func live_preview()->bool:
	if app.progress.reduced_motion:return false
	if app.screen=="leaderboard":return leaderboard.view.entry_age()<Style.ARRIVAL_TIME
	if entry_age()<Style.ARRIVAL_TIME:return true
	return false
func round_back(at:Vector2):
	app.draw_circle(at+Vector2(0,5),46,Color(0.1,0.1,0.05,0.18));app.draw_circle(at,46,Color("fffcf4"))
	app.draw_polyline(PackedVector2Array([at+Vector2(8,-17),at+Vector2(-9,0),at+Vector2(8,17)]),app.INK,7,true)
func arrow(at:Vector2,direction:int,enabled:bool,color:Color):
	app.draw_circle(at+Vector2(0,4),30,Color(0.1,0.1,0.05,0.15 if enabled else 0.05))
	app.draw_circle(at,30,Color("fffcf4") if enabled else Color("f1ede2"))
	app.draw_polyline(PackedVector2Array([at+Vector2(-direction*6,-12),at+Vector2(direction*7,0),at+Vector2(-direction*6,12)]),color if enabled else Color("cfc9b8"),6,true)
func page_arrow(target:Rect2,direction:int,enabled:bool):
	if enabled:
		var face=Style.pressed_clay(app,target,0,35)
		Style.chevron(app,face.get_center(),15,float(direction))
	else:
		Style.clay_surface(app,target,0,35,0.6,0.74)
		Style.chevron(app,target.get_center(),15,float(direction),Color("a3977c"))
func price_for(product:String)->Dictionary:
	var live=app.services.prices.get(product,"")
	return {"text":live if not str(live).is_empty() else Catalog.suggested(product),"live":not str(live).is_empty()}
func owns_pack(id:String)->bool:
	return Catalog.BUNDLES[id].items.all(func(item):return item in coll().owned)
func item_art(id:String,rect:Rect2,canvas:CanvasItem=app):
	var item=Data.ITEMS[id]
	match item.type:
		"boots":
			var size=Vector2(rect.size.x*0.55,rect.size.y)
			var back=Rect2(rect.position+Vector2(0,size.y*0.13),size*0.87)
			var front=Rect2(rect.position+Vector2(rect.size.x*0.43,0),size)
			app.collection_ui.boot(id,back,canvas,true)
			app.collection_ui.boot(id,front,canvas,true)
		"friend":
			var width=minf(rect.size.x,rect.size.y*1.08);var face=Rect2(rect.get_center()-Vector2(width,width/1.08)/2,Vector2(width,width/1.08))
			canvas.draw_texture_rect_region(app.atlas,face,app.Friend.BODY_REGIONS[3])
			if Data.SCARF_COLORS.has(id):app.collection_ui.scarf_icon(Rect2(face.position+face.size*Vector2(0.10,0.73),face.size*Vector2(0.82,0.23)),id,canvas)
		"trail":
			TrailArt.swatch(canvas,id,rect,app.atlas,app.Friend.BODY_REGIONS[0])
		_:
			var h=minf(rect.size.y,rect.size.x/0.85)
			var frame=Rect2(rect.get_center()-Vector2(h*0.425,h*0.5),Vector2(h*0.85,h))
			canvas.draw_colored_polygon(Paint.rounded(frame.grow(5),20),Color.WHITE)
			canvas.draw_texture_rect_region(Art.WORLDS,frame,Rect2(40,1,316,371),THEME_TINTS.get(id,Color.WHITE))

func draw():
	match app.screen:
		"wardrobe":draw_shop()
		"item":draw_item()
		"store_packs":draw_packs()
		"pack_detail":draw_pack_detail()
		"subscription":draw_subscription()
		"leaderboard":leaderboard.draw()

func draw_shelf():
	if not scrolling():return
	var view=scroll_view()
	var items=list_ids()
	var bundles=app.screen=="store_packs" or tab=="packs"
	for i in range(items.size()):
		var rect=card(i)
		if not rect.grow(16).intersects(view):continue
		var target=(pack_details_button(rect) if bundles else rect).intersection(view)
		var press:float=app.clay_press_at(target) if target.size.y>=44 else 0.0
		rect.position-=view.position
		rect.position.y+=Style.arrival(app,17.0,0.0,entry_age())
		if bundles:draw_pack_card(items[i],rect,press)
		elif tab=="trail":draw_trail_card(items[i],rect,press)
		else:draw_item_card(items[i],rect,press)
	var limit=max_scroll()
	if limit>0.0:
		var rail=Rect2(view.size.x-27,15,8,view.size.y-30)
		var height=maxf(58.0,rail.size.y*view.size.y/(view.size.y+limit))
		Style.soft_box(shelf,rail,Color("e9e0c6"),4,Color("e9e0c6"))
		var thumb=Rect2(rail.position+Vector2(0,(rail.size.y-height)*scroll_offset()/limit),Vector2(rail.size.x,height))
		Style.soft_box(shelf,thumb,Color("789775"),4,Color("789775"))

# ------------------------------------------------------------------ main shop
func draw_shop():
	shelf.queue_redraw()
	Style.garden_page(app,0)
	Style.back(app)
	Style.garden_title(app,"Little Shop",Rect2(167,78,529,108),65)
	Art.platform(app,Rect2(94,467,675,49),0)
	draw_look(Rect2(40,185,783,304))
	Style.garden_detail(app,8,Vector2(110,464),103)
	Style.garden_detail(app,8,Vector2(756,469),110)

	Style.clay_surface(app,Rect2(28,513,807,144),0,42)
	for i in range(TABS.size()):
		var active=tab==TABS[i]
		var target=tab_rect(i)
		var press:float=app.clay_press_at(target)
		var c=tab_center(i)+Vector2(0,press*6)
		if active or press>0:
			Style.clay_surface(app,Rect2(c-Vector2(65,62),Vector2(130,124)),2 if active else 1,29,1.0-press)
		Style.garden_icon(app,TABS[i],c+Vector2(0,-18),75)
		app.label(TAB_NAMES[i],Rect2(c+Vector2(-67,27),Vector2(134,36)),25,Style.INK,active,true,true)

	draw_no_ads_banner(no_ads_rect())
	if app.toast_left>0:
		var status=Rect2(65,1540,733,103)
		Style.clay_surface(app,status,5,33)
		app.label(app.toast_text,status.grow(-13),24,Style.IVORY_INK,true,true,true)
	Navigation.draw(app)

func draw_look(rect:Rect2):
	var eq=coll().equipped
	var ground=rect.end.y-23
	var cx=rect.get_center().x
	var rise=-Style.arrival(app,27)
	Style.ground_shadow(app,Vector2(cx-166,ground),150)
	Style.ground_shadow(app,Vector2(cx+60,ground),135)
	var trail=eq.get("trail","no-trail")
	if trail!="no-trail":
		TrailArt.draw_still(app,trail,Vector2(cx-166,ground+rise),0.76)
	app.skin(app.atlas,app.Friend.BODY_REGIONS[0],Rect2(cx-256,ground-244+rise,180,195))
	app.collection_ui.boot(eq.boots,Rect2(cx-249,ground-64+rise,88,64))
	app.collection_ui.boot(eq.boots,Rect2(cx-172,ground-64+rise,88,64))
	app.skin(app.atlas,app.Friend.BODY_REGIONS[3],Rect2(cx-34,ground-188+rise,188,188))
	if Data.SCARF_COLORS.has(eq.friend):
		app.collection_ui.scarf_icon(Rect2(cx-13,ground-57+rise,146,42),eq.friend)
	var swatch=Rect2(cx+223,ground-187,117,138)
	Style.clay_surface(app,swatch.grow(9),0,23)
	Paint.image(app,Art.WORLDS,Rect2(40,1,316,371),swatch,17,THEME_TINTS.get(eq.theme,Color.WHITE))
	var plate=Rect2(cx+198,ground-65,167,44)
	Style.clay_surface(app,plate,1,18)
	app.label("Your room",plate.grow(-5),22,Style.INK,true,true,true)

func draw_item_card(id:String,rect:Rect2,press:float):
	var item=Data.ITEMS[id]
	var rarity=Data.rarity(id)
	var equipped=coll().equipped.get(item.type,"")==id
	var owned=id in coll().owned
	rect.position.y+=7.0*press
	Style.clay_surface(shelf,rect,0 if int(rect.position.x)<430 else 1,44,1.0-press)
	var badge=Rect2(rect.position+Vector2(20,16),Vector2(138 if rarity=="starter" else 156,36))
	Style.recess(shelf,badge,15)
	app.label(rarity.capitalize(),badge.grow(-5),21,RARITY_INK[rarity],true,true,true,shelf)
	if item.get("new",false):
		app.label("New",Rect2(rect.end.x-80,rect.position.y+17,64,34),21,Style.TEXT_MUTED,true,true,true,shelf)

	var center=rect.position+Vector2(rect.size.x/2,155)
	var halo=Rect2(center-Vector2(90,89),Vector2(180,178))
	Style.wash(shelf,halo,Color(1,0.99,0.92,0.51),Color(1,0.98,0.86,0.25),Color(1,0.98,0.86,0.05),89)
	Style.ground_shadow(shelf,center+Vector2(0,71),212,0.12)
	item_art(id,Rect2(center-Vector2(131,84),Vector2(262,164)),shelf)
	app.label(item.name,Rect2(rect.position+Vector2(14,231),Vector2(rect.size.x-28,43)),32,Style.INK,true,true,true,shelf)
	var bar=Rect2(rect.position.x+26,rect.end.y-55,rect.size.x-52,44)
	Style.clay_surface(shelf,bar,4 if equipped else 0 if owned else 2,16)
	var text="Equipped" if equipped else "Equip" if owned else str(price_for(Catalog.product_for(id)).text)
	app.label(text,bar.grow(-5),25,Style.IVORY_INK if equipped else Style.INK,true,true,true,shelf)

func draw_trail_card(id:String,rect:Rect2,press:float):
	rect.position.y+=7.0*press
	Style.clay_surface(shelf,rect,0,43,1.0-press)
	var swatch=Rect2(rect.position+Vector2(20,18),Vector2(rect.size.x-40,150))
	item_art(id,swatch,shelf)
	var equipped=coll().equipped.trail==id
	var owned=id in coll().owned
	var tag=Rect2(rect.end.x-253,rect.end.y-65,174,49)
	app.label(Data.ITEMS[id].name,Rect2(rect.position.x+32,tag.position.y-5,rect.size.x-302,61),39,Style.INK,true,false,true,shelf)
	Style.clay_surface(shelf,tag,4 if equipped else 1 if owned else 2,21)
	var caption="Equipped" if equipped else "Equip" if owned else str(price_for(Catalog.product_for(id)).text)
	app.label(caption,tag.grow(-8),25,Style.IVORY_INK if equipped else Style.INK,true,true,true,shelf)
	Style.chevron(shelf,Vector2(rect.end.x-42,tag.get_center().y),14)

func draw_pack_card(id:String,rect:Rect2,press:float):
	var pack:Dictionary=Catalog.BUNDLES[id]
	var owned=owns_pack(id)
	Style.clay_surface(shelf,rect,0,51)
	var display=Rect2(rect.position+Vector2(24,24),Vector2(300,402))
	PackArt.display(shelf,id,display)
	var left=rect.position.x+355
	var width=rect.end.x-left-28
	var title=Paint.wrap(app,pack.name,width-8,39,true)
	app.label(title,Rect2(left,rect.position.y+19,width,87),40,Style.INK,true,false,true,shelf)
	var value=price_for(id)
	var caption="Owned" if owned else "%s%s"%[value.text," preview" if not value.live else ""]
	app.label("%d looks"%pack.items.size(),Rect2(left,rect.position.y+106,width*0.45,34),24,Style.TEXT_MUTED,true,false,true,shelf)
	app.label(caption,Rect2(left+width*0.45,rect.position.y+106,width*0.55,34),22,Style.TEXT_MUTED,true,true,true,shelf)
	var rule_y=rect.position.y+151
	shelf.draw_line(Vector2(left,rule_y),Vector2(left+width,rule_y),Style.LINE,2,true)
	draw_pack_contents(pack.items,Rect2(left,rect.position.y+157,width,184))
	var details=pack_details_button(rect)
	details.position.y+=6.0*press
	Style.clay_surface(shelf,details,1,29,1.0-press)
	app.label("See what’s inside",Rect2(details.position+Vector2(18,0),Vector2(details.size.x-65,details.size.y)),29,Style.INK,true,false,true,shelf)
	Style.chevron(shelf,details.get_center()+Vector2(details.size.x/2-27,0),10)

func draw_pack_contents(items:Array,rect:Rect2):
	var height=minf(41.0,rect.size.y/items.size())
	for i in range(items.size()):
		var at=rect.position+Vector2(0,i*height)
		shelf.draw_circle(at+Vector2(5,height/2),3,Color("779783"),true)
		app.label(Data.ITEMS[items[i]].name,Rect2(at+Vector2(16,0),Vector2(rect.size.x-23,height)),24,Style.INK,false,false,true,shelf)

func pack_item(index:int)->Rect2:
	var position=Vector2(49+(index%2)*394,PACK_ITEMS_TOP+floori(index/2.0)*PACK_ITEM_STEP)
	return Rect2(position,PACK_ITEM_SIZE)

func pack_buy_button()->Rect2:
	var count:int=Catalog.BUNDLES[selected_pack].items.size()
	var y=PACK_ITEMS_TOP+(ceili(count/2.0)-1)*PACK_ITEM_STEP+PACK_ITEM_SIZE.y+35
	return Rect2(59,y,745,107)

func pack_restore_button()->Rect2:
	var buy=pack_buy_button()
	return Rect2(212,buy.end.y+83,439,79)

func draw_pack_detail():
	var pack:Dictionary=Catalog.BUNDLES[selected_pack]
	Style.garden_page(app,0)
	Style.back(app)
	Style.garden_title(app,pack.name,Rect2(153,99,557,119),59)
	var summary=Rect2(51,251,761,208)
	Style.clay_surface(app,summary,0,43)
	PackArt.display(app,selected_pack,Rect2(summary.position+Vector2(17,14),Vector2(218,180)))
	var text=Rect2(summary.position+Vector2(262,25),Vector2(466,159))
	var description=Paint.wrap(app,pack.blurb,text.size.x-12,29)
	app.label(description,text,29,Style.INK,false,false,true)
	var contents=Rect2(51,487,761,58)
	Style.clay_surface(app,contents,1,23)
	var amount:int=pack.items.size()
	app.label("Inside this pack",Rect2(74,contents.position.y,510,contents.size.y),32,Style.INK,true,false,true)
	app.label("%d looks"%amount,Rect2(620,contents.position.y,166,contents.size.y),25,Style.TEXT_MUTED,true,true,true)

	for i in range(amount):
		var item:String=pack.items[i]
		var card=pack_item(i)
		card.position.y+=Style.arrival(app,16.0,0.022*i)
		Style.clay_surface(app,card,0 if i%2==0 else 1,36)
		var art=Rect2(card.position+Vector2(36,17),Vector2(card.size.x-72,162))
		item_art(item,art)
		var name=Data.ITEMS[item].name
		app.label(name,Rect2(card.position+Vector2(12,188),Vector2(card.size.x-24,48)),29,Style.INK,true,true,true)
		var type=PACK_ITEM_TYPES[Data.ITEMS[item].type]
		var caption=type+" · Owned" if item in coll().owned else type
		app.label(caption,Rect2(card.position+Vector2(12,232),Vector2(card.size.x-24,26)),20,Style.TEXT_MUTED,false,true,true)
	draw_pack_purchase()

func draw_pack_purchase():
	var buy=pack_buy_button()
	var value=price_for(selected_pack)
	var note:String
	if owns_pack(selected_pack):
		Style.clay_surface(app,buy,1,36)
		app.label("You own every look in this pack",buy.grow(-14),32,Style.INK,true,true,true)
		note="Equip your looks from their Shop categories."
	elif app.services.can_buy(selected_pack):
		Style.garden_action(app,buy,"Buy pack · "+str(value.text),"bags",2)
		note=app.services.message
	else:
		Style.clay_surface(app,buy,0,36)
		var price_label="Pack price · " if value.live else "Preview price · "
		app.label(price_label+str(value.text),buy.grow(-14),33,Style.INK,true,true,true)
		note=app.services.message
	if app.toast_left>0:note=app.toast_text
	var note_rect=Rect2(buy.position.x,buy.end.y+9,buy.size.x,62)
	app.label(Paint.wrap(app,note,note_rect.size.x-20,24),note_rect,24,Style.TEXT_MUTED,false,true,true)
	Style.action(app,pack_restore_button(),"Restore purchases","cream","","",false)

func draw_no_ads_banner(target:Rect2):
	var rect=Style.pressed_clay(app,target,1,43)
	Style.garden_icon(app,"theme",rect.position+Vector2(76,64),97)
	app.label("No Ads",Rect2(rect.position+Vector2(145,15),Vector2(330,49)),37,Style.INK,true,false,true)
	app.label("Quiet Garden · %s / month"%price_for(Catalog.SUBSCRIPTION).text,Rect2(rect.position+Vector2(145,67),Vector2(460,43)),25,Style.TEXT_MUTED,false,false,true)
	Style.chevron(app,rect.end+Vector2(-43,-rect.size.y/2),14)

# ------------------------------------------------------------------ item page
func draw_item():
	var item=Data.ITEMS[selected];var owned=selected in coll().owned
	var rarity=Data.rarity(selected)
	Style.garden_page(app,0)
	Style.back(app)
	Style.garden_title(app,item.name,Rect2(154,87,555,109),56)
	var stage=Rect2(41,286,781,651)
	Style.clay_surface(app,stage,0,54)
	if item.type not in ["theme","trail"]:
		var inset=stage.grow(-23)
		Style.garden_scene(app,0,inset,36)
		Style.wash(app,inset,Color("fff0ca85"),Color("fff3df25"),Color("fae6b99e"),36)
	var tag=Rect2(281,213,300,49)
	Style.clay_surface(app,tag,1,20)
	app.label(rarity.capitalize(),tag,27,Style.INK,true,true,true)
	for n in range(RARITY_STARS[rarity]):
		var sat=Vector2(650+n*31,237)
		Paint.star(app,sat+Vector2(0,2),14,RARITY_INK[rarity].darkened(0.3));Paint.star(app,sat,12,Color("ffdd77"))
	if item.type=="trail":
		item_art(selected,stage.grow(-23))
	elif item.type!="theme":
		var bob=-Style.arrival(app,29)
		Art.platform(app,Rect2(188,796,487,57),0)
		Style.garden_detail(app,8,Vector2(659,798),114)
		match item.type:
			"boots":
				app.skin(app.atlas,app.Friend.BODY_REGIONS[0],Rect2(281,400+bob,300,322))
				app.collection_ui.boot(selected,Rect2(290,660+bob*0.3,150,113));app.collection_ui.boot(selected,Rect2(415,670+bob*0.3,150,113))
			"friend":
				app.skin(app.atlas,app.Friend.BODY_REGIONS[3],Rect2(251,440+bob,360,330))
				if Data.SCARF_COLORS.has(selected):app.collection_ui.scarf_icon(Rect2(285,680+bob,295,86),selected)
	else:
		Style.recess(app,Rect2(267,318,329,529),37)
		arrow(Vector2(215,885),-1,true,Style.INK);arrow(Vector2(648,885),1,true,Style.INK)
		app.label("Room %02d"%(app.collection_ui.preview_room+1),Rect2(280,860,303,50),30,Style.INK,true,true)
	# Feature chips.
	var chips=[["leaf","Cosmetic only"],["heart","For both friends"],["shield","Yours to keep"]]
	for i in range(3):
		var r=Rect2(40+i*265,960,253,86)
		Style.clay_surface(app,r,0,27)
		Paint.icon(app,chips[i][0],r.position+Vector2(42,43),41,Style.INK)
		app.label(chips[i][1],Rect2(r.position+Vector2(80,0),Vector2(165,86)),22,app.INK,true,false,true)
	var blurb=Rect2(64,1081,735,69)
	Style.clay_surface(app,blurb,0,28)
	app.label(TrailArt.DETAILS[selected] if item.type=="trail" else BLURBS.get(item.type,""),blurb.grow(-12),28,Style.INK,false,true,true)
	var equipped=coll().equipped.get(item.type,"")==selected
	var price=price_for(Catalog.product_for(selected))
	Style.garden_action(app,Rect2(60,1250,743,130),"Equipped" if equipped else "Equip" if owned else "Buy  ·  "+price.text,item.type,1 if owned else 2)
	if item.type in ["boots","friend","trail"]:
		Style.garden_action(app,Rect2(160,1400,543,92),"Try in practice","trail" if item.type=="trail" else "house")
	var note=app.toast_text if app.toast_left>0 else ("Google Play shows the final price at checkout." if price.live else "Preview price: purchases open with the Google Play release.")
	var receipt=Rect2(60,1532,743,83)
	Style.clay_surface(app,receipt,0,29)
	app.label(Paint.wrap(app,note,695,25),receipt.grow(-14),25,Style.TEXT_MUTED,false,true,true)

# ------------------------------------------------------------------ packs page
func draw_packs():
	shelf.queue_redraw()
	Style.garden_page(app,0)
	Style.back(app)
	Style.garden_title(app,"Shop Packs",Rect2(154,77,555,110),62)
	Style.garden_action(app,RESTORE_PACKS,"Restore purchases","bags")
	var text=app.toast_text if app.toast_left>0 else app.services.message
	app.label(text,Rect2(60,1704,743,81),23,app.MUTED,false,true,true)

# ------------------------------------------------------------------ no ads
func draw_subscription():
	Style.garden_page(app,1)
	var vignette=Rect2(54,147,755,393)
	Style.clay_surface(app,vignette.grow(8),1,50)
	Style.garden_scene(app,0,vignette,45)
	Style.garden_detail(app,8,Vector2(753,518),138)
	Style.garden_icon(app,"theme",Vector2(431,244+Style.arrival(app,24)),165)
	Style.garden_title(app,"Quiet Garden",Rect2(166,353,531,110),62)
	Style.back(app)
	var card=Rect2(58,588,747,498)
	Style.lifted(app,card,Style.PAPER,42)
	var icon=Vector2(127,673)
	Style.garden_icon(app,"theme",icon,99)
	app.label("NO ADS",Rect2(185,627,550,35),24,Style.TEXT_MUTED,true,false,true)
	app.label("Play without ad breaks",Rect2(185,661,550,58),37,Style.INK,true,false,true)
	var price=price_for(Catalog.SUBSCRIPTION)
	var price_width=minf(400,app.heading.get_string_size(price.text,HORIZONTAL_ALIGNMENT_LEFT,-1,53).x+8)
	app.label(price.text,Rect2(87,771,price_width,70),53,Style.INK,true,false,true)
	app.label("/ month",Rect2(93+price_width,780,225,60),26,Style.TEXT_MUTED,true,false,true)
	var active=app.services.no_ads_remaining>0
	var action_label="No Ads active" if active else "See plan" if not price.live else "Go ad-free"
	Style.action(app,SUBSCRIBE,action_label,"gold")
	app.label("Cancel in Google Play",Rect2(87,1015,689,42),25,Style.TEXT_MUTED,false,false,true)
	Style.action(app,MANAGE,"Manage","cream","","",false)
	Style.action(app,RESTORE,"Restore","cream","","",false)
	var terms="Renews automatically. Google Play shows the final price before payment." if price.live else "Preview price. Purchases will be available through Google Play."
	app.label(Paint.wrap(app,terms,705,26),Rect2(79,1270,705,130),26,Style.TEXT_MUTED,false,true,true)
	if app.toast_left>0:app.label(app.toast_text,Rect2(60,1502,743,82),24,Style.TEXT_MUTED,false,true,true)
