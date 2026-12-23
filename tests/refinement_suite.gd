extends "res://tests/legacy-0.33/campaign_mechanics_suite.gd"
## Regression fixtures deliberately start in awkward positions. No completion
## is forced; the full campaign playthrough separately uses movement inputs only.
func run():
 Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
 app=load("res://main.tscn").instantiate();root.add_child(app);app.set_process_input(false);await frames(3)
 app.start_room(12);await frames(10)
 var actor=app.actors[0];var bloom=app.room.flowers[0]
 place(app.actors[1],bloom.pads[0].get_center()-Vector2(0,1));await frames(10)
 place(actor,bloom.a-Vector2(0,1));await frames(20);tap("jump");await frames(18)
 check(actor.velocity.y<0 and not actor.windborne,"JUMP on a flower remains an ordinary jump")
 place(actor,bloom.a-Vector2(0,1));await frames(30);tap("ride");await frames(20)
 check(actor.windborne,"The independent flower control starts an explicit ride")
 await frames(250)
 place(actor,bloom.b-Vector2(0,1));await frames(30);tap("ride");await frames(260)
 check(actor.position.distance_to(bloom.a)<4,"The flower remains reversible after a jump and ride")
 var hud=load("res://scripts/temple_hud.gd")
 check(not hud.RIDE_CONTROL.intersects(hud.SWITCH_CONTROL),"Flower touch target cannot also switch characters")
 for id in hud.CONTROLS:check(not hud.RIDE_CONTROL.intersects(hud.CONTROLS[id]),"Ride does not overlap "+id)
 for identity in range(2):
  app.start_room(0);app.set_boots_owner(identity,false);app.solo_controlled=identity;await frames(20)
  actor=app.actors[identity];place(actor,Vector2(420,1399));await frames(20)
  app.key_direction=1;await frames(55);app.key_direction=0
  var released=actor.position.x;await frames(40)
  check(actor.position.x-released<16,"Character %d stops predictably when direction is released"%identity)
  # A genuine coyote jump: walk from a platform edge, then press jump late.
  var ledge=app.room.surfaces[0];place(actor,Vector2(ledge.end.x-20,ledge.position.y-1));await frames(20)
  app.key_direction=1;var ticks=0
  while actor.grounded() and ticks<100:await frames(1);ticks+=1
  await frames(5);tap("jump");await frames(8);app.key_direction=0
  check(actor.velocity.y<0,"Character %d accepts a late edge jump"%identity)
  # A foot planted before the support changes must not stretch forever.
  place(actor,Vector2(180,1259));await frames(30)
  actor.foot_anchor[0].y+=150;actor.foot_anchor[1].y+=150;await frames(2)
  check(actor.foot_local.all(func(p):return absf(p.y)<32*actor.unit),"Character %d replants invalid leg anchors"%identity)
 # Sample every campaign landing, in both body shapes. Repeated explicit DROP
 # must lead back to the recovery floor, even below bridges and moving decks.
 var samples=0;var trapped=[]
 for room_index in range(app.Rooms.COUNT):
  app.start_room(room_index);await frames(4)
  var ledges=app.room.surfaces.filter(func(r):return not r in app.room.ceilings)
  for booted in [false,true]:
   app.set_boots_owner(0 if booted else 1,false);app.solo_controlled=0;actor=app.actors[0]
   for ledge in ledges:
    # Obstacles (wrong-colour lakes, beetles) restart the room: that is a recovery too.
    if app.screen!="play":
     app.start_room(room_index);await frames(4);app.set_boots_owner(0 if booted else 1,false);app.solo_controlled=0;actor=app.actors[0]
    place(actor,Vector2(ledge.get_center().x,ledge.position.y-1));await frames(18)
    var ticks=0
    var roof_exit=INF
    while actor.position.y<1398 and ticks<720 and app.screen=="play":
     app.key_direction=0
     if actor.grounded():
      app.drop_requested=true
      # Solid root roofs cannot be dropped through. Walk to their open edge,
      # then continue dropping; this is a recovery route, not a phase-through test.
      for roof in app.room.ceilings:
       if absf(actor.position.y-roof.position.y)<4 and actor.position.x>roof.position.x-actor.half_width and actor.position.x<roof.end.x+actor.half_width:
        roof_exit=roof.end.x+actor.half_width+25 if roof.position.x<50 or actor.position.x>roof.get_center().x else roof.position.x-actor.half_width-25
     if roof_exit!=INF:
      app.key_direction=signf(roof_exit-actor.position.x)
      if absf(actor.position.x-roof_exit)<5:roof_exit=INF;app.key_direction=0
     await frames(1);ticks+=1
    app.key_direction=0
    samples+=1
    if actor.position.y<1398 and app.screen=="play":trapped.append({"room":room_index+1,"boots":booted,"ledge":str(ledge),"at":str(actor.position)})
  for flower in app.room.get("flowers",[]):
   for point in [flower.a,flower.b]:
    # A previous fall into an obstacle restarts the room; start fresh for each endpoint.
    app.start_room(room_index);await frames(4);actor=app.actors[0]
    place(actor,point-Vector2(0,1));await frames(20)
    var entry=app.world.playful.flower_at(actor)
    check(not entry.is_empty(),"Room %d flower endpoint can be selected"%(room_index+1))
 check(trapped.is_empty(),"All %d landing/body combinations recover to the floor: %s"%[samples,str(trapped)])
 for index in [7,10,21,26,34,45,50,54]:
  app.start_room(index);await frames(5)
  check(app.room.get("home_y",1400)<1400,"Rebuilt room %d has a distinct elevated destination"%(index+1))
  app.gate_open=true;app.collected_keys={0:0,1:1}
  app.world.apply_links(app.room.links.map(func(_l):return 3))
  for i in range(2):place(app.actors[i],Vector2(app.room.home.get_center().x+(20 if i==0 else -20),app.room.home_y-1))
  await frames(50)
  check(app.screen in ["reunion","clear"],"Both friends finish room %d at its actual house height"%(index+1))
 var f=FileAccess.open("res://../../work/v25-refinement.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"landing_recovery_samples":samples,"trapped":trapped,"failures":failures},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
