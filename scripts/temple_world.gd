extends Node2D
## Real collision geometry and matching presentation, independent of menu artwork.
var app
var ferry_departed=false
var ferry_wait=0.7
var lift_wait=0.0
var playful=preload("res://scripts/playful_garden.gd").new()
var hazards=preload("res://scripts/garden_hazards.gd").new()
var toys=preload("res://scripts/garden_toys.gd").new()
var trails=preload("res://scripts/trails.gd").new()
var delight=preload("res://scripts/garden_delight.gd").new()
var seals=preload("res://scripts/garden_seals.gd").new()
var lift_body: AnimatableBody2D
var lift_position=0.0
var lift_arrived=false
var lift_riders=[]
var lift_active=false
var lift_phase=0.0
var lift_direction=-1
var carry_query=PhysicsTestMotionParameters2D.new()
var ferry_body: AnimatableBody2D
var ferry_direction=1.0
var ferry_riders=[]
var home_grace=[0.0,0.0]
var home_message=""
var spring_timers=[]
var spring_pulses=[]
var link_bodies=[]
var link_states=[]
var link_visuals=[]
var bridge_entrants=[]
var bridge_crossers=[]
var painted_pads:Array[Vector2]=[]
var stone:Texture2D
var door_art=preload("res://assets/game/temple-door-v09.png")
var gate_art:Texture2D
const GardenMechanisms=preload("res://scripts/garden_sculpted.gd")
const TextureArt=preload("res://scripts/garden_textures.gd")
func build():
 var room=app.room
 if not room.has("place"):stone=load("res://assets/game/temple-platform-v09.png")
 if not room.get("door_lock",false):gate_art=load("res://assets/game/garden-gate-v08.png")
 var bg=Sprite2D.new();bg.texture=TextureArt.backdrop(room.get("place",0),true) if room.has("place") else load("res://assets/game/temple-background-v09.png");bg.centered=false
 bg.scale=Vector2(863,1823 if room.has("place") else 1465)/Vector2(bg.texture.get_size());bg.z_index=-3
 var mat=ShaderMaterial.new();mat.shader=load("res://scripts/room_theme.gdshader");bg.material=mat;add_child(bg);app.theme_backdrop=bg
 if not room.has("place"):
  var footer=Sprite2D.new();footer.texture=TextureArt.backdrop(posmod(room.get("biome",0),4),true);footer.centered=false
  footer.scale=Vector2(863,1823)/footer.texture.get_size();footer.z_index=-4;footer.material=mat;add_child(footer)
 var stage=preload("res://scripts/temple_stage.gd").new();stage.world=self;stage.z_index=-2;add_child(stage)
 app.make_solid(Rect2(0,1400,863,65))
 for rect in room.surfaces:
  var surface=app.make_solid(rect)
  # Land from above; jumping into a platform's underside must not cancel a hop.
  # Low tunnel lintels remain solid: Coral fits below; booted Mint goes above.
  if not rect in room.ceilings:
   surface.get_child(0).one_way_collision=true
   surface.get_child(0).one_way_collision_margin=10
 app.make_solid(Rect2(-80,-200,80,1665));app.make_solid(Rect2(863,-200,80,1665))
 app.gate=null
 if not room.ferry.is_empty():
  ferry_body=AnimatableBody2D.new();ferry_body.sync_to_physics=false;ferry_body.collision_layer=1;ferry_body.collision_mask=2
  var shape=CollisionShape2D.new();var box=RectangleShape2D.new();box.size=room.ferry.rect.size
  shape.shape=box;shape.position=box.size/2;shape.one_way_collision=true;shape.one_way_collision_margin=10;ferry_body.add_child(shape)
  ferry_body.position=room.ferry.rect.position;add_child(ferry_body)
 if room.gate.has_area():
  app.gate=app.make_solid(room.gate)
  if room.get("door_lock",false):app.gate.collision_layer=0
 if not room.lift.is_empty():
  lift_body=AnimatableBody2D.new();lift_body.sync_to_physics=false;lift_body.collision_layer=1;lift_body.collision_mask=2
  var shape=CollisionShape2D.new();var box=RectangleShape2D.new();box.size=room.lift.rect.size
  shape.shape=box;shape.position=box.size/2;shape.one_way_collision=true;shape.one_way_collision_margin=10;lift_body.add_child(shape)
  lift_body.position=room.lift.rect.position;lift_position=lift_body.position.y;add_child(lift_body)
  if room.lift.get("mode","")=="balance":
   lift_position=(room.lift.rect.position.y+room.lift.top)/2.0;lift_body.position.y=lift_position
   ferry_body.position.y=lift_position
 for link in room.get("links",[]):
  var body
  if link.kind=="bell":
   body=StaticBody2D.new();body.collision_layer=0;add_child(body)
  else:body=app.make_solid(link.rect)
  if link.kind=="bridge":body.get_child(0).one_way_collision=true;body.collision_layer=0
  link_bodies.append(body);link_states.append(0);link_visuals.append(0.0)
  bridge_entrants.append({});bridge_crossers.append({})
 app.actors=[]
 for i in range(2):
  var a=app.Friend.new();a.identity=i;a.wearer=i==app.boots_owner;a.unit=room.scale;a.pace=1.65;a.jump_enabled=true
  if app.coop and app.coop.active:a.locally_controlled=i==app.coop.local_character;a.network_remote=i!=app.coop.local_character
  else:a.locally_controlled=true # Releasing solo control brakes the parked friend.
  a.art=app.atlas;a.blink_art=app.blink_atlas;a.relief_art=app.relief_atlas;a.alert_art=app.alert_atlas
  a.reduced_motion=app.progress.reduced_motion;a.position=room.mint if i==0 else room.coral;a.z_index=3
  a.platform_floor_layers=0 # lift displacement is applied once, with an obstruction check.
  add_child(a);app.actors.append(a)
 for spring in room.springs:spring_timers.append(0.0);spring_pulses.append(0.0)
 var hud=load("res://scripts/temple_hud.gd").new();hud.app=app;hud.z_index=30;add_child(hud)
 playful.build(self)
 hazards.build(self)
 toys.build(self)
 delight.build(self)
 seals.build(self)
 app.apply_cosmetics();reset_physics_interpolation()
func _process(_delta):
 if not visible:return
 if app:delight.update(_delta)
 if app and app.screen=="reunion":playful.exit_bloom=1.0
 queue_redraw()
## Surfaces the route driver may stand on: hazards plus toys.
func route_rects()->Array:
 return hazards.solid_rects()+toys.solid_rects()
func on_pad(actor,rect: Rect2)->bool:
 return actor.grounded() and absf(actor.position.x-rect.get_center().x)<rect.size.x*0.42 and absf(actor.position.y-rect.get_center().y)<15
func links_ready()->bool:
 return link_states.all(func(state):return (int(state)&2)>0)
func link_available(index:int)->bool:
 for prerequisite in app.room.links[index].get("requires",[]):
  if int(prerequisite)<0 or int(prerequisite)>=link_states.size() or (int(link_states[int(prerequisite)])&2)==0:return false
 return true
func apply_links(states: Array):
 for i in range(mini(states.size(),link_states.size())):
  link_states[i]=int(states[i])
  var active=(int(states[i])&1)>0
  var kind=app.room.links[i].kind
  if kind!="bridge":link_bodies[i].collision_layer=1 if kind=="vine" and not active else 0
func update_links(delta: float):
 var states=link_states.duplicate()
 for i in range(states.size()):
  var link=app.room.links[i];var held=[];var solved=(int(states[i])&2)>0
  for actor in app.actors:
   if on_pad(actor,link.pad):held.append(actor.identity)
  if toys.crate_on(link.pad)>=0:held.append(9)
  var active=solved or (link_available(i) and not held.is_empty())
  if link.kind=="bridge" and app.room.get("campaign_door",false):
   active=update_bridge(i,link,active,held)
  if not solved and active:
   for actor in app.actors:
    var crossed=link.kind!="bridge" or not app.room.get("campaign_door",false) or (not held.is_empty() and bridge_crossers[i].has(actor.identity))
    if crossed and not actor.identity in held and actor.grounded() and link.goal.has_point(actor.position-Vector2(0,10)):
     solved=true;active=true;app.play_sound("seed");app.toast("Bell %d answered. Trade jobs for the next one."%(i+1) if app.room.get("relay",false) else "Path opened! Now help your friend across.")
  if not active and link.kind=="vine":
   # A released button never closes solid geometry through a passing friend.
   for actor in app.actors:
    if link.rect.intersects(Rect2(actor.position-Vector2(actor.half_width,actor.body_height),Vector2(actor.half_width*2,actor.body_height))):active=true
  states[i]=(1 if active else 0)|(2 if solved else 0)
 apply_links(states)
 animate_links(delta)
func update_bridge(index:int,link:Dictionary,active:bool,held:Array)->bool:
 var deck:Rect2=link.rect
 var exit_right=link.goal.get_center().x>deck.get_center().x
 var occupied=false
 for actor in app.actors:
  var at:Vector2=actor.position
  if not actor.grounded() or absf(at.y-deck.position.y)>13:continue
  var on_deck=link_bodies[index].collision_layer!=0 and at.x>deck.position.x-6 and at.x<deck.end.x+6
  if on_deck:
   occupied=true
   if not held.is_empty() and bridge_entrants[index].has(actor.identity) and absf(at.x-deck.get_center().x)<deck.size.x*0.32:
    bridge_crossers[index][actor.identity]=true
  elif (at.x<=deck.position.x if exit_right else at.x>=deck.end.x):
   bridge_entrants[index][actor.identity]=true
  elif not bridge_crossers[index].has(actor.identity) and (at.x>deck.end.x+20 if exit_right else at.x<deck.position.x-20):
   # Reached the far bank without walking the deck: that does not count.
   bridge_entrants[index].erase(actor.identity)
 return active or occupied
func animate_links(delta: float):
 for i in range(link_states.size()):
  var active=(int(link_states[i])&1)>0
  var previous=link_visuals[i]
  link_visuals[i]=move_toward(previous,1.0 if active else 0.0,delta*(12.0 if app.progress.reduced_motion else 2.85))
  if app.room.links[i].kind=="bridge":
   link_bodies[i].collision_layer=1 if active and link_visuals[i]>=0.985 else 0
func carry(rider,displacement: Vector2,deck: Rect2):
 if rider.network_remote or displacement.is_zero_approx():return
 rider.position+=displacement
 rider.carry_foot_contacts(Rect2(to_global(deck.position),deck.size),displacement)
func platform_riders(rect: Rect2)->Array:
 var riders=[]
 for actor in app.actors:
  # Each friend must stand on the actual deck; friends are never platforms.
  var edge_contact=actor.half_width*.35
  if actor.windborne or actor.drop_left>0 or actor.velocity.y<0 or absf(actor.position.y-rect.position.y)>=4 or actor.position.x<=rect.position.x-edge_contact or actor.position.x>=rect.end.x+edge_contact:continue
  var on_bank=false
  var horizontal_ferry=ferry_body!=null and rect.position==ferry_body.position and app.room.ferry.get("mode","")!="balance"
  # A returned lift must accept fresh passengers at its boarding station,
  # even though its last recorded direction is still downward.
  var leaving_lift_station=lift_body!=null and rect.position==lift_body.position and app.room.lift.get("mode","")!="balance" and absf(rect.position.y-app.room.lift.rect.position.y)>4 and (absf(rect.position.y-float(app.room.lift.top))<16 or lift_direction>0)
  if horizontal_ferry or leaving_lift_station:
   for bank in app.room.surfaces:
    if absf(actor.position.y-bank.position.y)<4 and actor.position.x>bank.position.x+8 and actor.position.x<bank.end.x-8:on_bank=true;break
  if not on_bank:riders.append(actor.identity)
 return riders
func align_deck_contacts():
 for body in [lift_body,ferry_body]:
  if body==null:continue
  var rect=Rect2(body.position,app.room.lift.rect.size if body==lift_body else app.room.ferry.rect.size)
  var deck=Rect2(body.global_position,rect.size)
  var contacts=platform_riders(rect)
  for id in contacts:
   var actor=app.actors[id]
   if not actor.network_remote and actor.grounded():
    # The collision server can report the previous deck transform by a few
    # pixels. Settle actual contact, bounded to the same four-pixel tolerance,
    # so walking ashore does not start beneath the bank's one-way surface.
    var correction=Vector2(0,rect.position.y-actor.position.y)
    if absf(correction.y)<4 and carry_is_clear(actor,correction,contacts):actor.position+=correction
    actor.align_deck_feet(deck)
func carry_is_clear(actor,movement: Vector2,riders: Array)->bool:
 var bodies: Array[RID]=[]
 for id in riders:bodies.append(app.actors[id].get_rid())
 carry_query.from=actor.global_transform;carry_query.motion=movement;carry_query.exclude_bodies=bodies
 return not PhysicsServer2D.body_test_motion(actor.get_rid(),carry_query)
func update_ferry(delta: float):
 if ferry_body==null:return
 if app.room.ferry.get("mode","")=="balance":return
 if app.room.get("challenge_rules",false) and app.room.ferry.get("mode","automatic")=="automatic" and ferry_wait>0:
  ferry_wait=maxf(0,ferry_wait-delta)
  return
 var r=app.room.ferry;var deck=Rect2(ferry_body.position,r.rect.size)
 ferry_riders=platform_riders(deck)
 var target=r.end_x if ferry_direction>0 else r.rect.position.x
 if r.get("mode","automatic")=="partner":
  # The far-bank operator pulls a friend's carriage. Releasing the wheel
  # always returns it to the boarding bank, including after a missed ride.
  var held=false
  for actor in app.actors:
   if actor.identity in ferry_riders:continue
   for pad in r.get("pads",[]):
    if on_pad(actor,pad):held=true
  for pad in r.get("pads",[]):
   if toys.crate_on(pad)>=0:held=true
  if r.get("await_rider",false):
   if not held:ferry_departed=false
   elif not ferry_riders.is_empty():ferry_departed=true
   target=r.end_x if held and ferry_departed else r.rect.position.x
  else:target=r.end_x if held else r.rect.position.x
  ferry_direction=signf(target-ferry_body.position.x)
 var next=move_toward(ferry_body.position.x,target,r.speed*delta);var movement=Vector2(next-ferry_body.position.x,0)
 ferry_body.position.x=next
 for id in ferry_riders:
  if carry_is_clear(app.actors[id],movement,ferry_riders):carry(app.actors[id],movement,deck)
 if absf(next-target)<0.1 and r.get("mode","automatic")=="automatic":
  ferry_direction*=-1
  if app.room.get("challenge_rules",false):ferry_wait=0.7
func on_mushroom(actor)->int:
 for i in range(app.room.springs.size()):
  var s=app.room.springs[i]
  if actor.grounded() and actor.position.x>s.position.x-8 and actor.position.x<s.end.x+8 and absf(actor.position.y-s.end.y)<20:return i
 return -1
func exit_reason()->String:
 if not links_ready():
  if app.room.get("relay",false):
   for i in range(link_states.size()):
    if (int(link_states[i])&2)==0:return "Bell %d / %d: hold its leaf for your friend."%[i+1,link_states.size()]
  return "Hold the linked switch while your friend crosses."
 if app.collected_keys.size()<app.room.keys.size():
  for i in range(app.room.keys.size()):
   if not app.collected_keys.has(i):return "Find %s's colored seed first."%("Mint" if app.room.key_owners[i]==0 else "Coral")
 if app.gate!=null and not app.gate_open:
  if app.room.get("split_finish",false):return "Boots to the upper leaf. Your friend holds the lower one."
  return "Hold both buttons together to unlock home."
 if app.home_count<2:return "One friend is waiting. Bring the other home."
 return "Both home!"
func update_lift(delta: float):
 if lift_body==null:return
 if app.room.lift.get("mode","")=="balance":update_balance(delta);return
 var r=app.room.lift;var deck=Rect2(lift_body.position,r.rect.size)
 var riders=platform_riders(deck);var holder=-1
 for actor in app.actors:
  for pad in r.pads:
   if on_pad(actor,pad):holder=actor.identity
 for pad in r.pads:
  if toys.crate_on(pad)>=0:holder=9
 var automatic=r.get("mode", "partner")=="automatic"
 if automatic and lift_wait>0:
  lift_wait=maxf(0,lift_wait-delta);lift_active=true;return
 var next=lift_position
 if automatic:
  # Continuous cosine travel slows naturally into each reversal, with no dwell
  # and no dependence on a rider, button, selected friend or reduced motion.
  lift_phase=fposmod(lift_phase+delta*2.0*r.get("speed",245.0)/(r.rect.position.y-r.top),TAU)
  next=lerpf(r.rect.position.y,r.top,(1.0-cos(lift_phase))*0.5)
  for stop in r.get("stops",[]):
   if (lift_position<float(stop) and next>=float(stop)) or (lift_position>float(stop) and next<=float(stop)):
    next=float(stop);lift_wait=0.7
    var station=acos(1.0-2.0*(r.rect.position.y-next)/(r.rect.position.y-r.top))
    lift_phase=station if lift_phase<PI else TAU-station
    break
  lift_active=true
 else:
  lift_active=not riders.is_empty() and holder>=0 and not holder in riders
  var top=absf(lift_position-r.top)<1
  if top and not riders.is_empty():lift_arrived=true
  if riders.is_empty():lift_arrived=false
  var target=r.top if lift_active or lift_arrived else r.rect.position.y
  next=move_toward(lift_position,target,210*delta)
 var displacement=Vector2(0,next-lift_position)
 # Never carry a friend's head through a ceiling.
 for id in riders:
  if displacement.y<0 and not carry_is_clear(app.actors[id],displacement,riders):
   displacement=Vector2.ZERO
   if automatic:lift_phase=TAU-lift_phase # reverse safely instead of trapping a rider.
   break
 if absf(displacement.y)>0.001:lift_direction=int(signf(displacement.y))
 lift_position+=displacement.y;lift_body.position.y=lift_position
 for id in riders:
  carry(app.actors[id],displacement,deck)
 lift_riders=riders
func update_balance(delta:float):
 var r=app.room.lift;var low=r.rect.position.y;var middle=(low+r.top)/2.0
 var lift_deck=Rect2(lift_body.position,r.rect.size)
 var ferry_deck=Rect2(ferry_body.position,app.room.ferry.rect.size)
 lift_riders=platform_riders(lift_deck)
 ferry_riders=platform_riders(ferry_deck)
 var paired=not lift_riders.is_empty() and not ferry_riders.is_empty()
 var target=middle
 if paired:target=low if app.boots_owner in lift_riders else r.top
 # An unoccupied side returns to the boarding floor, so missed rides recover.
 var motion=Vector2(0,move_toward(lift_position,target,170*delta)-lift_position)
 for id in lift_riders:
  if motion.y<0 and not carry_is_clear(app.actors[id],motion,lift_riders):motion=Vector2.ZERO
 for id in ferry_riders:
  if motion.y>0 and not carry_is_clear(app.actors[id],-motion,ferry_riders):motion=Vector2.ZERO
 lift_position+=motion.y;lift_body.position.y=lift_position;ferry_body.position.y=low+r.top-lift_position
 lift_direction=int(signf(motion.y)) if absf(motion.y)>0.001 else lift_direction;lift_active=paired
 for id in lift_riders:carry(app.actors[id],motion,lift_deck)
 for id in ferry_riders:carry(app.actors[id],-motion,ferry_deck)
func step(delta: float):
 if app.coop and app.coop.active:step_online(delta);return
 var room=app.room
 app.run_seconds+=delta;app.transfer_left=maxf(0,app.transfer_left-delta)
 if app.pass_requested:
  app.pass_requested=false
  if app.bot:app.bot.player_pass()
  else:app.try_pass()
 var direction=app.key_direction
 for id in app.pointer_ids.values():
  if id=="left":direction-=1
  elif id=="right":direction+=1
 direction=clampf(direction,-1,1)
 var walker=app.actors[app.solo_controlled];var roller=app.actors[1-app.solo_controlled]
 if app.bot:app.bot.step()
 apply_character_input(walker,direction,app.jump_requested,app.drop_requested,app.ride_requested)
 app.jump_requested=false;app.drop_requested=false;app.ride_requested=false
 if app.bot:
  var input=app.bot.navigator
  apply_character_input(roller,input.direction_input,input.jump_requested,input.drop_requested,input.ride_requested)
 else:roller.motor=0
 update_lift(delta)
 update_ferry(delta)
 update_links(delta)
 playful.update(delta,true)
 playful.step_actor(roller,delta);playful.step_actor(walker,delta)
 toys.update(delta,true)
 align_deck_contacts()
 hazards.update(delta)
 seals.update(delta,not app.coop.active or app.coop.is_host())
 trails.update(app.actors,delta,app.progress.reduced_motion,app.run_seconds)
 if app.screen!="play":return
 for i in range(room.springs.size()):
  spring_timers[i]=maxf(0,spring_timers[i]-delta);spring_pulses[i]=maxf(0,spring_pulses[i]-delta)
 finish_step(delta)

func apply_character_input(actor,direction:float,jump:bool,drop:bool,ride:bool):
 if drop:actor.drop_through()
 elif ride:
  if not toys.request_bell(actor):playful.request_ride(actor)
 if not drop and jump and not actor.windborne:
  if not hazards.request_bounce(actor) and actor.shows_boots:actor.jump_buffer=0.20
 actor.jump_speed=740
 var mushroom=on_mushroom(actor)
 if mushroom>=0 and actor.jump_buffer>0:
  actor.jump_speed=1250;spring_pulses[mushroom]=0.35;app.play_sound("bounce")
 actor.motor=hazards.seed_drag(actor,direction)

func step_online(delta: float):
 app.run_seconds+=delta;app.transfer_left=maxf(0,app.transfer_left-delta)
 if app.pass_requested:app.pass_requested=false;app.try_pass()
 var local=app.actors[app.coop.local_character]
 var direction=app.key_direction
 for id in app.pointer_ids.values():
  if id=="left":direction-=1
  elif id=="right":direction+=1
 apply_character_input(local,clampf(direction,-1,1),app.jump_requested,app.drop_requested,app.ride_requested)
 app.jump_requested=false;app.drop_requested=false;app.ride_requested=false
 if app.coop.is_host():update_lift(delta);update_ferry(delta);update_links(delta)
 else:app.coop.follow_platforms(delta);animate_links(delta)
 playful.update(delta,app.coop.is_host())
 for actor in app.actors:
  if not actor.network_remote:playful.step_actor(actor,delta)
 toys.update(delta,app.coop.is_host())
 hazards.update(delta)
 seals.update(delta,not app.coop.active or app.coop.is_host())
 trails.update(app.actors,delta,app.progress.reduced_motion,app.run_seconds)
 if app.screen!="play":return
 if not app.coop.is_host() and not local.windborne:app.coop.settle_local_support()
 align_deck_contacts()
 local.at_home=local.grounded() and in_home(local)
 for i in range(spring_pulses.size()):
  spring_timers[i]=maxf(0,spring_timers[i]-delta);spring_pulses[i]=maxf(0,spring_pulses[i]-delta)
 if app.coop.is_host():finish_step(delta)
 elif local.position.y>1490:app.fail_room(local.identity,"fall")
 app.coop.after_step(delta)

func in_home(actor)->bool:
 var home=app.room.home;var floor_y=app.room.get("home_y",1400.0)
 if app.room.get("campaign_door",false):
  return app.gate_open and app.gate_visual>=0.88 and absf(actor.position.y-floor_y)<18 and absf(actor.position.x-home.get_center().x)<57
 return absf(actor.position.y-floor_y)<18 and actor.position.x>=home.position.x+8 and actor.position.x<=home.end.x-8

func finish_step(delta: float):
 var room=app.room
 app.update_gate(delta);app.collect_trail();app.collect_keys()
 for burst in app.leaf_bursts:burst.age+=delta
 app.leaf_bursts=app.leaf_bursts.filter(func(b):return b.age<0.55)
 app.blocked_reason=app.standing_obstacle(app.actors[1-app.boots_owner]);app.pass_blocked=not app.blocked_reason.is_empty()
 app.home_count=0
 for actor in app.actors:
  if actor.position.y>1490:
   app.fail_room(actor.identity,"fall")
   return
  var inside=in_home(actor)
  home_grace[actor.identity]=0.12 if inside and actor.grounded() else maxf(0,home_grace[actor.identity]-delta)
  if not inside:home_grace[actor.identity]=0
  actor.at_home=inside and home_grace[actor.identity]>0
  if actor.at_home:app.home_count+=1
 if app.home_count>0 and exit_reason()!=home_message:
  home_message=exit_reason()
  if app.home_count==2 and home_message!="Both home!":app.toast(home_message)
 app.completion_hold=app.completion_hold+delta if app.home_count==2 and links_ready() and (app.gate==null or app.gate_open) and app.collected_keys.size()==room.keys.size() else 0.0
 if app.completion_hold>0.22:
  app.reunion_left=1.15
  for actor in app.actors:
   actor.celebrating=true;actor.velocity=Vector2.ZERO;actor.motor=0;actor.ground_speed=0
   actor.previous_gait=actor.gait;actor.previous_roll_angle=actor.roll_angle;actor.old_foot_local=actor.foot_local.duplicate()
   actor.old_foot_angle=actor.foot_angle.duplicate();actor.old_foot_heading=actor.foot_heading.duplicate();actor.old_shadow_local=actor.shadow_local
  app.set_screen("reunion");app.play_sound("win")
func slab(rect: Rect2,canvas:CanvasItem=null):
 if canvas==null:canvas=self
 if app.room.has("place"):
  TextureArt.platform(canvas,rect,app.room.get("material",1));return
 var box=StyleBoxFlat.new();box.bg_color=Color(0.19,0.29,0.23,0.16);box.set_corner_radius_all(14)
 canvas.draw_style_box(box,Rect2(rect.position+Vector2(0,9),rect.size))
 var unit=rect.size.y/245.0;var edge=minf(rect.size.x/3,375*unit)
 canvas.draw_texture_rect_region(stone,Rect2(rect.position-Vector2(0,3),Vector2(edge,rect.size.y+3)),Rect2(60,230,375,245))
 var x=rect.position.x+edge
 while x<rect.end.x-edge-0.1:
  var width=minf(325*unit,rect.end.x-edge-x)
  canvas.draw_texture_rect_region(stone,Rect2(x,rect.position.y-3,width,rect.size.y+3),Rect2(435,230,width/unit,245));x+=width
 canvas.draw_texture_rect_region(stone,Rect2(rect.end.x-edge,rect.position.y-3,edge,rect.size.y+3),Rect2(1735,230,375,245))
func text_at(value: String,at: Vector2,size: int=22,color: Color=Color("193f38")):
 draw_string(app.body_bold,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func leaf(at: Vector2,color: Color,size: float=11):
 draw_set_transform(at,0.5,Vector2(0.65,1));draw_circle(Vector2.ZERO,size,color);draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
func pad_art(pad: Rect2,lit: bool,role: String=""):
 for at in painted_pads:
  if at.distance_to(pad.get_center())<24:return
 painted_pads.append(pad.get_center())
 GardenMechanisms.pressure_pad(self,pad,lit,role)
func draw_door_art(canvas:CanvasItem):
 var x=app.room.home.get_center().x;var y=app.room.get("home_y",1400.0)
 var source=Rect2(45,315,935,950);var size=source.size*(218.0/source.size.y)
 canvas.draw_texture_rect_region(door_art,Rect2(Vector2(x-size.x/2,y-size.y),size),source)
func door():
 var x=app.room.home.get_center().x;var y=app.room.get("home_y",1400.0)
 if app.room.get("campaign_door",false):
  draw_portal(Vector2(x,y))
  return
 text_at("HOME",Vector2(x-31,y-250),22);text_at(str(app.home_count)+"/2",Vector2(x-18,y-220),22)
 draw_line(Vector2(app.room.home.position.x+6,y+5),Vector2(app.room.home.end.x-6,y+5),Color(0.48,0.80,0.63,0.65),7,true)
func draw_portal(at:Vector2):
 var opened=smoothstep(0.0,1.0,app.gate_visual)
 if opened>0.003:
  var half_width=42.0*opened
  var opening=PackedVector2Array([at+Vector2(-half_width,-8)])
  for step in range(21):
   var x=lerpf(-half_width,half_width,float(step)/20.0)
   var top=-111.0-53.0*sqrt(maxf(0.0,1.0-pow(x/43.0,2)))
   opening.append(at+Vector2(x,top))
  opening.append(at+Vector2(half_width,-8))
  draw_colored_polygon(opening,Color("244e43"))
  for i in range(4):
   var inset=half_width*(1.0-float(i)*0.19)
   draw_line(at+Vector2(-inset,-9-i*8),at+Vector2(inset,-9-i*8),Color(0.98,0.77,0.35,0.19-i*0.025),8,true)
  draw_line(at+Vector2(-half_width,-5),at+Vector2(half_width,-5),Color("f4d485"),6,true)
  if not app.progress.reduced_motion and opened<0.998:
   for i in range(8):
    var direction=Vector2.from_angle(TAU*float(i)/8.0)
    var mote=at-Vector2(0,78)+direction*(24+opened*106)
    draw_circle(mote,3.8*(1-opened)+1,Color(1,0.87,0.47,1-opened))
 if opened<0.9:
  var lock_rect=Rect2(at+Vector2(-17,-92+opened*28),Vector2(34,46))
  TextureArt.prop(self,8,lock_rect,Color(1,1,1,1-opened))
 var ready=app.gate_visual>=0.88
 var caption="HOME  %d/2"%app.home_count if ready else "SEALED"
 var width=app.body_bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
 text_at(caption,at+Vector2(-width/2,-234),24)
 if not ready:
  var charge=clampf(app.gate_charge/app.room.door_hold,0,1)
  draw_line(at+Vector2(-33,-220),at+Vector2(33,-220),Color(0.15,0.29,0.23,0.36),6,true)
  if charge>0:draw_line(at+Vector2(-33,-220),at+Vector2(-33+charge*66,-220),Color("f6d780"),6,true)
func _draw():
 if app==null:return
 painted_pads.clear()
 var r=app.room
 if app.level>=8 and not r.has("place"):
  # Small ambient details distinguish each garden without obscuring platforms.
  for n in range(9):
   var at=Vector2(35 if n%2==0 else 828,210+n*125)
   var sway=0.0 if app.progress.reduced_motion else sin(app.elapsed*1.3+n)*3
   at.x+=sway
   if r.biome==2:
    draw_line(at-Vector2(0,24),at,Color("9f9e84"),2,true);draw_circle(at,15,Color(1,0.83,0.40,0.15));draw_circle(at,7,Color("ffe3a2"))
   else:
    for petal in range(5):draw_circle(at+Vector2.from_angle(petal*TAU/5)*7,5,Color("f3baa5") if r.biome==3 else Color("b9e2f0"))
    draw_circle(at,4,app.GOLD)
  if r.mechanic=="rain" and not app.progress.reduced_motion:
   for n in range(28):
    var p=Vector2(fposmod(n*97.0,863),fposmod(n*163.0+app.elapsed*110,1465))
    draw_line(p,p+Vector2(-3,12),Color(0.8,0.95,1,0.18),1.5,true)
 door()
 playful.draw_exit()
 for i in range(link_states.size()):
  var link=r.links[i];var lit=(int(link_states[i])&1)>0;var solved=(int(link_states[i])&2)>0
  GardenMechanisms.link_path(self,link,link_visuals[i],solved,i,link_available(i))
  if link.kind=="bridge":GardenMechanisms.bridge(self,link,link_visuals[i],solved)
 if ferry_body!=null:
  var f=r.ferry
  GardenMechanisms.cable_car(self,f,ferry_body.position,ferry_direction)
  for p in f.get("pads",[]):
   var held=app.actors.any(func(a):return on_pad(a,p))
   GardenMechanisms.winch(self,p,held)
 if lift_body!=null:
  if r.lift.get("mode","")=="balance":GardenMechanisms.counterweight(self,r.lift,lift_position,ferry_body.position.y)
  else:GardenMechanisms.lift_rails(self,r.lift)
  GardenMechanisms.lift_deck(self,r.lift,lift_position,lift_direction,lift_active)
  for p in r.lift.pads:
   var active=false
   for a in app.actors:
    if on_pad(a,p):active=true
   pad_art(p,active,"lift")
 toys.draw(self)
 playful.draw()
 hazards.draw(self)
 toys.draw_front(self)
 delight.draw(self)
 seals.draw(self)
 trails.draw(self)
 var controlled=app.coop.local_character if app.coop and app.coop.active else app.solo_controlled
 for i in range(r.springs.size()):
  GardenMechanisms.spring_pad(self,r.springs[i],spring_pulses[i],on_mushroom(app.actors[controlled])==i,app.progress.reduced_motion)
 for i in range(r.keys.size()):
  if app.collected_keys.has(i):continue
  var at=r.keys[i]+Vector2(0,0 if app.progress.reduced_motion else sin(app.elapsed*2.6+i)*4)
  var tint=Color.WHITE if hazards.seed_available(i) and seals.available(i) else Color(0.61,0.58,0.51,0.64)
  TextureArt.detail(self,4 if r.key_owners[i]==0 else 5,Rect2(at-Vector2(19,29),Vector2(38,58)),tint)
  hazards.draw_seed_trap(self,i,r.keys[i])
  if int(r.get("toys",{}).get("flood",{}).get("after",-9))==i:toys.draw_flood_badge(self,at)
 if app.bot and app.screen=="play":app.bot.draw_marker(self)
 for i in range(r.leaves.size()):
  if not app.collected_leaves.has(i):
   var at=r.leaves[i]+Vector2(0,0 if app.progress.reduced_motion else sin(app.elapsed*3+i)*3)
   TextureArt.detail(self,6,Rect2(at-Vector2(11,15),Vector2(22,30)))
 if app.gate!=null:
  var fraction=1-app.gate_visual
  if fraction>0.01 and not r.get("door_lock",false):
   var rect=r.gate;rect.size.y*=fraction
   draw_texture_rect_region(gate_art,rect,Rect2(60,195+1760*app.gate_visual,605,1760*fraction))
  for i in range(r.switches.size()):pad_art(r.switches[i],app.pad_owners[i]>=0,r.pad_roles[i] if not r.pad_roles.is_empty() else "home")
  var center=Vector2(r.home.get_center().x,r.get("home_y",1400.0)-65) if r.get("door_lock",false) else Vector2(r.gate.get_center().x,r.gate.position.y-24)
  var ready=app.gate_open and links_ready() and app.collected_keys.size()==r.keys.size()
  if not ready and not r.get("campaign_door",false):TextureArt.prop(self,8,Rect2(center-Vector2(15,21),Vector2(30,42)))
 if not app.progress.reduced_motion:
  preload("res://scripts/boot_flight.gd").draw(self,app.actors,app.boots_owner,app.transfer_left,r.scale)
  for burst in app.leaf_bursts:
   for i in range(6):
    var at=burst.position+Vector2.from_angle(i*TAU/6)*(12+burst.age*80)
    draw_circle(at,maxf(0.1,3*(1-burst.age/0.55)),Color(1,0.82,0.35,1-burst.age/0.55))
