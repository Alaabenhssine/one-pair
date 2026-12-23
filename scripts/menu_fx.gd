extends Node2D
## Brief decorative effects on Home, Daily and Share.
const Paint=preload("res://scripts/ui_paint.gd")
const TWINKLES={
	"home":[Vector2(70,300),Vector2(520,150),Vector2(780,330),Vector2(120,720),Vector2(470,600),Vector2(800,900)],
	"daily":[Vector2(90,180),Vector2(780,190),Vector2(40,360)],
	"share":[Vector2(80,290),Vector2(780,300),Vector2(90,830)],
}
var app
var wait=0.0
var drawn=false

func _ready():z_index=10

func active()->bool:
	if app==null or app.progress.reduced_motion or app.toast_left>0:return false
	return TWINKLES.has(app.screen) and not (app.screen=="wardrobe" and app.boutique.tab=="trail")

func _process(delta):
	if not active():
		if drawn:drawn=false;queue_redraw()
		return
	wait-=delta
	if wait>0:return
	wait=1.0/30.0;drawn=true;queue_redraw()

func _draw():
	if not drawn:return
	var t=app.elapsed
	var points=TWINKLES.get(app.screen,[])
	for n in range(points.size()):
		# Each twinkle swells and fades on its own beat; it never moves.
		var k=pow(maxf(0.0,sin(t*1.7+n*2.1)),3.0)
		if k<0.02:continue
		Paint.sparkle(self,points[n],6+k*12,Color(1,0.96,0.75,0.9*k),0.0)
		draw_circle(points[n],2.5+k*3,Color(1,1,1,0.9*k))
