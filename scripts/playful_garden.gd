extends RefCounted
## Explicit flower travel, safe clockwork hedges, and the living exit.
const Art=preload("res://scripts/garden_sculpted.gd")
var world
var app
var thorn_bodies=[]
var thorn_states=[]
var thorn_visuals=[]
var flights={}
var cooldown=[0.0,0.0]
var flower_power=[]
var exit_bloom=0.0

func build(owner):
 world=owner;app=world.app
 for thorn in app.room.get("brambles",[]):
  thorn_bodies.append(app.make_solid(thorn.rect));thorn_states.append(0);thorn_visuals.append(0.0)
 for flower in app.room.get("flowers",[]):flower_power.append(0)

func flower_at(actor)->Dictionary:
 if flights.has(actor.identity) or not actor.grounded():return {}
 # An outward flower takes priority at a junction shared with a return bloom.
 for reverse in [false,true]:
  for i in range(app.room.get("flowers",[]).size()):
   var flower=app.room.flowers[i];var point=flower.b if reverse else flower.a
   if absf(actor.position.y-point.y)<18 and absf(actor.position.x-point.x)<37:
    return {"index":i,"reverse":reverse,"from":point,"to":flower.a if reverse else flower.b}
 return {}

func can_ride(actor,entry:Dictionary)->bool:
 if entry.is_empty():return false
 if entry.reverse:return true
 var flower=app.room.flowers[entry.index]
 if flower.pads.is_empty():return true
 # Shared power is an identity bitmask, so you cannot power your own journey.
 return (int(flower_power[entry.index]) & ~(1 << actor.identity))!=0

func request_ride(actor)->bool:
 var entry=flower_at(actor)
 if entry.is_empty():return false
 if not can_ride(actor,entry):
  app.toast("Your friend needs to hold the blue leaf.")
  return true # The same tap must not accidentally jump away from a locked flower.
 var distance=entry.from.distance_to(entry.to)
 flights[actor.identity]={"from":actor.position,"to":entry.to,"age":0.0,"duration":clampf(distance/560.0,0.85,1.65)}
 actor.jump_buffer=0;actor.velocity=Vector2.ZERO;actor.windborne=true;actor.collision_mask=0
 actor.feet_ready=false;actor.motor=0;actor.shadow_visible=false
 actor.foot_local[0]=Vector2(-18*actor.unit,-8);actor.foot_local[1]=Vector2(18*actor.unit,-8);actor.old_foot_local=actor.foot_local.duplicate()
 app.play_sound("bounce")
 return true

## Fling a friend along a parabola that peaks above both ends (seesaws).
func launch(actor,to:Vector2,lob:float=0.0):
 if flights.has(actor.identity):return
 var from=actor.position
 var arc=absf(from.y-to.y)*0.5+120.0+lob
 var duration=clampf(sqrt(8.0*arc/1200.0)*0.95,0.75,1.45)
 flights[actor.identity]={"from":from,"to":to,"age":0.0,"duration":duration,"ballistic":true,"arc":arc}
 actor.jump_buffer=0;actor.velocity=Vector2.ZERO;actor.windborne=true;actor.collision_mask=0
 actor.feet_ready=false;actor.motor=0;actor.shadow_visible=false
 actor.foot_local[0]=Vector2(-18*actor.unit,-8);actor.foot_local[1]=Vector2(18*actor.unit,-8);actor.old_foot_local=actor.foot_local.duplicate()
 app.play_sound("bounce")

func step_actor(actor,delta:float):
 if not flights.has(actor.identity):actor.step(delta);return
 var flight=flights[actor.identity];flight.age+=delta
 var steering=actor.motor
 var skilled=bool(app.room.get("flight_skill",false))
 var t=clampf(flight.age/flight.duration,0,1);var ease=t*t*(3-2*t)
 var previous=actor.position
 if flight.get("ballistic",false):
  # A seesaw fling: steady sideways speed under a real parabola.
  actor.position=Vector2(lerpf(flight.from.x,flight.to.x,t),lerpf(flight.from.y,flight.to.y,t)-4.0*flight.arc*t*(1.0-t))
 else:actor.position=flight.from.lerp(flight.to,ease)-Vector2(0,sin(t*PI)*90)
 if skilled:
  flight.offset=float(flight.get("offset",0))+steering*180.0*delta
  var wind=flight_wind(flight)
  actor.position.x+=wind*t+flight.offset
 actor.velocity=(actor.position-previous)/delta
 if absf(actor.velocity.x)>5:
  actor.facing=signf(actor.velocity.x);actor.previous_body_heading=actor.body_heading
  actor.body_heading=move_toward(actor.body_heading,0 if actor.facing>0 else PI,delta*PI/actor.TURN_TIME)
 if actor.shows_boots:
  actor.remember_foot_pose()
  actor.update_airborne_boots(delta)
 actor.ground_speed=0;actor.motor=0;actor.jump_buffer=0
 actor.previous_roll_angle=actor.roll_angle
 if actor.rolling:actor.roll_angle+=delta*1.7*signf(flight.to.x-flight.from.x+0.01)
 if t>=1:
  if not skilled:actor.position=flight.to-Vector2(0,1)
  actor.velocity=Vector2(0,45.0 if skilled else 0.0);actor.windborne=false
  actor.collision_mask=actor.terrain_mask;actor.feet_ready=false;actor.landing_pulse=0.18
  if skilled and not valid_landing(actor,flight.to):
   flights.erase(actor.identity);app.fail_room(actor.identity,"landing");return
  cooldown[actor.identity]=0.4;flights.erase(actor.identity)

func valid_landing(actor,target:Vector2)->bool:
 var surfaces=app.room.surfaces+world.route_rects()
 if target.y>=1390:surfaces.append(Rect2(0,1400,863,65))
 for rect in surfaces:
  if absf(rect.position.y-target.y)>12 or target.x<rect.position.x or target.x>rect.end.x:continue
  if actor.position.x>rect.position.x-actor.half_width+8 and actor.position.x<rect.end.x+actor.half_width-8:return true
 return false

func flight_wind(flight:Dictionary)->float:
 var direction=1.0 if flight.to.x<250 else -1.0 if flight.to.x>610 else signf(flight.to.x-flight.from.x)
 if direction==0:direction=1.0
 return direction*(130.0+minf(35.0,float(app.level-10)*.32))

func steer_input(actor)->float:
 if not app.room.get("flight_skill",false) or not flights.has(actor.identity):return 0.0
 var flight=flights[actor.identity]
 var t=clampf(flight.age/flight.duration,0,1)
 var error=float(flight.get("offset",0))+flight_wind(flight)*t
 return -signf(error) if absf(error)>2 else 0.0

func apply_shared(states:Array,power:Array):
 for i in range(mini(power.size(),flower_power.size())):flower_power[i]=int(power[i])
 for i in range(mini(states.size(),thorn_states.size())):
  var open=int(states[i])>0
  # A late packet may never create a wall through the locally controlled body.
  for actor in app.actors:
   if thorn_states[i]>0 and not actor.network_remote and occupied(actor,app.room.brambles[i].rect):open=true
  thorn_states[i]=1 if open else 0;thorn_bodies[i].collision_layer=0 if open else 1

func occupied(actor,rect:Rect2)->bool:
 return rect.grow(12).intersects(Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height)))

func update(delta:float,authoritative:bool):
 for i in range(2):cooldown[i]=maxf(0,cooldown[i]-delta)
 if authoritative:
  for i in range(flower_power.size()):
   var mask=0
   for actor in app.actors:
    for pad in app.room.flowers[i].pads:
     if world.on_pad(actor,pad):mask|=1<<actor.identity
   for pad in app.room.flowers[i].pads:
    if world.toys.crate_on(pad)>=0:mask|=1<<2
   if app.room.flowers[i].get("latch",false):
    if flower_power[i]==3:
     mask=3
    elif mask>0:
     for actor in app.actors:
      if (mask & (1<<actor.identity))==0 and actor.position.distance_to(app.room.flowers[i].b)<55 and actor.grounded():
       mask=3
       app.play_sound("seed")
       app.toast("Flower rooted! Your friend can follow.")
       break
   flower_power[i]=mask
  var states=[]
  for thorn in app.room.get("brambles",[]):
   var clock=world.hazards.hazard_clock(int(thorn.get("after",-1)))
   var phase=fposmod(clock+thorn.phase,thorn.period)
   var open=clock<0 or phase<thorn.opening or app.collected_keys.has(int(thorn.get("until",-1)))
   if thorn_states[states.size()]>0:
    for actor in app.actors:
     if occupied(actor,thorn.rect):open=true
   states.append(1 if open else 0)
  apply_shared(states,flower_power)
 if app.room.get("expert",false):
  for i in range(thorn_states.size()):
   if thorn_states[i]>0:continue
   var rect:Rect2=app.room.brambles[i].rect
   for actor in app.actors:
    if actor.network_remote or actor.windborne or not actor.grounded() or absf(actor.motor)<.2:continue
    var body=Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height))
    if body.grow(4).intersects(rect) and actor.motor*(rect.get_center().x-actor.position.x)>0:
     world.hazards.hit(actor,"thorns");return
 for i in range(thorn_visuals.size()):thorn_visuals[i]=move_toward(thorn_visuals[i],float(thorn_states[i]),delta*5)
 var ready=app.gate_open and app.collected_keys.size()==app.room.keys.size() and world.links_ready()
 exit_bloom=move_toward(exit_bloom,1.0 if ready else 0.0,delta*1.6)

func hint(actor)->String:
 var entry=flower_at(actor)
 if entry.is_empty():return ""
 if not can_ride(actor,entry):return "Ask your partner to stand on the blue leaf to open this flower."
 return "Tap the flower button to RIDE. JUMP stays a jump." if not entry.reverse else "Flower button: return to the other bloom."

func flower(point:Vector2,tint:Color,ready:bool,index:int,returning:bool):
 var time=0.0 if app.progress.reduced_motion else app.elapsed
 var breath=sin(time*2+index)*1.4 if ready else 0.0
 Art.TextureArt.prop(world,2,Rect2(point+Vector2(-60,-23-breath),Vector2(120,62+breath)),Color.WHITE if ready else Color(0.82,0.87,0.82))
 Art.number_in_stone(world,point+Vector2(0,24),index,tint)
 if ready and not app.progress.reduced_motion:
  for j in range(4):
   var u=fposmod(time*0.45+j/4.0,1.0);var pos=point+Vector2(sin(u*TAU+j)*23,-18-u*60)
   world.draw_circle(pos,2.5,Color(tint,0.7*(1-u)))

func draw():
 var time=0.0 if app.progress.reduced_motion else app.elapsed
 var painted={}
 for i in range(app.room.get("flowers",[]).size()):
  var f=app.room.flowers[i];var tint=[Color("79b9bf"),Color("b49ace"),Color("e5ac79")][i%3]
  var active=f.pads.is_empty() or flower_power[i]>0
  for j in range(12):
   var t=(j+0.5)/12.0;var at=f.a.lerp(f.b,t)-Vector2(0,sin(t*PI)*90+30)
   world.draw_circle(at,2,Color(tint,0.23))
  if not painted.has(f.a):
   flower(f.a,tint,active,i,false);painted[f.a]=true
  if not painted.has(f.b) and not app.room.flowers.any(func(other):return other.a.distance_to(f.b)<5):
   flower(f.b,tint,true,i,true);painted[f.b]=true
  for pad in f.pads:
   world.pad_art(pad,flower_power[i]>0)
   Art.number_in_stone(world,pad.get_center()+Vector2(0,13),i,tint)
 for i in range(thorn_bodies.size()):
  var thorn=app.room.brambles[i];var rect=thorn.rect;var open=thorn_visuals[i]
  Art.gate(world,rect,open)
  var at=Vector2(rect.get_center().x,rect.position.y-25)
  Art.TextureArt.detail(world,7,Rect2(at-Vector2(26,20),Vector2(52,40)),Color(0.83,1,0.87) if thorn_states[i]>0 else Color.WHITE)
  var phase=fposmod(maxf(0,world.hazards.hazard_clock(int(thorn.get("after",-1))))+thorn.phase,thorn.period)
  var fraction=phase/thorn.opening if phase<thorn.opening else (phase-thorn.opening)/(thorn.period-thorn.opening)
  world.draw_arc(at,23,-PI/2,-PI/2+TAU*(1-fraction),32,Color("b3d69c") if thorn_states[i]>0 else Color("e0bd71"),2,true)
 if app.room.get("flight_skill",false):
  for id in flights:
   var f=flights[id];var target=f.to
   var error=float(f.get("offset",0))+flight_wind(f)
   var tint=Color("b6dc9a") if absf(error)<30 else Color("edc06b")
   Art.pressure_pad(world,Rect2(target-Vector2(44,25),Vector2(88,50)),absf(error)<30,"")
   Art.TextureArt.detail(world,6,Rect2(target+Vector2(-12,-50),Vector2(24,34)),tint)
 # Sparse fireflies follow flight arcs; bounded counts keep phones inexpensive.
 for actor in app.actors:
  if actor.windborne or (not actor.grounded() and absf(actor.velocity.y)>700):
   for n in range(5):
    var at=actor.position+Vector2(sin(time*5+n)*15,18+n*13)
    world.draw_circle(at,3-n*0.35,Color(0.95,0.85,0.50,0.5-n*0.07))

func draw_exit():
 var center=Vector2(app.room.home.get_center().x,app.room.get("home_y",1400.0)-114)
 var time=0.0 if app.progress.reduced_motion else app.elapsed
 if exit_bloom>0.01:
  for i in range(3):
   var angle=PI+float(i)/2*PI;var pos=center+Vector2(cos(angle)*91,sin(angle)*103)
   Art.TextureArt.detail(world,8,Rect2(pos-Vector2(32,21),Vector2(64,42)),Color(1,1,1,exit_bloom))
 if exit_bloom>0.1 and not app.progress.reduced_motion:
  for i in range(9):
   var u=fposmod(time*0.28+i/9.0,1);var at=center+Vector2(sin(i*2.4+u*3)*85,110-u*250)
   world.draw_circle(at,2.5,Color(1,0.84,0.38,exit_bloom*(1-u)*0.6))
