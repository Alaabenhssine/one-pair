extends RefCounted
const TextureArt=preload("res://scripts/garden_textures.gd")
static func oval(canvas:Node2D,at:Vector2,size:Vector2,color:Color):
 var points=PackedVector2Array()
 for i in range(32):points.append(at+Vector2.from_angle(i*TAU/32)*size)
 canvas.draw_colored_polygon(points,color)
static func leaf(canvas:Node2D,at:Vector2,angle:float,length:float,color:Color):
 canvas.draw_set_transform(at,angle+0.65,Vector2.ONE)
 TextureArt.detail(canvas,6,Rect2(-length*0.5,-length*0.5,length,length),color)
 canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
static func spring_pad(canvas:Node2D,rect:Rect2,pulse:float,ready:bool,reduced:bool):
 var at=Vector2(rect.get_center().x,rect.end.y)
 var compression=sin(clampf(pulse/0.35,0,1)*PI)*8 if not reduced else 0.0
 TextureArt.prop(canvas,0,Rect2(at+Vector2(-62,-9+compression),Vector2(124,62-compression)))
 if ready and not reduced:
  for i in range(3):
   var t=fposmod(canvas.app.elapsed*0.6+i/3.0,1)
   canvas.draw_circle(at+Vector2(sin(i*2.3)*35,-12-t*28),2.2,Color(1,0.91,0.58,(1-t)*0.7))
static func pressure_pad(canvas:Node2D,rect:Rect2,lit:bool,role:String):
 var at=rect.get_center();var width=rect.size.x
 TextureArt.prop(canvas,1,Rect2(at+Vector2(-width/2,-13+(3 if lit else 0)),Vector2(width,36)),Color(0.90,1,0.88) if lit else Color.WHITE)
 if lit:
  for side in [-1,1]:canvas.draw_circle(at+Vector2(side*(width*0.34),3),3,Color("fff0af"))
 if role=="home":TextureArt.prop(canvas,8,Rect2(at+Vector2(-7,-5),Vector2(14,18)),Color(1,1,1,0.7))
static func rope(canvas:Node2D,a:Vector2,b:Vector2,width:float=4):
 canvas.draw_line(a+Vector2(2,1),b+Vector2(2,1),Color(0.23,0.17,0.09,0.18),width+3,true)
 canvas.draw_line(a,b,Color("9b7950"),width,true)
 canvas.draw_line(a-Vector2(1,0),b-Vector2(1,0),Color("e1c68b"),maxf(1,width*0.36),true)
static func bridge(canvas:Node2D,link:Dictionary,extension:float,latched:bool):
 var deck:Rect2=link.rect
 var left_to_right=link.goal.get_center().x>deck.get_center().x
 var start=Vector2(deck.position.x if left_to_right else deck.end.x,deck.position.y)
 var end=Vector2(deck.end.x if left_to_right else deck.position.x,deck.position.y)
 for at in [start,end]:
  rope(canvas,at+Vector2(0,-22),at+Vector2(0,13),7)
  canvas.draw_circle(at+Vector2(0,-23),6,Color("dbbb75"))
 if extension<0.03:
  for i in range(1,9):
   var t=float(i)/9.0
   canvas.draw_circle(start.lerp(end,t)+Vector2(0,18*sin(t*PI)),3,Color(0.68,0.50,0.29,0.46))
  return
 var reached=start.lerp(end,extension)
 var planks=Rect2(Vector2(minf(start.x,reached.x),start.y),Vector2(absf(reached.x-start.x),deck.size.y))
 TextureArt.platform(canvas,planks,0)
 rope(canvas,start+Vector2(0,-15),reached+Vector2(0,-15),3)
 if latched:
  for at in [start,end]:canvas.draw_circle(at+Vector2(0,-23),4,Color("d4f2a7"))
static func lift_rails(canvas:Node2D,lift:Dictionary):
 for x in [lift.rect.position.x+17,lift.rect.end.x-17]:rope(canvas,Vector2(x,lift.top-26),Vector2(x,lift.rect.position.y+15),5)
 TextureArt.detail(canvas,3,Rect2(lift.rect.get_center().x-30,lift.top-78,60,60))
static func lift_deck(canvas:Node2D,lift:Dictionary,y:float,_direction:int,_active:bool):
 TextureArt.prop(canvas,6,Rect2(lift.rect.position.x-5,y-45,lift.rect.size.x+10,79))
static func number_in_stone(canvas:Node2D,at:Vector2,index:int,tint:Color):
 TextureArt.prop(canvas,1,Rect2(at-Vector2(18,11),Vector2(36,23)),tint.lightened(0.65))
 var text=str(index+1);var font=canvas.app.body_bold;var size=16;var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 canvas.draw_string(font,at+Vector2(-width/2,5),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("574c33"))
static func gate(canvas:Node2D,rect:Rect2,open:float):
 if open>=0.995:return
 # Narrow blockers are carved posts, not a wide doorway squeezed sideways.
 # Repeat the straight shaft at a uniform scale; clip it as it retracts.
 var width=maxf(48,rect.size.x+14);var unit=width/67.0
 var visible_height=rect.size.y*(1-open);var y=0.0
 var pieces=[Rect2(436,921,67,68),Rect2(436,989,67,94),Rect2(436,1083,67,85)]
 while y<visible_height-0.1:
  var source=pieces[0] if y==0 else pieces[2] if rect.size.y-y<=85*unit else pieces[1]
  var height=minf(source.size.y*unit,visible_height-y)
  canvas.draw_texture_rect_region(TextureArt.PROPS,Rect2(rect.get_center().x-width/2,rect.position.y+y,width,height),Rect2(source.position,Vector2(source.size.x,height/unit)))
  y+=height
static func link_path(canvas:Node2D,link:Dictionary,open:float,solved:bool,index:int,available:bool=true):
 var tint=[Color("d8b56b"),Color("99c5c8"),Color("bcabd3")][index%3]
 var start=link.pad.get_center();var end=link.goal.get_center()
 if open>0.01 and not canvas.app.progress.reduced_motion:
  for i in range(4):
   var t=fposmod(canvas.app.elapsed*0.32+i/4.0,1);var p=start.lerp(end,t)-Vector2(0,sin(t*PI)*35)
   canvas.draw_circle(p,2.1,Color(tint,0.45*sin(t*PI)))
 var winch=not canvas.app.room.ferry.is_empty() and canvas.app.room.ferry.get("pads",[]).any(func(p):return p.get_center().distance_to(start)<5)
 if not winch:
  var held=canvas.app.actors.any(func(actor):return canvas.on_pad(actor,link.pad))
  canvas.pad_art(link.pad,held);number_in_stone(canvas,start+Vector2(0,13),index,tint)
 if link.kind=="vine":gate(canvas,link.rect,open)
 var goal=Vector2(link.goal.get_center().x,link.goal.end.y-10);var markers=[]
 for spring in canvas.app.room.springs:
  if absf(spring.end.y-goal.y)<2:markers.append(spring.get_center().x)
 for flower in canvas.app.room.flowers:
  for point in [flower.a,flower.b]:
   if absf(point.y-goal.y)<2:markers.append(point.x)
 var bell_x=goal.x;var separation=-1.0
 for candidate in [goal.x,link.goal.position.x+18,link.goal.end.x-18]:
  var distance=1000.0
  for marker in markers:distance=minf(distance,absf(candidate-marker))
  if distance>separation:separation=distance;bell_x=candidate
 var tilt=sin(canvas.app.elapsed*6)*0.035 if solved and not canvas.app.progress.reduced_motion else 0.0
 canvas.draw_set_transform(Vector2(bell_x,goal.y),tilt,Vector2.ONE)
 TextureArt.prop(canvas,4,Rect2(-25,-88,58,88),Color.WHITE if solved else Color(0.92,0.95,0.90) if available else Color(0.58,0.66,0.61))
 if not available:TextureArt.prop(canvas,8,Rect2(-1,-59,24,33))
 canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 number_in_stone(canvas,Vector2(bell_x+11,goal.y-37),index,tint)
static func tunnel_sign(canvas:Node2D,roof:Rect2):TextureArt.prop(canvas,5,Rect2(roof.get_center().x-28,roof.position.y-42,56,42))
static func cable_car(canvas:Node2D,ferry:Dictionary,position:Vector2,_direction:float):
 if ferry.get("mode","automatic")!="balance":rope(canvas,Vector2(ferry.rect.position.x,position.y-51),Vector2(ferry.end_x+ferry.rect.size.x,position.y-51),3)
 TextureArt.prop(canvas,6,Rect2(position.x-5,position.y-45,ferry.rect.size.x+10,79))
static func winch(canvas:Node2D,pad:Rect2,held:bool):
 canvas.pad_art(pad,held,"lift");TextureArt.prop(canvas,3,Rect2(pad.get_center().x-32,pad.get_center().y-78,64,78))
 if held:canvas.draw_circle(pad.get_center()+Vector2(0,-41),3,Color("ffe9a2"))
static func counterweight(canvas:Node2D,lift:Dictionary,left:float,right:float):
 var center=Vector2(431,lift.top-85);var angle=(left-lift.top)*0.003
 canvas.draw_set_transform(center,angle,Vector2.ONE);TextureArt.detail(canvas,3,Rect2(-78,-78,156,156));canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 for pair in [[lift.rect.get_center().x,left],[canvas.app.room.ferry.rect.get_center().x,right]]:
  rope(canvas,center+Vector2(signf(pair[0]-center.x)*65,0),Vector2(pair[0],center.y),5)
  rope(canvas,Vector2(pair[0],center.y),Vector2(pair[0],pair[1]-42),5)
