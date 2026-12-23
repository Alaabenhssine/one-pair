extends RefCounted
## A soft golden handoff marks the active friend without putting shoes on Coral.
static func draw(canvas: Node2D, actors: Array, owner: int, left: float, unit: float):
	if left<=0.06:return
	var a=actors[1-owner].position-Vector2(0,actors[1-owner].body_height*0.5)
	var b=actors[owner].position-Vector2(0,actors[owner].body_height*0.5)
	var points=PackedVector2Array()
	var travel=clampf((0.32-left)/0.26,0,1)
	for i in range(13):
		var t=maxf(0,travel-i*0.018);points.append(a.lerp(b,t)+Vector2(0,-sin(t*PI)*210))
	canvas.draw_polyline(points,Color(0.96,0.77,0.27,0.35),5,true)
	var at=a.lerp(b,travel)+Vector2(0,-sin(travel*PI)*210)
	canvas.draw_circle(at,24*unit,Color(1.0,0.84,0.35,0.14))
	canvas.draw_circle(at,12*unit,Color("ffdf78"))
	canvas.draw_circle(at+Vector2(-3,-4)*unit,4*unit,Color("fff8d8"))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
