extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func frames(n):
 for i in range(n):await physics_frame
func check(ok,message):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func place(actor,point):
 actor.position=point;actor.velocity=Vector2.ZERO;actor.feet_ready=false;actor.reset_physics_interpolation()
func tap(id):
 for h in app.hitboxes:
  if h.id==id:
   for down in [true,false]:
    var event=InputEventScreenTouch.new();event.index=9;event.pressed=down;event.position=h.rect.get_center()+app.position;app._input(event)
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for id in range(2):
  app.coop.active=true;app.coop.slot=1;app.coop.local_character=id;app.coop.simulation_only=true
  app.start_room(3);app.set_boots_owner(id,false)
  var actor=app.actors[id];var deck=app.world.lift_body
  place(actor,deck.position+Vector2(85,-1))
  var feet_error=0.0;var contact_error=0.0;var max_step=0.0;var before=deck.position.y
  for i in range(1800):
   var distance=clampf((i-40)*1.7,0,930) if i<650 else clampf(930-(i-650)*1.7,0,930)
   if i%12==0:
    app.coop.world_samples=[{"at":app.coop.now()-0.15,"data":{"lift":1390-distance,"lift_dir":-1 if i<650 else 1,"lift_phase":0,"ferry":0,"ferry_dir":1}}]
   await physics_frame
   if i>30:
    contact_error=maxf(contact_error,absf(actor.position.y-deck.position.y))
    for foot in actor.foot_local:feet_error=maxf(feet_error,absf(foot.y))
    max_step=maxf(max_step,absf(deck.position.y-before))
   before=deck.position.y
  check(contact_error<4,"Guest %d stays on deck through a full up/down ride with delayed samples"%id)
  check(feet_error<6,"Guest %d planted boots do not stretch: maximum %.2f px"%[id,feet_error])
  check(max_step<3.1,"Guest %d corrections remain smooth"%id)
  tap("jump");await frames(12)
  check(actor.velocity.y<0 and actor.position.y<deck.position.y-20,"Guest %d can explicitly jump off the lift"%id)
  # A real host/solo ride exercises the other half of the carry path.
  app.coop.active=false;app.start_room(3);app.set_boots_owner(id,false)
  actor=app.actors[id];deck=app.world.lift_body
  place(actor,deck.position+Vector2(85,-1));place(app.actors[1-id],app.room.lift.pads[0].get_center()-Vector2(0,1))
  await frames(20);feet_error=0
  for i in range(620):
   await physics_frame
   for foot in actor.foot_local:feet_error=maxf(feet_error,absf(foot.y))
  check(feet_error<6 and absf(actor.position.y-deck.position.y)<4,"Host %d boots remain planted through the partner lift ride"%id)
  # Stand and roll across an actual launch pad with no jump input.
  app.coop.active=true;app.coop.slot=0;app.coop.local_character=id
  app.start_room(4);app.set_boots_owner(1-id,false)
  actor=app.actors[id]
  var pad=app.room.springs[0];var ground=pad.end.y
  place(actor,Vector2(pad.position.x-28,ground-1));await frames(20)
  app.key_direction=1;await frames(95);app.key_direction=0
  check(actor.position.y>ground-4 and actor.rolling,"Barefoot %d rolls across a launch pad without automatic jumping"%id)
  place(actor,Vector2(pad.get_center().x,ground-1));await frames(20)
  tap("jump");await frames(30)
  check(actor.position.y>ground-4,"Barefoot %d cannot launch by pressing JUMP without the boots"%id)
  app.try_pass();await frames(45)
  check(actor.shows_boots and actor.position.y>ground-4,"Receiving the boots on a pad does not automatically launch %d"%id)
  tap("jump");await frames(25)
  check(actor.position.y<ground-150 and actor.velocity.y<0,"Explicit JUMP launches boot wearer %d from the gold pad"%id)
  # Drop works with either body shape and never bypasses the solid floor.
  for booted in [false,true]:
   app.coop.active=true;app.coop.slot=0;app.coop.local_character=id
   app.start_room(0);app.set_boots_owner(id if booted else 1-id,false)
   actor=app.actors[id];var ledge=app.room.surfaces[0]
   place(actor,Vector2(ledge.get_center().x,ledge.position.y-1));await frames(20)
   tap("drop");await frames(35)
   check(actor.position.y>ledge.position.y+20,"DROP descends through a ledge: identity %d, boots %s"%[id,booted])
   await frames(160);tap("drop");await frames(35)
   check(actor.position.y>1398 and actor.position.y<1402,"DROP preserves the solid floor: identity %d, boots %s"%[id,booted])
 app.coop.active=false;app.start_room(0);await frames(20)
 tap("swap_control");await frames(2)
 check(app.solo_controlled==1 and app.boots_owner==0,"Solo portrait touch selects the barefoot friend without transferring boots")
 var coral=app.actors[1];var start=coral.position
 app.key_direction=-1;tap("jump");await frames(25);app.key_direction=0
 check(coral.position.x<start.x-20 and absf(coral.position.y-start.y)<4,"Solo's selected barefoot friend rolls but cannot jump")
 await frames(30);var parked=coral.position;tap("swap_control");await frames(100)
 check(coral.position.distance_to(parked)<2,"The unselected solo friend stays parked after releasing movement")
 app.pass_requested=true;await frames(3)
 check(app.solo_controlled==0 and app.boots_owner==1,"Solo PASS keeps the selected friend controllable while giving away boots")
 app.start_room(6);await frames(20)
 var link=app.room.links[0]
 place(app.actors[0],link.pad.get_center()-Vector2(0,1));await frames(20)
 check(app.world.link_states[0]==1 and app.world.link_bodies[0].collision_layer==0,"Holding a numbered switch opens its linked vine")
 place(app.actors[0],link.pad.get_center()+Vector2(100,-1));await frames(20)
 check(app.world.link_states[0]==0 and app.world.link_bodies[0].collision_layer==1,"An unfinished path closes when its holder leaves")
 place(app.actors[0],link.pad.get_center()-Vector2(0,1));place(app.actors[1],Vector2(link.goal.get_center().x,link.goal.end.y-11));await frames(30)
 check(app.world.link_states[0]==3,"A different friend reaching the linked landing latches the path open")
 place(app.actors[0],Vector2(110,1399));await frames(20)
 check(app.world.link_states[0]==3,"A completed path stays open for both friends to return")
 app.start_room(6);await frames(5);check(app.world.link_states==[0],"Restart resets linked paths")
 var f=FileAccess.open("res://../../work/campaign-v23-mechanics.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
