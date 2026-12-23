extends RefCounted
## Cosmetic reactions only. No timers, collision shapes, velocity or ownership
## are changed here; both phones keep the same authoritative puzzle state.
const STAR=preload("res://assets/icons/star.png")
const Outcome=preload("res://scripts/room_outcome.gd")
var world
var app
var particles=[]
var wisps=[]
var close_calls={}
var cooldown=[0.0,0.0]
var was_flying=[false,false]
var known_keys={}
var known_links=[]
var was_open=false
var door_glow=0.0
var scan_left=0.0
var near_misses=0
var known_bloom=0
var known_docks={}

func build(owner):
 world=owner;app=world.app
 known_links=world.link_states.duplicate()
 known_bloom=world.toys.bloom_state

func burst(at:Vector2,count:int=7):
 if app.progress.reduced_motion:return
 for i in range(count):
  var angle=-PI*.92+float(i)/maxi(1,count-1)*PI*.84
  particles.append({"at":at,"v":Vector2.from_angle(angle)*(65+i%3*24),"age":0.0,"life":.66+i%2*.16,"angle":i*.65,"spin":(-1 if i%2==0 else 1)*1.6,"size":13+i%3*3})
 if particles.size()>48:particles=particles.slice(particles.size()-48)

func wisp(from:Vector2,to:Vector2):
 if app.progress.reduced_motion:return
 wisps.append({"from":from,"to":to,"age":0.0,"life":.72})
 if wisps.size()>5:wisps.pop_front()

func key_event(actor,index:int):
 if known_keys.has(index):return
 known_keys[index]=true
 actor.react("joy",.62)
 var at:Vector2=app.room.keys[index]
 burst(at)
 if known_keys.size()==app.room.keys.size():
  for friend in app.actors:friend.react("wonder",.8)
  wisp(at,Vector2(app.room.home.get_center().x,app.room.get("home_y",1400.0)-135))

func close_call(actor):
 var id=actor.identity
 if cooldown[id]>0:return
 cooldown[id]=3.0;near_misses+=1
 actor.react("close",.48)
 burst(actor.position-Vector2(0,actor.body_height+12),4)
 if actor.locally_controlled:app.play_sound("leaf")

func update(delta:float):
 if app.screen not in ["play","reunion"]:return
 for id in range(2):cooldown[id]=maxf(0,cooldown[id]-delta)
 door_glow=maxf(0,door_glow-delta)
 for p in particles:p.age+=delta;p.v.y+=165*delta;p.at+=p.v*delta;p.angle+=p.spin*delta
 particles=particles.filter(func(p):return p.age<p.life)
 for w in wisps:w.age+=delta
 wisps=wisps.filter(func(w):return w.age<w.life)
 if app.progress.reduced_motion:particles.clear();wisps.clear()
 for i in app.collected_keys:
  if not known_keys.has(i):key_event(app.actors[app.room.key_owners[i]],i)
 if app.gate_open and not was_open:
  door_glow=1.25
  for actor in app.actors:actor.react("joy",.66)
 was_open=app.gate_open
 if known_bloom!=world.toys.bloom_state:
  known_bloom=world.toys.bloom_state
  if not world.toys.bells.is_empty():
   var bell=world.toys.bells[0].at-Vector2(0,50)
   for b in world.toys.bloom_sets[known_bloom]:wisp(bell,b.rect.get_center())
 for i in range(world.toys.crates.size()):
  var c=world.toys.crates[i]
  if c.get("docked",false) and not known_docks.has(i):
   known_docks[i]=true;burst(c.pos-Vector2(0,72),5)
   for actor in app.actors:
    if actor.position.distance_to(c.pos)<170:actor.react("joy",.5)
 for i in range(world.link_states.size()):
  if (int(world.link_states[i])&2)!=0 and (int(known_links[i])&2)==0:
   var link=app.room.links[i]
   wisp(link.pad.get_center()-Vector2(0,20),link.goal.get_center())
   burst(link.goal.get_center()-Vector2(0,35),5)
   for actor in app.actors:actor.react("joy",.52)
  known_links[i]=world.link_states[i]
 for actor in app.actors:
  var id=actor.identity
  if actor.windborne and not was_flying[id]:
   actor.react("wonder",1.1)
   app.actors[1-id].react("joy",.6)
   burst(actor.position-Vector2(0,actor.body_height*.45),5)
  was_flying[id]=actor.windborne
 scan_left-=delta
 if scan_left>0 or app.screen!="play":return
 scan_left=.04
 for actor in app.actors:
  if cooldown[actor.identity]>0:continue
  for i in range(world.hazards.acorns.size()):
   var a=world.hazards.acorns[i];var phase=world.hazards.acorn_phase(a,app.run_seconds)
   var key="a%d:%d"%[i,actor.identity]
   if world.hazards.acorn_falling(a,phase) and absf(actor.position.x-a.x)<105 and actor.position.y>a.top-15 and actor.position.y<a.land+35:
    close_calls[key]={"age":0.0,"at":a.x}
  for i in range(world.hazards.beetles.size()):
   var b=world.hazards.beetles[i];var key="b%d:%d"%[i,actor.identity]
   if absf(actor.position.x-b.x)<85 and actor.position.y<b.y-52 and actor.position.y>b.y-260:
    close_calls[key]={"age":0.0,"at":b.x}
  for key in close_calls.keys():
   if not key.ends_with(":"+str(actor.identity)):continue
   var event=close_calls[key];event.age+=.04
   if event.age>.8:close_calls.erase(key)
   elif actor.grounded() and absf(actor.position.x-event.at)>75:
    close_call(actor);close_calls.erase(key)

func draw(canvas:CanvasItem):
 if app.progress.reduced_motion:return
 if door_glow>0:
  var at=Vector2(app.room.home.get_center().x,app.room.get("home_y",1400.0)-130)
  Outcome.glow(canvas,at,Vector2(235,290)*(1.0+(1.25-door_glow)*.1),Color(1,.84,.4,door_glow*.23))
 for p in particles:
  var fade=1-p.age/p.life
  var size=p.size*(.6+.4*sin(minf(p.age/.12,1)*PI/2))
  canvas.draw_set_transform(p.at,p.angle,Vector2.ONE)
  canvas.draw_texture_rect(STAR,Rect2(-size/2,-size/2,size,size),false,Color(1,1,1,fade))
 canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
 for w in wisps:
  var t=clampf(w.age/w.life,0,1)
  for n in range(4):
   var u=clampf(t-n*.045,0,1)
   var at=w.from.lerp(w.to,u)-Vector2(0,sin(u*PI)*85)
   var size=17.0-n*3
   canvas.draw_texture_rect(STAR,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size),false,Color(1,1,1,(1-t)*(.8-n*.13)))
