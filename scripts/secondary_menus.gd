extends RefCounted

const Style=preload("res://scripts/mint_style.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const HELP_BACK=Rect2(35,1620,795,150)
const BEGIN=Rect2(40,1570,790,180)
const RECORD_PREV=Rect2(35,1660,150,85)
const RECORD_NEXT=Rect2(678,1660,150,85)
const FAVORITE=Rect2(40,1460,783,140)
const DAILY=Rect2(40,1620,783,125)

static func pair(app,floor_y:float):
	Garden.platform(app,Rect2(91,floor_y,681,56),0)
	Style.garden_detail(app,8,Vector2(102,floor_y+3),105)
	Style.garden_detail(app,8,Vector2(756,floor_y+3),108)
	for index in range(2):
		var at=Vector2(286+290*index,floor_y)
		Style.ground_shadow(app,at,150)
		app.coop_ui.portrait(index,Rect2(at-Vector2(123,290+Style.arrival(app,25)),Vector2(246,290)))

static func guide(app,tutorial:bool):
	Style.garden_page(app,1)
	if not tutorial:Style.back(app)
	Style.garden_title(app,"How to Play",Rect2(151,128,561,111),61)
	pair(app,642)
	var rules=[
		["boots","Move with the boots","The friend wearing the boots can walk and jump. The other friend rolls."],
		["friend","Pass the boots","Give your partner a turn when they need to jump or cross an obstacle."],
		["house","Go home together","Find both colored seeds and meet at the door."],
	]
	for i in range(rules.size()):
		var rule=rules[i]
		var card=Rect2(49,738+i*233+Style.arrival(app,24,0.027*i),765,202)
		Style.clay_surface(app,card,0 if i!=1 else 1,42)
		Style.garden_icon(app,rule[0],card.position+Vector2(94,100),123)
		app.label(rule[1],Rect2(card.position+Vector2(183,27),Vector2(540,57)),40,Style.INK,true,false,true)
		app.label(Paint.wrap(app,rule[2],532,30),Rect2(card.position+Vector2(185,87),Vector2(532,96)),30,Style.TEXT_MUTED,false,false,true)
	if tutorial:Style.garden_action(app,BEGIN,"Play Together","house",2)
	else:Style.garden_action(app,HELP_BACK,"Back to Settings","theme",1)

static func records(app):
	Style.garden_page(app,0)
	Style.back(app)
	Style.garden_title(app,"Personal Records",Rect2(141,140,581,113),57)
	Style.garden_icon(app,"trophy",Vector2(431,394-Style.arrival(app,30)),220)
	var medals=0
	for key in app.progress.bests:
		var index=int(key)
		if index>=0 and index<app.Rooms.COUNT and int(app.progress.bests[key])<=app.Rooms.TARGETS[index]:medals+=1
	for i in range(2):
		var card=Rect2(49+392*i,528,373,188)
		Style.clay_surface(app,card,1 if i==0 else 0,42)
		Style.garden_icon(app,"house" if i==0 else "trophy",card.position+Vector2(64,86),86)
		var left=card.position.x+123
		app.label("%d / %d"%[app.progress.completed.size(),app.Rooms.COUNT] if i==0 else str(medals),Rect2(left,card.position.y+35,232,72),51,Style.INK,true,false,true)
		app.label("Rooms home" if i==0 else "Teamwork medals",Rect2(left,card.position.y+109,232,41),26,Style.TEXT_MUTED,false,false,true)
	var headings=Rect2(45,750,773,58)
	Style.clay_surface(app,headings,5,21)
	app.label("Room",Rect2(72,751,358,54),25,Style.IVORY_INK,true,false,true)
	app.label("Best passes",Rect2(504,751,154,54),24,Style.IVORY_INK,true,true,true)
	app.label("Medal",Rect2(659,751,130,54),24,Style.IVORY_INK,true,true,true)
	for row in range(8):
		var index:int=app.records_page*8+row
		if index>=app.Rooms.COUNT:break
		var card=Rect2(45,828+row*99,773,88)
		var done:bool=index in app.progress.completed
		Style.clay_surface(app,card,1 if done else 0,25)
		app.label("%02d  %s"%[index+1,app.Rooms.NAMES[index]],Rect2(66,card.position.y,431,88),29,Style.INK,true,false,true)
		var best:int=app.progress.bests.get(str(index),-1)
		app.label(str(best) if best>=0 else "—",Rect2(510,card.position.y,142,88),31,Style.INK,true,true,true)
		if best>=0 and best<=app.Rooms.TARGETS[index]:
			Style.garden_icon(app,"trophy",Vector2(725,card.get_center().y),58)
	app.boutique.page_arrow(RECORD_PREV,-1,true)
	app.boutique.page_arrow(RECORD_NEXT,1,true)
	var page=Rect2(219,1667,425,72)
	Style.clay_surface(app,page,1,28)
	app.label("Page %d / %d"%[app.records_page+1,app.Rooms.RECORD_PAGES],page,29,Style.INK,true,true,true)

static func journey_complete(app):
	Style.garden_page(app,0)
	Style.garden_title(app,"All Rooms Home",Rect2(145,155,573,119),64)
	pair(app,790)
	var card=Rect2(52,903,759,448)
	Style.clay_surface(app,card,0,54)
	Style.garden_icon(app,"trophy",Vector2(431,1028-Style.arrival(app,25)),170)
	app.label("%d rooms together"%app.Rooms.COUNT,Rect2(87,1125,689,75),52,Style.INK,true,true,true)
	app.label("%d of %d stars"%[app.MenuArt.star_total(app),app.Rooms.COUNT*3],Rect2(87,1222,689,56),32,Style.TEXT_MUTED,true,true,true)
	Style.garden_action(app,FAVORITE,"Play a favourite","map",2)
	Style.garden_action(app,DAILY,"Daily room","house",1)
