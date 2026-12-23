extends RefCounted
## The same room result scene drives bot play, daily rooms and online co-op.
const Style=preload("res://scripts/mint_style.gd")
const Paint=preload("res://scripts/ui_paint.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const Stars=preload("res://scripts/room_stars.gd")
const Data=preload("res://scripts/collection.gd")
const DOOR=preload("res://assets/game/temple-door-v09.png")
const STAR=preload("res://assets/icons/star.png")
const CELEBRATION_TIME=1.36
const RETRY_TIME=1.18
const CLEAR_HITS={"next":Rect2(50,1484,763,128),"replay":Rect2(50,1644,241,106),"share":Rect2(311,1644,241,106),"rooms":Rect2(572,1644,241,106)}
const ONLINE_HITS={"online_ready":CLEAR_HITS.next,"online_lobby":Rect2(50,1644,440,106),"online_leave":Rect2(508,1644,305,106)}
const ONLINE_LEAVE=Rect2(205,1644,453,106)

static var light:GradientTexture2D

static func eased(value:float)->float:
	return 1.0-pow(1.0-clampf(value,0,1),3)

static func age(app)->float:
	return 99.0 if app.progress.reduced_motion else app.screen_age

static func motion_active(app,delta:float)->bool:
	if app.screen=="clear" and app.clear_auto_left>0 and not app.progress.reduced_motion:return true
	if app.progress.reduced_motion:return false
	if app.screen in ["clear","coop_clear"]:return app.screen_age-delta<CELEBRATION_TIME
	return app.screen=="retry" and app.screen_age-delta<RETRY_TIME

static func backdrop(app, retry:bool):
	var place=int(app.room.get("place",app.room.get("biome",0)))%4
	Style.garden_scene(app,place,Style.PAGE,0)
	var sky=Color("f4f5e8d9") if retry else Color("fff4dcde")
	Style.wash(app,Rect2(0,0,863,455),sky,Color(sky,0.86),Color(sky,0),0)
	var mist=Color("f2e9e1") if retry else Color("fff3db")
	Style.wash(app,Rect2(0,735,863,1088),Color(mist,0),Color(mist,0.88),Color(mist,0.96),0)

static func heading(app,text:String,subtitle:String):
	var ribbon=Rect2(274,65,315,68)
	Style.clay_surface(app,ribbon,5,31)
	app.label("ROOM %02d"%(app.level+1),ribbon,29,Style.IVORY_INK,true,true,true)
	app.label(text,Rect2(42,154,779,138),105 if text.length()<12 else 79,Style.INK,true,true,true)
	app.label(subtitle,Rect2(72,296,719,60),38,Style.INK,true,true,true)

static func glow(canvas:CanvasItem,at:Vector2,size:Vector2,tint:Color):
	if light==null:
		light=GradientTexture2D.new()
		light.gradient=Gradient.new()
		light.gradient.offsets=PackedFloat32Array([0,0.34,0.72,1])
		light.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.73),Color(1,1,1,0.18),Color.TRANSPARENT])
		light.fill=GradientTexture2D.FILL_RADIAL
		light.fill_from=Vector2(0.5,0.5);light.fill_to=Vector2(1,0.5)
	canvas.draw_texture_rect(light,Rect2(at-size/2,size),false,tint)

static func friend(app,id:int,at:Vector2,size:float,angle:float,stretch:Vector2,concerned:bool=false):
	var actor=app.actors[id]
	var booted:bool=actor.shows_boots
	var pose=id if booted else id+2
	if concerned and id==0:pose=2
	var source:Rect2=app.Friend.BODY_REGIONS[pose]
	var width=size*source.size.x/source.size.y
	var body=Rect2(-width/2,-size-(54 if booted else 0),width,size)
	app.draw_set_transform(at,angle,stretch)
	if booted:
		for index in range(2):
			app.collection_ui.boot(actor.boot_style,Rect2(-width*0.39+index*width*0.34,-78,width*0.45,78),app,true)
	app.draw_texture_rect_region(app.atlas if concerned else app.relief_atlas,body,source)
	if id==1 and actor.scarf:
		app.collection_ui.scarf_icon(Rect2(body.position+body.size*Vector2(0.07,0.75),body.size*Vector2(0.86,0.25)),actor.scarf_style)
	app.draw_set_transform(Vector2.ZERO)

static func celebration(app,time:float):
	var story=clampf(time/0.68,0,1)
	glow(app,Vector2(431,660),Vector2(635,696),Color(1,0.83,0.44,0.46+story*0.33))
	Garden.platform(app,Rect2(115,863,633,54),0)
	Style.ground_shadow(app,Vector2(431,864),310,0.28)
	var source=Rect2(45,315,935,950)
	var door_size=source.size*(397.0/source.size.y)
	var door=Rect2(Vector2(431,861)-Vector2(door_size.x/2,door_size.y),door_size)
	app.draw_texture_rect_region(DOOR,door,source)
	glow(app,Vector2(431,674),Vector2(245,225),Color(1,0.71,0.24,0.30*sin(story*PI)+0.18))
	for id in range(2):
		var ground=Vector2(259 if id==0 else 596,860)
		var beat=clampf((time-0.09-id*0.10)/0.57,0,1)
		var land=clampf((time-0.63-id*0.10)/0.22,0,1)
		var lift=sin(beat*PI)*49.0
		var squash=sin(land*PI)*0.085
		Style.ground_shadow(app,ground+Vector2(0,2),190,0.26-lift*0.002)
		var at=ground+Vector2((1-2*id)*-30*(1.0-eased(time/0.38)),-lift)
		friend(app,id,at,253 if id==0 else 204,(-1+2*id)*sin(beat*PI)*0.10,Vector2(1+squash,1-squash))
	Style.garden_detail(app,8,Vector2(126,863),98)
	Style.garden_detail(app,8,Vector2(731,862),107)
	for i in range(12):
		var p=Vector2(431,626)+Vector2.from_angle(i*TAU/12+0.08)*Vector2(270,188)
		var trail=clampf((time-0.10-i*0.013)/0.68,0,1)
		var twinkle=sin(trail*PI)
		if twinkle>0.01:
			Paint.sparkle(app,p+Vector2(0,-45*trail),7+11*twinkle,Color(1,0.92,0.67,twinkle),0.2)

static func reward_stars(app,time:float):
	for index in range(3):
		var center=Vector2(431+(index-1)*146,1005+16*abs(index-1))
		var source=Rect2(Vector2.ZERO,Vector2(STAR.get_size()))
		app.draw_colored_polygon(Stars.shape(center+Vector2(0,2),35),Color("fff9e6"))
		app.draw_colored_polygon(Stars.shape(center,35),Color("d5c7aa"))
		if index>=app.last_stars:continue
		var step=clampf((time-0.36-index*0.17)/0.34,0,1)
		if step<=0:continue
		var size=102.0*(eased(step)+0.16*sin(step*PI))
		var at=center+Vector2(0,7*(1-step))
		app.draw_texture_rect_region(STAR,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size),source)
		if step<0.94:
			for ray in range(4):
				var p=at+Vector2.from_angle(ray*TAU/4+0.5)*(40+step*36)
				Paint.sparkle(app,p,3+9*(1-step),Color(1,0.82,0.33,sin(step*PI)))

static func carved_mark(app,icon:String,at:Vector2,size:float):
	Style.outline_icon(app,icon,at+Vector2(0,2),size,Color("fff9e6"))
	Style.outline_icon(app,icon,at,size,Color("386753"))

static func stats(app,flies:Vector2i):
	var details=[["passes",str(app.passes),"Passes"],["leaf","%d/%d"%[app.collected_leaves.size(),app.room.leaves.size()],"Leaves"],["clock",Stars.clock(app.run_seconds),"Time"]]
	if flies.y>0:details.insert(2,["firefly","%d/%d"%[flies.x,flies.y],"Fireflies"])
	var column_width=700.0/details.size()
	for index in range(details.size()):
		var left=81+index*column_width
		var center=left+column_width/2
		var row:Array=details[index]
		if index>0:app.draw_line(Vector2(left,1134),Vector2(left,1237),Color("d8cbb0"),2,true)
		carved_mark(app,row[0],Vector2(center,1118),49)
		app.label(row[1],Rect2(left,1142,column_width,62),51,Style.INK,true,true,true)
		app.label(row[2],Rect2(left,1204,column_width,43),27,Style.TEXT_MUTED,true,true,true)

static func result_note(app,kind:String,flies:Vector2i)->String:
	var mission:Dictionary=app.room.get("mission",{})
	if not mission.is_empty():
		return "%s complete"%mission.name if Stars.mission_complete(app) else "%s · %d/%d"%[mission.name,flies.x,flies.y]
	if kind!="story":return str(app.run_context.date) if kind=="daily" else Data.pretty(app.run_context.code)
	var target:int=app.Rooms.TARGETS[app.level]
	if app.passes<=target:return "Teamwork medal earned"
	return "Medal goal · %d %s or fewer"%[target,"pass" if target==1 else "passes"]

static func recap(app,time:float):
	var panel=Rect2(47,936,769,512)
	Style.clay_surface(app,panel.grow(5),1,53)
	Style.clay_surface(app,panel,0,47)
	reward_stars(app,time)
	var flies=Stars.fireflies(app)
	stats(app,flies)
	var kind:String=app.run_context.get("kind","story")
	if kind=="story":
		var first=app.level-app.level%10
		var done:=0
		var bar=Rect2(88,1296,446,22)
		Style.recess(app,bar,11)
		for index in range(first,first+10):
			if index in app.progress.completed:done+=1
		var width=(bar.size.x-6)*done/10.0
		if width>0:Style.wash(app,Rect2(bar.position+Vector2(3,3),Vector2(width,16)),Color("a2cbb0"),Color("8abfa1"),Color("73a78d"),8)
		app.label("%d/10 rooms"%done,Rect2(556,1274,215,62),26,Style.TEXT_MUTED,true,true,true)
	var note=Rect2(88,1351 if kind=="story" else 1305,686,64)
	var earned=kind=="story" and app.passes<=app.Rooms.TARGETS[app.level] and app.room.get("mission",{}).is_empty()
	Style.wash(app,note,Color("edf4df"),Color("e4eed9"),Color("d4e5cf"),30)
	if earned:Garden.detail(app,6,Rect2(note.position+Vector2(21,8),Vector2(40,47)))
	app.label(result_note(app,kind,flies),note.grow(-12),28,Style.INK,true,true,true)

static func small_action(app,rect:Rect2,caption:String,icon:String,rooms:bool=false):
	var face=Style.pressed_clay(app,rect,1 if rooms else 0,37)
	var center=face.get_center()
	carved_mark(app,icon,Vector2(center.x,center.y-15),53)
	app.label(caption,Rect2(face.position.x+8,center.y+9,face.size.x-16,38),29,Style.INK,true,true,true)

static func clear(app):
	var time=age(app)
	var online=app.screen=="coop_clear"
	backdrop(app,false)
	heading(app,"Both home!",app.room.name)
	celebration(app,time)
	recap(app,time)
	if online:
		var net=app.coop
		var ready=net.slot>=0 and net.slot<net.players.size() and net.players[net.slot]!=null and net.players[net.slot].ready
		var caption="Waiting for your friend" if ready else "Ready for the next room" if app.level<net.room_limit()-1 else "Back to our lobby"
		Style.garden_action(app,ONLINE_HITS.online_ready,caption,"house",1 if ready else 2)
		if net.is_host() and not net.quick_match:
			small_action(app,ONLINE_HITS.online_lobby,"Choose a room","map",true)
			small_action(app,ONLINE_HITS.online_leave,"Leave room","exit")
		else:small_action(app,ONLINE_LEAVE,"Leave room","exit")
		if not net.status.is_empty():app.label(net.status,Rect2(67,1762,729,45),24,Style.INK,true,true,true)
		return
	var next:Dictionary=app.next_context()
	var kind:String=app.run_context.get("kind","story")
	var caption="Next room" if not next.is_empty() else "Our journey" if kind=="story" else "Back to rooms"
	if kind=="daily":caption="Daily archive" if next.is_empty() else "Next daily"
	Style.garden_action(app,CLEAR_HITS.next,caption,"house",2)
	if app.clear_auto_left>0 and not app.progress.reduced_motion:
		var left=Vector2(CLEAR_HITS.next.position.x+44,CLEAR_HITS.next.end.y-13)
		app.draw_line(left,left+Vector2((CLEAR_HITS.next.size.x-88)*app.clear_auto_left/4.0,0),Color("af7a2c"),4,true)
	small_action(app,CLEAR_HITS.replay,"Stay here" if app.clear_auto_left>0 else "Replay","stay" if app.clear_auto_left>0 else "replay")
	small_action(app,CLEAR_HITS.share,"Share","share")
	small_action(app,CLEAR_HITS.rooms,"Rooms","map",true)

static func retry(app):
	var time=age(app)
	var text:Array=Stars.RETRY_TEXT.get(app.retry_reason,["OOPS!","%s got hurt.","Try a different moment."])
	var who="Mint" if app.retry_actor==0 else "Coral"
	var title:String=text[0].to_lower().capitalize()
	backdrop(app,true)
	heading(app,title,app.room.name)
	glow(app,Vector2(431,656),Vector2(642,634),Color(1,0.89,0.70,0.68))
	Garden.platform(app,Rect2(160,839,543,54),1)
	Style.ground_shadow(app,Vector2(431,838),244,0.27)
	var entry=clampf(time/0.69,0,1)
	var tilt=sin(entry*TAU*1.4)*(1-entry)*0.19
	var recoil=sin(entry*TAU)*(1-entry)*0.13
	friend(app,app.retry_actor,Vector2(431,836-24*sin(entry*PI)),339 if app.retry_actor==0 else 288,tilt,Vector2(1+recoil,1-recoil),true)
	for index in range(3):
		var sparkle=clampf((time-0.03-index*0.06)/0.96,0,1)
		var strength=sin(sparkle*PI)
		if strength>0.01:
			var at=Vector2(431,535)+Vector2.from_angle(-PI+index*PI/3+sparkle*1.25)*Vector2(182,66)-Vector2(0,22*sparkle)
			Paint.sparkle(app,at,12+10*strength,Color(1,0.83,0.40,strength),sparkle)
	Style.garden_detail(app,8,Vector2(168,834),103)
	Style.garden_detail(app,8,Vector2(693,833),101)
	var panel=Rect2(47,929,769,406)
	Style.clay_surface(app,panel.grow(5),1,52)
	Style.clay_surface(app,panel,0,46)
	var emblem=Rect2(83,961,106,106)
	Style.clay_surface(app,emblem,3,44)
	var icon:String=Stars.RETRY_ICONS.get(app.retry_reason,"stopwatch")
	Paint.emoji(app,"boot" if icon=="dizzy" else icon,emblem.get_center(),78,false)
	var cause:String=text[1]%who
	app.label(Paint.wrap(app,cause,568,37,true),Rect2(215,951,559,125),37,Style.INK,true,false,true)
	app.draw_line(Vector2(82,1102),Vector2(779,1102),Color("d2c6ab"),2,true)
	Garden.detail(app,6,Rect2(96,1147,54,64))
	app.label("Next try",Rect2(178,1127,582,55),38,Style.INK,true,false,true)
	var tip:String=Stars.RETRY_TIPS.get(app.retry_reason,text[2].replace("\n"," "))
	app.label(Paint.wrap(app,tip,581,33),Rect2(178,1191,583,104),33,Style.TEXT_MUTED,false,false)
	var online=app.coop and app.coop.active
	var ready=not online or app.coop.can_retry()
	if ready:Style.garden_action(app,Stars.RETRY_BUTTON,"Try again","house",2)
	else:Style.action(app,Stars.RETRY_BUTTON,"Waiting for your friend","cream","","",false)
	small_action(app,Stars.LEAVE_BUTTON,"Leave room" if online else "Rooms","map",true)
	if online and not app.coop.status.is_empty():app.label(app.coop.status,Rect2(68,1695,727,55),25,Style.INK,true,true,true)
