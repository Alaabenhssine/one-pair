extends Node2D
## Live scenery sits above palette treatments. Cosmetics cannot hide gameplay.
var app
var garden_gate=preload("res://assets/game/garden-gate-v08.png")
func _process(_delta):
	if app.screen in ["play","reunion"]: queue_redraw()
func leaf(at: Vector2, radius: float, color: Color):
	if radius<1.0 or color.a<0.01:return
	var points=PackedVector2Array()
	for i in range(24):
		var t=i/24.0*TAU
		points.append(at+Vector2(cos(t)*radius*0.7,sin(t)*radius).rotated(0.5))
	draw_colored_polygon(points,color)
	draw_line(at+Vector2(-radius*0.25,radius*0.6),at+Vector2(radius*0.25,-radius*0.6),Color("b48725"),clampf(radius*0.13,0.6,2),true)
func _draw():
	if app==null or app.screen not in ["play","reunion"]: return
	var room=app.room
	var home_line=PackedVector2Array()
	for i in range(1,room.floor.size()):
		var a: Vector2=room.floor[i-1];var b: Vector2=room.floor[i]
		if b.x<=room.home.position.x or a.x>=room.home.end.x: continue
		var first=a.lerp(b,clampf((room.home.position.x-a.x)/(b.x-a.x),0,1))
		var last=a.lerp(b,clampf((room.home.end.x-5-a.x)/(b.x-a.x),0,1))
		home_line.append(first+Vector2(0,9));home_line.append(last+Vector2(0,9))
	if home_line.size()>1: draw_polyline(home_line,Color(0.35,0.69,0.52,0.48),9,true)
	if app.screen=="reunion" and not app.progress.reduced_motion:
		var age=1.15-app.reunion_left
		for actor in app.actors:
			for i in range(8):
				var t=clampf(age-i*0.035,0,1)
				var at=actor.position+Vector2(sin(i*2.4)*t*120,-90-t*150+45*t*t)
				leaf(at,5*(1-t),Color(0.95,0.77,0.28,1-t))
	for i in range(room.keys.size()):
		if app.collected_keys.has(i):continue
		var seed: Vector2=room.keys[i]
		if not app.progress.reduced_motion:seed.y+=sin(app.elapsed*2.4+i*PI)*6
		draw_circle(seed,31,Color(0.98,0.81,0.3,0.16))
		draw_circle(seed,21,Color("fff6d0"));draw_circle(seed+Vector2(0,4),12,Color("c19455"))
		leaf(seed+Vector2(-8,-12),12,Color("86c7a1"));leaf(seed+Vector2(8,-16),13,Color("5b9c7c"))
		draw_arc(seed,26,0,TAU,32,Color("e6bb63"),2,true)
	if room.spring.has_area():
		var center=room.spring.get_center()+Vector2(0,3)
		var compress=sin(app.spring_pulse/0.35*PI)*7
		draw_set_transform(center,0,Vector2(1,0.4))
		draw_circle(Vector2(0,8),39,Color("785a44"))
		draw_set_transform(center+Vector2(0,-9+compress),0,Vector2(1,0.34))
		draw_circle(Vector2.ZERO,41,Color("b8754a"));draw_circle(Vector2(0,-6),37,Color("ecbb72"))
		for x in [-19,3,22]:draw_circle(Vector2(x,-9),5,Color("fff0c6"))
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for i in range(room.leaves.size()):
		if app.collected_leaves.has(i): continue
		var at: Vector2=room.leaves[i]
		if not app.progress.reduced_motion: at.y+=sin(app.elapsed*2.6+i)*4
		draw_circle(at,23,Color(1,0.87,0.37,0.18));leaf(at,15,Color("f3c849"))
	if not app.progress.reduced_motion:
		for burst in app.leaf_bursts:
			for i in range(7):
				var at=burst.position+Vector2.from_angle(i*TAU/7)*(12+burst.age*100)+Vector2(0,-burst.age*42)
				draw_circle(at,4*(1-burst.age/0.55),Color(0.95,0.76,0.21,1-burst.age/0.55))
	if app.gate:
		if app.level==5:
			var sign_box=StyleBoxFlat.new();sign_box.bg_color=Color("e4dece");sign_box.set_corner_radius_all(9)
			draw_style_box(sign_box,Rect2(351,559,160,69))
			draw_string(app.body_bold,Vector2(366 if not app.gate_open else 388,606),"LOCKED" if not app.gate_open else "OPEN",HORIZONTAL_ALIGNMENT_LEFT,-1,31,app.INK)
		var fraction=1.0-app.gate_visual
		if fraction>0.01:
			if app.level==3:
				var rect=room.gate
				rect.size.y*=fraction
				draw_texture_rect_region(garden_gate,rect,Rect2(60,195+1760*app.gate_visual,605,1760*fraction))
			else:
				var rect=Rect2(522,812,145,233) if app.level==7 else Rect2(323,698,226,392)
				rect.size.y*=fraction
				draw_texture_rect_region(app.tex(13),rect,Rect2(522,812+233*app.gate_visual,145,233*fraction))
		for i in range(room.switches.size()):
			var pad: Rect2=room.switches[i];var lit=app.pad_owners[i]>=0
			var at=pad.get_center()+Vector2(0,5)
			draw_set_transform(at,0,Vector2(1,0.23))
			draw_circle(Vector2.ZERO,pad.size.x*0.44,Color("3c6659"))
			draw_circle(Vector2(0,-5 if lit else -16),pad.size.x*0.36,Color("a4e4a6") if lit else Color("f5e8c3"))
			draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
			if not room.pad_roles.is_empty():
				if room.pad_roles[i]=="roller":
					draw_arc(at+Vector2(0,-37),15,0,TAU,24,app.INK,3,true)
					draw_circle(at+Vector2(-5,-39),2,app.INK);draw_circle(at+Vector2(5,-39),2,app.INK)
				else:
					draw_texture_rect_region(app.actors[0].art,Rect2(at+Vector2(-15,-58),Vector2(30,25)),app.actors[0].BOOT_REGIONS[0])
			else:draw_string(app.body_bold,at+Vector2(-8,-31),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,24,app.INK)
		var center=Vector2(room.gate.get_center().x,room.gate.position.y-38)
		draw_circle(center,27,app.MINT if app.gate_open else app.CREAM)
		if app.gate_open:
			draw_polyline(PackedVector2Array([center+Vector2(-11,0),center+Vector2(-3,8),center+Vector2(13,-10)]),app.INK,4,true)
		else:
			draw_string(app.body_bold,center+Vector2(-17,9),str(int(app.pad_owners[0]>=0)+int(app.pad_owners[1]>=0))+"/2",HORIZONTAL_ALIGNMENT_LEFT,-1,24,app.INK)
			if app.gate_charge>0: draw_arc(center,30,-PI/2,-PI/2+TAU*app.gate_charge/0.28,28,app.GOLD,5,true)
	if true:
		var home_label=room.home_label if room.home_label!=Vector2.ZERO else Vector2(778,770)
		var rect=Rect2(home_label-Vector2(44,18),Vector2(88,45))
		var style=StyleBoxFlat.new();style.bg_color=app.CREAM;style.set_corner_radius_all(18);draw_style_box(style,rect)
		draw_string(app.body_bold,rect.position+Vector2(20,32),str(app.home_count)+"/2",HORIZONTAL_ALIGNMENT_LEFT,-1,29,app.INK)
	if not app.progress.reduced_motion:
		preload("res://scripts/boot_flight.gd").draw(self,app.actors,app.boots_owner,app.transfer_left,room.scale)
