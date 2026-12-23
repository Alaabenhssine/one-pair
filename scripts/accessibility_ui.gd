extends RefCounted

const Style=preload("res://scripts/mint_style.gd")
const Hud=preload("res://scripts/temple_hud.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const Practice=preload("res://scripts/control_preview.gd")
const OPTION_ICONS=preload("res://assets/game/garden-accessibility-icons.png")

const OPTIONS=[
	["reduced_motion","Reduce motion","Fewer and calmer animations."],
	["large_labels","Large labels","Make text easier to read."],
	["high_contrast","High contrast cues","Make in-room labels and cues stand out."],
	["haptics","Haptics","Feel a tap at key moments."],
]
const PREVIEW=Rect2(45,1580,773,150)
const PREVIEW_BACK=Rect2(100,1701,663,94)
const RESET=Rect2(710,20,127,115)
const CONTROLS={
	"left":Rect2(36,1477,151,154),
	"right":Rect2(206,1477,151,154),
	"pass":Rect2(430,1462,166,175),
	"jump":Rect2(632,1454,184,181),
}

static func option(index:int)->Rect2:
	return Rect2(65,790+index*100,733,94)

static func configure(app):
	if app.screen=="access":
		app.add_hit("settings",Style.MENU_BACK)
		for index in range(OPTIONS.size()):
			app.add_hit(OPTIONS[index][0],option(index))
		app.add_hit("preview",PREVIEW)
	else:
		app.add_hit("preview_back",Style.MENU_BACK)
		app.add_hit("reset_preview",RESET)
		for id in CONTROLS:
			app.add_hit(id,CONTROLS[id])
			app.hitboxes[-1].ellipse=true
		app.add_hit("preview_back",PREVIEW_BACK)

static func option_icon(app,index:int,at:Vector2):
	var region=Rect2((index%2)*144,floori(index/2.0)*144,144,144)
	app.skin(OPTION_ICONS,region,Rect2(at-Vector2(34,34),Vector2(68,68)))

static func draw_access(app):
	Style.garden_page(app,1)
	Style.back(app)
	Style.garden_title(app,"Accessibility",Rect2(155,115,553,112),64)
	Garden.platform(app,Rect2(83,673,697,53),0)
	Style.garden_detail(app,8,Vector2(102,680),112)
	Style.garden_detail(app,8,Vector2(761,680),112)
	var rise=Style.arrival(app,28)
	for index in range(2):
		var at=Vector2(285+289*index,673)
		Style.ground_shadow(app,at,150)
		app.coop_ui.portrait(index,Rect2(at-Vector2(132,307+rise),Vector2(264,307)))

	Style.clay_surface(app,Rect2(43,763,777,447),0,51)
	for index in range(OPTIONS.size()):
		var row=option(index)
		var data=OPTIONS[index]
		var amount:float=float(app.progress[data[0]]) if app.progress.reduced_motion else app.access_switches[index]
		if index>0:
			app.draw_line(row.position+Vector2(13,-3),Vector2(row.end.x-12,row.position.y-3),Style.LINE,2,true)
		option_icon(app,index,row.position+Vector2(56,46))
		app.label(data[1],Rect2(row.position+Vector2(112,4),Vector2(464,48)),34,Style.INK,true,false,true)
		app.label(data[2],Rect2(row.position+Vector2(112,52),Vector2(464,38)),25,Style.TEXT_MUTED,false,false,true)
		var track=Rect2(row.end.x-139,row.position.y+20,127,56)
		Style.recess(app,track,27)
		if amount>0.0:Style.clay_surface(app,track,4,25,1.0,amount)
		var cap=Vector2(lerpf(track.position.x+28,track.end.x-28,amount),track.get_center().y-1)
		Style.clay_surface(app,Rect2(cap-Vector2(23,23),Vector2(46,46)),0,21)

	var guide=Rect2(46,1240,771,271)
	Style.clay_surface(app,guide,1,49)
	app.draw_line(Vector2(431,1272),Vector2(431,1482),Color("abc7ab"),2,true)
	for index in range(2):
		var x=guide.position.x+29+index*381
		app.coop_ui.portrait(index,Rect2(x+95,1262,139,125))
		app.label("With the boots" if index==0 else "Barefoot",Rect2(x,1391,329,49),32,Style.INK,true,true,true)
		app.label("Walk and jump" if index==0 else "Roll along the ground",Rect2(x,1439,329,43),25,Style.TEXT_MUTED,false,true,true)
	Style.garden_action(app,PREVIEW,"Try the controls","boots",2)

static func draw_preview(app):
	var practice=app.control_preview
	Style.garden_page(app,0)
	Style.wash(app,Rect2(0,220,863,963),Color("fff2d900"),Color("fff2d94f"),Color("fbe8bdaf"),0)
	Style.back(app)
	var reset=Style.pressed_clay(app,RESET,0,42)
	app.label("Reset",reset.grow(-9),32,Style.INK,true,true,true)
	Style.garden_title(app,"Try the controls",Rect2(139,146,585,112),62)
	var directions=Rect2(130,291,603,63)
	Style.clay_surface(app,directions,1,27)
	app.label("Move, jump, and pass the boots.",directions.grow(-12),30,Style.INK,false,true,true)
	Garden.platform(app,Rect2(0,Practice.FLOOR_Y,863,54),0)
	Style.garden_detail(app,8,Vector2(56,Practice.FLOOR_Y),103)
	Style.garden_detail(app,8,Vector2(802,Practice.FLOOR_Y),109)
	if not is_instance_valid(practice):return

	var wearer:int=practice.boots_owner
	var active_name="Mint" if wearer==0 else "Coral"
	var friend_name="Coral" if wearer==0 else "Mint"
	var wearer_sprite=Rect2(65,1204,112,114)
	var role=Rect2(44,1185,775,158)
	Style.clay_surface(app,role,1 if wearer==0 else 3,46)
	var source:Rect2=app.Friend.BODY_REGIONS[0 if wearer==0 else 3]
	var size=source.size*minf(wearer_sprite.size.x/source.size.x,wearer_sprite.size.y/source.size.y)
	app.skin(app.atlas,source,Rect2(wearer_sprite.get_center()-size/2,size))
	app.label(active_name+" has the boots",Rect2(193,1206,477,62),42,Style.INK,true,false,true)
	var count:int=practice.passes
	app.label("%d %s"%[count,"pass" if count==1 else "passes"],Rect2(195,1271,362,42),29,Style.TEXT_MUTED,false,false,true)
	var boot_style:String=practice.actors[wearer].boot_style
	for index in range(2):
		app.collection_ui.boot(boot_style,Rect2(659+index*51,1225+index*11,78,69))
	Style.clay_surface(app,Rect2(42,1380,779,292),0,51)
	for id in CONTROLS:
		var target:Rect2=CONTROLS[id]
		var tile=2 if id=="pass" else 1 if id=="jump" else 0
		var face=Hud.sculpted_button(app,target,tile,practice.press_weights.get(id,0.0))
		var center=face.get_center()
		if id=="jump":
			Hud.direction_arrow(app,center-Vector2(0,28),Vector2.UP,24,Style.INK)
			app.label("Jump",Rect2(center+Vector2(-61,11),Vector2(122,46)),31,Style.INK,true,true,true)
		elif id=="pass":
			app.label("Pass",Rect2(center+Vector2(-60,8),Vector2(120,46)),31,Style.INK,true,true,true)
		else:
			var dir=1.0 if id=="right" else -1.0
			Style.line(app,[center+Vector2(-dir*12,-22),center+Vector2(dir*12,0),center+Vector2(-dir*12,22)],Style.INK,12)
	app.label("Move "+active_name,Rect2(64,1407,268,44),28,Style.INK,true,true,true)
	app.label("Give to "+friend_name,Rect2(414,1628,200,34),23,Style.TEXT_MUTED,false,true,true)
	var returning_to_shop=app.return_screens.get("control_preview","")=="item"
	Style.action(app,PREVIEW_BACK,"Back to shop" if returning_to_shop else "Back to Accessibility","mint","","",false)
