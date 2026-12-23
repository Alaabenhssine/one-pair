extends RefCounted
## Three stars per room: reach home, gather every leaf and firefly, beat the par.
## Rooms without an authored par time use the existing low-pass target instead.

const GOLD=Color("f3c849")
const EMPTY=Color(0.42,0.56,0.51,0.35)

static func fireflies(app)->Vector2i:
	if app.world==null or not ("hazards" in app.world):return Vector2i.ZERO
	return Vector2i(app.world.hazards.collected_flies.size(),app.world.hazards.fireflies.size())

static func earned(app)->int:
	var stars=1
	var flies=fireflies(app)
	if app.collected_leaves.size()>=app.room.leaves.size() and flies.x>=flies.y:stars+=1
	var par=float(app.room.get("par",0))
	if (par>0 and app.run_seconds<=par) or (par<=0 and app.passes<=app.Rooms.TARGETS[app.level]):stars+=1
	return stars

static func key(app,index:int)->String:
	return str(preload("res://scripts/temple_rooms.gd").stable_id(index))

## Saves the best stars and pays 10 style tokens for each star earned the first time.
static func record(app)->int:
	app.last_stars=earned(app)
	if app.run_context.get("kind","story")=="daily":return 0
	var id=key(app,app.level)
	app.progress.stars[id]=maxi(app.last_stars,int(app.progress.stars.get(id,0)))
	var award=0
	for n in range(1,app.last_stars+1):
		award+=preload("res://scripts/collection.gd").reward(app.progress.collection,"star:%s:%d"%[id,n],10)
	if mission_complete(app):
		award+=preload("res://scripts/collection.gd").reward(app.progress.collection,"firefly-mission:"+id,15)
	return award

static func mission_complete(app)->bool:
	return app.world!=null and not app.world.hazards.mission.is_empty() and app.world.hazards.all_fireflies()

static func clock(seconds:float)->String:
	var s=int(ceil(seconds))
	return "%d:%02d"%[s/60,s%60]

static func shape(at:Vector2,size:float)->PackedVector2Array:
	var points=PackedVector2Array()
	for n in range(10):points.append(at+Vector2.from_angle(-PI/2+n*PI/5)*(size if n%2==0 else size*0.46))
	return points

static func row(canvas:CanvasItem,center:Vector2,count:int,size:float,gap:float,age:float=99.0):
	for n in range(3):
		var at=center+Vector2((n-1)*gap,0)
		canvas.draw_colored_polygon(shape(at+Vector2(0,2),size),Color(0.1,0.2,0.15,0.18))
		canvas.draw_colored_polygon(shape(at,size),EMPTY)
		if n>=count:continue
		# Earned stars pop in one after another with a small overshoot.
		var k=clampf((age-0.3-n*0.25)/0.35,0,1)
		if k<=0:continue
		var grow=size*(k+sin(k*PI)*0.45)
		canvas.draw_colored_polygon(shape(at,grow),GOLD)
		canvas.draw_colored_polygon(shape(at+Vector2(-grow*0.12,-grow*0.15),grow*0.4),Color(1,1,1,0.35))
		if k<1:
			for r in range(6):canvas.draw_circle(at+Vector2.from_angle(r*TAU/6)*(size+k*26),3*(1-k),GOLD)

static func draw_clear(app,rect:Rect2):
	row(app,Vector2(rect.position.x+62,rect.get_center().y),app.last_stars,19,42,99.0 if app.progress.reduced_motion else app.screen_age)
	var flies=fireflies(app)
	var parts=["Leaves %d/%d"%[app.collected_leaves.size(),app.room.leaves.size()]]
	if flies.y>0:parts.append("Fireflies %d/%d"%[flies.x,flies.y])
	var par=float(app.room.get("par",0))
	parts.append(clock(app.run_seconds)+(" / "+clock(par) if par>0 else ""))
	app.label("  ·  ".join(parts),Rect2(rect.position.x+128,rect.position.y+4,rect.size.x-130,rect.size.y-6),22,app.MUTED,true,true,true)

static func draw_card(app,rect:Rect2,index:int):
	var count=int(app.progress.stars.get(key(app,index),0))
	# Stars sit under the room name, clear of the thumbnail.
	var pill=Rect2(rect.position+Vector2(150,110),Vector2(116,32))
	var style=StyleBoxFlat.new();style.bg_color=Color(0.98,0.93,0.78,0.95);style.set_corner_radius_all(16)
	app.draw_style_box(style,pill)
	row(app,pill.get_center(),count,12,33)

const RETRY_TEXT={
	"landing":["MISSED THE LANDING","%s missed the landing leaf.","Use the arrows in the air to counter the breeze."],
	"thorns":["PRICKLES!","%s landed in the brambles.","Watch the landing before jumping."],
	"beetle":["BONK!","%s walked into a beetle.","Beetles patrol back and forth.\nWait until it turns around."],
	"acorn":["OUCH!","An acorn landed on %s.","Watch for the growing shadow,\nthen dash through after it lands."],
	"splash":["SPLASH!","%s swam in the wrong lake.","Each friend may only swim\nin the lake of their own colour."],
	"flood":["GLUG!","The pond caught %s.","Climb before the water rises."],
	"snap":["SNAP!","A seedpod caught %s.","Wait for the petals to open, then grab the seed."],
	"fall":["MISSED THE LANDING","%s slipped off the path.","Line up with the next landing before moving on."],
}

const RETRY_BUTTON=Rect2(50,1404,763,138)
const LEAVE_BUTTON=Rect2(223,1577,417,111)
const RETRY_ICONS={"landing":"dizzy","beetle":"beetle","acorn":"acorn","splash":"water","snap":"blossom","fall":"dizzy","flood":"water","thorns":"leaf"}
const RETRY_TIPS={"beetle":"Booted friends can hop a beetle. Barefoot friends wait for it to turn.",
	"landing":"Steer in the air against the breeze. Aim for the sculpted leaf on the landing.",
	"thorns":"Brambles hurt both friends. Wait for the landing to line up, then jump.",
	"acorn":"Every acorn shows a shadow first. Cross right after it lands.",
	"splash":"Mint wades green water, Coral wades pink. Hop the stones with the boots.",
	"snap":"Seedpods open on a clock. Wait beside them, then grab.",
	"fall":"Line up with the landing before you jump or roll.",
	"flood":"The water starts when you take the seed with the drop. Plan the climb first, then grab it."}
