extends RefCounted
## Seed-circuit locks use actual grounded partner bodies and puzzle state.
const Art=preload("res://scripts/garden_textures.gd")
const Sculpt=preload("res://scripts/garden_sculpted.gd")
var world
var app
var locks={}
var charge={}
var announced={}

func build(owner):
 world=owner;app=world.app;locks=app.room.get("seed_locks",{})
 for key in locks:charge[int(key)]=0.0
func rules(index:int)->Dictionary:return locks.get(str(index),locks.get(index,{}))
func prerequisites(index:int)->bool:
 var rule=rules(index)
 for key in rule.get("seeds",[]):
  if not app.collected_keys.has(int(key)):return false
 for link in rule.get("links",[]):
  if (int(world.link_states[int(link)])&2)==0:return false
 if rule.has("bloom") and world.toys.bloom_state!=int(rule.bloom):return false
 if rule.has("dock"):
  var c=int(rule.dock)
  if c>=world.toys.crates.size() or not world.toys.crates[c].get("docked",false):return false
 if rule.has("crate_at"):
  var target=rule.crate_at;var c=world.toys.crates[int(target[0])]
  if c.pos.distance_to(Vector2(target[1],target[2]))>20 or absf(c.vy)>1:return false
 return true
func pad(index:int)->Rect2:
 var rule=rules(index)
 if not rule.has("pad"):return Rect2()
 return Rect2(Vector2(rule.pad[0]-43,rule.pad[1]-25),Vector2(86,50))
func held(index:int)->bool:
 var rule=rules(index);var rect=pad(index)
 if not rect.has_area():return true
 var actor=app.actors[int(rule.partner)]
 if rule.has("pad_boots") and actor.shows_boots!=bool(rule.pad_boots):return false
 return world.on_pad(actor,rect)
func available(index:int)->bool:
 var rule=rules(index)
 if rule.is_empty():return true
 if not prerequisites(index):return false
 var actor=app.actors[app.room.key_owners[index]]
 if rule.has("boots") and actor.shows_boots!=bool(rule.boots):return false
 return not rule.has("pad") or (held(index) and float(charge.get(index,0))>=.999)
func update(delta:float,authoritative:bool):
 if not authoritative:return
 for raw in locks:
  var index=int(raw)
  if app.collected_keys.has(index):continue
  var rule=rules(index);var powered=prerequisites(index) and held(index)
  var speed=1.0/maxf(.1,float(rule.get("hold",.35))) if powered else -5.0
  charge[index]=clampf(float(charge[index])+delta*speed,0,1)
  if charge[index]>=1 and not announced.has(index):
   announced[index]=true;world.delight.burst(app.room.keys[index],5)
   if rule.has("pad"):world.delight.wisp(pad(index).get_center()-Vector2(0,20),app.room.keys[index])
func shared_state()->Dictionary:
 var values=[]
 for i in range(app.room.keys.size()):values.append(float(charge.get(i,0)))
 var triggers=[]
 for i in range(app.room.keys.size()):triggers.append(float(world.hazards.trigger_times.get(i,-1)))
 return {"charge":values,"floor_at":world.hazards.floor_wake_at,"triggers":triggers}
func apply_shared(data:Dictionary):
 var values=data.get("charge",[])
 for i in range(mini(values.size(),app.room.keys.size())):charge[i]=clampf(float(values[i]),0,1)
 if data.has("floor_at"):world.hazards.floor_wake_at=float(data.floor_at)
 var triggers=data.get("triggers",[])
 for i in range(mini(triggers.size(),app.room.keys.size())):
  if float(triggers[i])>=0:world.hazards.trigger_times[i]=float(triggers[i])
func all_pads()->Array:
 var result=[]
 for key in locks:
  var rect=pad(int(key))
  if rect.has_area():result.append(rect)
 return result
func explanation(index:int)->String:
 var rule=rules(index)
 if not prerequisites(index):return "Wake the earlier seed pods to open this one."
 if rule.has("boots") and app.actors[app.room.key_owners[index]].shows_boots!=bool(rule.boots):
  return "This pod needs the boots." if rule.boots else "This pod needs a barefoot friend."
 if rule.has("pad") and not available(index):return "%s must hold this pod's matching leaf plate."%("Mint" if int(rule.partner)==0 else "Coral")
 return "The seed pod is awake."
func draw(canvas:Node2D):
 var painted=[]
 for raw in locks:
  var index=int(raw)
  if app.collected_keys.has(index):continue
  var rule=rules(index);var target:Vector2=app.room.keys[index]
  var ready=available(index);var enabled=prerequisites(index);var rect=pad(index)
  if rect.has_area() and enabled and not painted.any(func(p):return p.distance_to(rect.get_center())<20):
   painted.append(rect.get_center());Sculpt.pressure_pad(canvas,rect,held(index),"")
   var at=rect.get_center()-Vector2(0,12)
   Art.detail(canvas,4 if int(rule.partner)==0 else 5,Rect2(at-Vector2(10,29),Vector2(20,30)))
   var friend=app.actors[int(rule.partner)]
   if friend.position.distance_to(rect.get_center())<160:
    var from=rect.get_center()-Vector2(0,20)
    for n in range(1,17):
     var t=float(n)/17;var p=from.lerp(target,t)-Vector2(0,sin(t*PI)*55)
     canvas.draw_circle(p,2.1,Color("92bb78") if held(index) else Color(.45,.60,.43,.42))
  if not ready:
   var tint=Color("aaca9a") if app.room.key_owners[index]==0 else Color("e5aa92")
   if not enabled:tint=tint.darkened(.2)
   for side in [-1,1]:
    canvas.draw_set_transform(target+Vector2(side*12,10),side*.38,Vector2.ONE)
    Art.detail(canvas,6,Rect2(-13,-25,26,45),tint)
   canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
  Sculpt.number_in_stone(canvas,target+Vector2(0,33),index,Color("e6d4a3"))
