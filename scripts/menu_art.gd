extends RefCounted
## Menu controls layered over the original illustrated Home, Daily and Results art.
const Paint=preload("res://scripts/ui_paint.gd")
const Stars=preload("res://scripts/room_stars.gd")
const Data=preload("res://scripts/collection.gd")
const Rooms=preload("res://scripts/levels.gd")
const Style=preload("res://scripts/mint_style.gd")

const INK=Color("193f38")
const MUTED=Color("6a8f83")
const BG=Color("faf6ec")

# ------------------------------------------------------------------ hitboxes
const HOME_HITS={"continue":Rect2(40,1384,783,102),"daily":Rect2(40,1511,380,108),"wardrobe":Rect2(443,1511,380,108),"settings":Rect2(722,15,130,125)}
const SHARE_HITS={"share_back":Style.MENU_BACK,"share_card":Rect2(40,1440,783,140),"copy_code":Rect2(40,1598,783,104)}
const SHARE_CARD=Rect2(45,276,773,1124)
const DAILY_HITS={"home":Rect2(15,15,135,135),"play_daily":Rect2(62,1223,739,104),"archive":Rect2(62,1341,350,101),"code":Rect2(444,1341,357,101),"copy_daily":Rect2(182,1519,499,100)}

static func ease_out(k:float)->float:
	return 1.0-pow(1.0-clampf(k,0.0,1.0),3)

static func cover(app,top:float,fade:float=50.0,color:Color=BG):
	Paint.gradient(app,Rect2(0,top-fade,863,fade),Color(color,0.0),color,0)
	app.draw_rect(Rect2(0,top,863,1823-top),color)

static func pill(app,rect:Rect2,icon:String,text:String,fill:Color=Color("fffcf4"),ink:Color=INK,size:int=0):
	Paint.card(app,rect,fill,fill.darkened(0.05),rect.size.y/2)
	var h=rect.size.y
	Paint.emoji(app,icon,rect.position+Vector2(h*0.55,h/2),h*0.62,false)
	app.label(text,Rect2(rect.position+Vector2(h*0.98,0),Vector2(rect.size.x-h*1.2,h)),size if size>0 else int(h*0.4),ink,true,false,true)

static func star_total(app)->int:
	var total=0
	for value in app.progress.stars.values():total+=int(value)
	return total

static func countdown()->String:
	var left=86400-int(fposmod(Time.get_unix_time_from_system(),86400.0))
	return "%dh %02dm"%[left/3600,(left%3600)/60]

# ---------------------------------------------------------------------- home
static func home(app):
	app.full(app.tex(2))
	app.draw_rect(Rect2(15,12,250,122),Color8(249,245,235))
	var counter=Rect2(28,34,232,76)
	Style.clay_surface(app,counter,5,35)
	Paint.star(app,Vector2(69,74),22,Color("a46c20"))
	Paint.star(app,Vector2(69,71),22,Style.SOFT_GOLD)
	app.label("%d / %d"%[star_total(app),Rooms.COUNT*3],Rect2(105,34,138,76),27,Style.IVORY_INK,true,false,true)
	cover(app,1055,28,Style.PAPER)
	var all_done=app.progress.completed.size()==Rooms.COUNT and not app.run_exists
	var current=app.level if app.run_exists else app.latest_room()
	var chapter=int(current/10)
	var card=Rect2(40,1058,783,298)
	var entry=0.0 if app.screen!="home" or app.progress.reduced_motion else 17.0*(1.0-ease_out(app.screen_age/0.34))
	app.draw_set_transform(Vector2(0,entry))
	Style.lifted(app,card,Style.PAPER,53)
	var info=Rect2(69,1084,725,187)
	Style.recess(app,info,32)
	Style.clay_surface(app,info.grow(-4),1,26)
	var thumb=app.collection_ui.thumbnail(current)
	var thumbnail_rect=Rect2(565,1101,211,153)
	Style.clay_surface(app,thumbnail_rect.grow(6),0,34)
	Paint.image(app,thumb,Rect2(Vector2.ZERO,Vector2(thumb.get_size())),thumbnail_rect,27)
	Style.garden_detail(app,8,Vector2(754,1246),67)
	var chapter_text="ALL %d HOME"%Rooms.COUNT if all_done else "ROOM %02d  ·  %s"%[current+1,Rooms.CHAPTER_NAMES[chapter].to_upper()]
	var chapter_plate=Rect2(88,1104,454,53)
	Style.clay_surface(app,chapter_plate,5,23)
	app.label(chapter_text,chapter_plate.grow(-12),23,Style.IVORY_INK,true,true,true)
	app.label("Pick a favourite room" if all_done else Rooms.NAMES[current],Rect2(91,1168,453,75),48,Style.INK,true,false,true)
	for n in range(mini(10,Rooms.COUNT-chapter*10)):
		var index=chapter*10+n
		var cell=Rect2(69+n*72.8,1287,66,43)
		var fill=Style.SOFT_GOLD if index==current and not all_done else Style.SOFT_MINT if index in app.progress.completed else Style.PAPER
		Style.lifted(app,cell,fill,15,true)
		app.label(str(index+1),cell,23,Style.INK if index==current else Style.TEXT_MUTED,true,true,true)
	app.draw_set_transform(Vector2.ZERO)
	var play="Choose a room" if all_done else "Keep going" if app.run_exists else "Play Together"
	Style.garden_action(app,HOME_HITS.continue,play,"house",2)
	var daily_room=Data.daily(Data.today())
	if app.progress.collection.daily_bests.has(daily_room.date):
		Style.action(app,HOME_HITS.daily,"Daily room","cream","book","New in "+countdown())
	else:Style.garden_action(app,HOME_HITS.daily,"Daily room","map")
	Style.garden_action(app,HOME_HITS.wardrobe,"Shop","bags",1)

# --------------------------------------------------------------- share card
static func share(app):
	Style.garden_page(app,2)
	Style.back(app,SHARE_HITS.share_back)
	Style.garden_title(app,"Share Your Room",Rect2(139,124,585,110),61)
	var card=SHARE_CARD
	Style.clay_surface(app,card,0,54)
	var photo=Rect2(card.position+Vector2(24,24),Vector2(725,520))
	Style.recess(app,photo.grow(5),41)
	Paint.image(app,app.tex(24),Rect2(60,295,744,600),photo,40)
	Style.garden_detail(app,8,photo.end-Vector2(14,7),107)
	app.label("Both Home!",Rect2(card.position.x,card.position.y+554,card.size.x,83),71,Style.INK,true,true,true)
	app.label(app.room.name,Rect2(card.position.x+30,card.position.y+644,card.size.x-60,54),38,INK,true,true,true)
	for n in range(3):
		var at=Vector2(431+(n-1)*78,card.position.y+736)
		Paint.star(app,at+Vector2(0,4),32,Color(0.2,0.15,0.05,0.15))
		Paint.star(app,at,32,Color("f5b528") if n<app.last_stars else Color("eadfcb"))
		if n<app.last_stars:Paint.star(app,at+Vector2(-5,-6),11,Color(1,1,1,0.5))
	# Stat chips.
	var chips=[["footprints","%d pass%s"%[app.passes,"" if app.passes==1 else "es"]],["leaves","%d/%d leaves"%[app.collected_leaves.size(),app.room.leaves.size()]],["stopwatch",Stars.clock(app.run_seconds)]]
	var x=card.position.x+34
	for i in range(3):
		var w=[250.0,250.0,170.0][i]
		pill(app,Rect2(x,card.position.y+790,w,64),chips[i][0],chips[i][1],Color("fffcf4"),INK,24)
		x+=w+18
	# Ticket with the room code.
	var ticket=Rect2(card.position+Vector2(34,880),Vector2(705,214))
	Style.clay_surface(app,ticket,1,41)
	app.coop_ui.mode_icon(2,ticket.position+Vector2(96,107-Style.arrival(app,23)),127)
	app.label("TRY MY ROOM",Rect2(ticket.position+Vector2(210,34),Vector2(470,40)),26,Color("23806f"),true,true,true)
	app.label(Data.pretty(app.run_context.get("code",Data.story(app.level).code)),Rect2(ticket.position+Vector2(210,78),Vector2(470,90)),70,INK,true,true,true)
	app.label("Open ONE PAIR · Room code",Rect2(ticket.position+Vector2(210,162),Vector2(470,34)),20,MUTED,true,true,true)
	Style.garden_action(app,SHARE_HITS.share_card,"Share card","map",2)
	Style.garden_action(app,SHARE_HITS.copy_code,"Copy room code","theme",1)

# --------------------------------------------------------------------- daily
static func daily(app):
	Style.garden_page(app,2)
	Style.back(app,DAILY_HITS.home)
	var title_plate=Rect2(169,71+Style.arrival(app,24),525,113)
	Style.garden_title(app,"Daily Room",title_plate,61)
	var daily_room=Data.daily(Data.today())
	var played=app.progress.collection.daily_bests.has(daily_room.date)
	var art=Rect2(49,230,765,348)
	Style.clay_surface(app,art.grow(11),0,48)
	Style.garden_scene(app,0,art,39)
	Style.Garden.platform(app,Rect2(131,552,601,44),0)
	var rise=Style.arrival(app,20)
	app.coop_ui.portrait(0,Rect2(168,296+rise,226,256))
	app.coop_ui.portrait(1,Rect2(463,296+rise,226,256))
	Style.garden_detail(app,8,art.end+Vector2(-36,-12),108)
	Style.clay_surface(app,Rect2(36,670,791,794).grow(5),1,44)
	Style.lifted(app,Rect2(36,670,791,794),Style.PAPER,38)
	var info=Rect2(62,697,739,315)
	Style.clay_surface(app,info,1,30)
	var preview=Rect2(78,719,218,271)
	var texture=app.collection_ui.thumbnail(daily_room.index)
	Paint.image(app,texture,Rect2(Vector2.ZERO,Vector2(texture.get_size())),preview,20)
	Style.garden_detail(app,8,Vector2(290,976),67)
	var date=Rect2(317,727,273,53)
	Style.clay_surface(app,date,5,23)
	app.label(Data.date_label(daily_room.day,true),date.grow(-10),23,Style.IVORY_INK,true,true,true)
	var title=Paint.wrap(app,Data.room_title(daily_room),457,39,true)
	app.label(title,Rect2(318,796,457,117),39,Style.INK,true,false,true)
	app.label("New in "+countdown(),Rect2(318,949,457,36),26,Style.TEXT_MUTED,false,false,true)
	var streak=0
	for back in range(60):
		if app.progress.collection.daily_bests.has(Data.date(daily_room.day-back)):streak+=1
		elif back>0:break
	app.label("%d day streak"%streak,Rect2(62,1126,739,47),22,Style.TEXT_MUTED,false,true,true)
	var letters=["M","T","W","T","F","S","S"]
	for i in range(7):
		var day=daily_room.day-6+i
		var stamp=Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_datetime_string(Data.date(day)+"T00:00:00")))
		var cell=Rect2(62+i*106,1054,101,56)
		var done=app.progress.collection.daily_bests.has(Data.date(day))
		var fill=Style.SOFT_GOLD if i==6 else Style.SOFT_MINT if done else Color("eeeadf")
		Style.wash(app,cell,fill.lightened(0.16),fill,fill.darkened(0.035),28)
		app.label(letters[posmod(int(stamp.weekday)-1,7)],cell,26,Style.INK,true,true,true)
		if done:Style.outline_icon(app,"check",cell.position+Vector2(78,17),17)
	Style.garden_action(app,DAILY_HITS.play_daily,"Play again" if played else "Play today","house",2)
	Style.garden_action(app,DAILY_HITS.archive,"Past rooms","map")
	Style.garden_action(app,DAILY_HITS.code,"Enter a code","theme",1)
	Style.action(app,DAILY_HITS.copy_daily,Data.pretty(daily_room.code)+"  ·  Copy code","cream","","",false)
	app.label("Changes at midnight UTC  ·  Always playable offline",Rect2(60,1687,743,40),23,Style.TEXT_MUTED,false,true,true)

const PRIVACY=[["house","Saved on your phone","Progress and wardrobe rewards stay on this device. There is no cloud save.","d8f4ec"],
	["joystick","Solo works offline","Practice rooms never need a connection.","fff1c2"],
	["globe","Online play","Live movement, room state and your chosen looks travel through the room service to your friend.","d6ecff"],
	["envelope","Room-only chat","Messages and emoji go only to your partner. Mute them any time; messages clear when you leave.","ffd9cc"],
	["people","Human or AI partner","Quick Match searches for a player for 20 seconds, then offers Mint as a labelled AI partner.","ffd6e4"],
	["info","Uninstalling","Removing the game also removes local progress.","e7defe"]]
const CREDITS=[["hearts","Mint & Coral","Mint walks. Coral rolls. One very busy pair of boots.","ffd6e4"],
	["palette","Art direction","Based on the client-supplied ONE PAIR visual handoff.","fff1c2"],
	["joystick","Engine","Built with Godot Engine 4.6 (MIT licence).","d6ecff"],
	["pencil","Type","Nunito and Lilita One typefaces (SIL Open Font Licence).","d8f4ec"],
	["sparkles","3D icons","Microsoft Fluent Emoji 3D, MIT licence.","e7defe"],
	["map","%d rooms"%Rooms.COUNT,"Two friends. Both home.","ffd9cc"]]

static func information(app):
	var privacy=app.screen=="privacy"
	Style.garden_page(app,1 if privacy else 2)
	Style.back(app,Rect2(15,15,135,135))
	Style.garden_icon(app,"house" if privacy else "packs",Vector2(431,145-Style.arrival(app,26)),164)
	Style.garden_title(app,"Privacy" if privacy else "Credits",Rect2(161,249,541,113),66)
	var rows=PRIVACY if privacy else CREDITS
	for i in range(rows.size()):
		var r=Rect2(40,406+i*184+Style.arrival(app,19,i*0.018),783,160)
		Style.clay_surface(app,r,0 if i%2==0 else 1,41)
		var at=r.position+Vector2(78,r.size.y/2)
		if rows[i][0] in Style.MENU_ICON_NAMES:Style.garden_icon(app,rows[i][0],at,88)
		else:Paint.emoji(app,rows[i][0],at,71,false)
		app.label(rows[i][1],Rect2(r.position+Vector2(147,21),Vector2(593,49)),34,Style.INK,true,false,true)
		app.label(Paint.wrap(app,rows[i][2],590,27),Rect2(r.position+Vector2(149,71),Vector2(590,72)),27,Style.TEXT_MUTED,false,false,true)
	Style.garden_action(app,Rect2(40,1560,783,120),"Back to Settings","theme")
