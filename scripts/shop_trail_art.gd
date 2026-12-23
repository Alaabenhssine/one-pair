extends RefCounted

const Style=preload("res://scripts/mint_style.gd")
const Garden=preload("res://scripts/garden_textures.gd")
const Trails=preload("res://scripts/trails.gd")
const DETAILS={
	"no-trail":"Turn off the effect behind both friends.",
	"sparkle":"A sprinkle of gold stars follows each step.",
	"leafy":"Little green leaves drift in your wake.",
	"petals":"Soft pink petals flutter as you move.",
	"bubbles":"Floating bubbles catch the light.",
	"hearts":"Pink hearts float behind both friends.",
	"rainbow":"A string of rainbow colours follows each step.",
}
const GARDENS={
	"no-trail":[0,"fff3d72b","f6e6b918","d8b78621"],
	"sparkle":[3,"252d6685","28366e91","34335dad"],
	"leafy":[0,"4862463d","3f5a2c59","444f2e80"],
	"petals":[3,"805b7540","6347696b","62476387"],
	"bubbles":[1,"3c6c7863","3665727a","24596f93"],
	"hearts":[2,"644b4538","6f4b4356","583d3d78"],
	"rainbow":[3,"38315f64","352c6269","3a306594"],
}
const TICK=1.0/120.0
const SAMPLE_SPEED=259.0
static var stills={}

static func swatch(canvas:CanvasItem,id:String,rect:Rect2,atlas:Texture2D,mint:Rect2):
	var palette:Array=GARDENS[id]
	var radius=minf(rect.size.y*0.22,37.0)
	Style.garden_scene(canvas,palette[0],rect,radius)
	Style.wash(canvas,rect,Color(palette[1]),Color(palette[2]),Color(palette[3]),radius)
	var full_scene=rect.size.y>410
	var scale=minf(rect.size.x/(357.0 if full_scene else 435.0),rect.size.y/155.0)
	var x=0.69 if id!="no-trail" else 0.5
	var feet=rect.position+rect.size*Vector2(x,0.77 if full_scene else 0.84)
	var ledge=Rect2(rect.position.x+rect.size.x*0.06,feet.y+2,rect.size.x*0.88,9*scale)
	if full_scene or rect.size.x>450:
		Garden.platform(canvas,ledge,0 if palette[0]==0 or palette[0]==2 else 1)
	Style.ground_shadow(canvas,feet+Vector2(0,1),93*scale,0.20)
	if id!="no-trail":draw_still(canvas,id,feet,scale*(0.76 if full_scene else 0.94))
	var body_size=Vector2(103,111)*scale
	canvas.draw_texture_rect_region(atlas,Rect2(feet-Vector2(body_size.x/2,body_size.y),body_size),mint)
	Style.Paint.outline(canvas,rect.grow(-1),radius,Color("fff7df87"),2)

static func draw_still(canvas:CanvasItem,id:String,feet:Vector2,scale:float=1.0):
	if not Trails.KINDS.has(id):return
	if not stills.has(id):stills[id]=make_still(id)
	var trail=stills[id]
	for particle in trail.particles:
		trail.draw_particle(canvas,particle,feet,scale)

# A still records a short walk with the same spawn cadence, drift and fade as a room.
static func make_still(id:String):
	var trail=Trails.new()
	trail.random.seed=25271
	trail.set_styles([id,"no-trail"])
	var actor={"identity":0,"position":Vector2.ZERO,"velocity":Vector2(SAMPLE_SPEED,0),"body_height":143.0}
	for step in range(144):
		actor.position.x=(step-143)*TICK*SAMPLE_SPEED
		trail.update([actor],TICK,false,step*TICK)
	return trail
