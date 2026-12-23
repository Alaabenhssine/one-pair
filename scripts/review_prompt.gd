extends RefCounted
## "Enjoying ONE PAIR?" card shown over the room-clear screen.
## It appears at most once every few days (services.cfg [review] every_days),
## only after the player has cleared a few rooms, never online, never in tests,
## and stops for good once the player opens the store page or taps "Don't ask".
## Every star opens the store: Google Play does not allow asking only happy
## players, so the stars are an invitation, not a filter.
const Style=preload("res://scripts/mint_style.gd")
const STAR=preload("res://assets/icons/star.png")
const DAY=86400.0
const APPEAR_AFTER=1.5   # seconds after the clear screen opens (after the celebration)
const ENTER_TIME=0.38
const CARD=Rect2(53,360,757,1100)
const HERO=Rect2(76,383,711,300)
const STARS=Rect2(131,930,601,110)
const HITS={
	"review_close":Rect2(698,403,86,86),
	"review_rate":Rect2(103,1085,657,124),
	"review_later":Rect2(103,1229,320,104),
	"review_never":Rect2(440,1229,320,104),
}

static func settings(app)->Dictionary:
	var config:ConfigFile=app.services.config if app.services else ConfigFile.new()
	return {
		"enabled":bool(config.get_value("review","enabled",true)),
		"every_days":float(config.get_value("review","every_days",5)),
		"min_rooms":int(config.get_value("review","min_rooms",3)),
		"package":str(config.get_value("review","package","com.onepair.game.prototype")),
	}

static func should_show(app)->bool:
	if app.test_mode or app.capture_mode or app.demo_mode or app.preview_room>=0:return false
	if app.coop and app.coop.active:return false
	var s=settings(app)
	if not s.enabled or app.progress.get("review_done",false):return false
	if app.progress.completed.size()<s.min_rooms:return false
	var last=float(app.progress.get("review_last_ask",0.0))
	return Time.get_unix_time_from_system()-last>=s.every_days*DAY

## Called when a room is cleared: the card opens a moment later.
static func queue(app):
	if should_show(app):app.review_pending=true

static func update(app):
	if app.review_pending and app.screen=="clear" and app.screen_age>=APPEAR_AFTER:
		app.review_pending=false
		open(app)
	elif app.review_pending and app.screen!="clear":
		app.review_pending=false

static func open(app):
	app.review_open=true
	app.review_age=0.0
	app.clear_auto_left=0.0   # never auto-advance underneath the card
	app.progress.review_last_ask=Time.get_unix_time_from_system()
	app.save_progress()
	app.configure_buttons()

static func close(app):
	app.review_open=false
	app.configure_buttons()

static func configure(app)->bool:
	if not (app.review_open and app.screen=="clear"):return false
	for id in HITS:app.add_hit(id,HITS[id])
	for i in range(5):app.add_hit("review_rate",star_rect(i))
	return true

static func action(app,id:String)->bool:
	if not app.review_open:return false
	if not id.begins_with("review_"):return true   # card is modal
	match id:
		"review_rate":
			app.progress.review_done=true
			app.save_progress()
			open_store(app)
			close(app)
			app.toast("Thank you! Mint and Coral appreciate it.")
		"review_never":
			app.progress.review_done=true
			app.save_progress()
			close(app)
		_:close(app)
	return true

static func open_store(app):
	var package=settings(app).package
	if OS.get_name()=="Android" and OS.shell_open("market://details?id="+package)==OK:return
	OS.shell_open("https://play.google.com/store/apps/details?id="+package)

static func star_rect(i:int)->Rect2:
	var size=104.0
	var gap=(STARS.size.x-size*5)/4.0
	return Rect2(STARS.position.x+i*(size+gap),STARS.position.y,size,size)

static func draw(app):
	if not app.review_open:return
	var t=1.0 if app.progress.reduced_motion else clampf(app.review_age/ENTER_TIME,0,1)
	var rise=(Style.PAGE.end.y-CARD.position.y)*pow(1.0-t,4)
	var offset=Vector2(0,rise)
	app.draw_rect(Style.PAGE,Color(0.08,0.14,0.12,0.5*t))
	Style.clay_surface(app,Rect2(CARD.position+offset,CARD.size),0,57)

	var scene=Rect2(HERO.position+offset,HERO.size)
	Style.recess(app,scene.grow(3),41)
	Style.garden_scene(app,int(app.room.get("place",app.room.get("biome",0)))%4,scene,38)
	Style.wash(app,scene,Color("faeec500"),Color("f8dfad25"),Color("b8844368"),38)
	var heart=scene.get_center()+Vector2(0,-14)
	Style.ground_shadow(app,heart+Vector2(0,78),150,0.19)
	Style.garden_icon(app,"friend",heart,170)
	Style.garden_detail(app,8,scene.end+Vector2(-29,-11),102)

	var close_face=Style.pressed_clay(app,HITS.review_close,0,38,rise)
	var center=close_face.get_center()
	for side in [-1,1]:
		Style.line(app,[center+Vector2(-12,-12*side),center+Vector2(12,12*side)],Style.INK,5)

	app.label("Enjoying ONE PAIR?",Rect2(Vector2(83,712)+offset,Vector2(697,90)),62,Style.INK,true,true,true)
	app.label("Mint and Coral would love your review.\nIt takes a few seconds and helps new pairs find us.",Rect2(Vector2(93,810)+offset,Vector2(677,100)),29,Style.TEXT_MUTED,false,true,true)

	var source=Rect2(Vector2.ZERO,Vector2(STAR.get_size()))
	for i in range(5):
		var r=star_rect(i)
		var pop=1.0 if app.progress.reduced_motion else clampf((app.review_age-ENTER_TIME-i*0.07)/0.2,0,1)
		var size=r.size.x*(0.6+0.4*pop)
		var at=r.get_center()+offset
		Style.ground_shadow(app,at+Vector2(0,size*0.46),size*0.8,0.12)
		app.draw_texture_rect_region(STAR,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size),source,Color(1,1,1,0.35+0.65*pop))

	Style.action(app,Rect2(HITS.review_rate.position+offset,HITS.review_rate.size),"Rate on Google Play","gold","",'',true)
	var later=Style.pressed_clay(app,HITS.review_later,0,39,rise)
	app.label("Maybe later",later.grow(-12),29,Style.TEXT_MUTED,true,true,true)
	var never=Style.pressed_clay(app,HITS.review_never,0,39,rise)
	app.label("Don't ask again",never.grow(-12),27,Style.TEXT_MUTED,true,true,true)
