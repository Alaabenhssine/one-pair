extends RefCounted
## "Garden specials": a friendly card shown over Home when the game opens,
## featuring the No Ads subscription and two packs. It appears at most once a
## day, never for subscribers, never mid-room, and closes with one tap.
const Style=preload("res://scripts/mint_style.gd")
const Catalog=preload("res://scripts/commerce_catalog.gd")
const MenuArt=preload("res://scripts/menu_art.gd")
const Navigation=preload("res://scripts/menu_navigation.gd")
const PackArt=preload("res://scripts/shop_pack_art.gd")
const CARD=Rect2(43,248,777,1327)
const HERO=Rect2(66,271,731,265)
const ENTER_TIME=0.42
const EXIT_TIME=0.17
const HITS={
	"offer_close":Rect2(688,291,86,86),
	"offer_noads":Rect2(73,566,717,273),
	"offer_later":Rect2(237,1435,389,99),
}
const PACK_CARDS=[Rect2(73,877,717,250),Rect2(73,1157,717,250)]

static func featured(app)->Array:
	# The starter pack, plus one pack that changes every day.
	var others=Catalog.BUNDLES.keys().filter(func(id):return id!="onepair_starter_pack")
	var today=int(Time.get_unix_time_from_system()/86400.0)
	var day=int(app.progress.get("offer_day",today))
	if day<0:day=today
	return ["onepair_starter_pack",others[posmod(day,others.size())]]

static func should_show(app)->bool:
	if app.test_mode or app.services==null:return false
	if app.services.no_ads_remaining>0:return false
	if not app.progress.get("tutorial",false) and app.progress.completed.size()<2:return false
	var day=int(Time.get_unix_time_from_system()/86400.0)
	return int(app.progress.get("offer_day",-1))!=day

static func mark_shown(app):
	app.progress.offer_day=int(Time.get_unix_time_from_system()/86400.0)
	app.save_progress()

static func configure(app):
	for id in HITS:app.add_hit(id,HITS[id])
	var packs=featured(app)
	for i in range(PACK_CARDS.size()):app.add_hit("offer_pack_"+packs[i],PACK_CARDS[i])

static func action(app,id:String)->bool:
	if not id.begins_with("offer_"):return false
	if app.clay_offer_exit>=0.0:return true
	if id in ["offer_close","offer_later"]:
		if app.progress.reduced_motion:app.set_screen("home")
		else:app.clay_offer_exit=0.0
		return true
	if id=="offer_noads":app.set_screen("subscription");return true
	if id.begins_with("offer_pack_"):
		return app.boutique.open_pack(id.trim_prefix("offer_pack_"))
	return false

static func draw(app):
	MenuArt.home(app)
	Navigation.draw(app)
	var position_y=0.0
	var dim=0.49
	var travel=Style.PAGE.end.y-CARD.position.y+70
	if not app.progress.reduced_motion:
		if app.clay_offer_exit>=0.0:
			var t=clampf(app.clay_offer_exit/EXIT_TIME,0,1)
			position_y=travel*t*t;dim*=1.0-t
		else:
			var t=clampf(app.screen_age/ENTER_TIME,0,1)
			position_y=travel*pow(1.0-t,4)
			dim*=MenuArt.ease_out(t)
	var offset=Vector2(0,position_y)
	app.draw_rect(Style.PAGE,Color(0.08,0.14,0.12,dim))
	Style.clay_surface(app,Rect2(CARD.position+offset,CARD.size),0,57)

	var scene=Rect2(HERO.position+offset,HERO.size)
	Style.recess(app,scene.grow(3),41)
	Style.garden_scene(app,0,scene,38)
	Style.wash(app,scene,Color("faeec500"),Color("f8dfad25"),Color("b8844368"),38)
	var gift_at=Vector2(431,358)+offset
	Style.ground_shadow(app,gift_at+Vector2(0,66),118,0.19)
	Style.garden_icon(app,"packs",gift_at,161)
	var sign=Rect2(Vector2(139,432)+offset,Vector2(585,82))
	Style.clay_surface(app,sign,0,34)
	app.label("Garden Specials",sign.grow(-18),55,Style.INK,true,true,true)
	Style.garden_detail(app,8,scene.end+Vector2(-29,-11),102)

	var close=Style.pressed_clay(app,HITS.offer_close,0,38,position_y)
	var center=close.get_center()
	for side in [-1,1]:
		Style.line(app,[center+Vector2(-12,-12*side),center+Vector2(12,12*side)],Style.INK,5)
	draw_plan(app,position_y)
	var packs=featured(app)
	for i in range(PACK_CARDS.size()):
		draw_pack(app,packs[i],PACK_CARDS[i],i,position_y)
	var later=Style.pressed_clay(app,HITS.offer_later,0,39,position_y)
	app.label("Maybe later",later.grow(-12),30,Style.TEXT_MUTED,true,true,true)

static func draw_plan(app,position_y:float):
	var card=Style.pressed_clay(app,HITS.offer_noads,1,46,position_y)
	var art=Rect2(card.position+Vector2(20,23),Vector2(180,223))
	Style.recess(app,art,35)
	Style.garden_scene(app,1,art.grow(-4),31)
	Style.wash(app,art.grow(-4),Color("fff3ce3d"),Color("fff3ceb3"),Color("f1ddaebf"),31)
	var at=art.get_center()+Vector2(0,2)
	Style.ground_shadow(app,at+Vector2(0,65),108,0.2)
	Style.garden_icon(app,"theme",at,151)

	var left=card.position.x+231
	app.label("Quiet Garden",Rect2(left,card.position.y+22,card.size.x-260,65),48,Style.INK,true,false,true)
	app.label("Play without ad breaks",Rect2(left,card.position.y+91,card.size.x-260,42),29,Style.INK,false,false,true)
	var price=app.boutique.price_for(Catalog.SUBSCRIPTION).text
	app.label(price+" / month",Rect2(left,card.position.y+140,card.size.x-260,39),26,Style.TEXT_MUTED,true,false,true)
	var action=Rect2(left,card.end.y-80,card.size.x-258,57)
	Style.clay_surface(app,action,2,23)
	app.label("See plan",Rect2(action.position+Vector2(21,0),Vector2(action.size.x-70,action.size.y)),28,Style.INK,true,false,true)
	Style.chevron(app,Vector2(action.end.x-28,action.get_center().y),10)

static func draw_pack(app,id:String,target:Rect2,side:int,position_y:float):
	var pack:Dictionary=Catalog.BUNDLES[id]
	var card=Style.pressed_clay(app,target,0 if side==0 else 3,41,position_y)
	var scene=Rect2(card.position+Vector2(15,15),Vector2(289,220))
	PackArt.display(app,id,scene)

	var text_x=card.position.x+332
	var title=Style.Paint.wrap(app,pack.name,card.size.x-358,37,true)
	app.label(title,Rect2(text_x,card.position.y+18,card.size.x-354,62),36,Style.INK,true,false,true)
	var detail=Style.Paint.wrap(app,pack.blurb,card.size.x-364,24)
	app.label(detail,Rect2(text_x,card.position.y+77,card.size.x-356,68),24,Style.INK,false,false,true)
	var price=Rect2(text_x,card.end.y-72,card.size.x-357,53)
	var owned:bool=app.boutique.owns_pack(id)
	var value=app.boutique.price_for(id)
	var status="Owned" if owned else "%s%s"%[value.text," preview" if not value.live else ""]
	app.label(status,Rect2(text_x,card.position.y+145,price.size.x,30),21,Style.TEXT_MUTED,true,false,true)
	Style.clay_surface(app,price,1,21)
	var caption="See what’s inside"
	app.label(caption,Rect2(price.position+Vector2(14,0),Vector2(price.size.x-48,price.size.y)),25,Style.INK,true,false,true)
	Style.chevron(app,Vector2(price.end.x-21,price.get_center().y),9)
