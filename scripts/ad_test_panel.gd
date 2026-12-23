extends CanvasLayer
## Test builds only ([ads] show_status=true with use_test_ads=true): shows what
## AdMob is doing and opens a Google test ad on demand. Hidden while playing.
const SCREENS=["home","rooms","clear","coop_home","coop_clear"]
const PANEL=Rect2(30,120,803,330)
const BUTTON=Rect2(50,360,763,76)
var ads
var canvas:Node2D

func _ready():
	layer=50
	canvas=Node2D.new();add_child(canvas);canvas.draw.connect(paint)

func refresh():
	if canvas:canvas.queue_redraw()

func _process(_delta):
	visible=ads.app.screen in SCREENS and not ads.showing
	canvas.position=ads.app.position

func paint():
	var font=ads.app.regular
	if font==null:return
	canvas.draw_rect(PANEL,Color(0.06,0.09,0.08,0.95))
	canvas.draw_string(font,PANEL.position+Vector2(20,38),"AD TEST BUILD 5",HORIZONTAL_ALIGNMENT_LEFT,760,28,Color(1,0.85,0.2))
	var y=72
	for entry in ads.history:
		canvas.draw_string(font,PANEL.position+Vector2(20,y),"- "+str(entry),HORIZONTAL_ALIGNMENT_LEFT,765,24,Color.WHITE)
		y+=31
	canvas.draw_rect(BUTTON,Color(1,0.8,0.2))
	canvas.draw_string(font,BUTTON.position+Vector2(0,50),"SHOW TEST AD",HORIZONTAL_ALIGNMENT_CENTER,BUTTON.size.x,34,Color(0.05,0.2,0.17))

# Runs before the game's own input, so a tap here never reaches buttons below.
func _input(event):
	if not visible or not (event is InputEventScreenTouch or event is InputEventMouseButton):return
	var point=event.position-canvas.position
	if not PANEL.has_point(point):return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.device==InputEvent.DEVICE_ID_EMULATION:return
	if event.pressed and BUTTON.has_point(point):ads.test_show()
