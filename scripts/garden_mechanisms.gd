extends RefCounted
## Small illustrated mechanisms share the garden's stone, moss and honey colors.
static func oval(canvas: Node2D,at: Vector2,size: Vector2,color: Color):
 var points=PackedVector2Array()
 for i in range(48):points.append(at+Vector2.from_angle(i*TAU/48)*size)
 canvas.draw_colored_polygon(points,color)
static func leaf(canvas: Node2D,at: Vector2,angle: float,length: float,color: Color):
 var points=PackedVector2Array()
 for i in range(17):
  var t=i/16.0;points.append(at+Vector2(t*length,sin(t*PI)*length*0.24).rotated(angle))
 for i in range(16,-1,-1):
  var t=i/16.0;points.append(at+Vector2(t*length,-sin(t*PI)*length*0.24).rotated(angle))
 canvas.draw_colored_polygon(points,color)
 canvas.draw_line(at,at+Vector2(length*0.85,0).rotated(angle),color.lightened(0.17),1.2,true)
static func spring_pad(canvas: Node2D,rect: Rect2,pulse: float,ready: bool,reduced: bool):
 var at=Vector2(rect.get_center().x,rect.end.y)
 var w=rect.size.x*0.5
 # The cap's contact line is the platform surface. Its rim is embedded below
 # it, so boots and Coral never appear to sink behind a floating mushroom.
 var flex=0.0 if reduced else sin(pulse/0.35*PI)*3.5
 oval(canvas,at+Vector2(0,9),Vector2(w+6,9),Color(0.18,0.27,0.17,0.19))
 oval(canvas,at+Vector2(0,6),Vector2(w+1,11),Color("527352"))
 for side in [-1,1]:
  leaf(canvas,at+Vector2(side*(w-14),9),-0.65 if side>0 else PI+0.65,18,Color("79915b"))
  leaf(canvas,at+Vector2(side*(w-9),8),0.3 if side>0 else PI-0.3,13,Color("a3ad6e"))
 oval(canvas,at+Vector2(0,5+flex),Vector2(w-3,10),Color("976c3e"))
 oval(canvas,at+Vector2(0,2+flex),Vector2(w-4,10),Color("cf9c59"))
 oval(canvas,at+Vector2(0,flex),Vector2(w-4,11),Color("e7b63b"))
 oval(canvas,at+Vector2(-2,-2+flex),Vector2(w-9,8),Color("ffe6a1") if ready else Color("f8d468"))
 # Inset upward chevron reads as a spring rather than a collectible coin.
 var mark=at+Vector2(0,flex)
 for offset in [-2,5]:
  canvas.draw_polyline(PackedVector2Array([mark+Vector2(-13,offset),mark+Vector2(0,offset-5),mark+Vector2(13,offset)]),Color("70562e"),3.5,true)
 # A readable, anchored sign distinguishes launch pads from leaf switches.
 var sign=StyleBoxFlat.new();sign.bg_color=Color("ffdc69");sign.border_color=Color("b58c43");sign.set_border_width_all(2);sign.set_corner_radius_all(10)
 canvas.draw_line(at+Vector2(0,-6),at+Vector2(0,-31),Color("b58c43"),3,true)
 canvas.draw_style_box(sign,Rect2(at+Vector2(-41,-61),Vector2(82,30)))
 var font=canvas.app.body_bold;var text="JUMP";var size=20
 var text_width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 canvas.draw_string(font,at+Vector2(-text_width/2,-39),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("314e3d"))
 for side in [-1,1]:
  oval(canvas,at+Vector2(side*(w-18),-1+flex),Vector2(2,1),Color("fff0c7"))
 if pulse>0 and not reduced:
  var t=1.0-pulse/0.35
  for side in [-1,1]:
   var p=at+Vector2(side*(w-10+t*7),-9-t*19)
   canvas.draw_line(p,p+Vector2(side*2,-5),Color(0.94,0.76,0.35,(1-t)*0.7),2,true)
static func pressure_pad(canvas: Node2D,rect: Rect2,lit: bool,role: String):
 var at=rect.get_center();var w=rect.size.x*0.43
 oval(canvas,at+Vector2(0,8),Vector2(w+5,10),Color(0.18,0.27,0.17,0.17))
 oval(canvas,at+Vector2(0,5),Vector2(w+2,11),Color("58765a"))
 oval(canvas,at+Vector2(0,3),Vector2(w,10),Color("8a9568"))
 var face=at+Vector2(0,4 if lit else 0)
 oval(canvas,face,Vector2(w-5,8),Color("8fc597") if lit else Color("dbc998"))
 oval(canvas,face-Vector2(2,1),Vector2(w-11,5),Color("c6e1ae") if lit else Color("f0deb3"))
 for side in [-1,1]:
  oval(canvas,at+Vector2(side*(w-7),5),Vector2(3,2),Color("e8c56c") if lit else Color("b3aa7c"))
 if role=="roller":
  canvas.draw_arc(face,6,0,TAU,24,Color("6b805b"),2,true)
 elif role=="walker":
  canvas.draw_polyline(PackedVector2Array([face+Vector2(-3,-4),face+Vector2(-3,3),face+Vector2(6,3)]),Color("967b45"),4,true)
 elif role=="home":
  canvas.draw_polyline(PackedVector2Array([face+Vector2(-9,1),face+Vector2(0,-5),face+Vector2(9,1)]),Color("7c7847"),2.5,true)
  canvas.draw_line(face+Vector2(-6,1),face+Vector2(-6,5),Color("7c7847"),2,true)
  canvas.draw_line(face+Vector2(6,1),face+Vector2(6,5),Color("7c7847"),2,true)
  for side in [-1,1]:
   var lamp=at+Vector2(side*(w+3),-7)
   oval(canvas,lamp,Vector2(7,5),Color("f5ce6c") if lit else Color("9c9b70"))
   if lit:oval(canvas,lamp,Vector2(13,8),Color(1,0.83,0.4,0.20))
 elif role=="lift":
  for side in [-1,1]:
   var p=face+Vector2(side*7,0)
   canvas.draw_polyline(PackedVector2Array([p+Vector2(-4,side*2),p+Vector2(0,-side*2),p+Vector2(4,side*2)]),Color("638061"),2,true)
 else:leaf(canvas,face+Vector2(-7,3),-0.5,15,Color("698959"))
static func lift_rails(canvas: Node2D,lift: Dictionary):
 var top=lift.top;var bottom=lift.rect.position.y
 for x in [lift.rect.position.x+15,lift.rect.end.x-15]:
  canvas.draw_line(Vector2(x+2,top-13),Vector2(x+2,bottom+8),Color(0.24,0.34,0.24,0.16),7,true)
  canvas.draw_line(Vector2(x,top-13),Vector2(x,bottom+8),Color("9d9561"),4,true)
  canvas.draw_line(Vector2(x-1,top-13),Vector2(x-1,bottom+8),Color("d4cca0"),1.4,true)
  for y in [top-10,bottom+8]:
   oval(canvas,Vector2(x,y),Vector2(6,8),Color("628063"))
   oval(canvas,Vector2(x-1,y-1),Vector2(3,4),Color("c5cba1"))
  for i in range(4):
   var y=lerpf(top+35,bottom-45,i/3.0)
   leaf(canvas,Vector2(x,y),-0.65 if i%2==0 else PI+0.65,15,Color("7b986e"))
static func lift_deck(canvas: Node2D,lift: Dictionary,y: float,direction: int,active: bool):
 var at=Vector2(lift.rect.get_center().x,y+16)
 var automatic=lift.get("mode","partner")=="automatic"
 oval(canvas,at,Vector2(19,9),Color("8e9262"))
 oval(canvas,at-Vector2(0,1),Vector2(17,7),Color("e0d5a3"))
 if automatic:
  # Two etched arrows identify a shuttle; the current direction is brighter.
  for side in [-1,1]:
   var p=at+Vector2(side*7,-1)
   canvas.draw_polyline(PackedVector2Array([p+Vector2(-3,-side*2),p+Vector2(0,side*2),p+Vector2(3,-side*2)]),Color("496a51") if direction==side else Color("aca574"),2,true)
 else:
  leaf(canvas,at+Vector2(-6,2),-0.5,13,Color("6a945d") if active else Color("9d9d76"))

static func link_path(canvas: Node2D,link: Dictionary,open: float,solved: bool,index: int):
 var tint=Color("d8a64d") if index==0 else Color("6b9fae")
 var start=link.pad.get_center();var end=link.goal.get_center() if link.kind=="bell" else link.rect.get_center()
 # Low-contrast stitched vines connect matching controls without covering routes.
 var bend=Vector2(start.x,end.y)
 for segment in [[start,bend],[bend,end]]:
  var length=segment[0].distance_to(segment[1]);var count=maxi(1,int(length/18))
  for n in range(count):
   var point=segment[0].lerp(segment[1],float(n)/count)
   canvas.draw_circle(point,2,Color(tint,0.30 if open<0.5 else 0.65))
 var shared_winch=not canvas.app.room.ferry.is_empty() and canvas.app.room.ferry.get("pads",[]).any(func(p):return p.get_center().distance_to(start)<5)
 if not shared_winch:pressure_pad(canvas,link.pad,open>0.5,"")
 var badge=start+Vector2(0,-32)
 if not shared_winch:
  oval(canvas,badge,Vector2(17,17),Color("fff7de"));canvas.draw_arc(badge,16,0,TAU,32,tint,3,true)
  canvas.draw_string(canvas.app.body_bold,badge+Vector2(-6,7),"✓" if solved else str(index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("314e3d"))
 if link.kind=="vine":
  var rect=link.rect;var bottom=rect.position.y+rect.size.y*(1-open)
  for x in [rect.position.x+6,rect.get_center().x,rect.end.x-6]:
   canvas.draw_line(Vector2(x,rect.position.y),Vector2(x,bottom),Color("5f8057"),6,true)
   for y in range(int(rect.position.y+10),int(bottom),28):leaf(canvas,Vector2(x,y),-0.5 if y%2==0 else 2.5,16,tint)
  if open<0.99:canvas.draw_line(Vector2(rect.position.x-2,bottom),Vector2(rect.end.x+2,bottom),tint,6,true)
 elif link.kind=="bridge":
  canvas.draw_line(link.rect.position+Vector2(0,12),link.rect.end-Vector2(0,link.rect.size.y-12),Color(tint,0.5),3,true)
 var goal=Vector2(link.goal.get_center().x,link.goal.end.y-10)
 # A physical bell at the matching landing communicates the second player's
 # job. The old unlabelled oval looked like another unexplained floor button.
 oval(canvas,goal+Vector2(0,3),Vector2(37,8),Color(tint,0.30))
 var bell_x=goal.x;var separation=-1.0
 var markers=[]
 for spring in canvas.app.room.springs:
  if absf(spring.end.y-goal.y)<2:markers.append(spring.get_center().x)
 for flower in canvas.app.room.flowers:
  for point in [flower.a,flower.b]:
   if absf(point.y-goal.y)<2:markers.append(point.x)
 for candidate in [goal.x,link.goal.position.x+20,link.goal.end.x-20]:
  var distance=1000.0
  for marker in markers:distance=minf(distance,absf(candidate-marker))
  if distance>separation:separation=distance;bell_x=candidate
 var post=Vector2(bell_x+23,goal.y)
 canvas.draw_line(post,post+Vector2(0,-86),Color("8c8461"),5,true)
 canvas.draw_line(post+Vector2(0,-86),post+Vector2(-29,-86),Color("b2a67a"),5,true)
 var bell=post+Vector2(-23,-63)
 var sway=sin(canvas.app.elapsed*10)*0.15 if solved and not canvas.app.progress.reduced_motion else 0.0
 oval(canvas,bell+Vector2(sway*15,0),Vector2(15,19),tint.darkened(0.12))
 oval(canvas,bell+Vector2(sway*15,-3),Vector2(12,16),Color("f7d87e") if solved else tint.lightened(0.4))
 oval(canvas,bell+Vector2(sway*15,11),Vector2(18,5),tint)
 canvas.draw_circle(bell+Vector2(sway*15,17),4,Color("b99049"))
 var tag=str(index+1)
 canvas.draw_string(canvas.app.body_bold,bell+Vector2(-5,4),tag,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("365d51"))
 if solved:
  canvas.draw_arc(bell,24,-0.8,0.8,16,Color("e6c55e"),2,true)
  canvas.draw_arc(bell,24,PI-0.8,PI+0.8,16,Color("e6c55e"),2,true)

static func tunnel_sign(canvas:Node2D,roof:Rect2):
 var at=Vector2(roof.get_center().x,roof.position.y-22)
 var plaque=StyleBoxFlat.new();plaque.bg_color=Color("e9dbc0");plaque.border_color=Color("a79b70");plaque.set_border_width_all(2);plaque.set_corner_radius_all(12)
 canvas.draw_style_box(plaque,Rect2(at-Vector2(65,17),Vector2(130,34)))
 canvas.draw_arc(at+Vector2(-39,0),9,0,TAU,24,Color("59856c"),2.5,true)
 canvas.draw_circle(at+Vector2(-42,-1),1.5,Color("426856"));canvas.draw_circle(at+Vector2(-36,-1),1.5,Color("426856"))
 canvas.draw_string(canvas.app.body_bold,at+Vector2(-20,7),"ROLL",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("426856"))
 for side in [-1,1]:
  var mouth=Vector2(roof.position.x-12 if side<0 else roof.end.x+12,roof.end.y+24)
  canvas.draw_polyline(PackedVector2Array([mouth+Vector2(-side*9,-5),mouth,mouth+Vector2(-side*9,5)]),Color("81a47d"),3,true)

static func cable_car(canvas:Node2D,ferry:Dictionary,position:Vector2,direction:float):
 if ferry.get("mode","automatic")!="partner":
  var at=position+Vector2(ferry.rect.size.x/2,14)
  canvas.draw_line(at-Vector2(20,0),at+Vector2(20,0),Color("6b8566"),3,true)
  for side in [-1,1]:canvas.draw_polyline(PackedVector2Array([at+Vector2(side*13,-5),at+Vector2(side*21,0),at+Vector2(side*13,5)]),Color("6b8566"),3,true)
  return
 var y=position.y;var center=position+Vector2(ferry.rect.size.x/2,0)
 for offset in [-15,9]:
  canvas.draw_line(Vector2(ferry.rect.position.x,y+offset),Vector2(ferry.end_x+ferry.rect.size.x,y+offset),Color("8a997d"),2,true)
 for side in [-1,1]:
  var at=center+Vector2(side*(ferry.rect.size.x/2-14),0)
  canvas.draw_line(at,at+Vector2(0,-30),Color("71846b"),4,true)
  oval(canvas,at+Vector2(0,-30),Vector2(7,8),Color("e6d29b"))
 # Low woven edge leaves characters visible and the landing surface obvious.
 canvas.draw_line(center+Vector2(-ferry.rect.size.x/2+15,-13),center+Vector2(ferry.rect.size.x/2-15,-13),Color("b7a471"),4,true)
 for n in range(5):
  var at=center+Vector2((n-2)*23,16)
  canvas.draw_line(at+Vector2(-9,-5),at+Vector2(9,5),Color("ae9464"),2,true)

static func winch(canvas:Node2D,pad:Rect2,held:bool):
 pressure_pad(canvas,pad,held,"lift")
 var at=pad.get_center()+Vector2(0,-39)
 canvas.draw_line(at+Vector2(0,20),at+Vector2(0,36),Color("8b926a"),7,true)
 oval(canvas,at,Vector2(25,25),Color("759078"))
 oval(canvas,at,Vector2(20,20),Color("ead5a5"))
 var spin=canvas.app.elapsed*2 if held and not canvas.app.progress.reduced_motion else 0.0
 for n in range(4):
  var delta=Vector2.from_angle(n*TAU/4+spin)*17
  canvas.draw_line(at-delta,at+delta,Color("8d9c70"),3,true)
 canvas.draw_circle(at,5,Color("f0c864") if held else Color("a4a17a"))
