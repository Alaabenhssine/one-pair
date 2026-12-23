extends "res://tests/campaign_mechanics_suite.gd"
## Deliberate bad decisions and physical goal access, separate from solution routes.
func run():
 Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
 app=load("res://main.tscn").instantiate();root.add_child(app);app.set_process_input(false);app.test_mode=true;await frames(3)
 app.start_room(10);await frames(8)
 app.set_boots_owner(1,false);app.solo_controlled=1
 var coral=app.actors[1];var mint=app.actors[0]
 place(coral,Vector2(790,1209));place(mint,Vector2(435,1039));await frames(25)
 app.key_direction=-1;await frames(120);app.key_direction=0
 check(coral.position.x>745 and app.world.on_pad(coral,app.room.switches[1]),"Reported booted Coral trap: the goal is accessible before the low arch")
 check(app.try_pass(),"The blocked walker can give away the boots")
 await frames(45)
 check(app.solo_controlled==1 and coral.rolling,"Handoff leaves Coral selected for the rolling escape")
 var before=coral.position.x;app.key_direction=-1;await frames(90);app.key_direction=0;await frames(30)
 check(coral.position.x<before-100 and app.collected_keys.has(1),"Same movement input now enters the tunnel and collects Coral's seed")
 check(not app.try_pass(),"Taking boots under the arch is refused without growing into the ceiling")
 app.key_direction=-1;await frames(100);app.key_direction=0;await frames(30)
 check(app.try_pass(),"Rolling out restores a valid boot transfer without restarting")
 # Every final switch must have room for BOTH standing shapes, regardless of
 # the shape the authored solution happens to use. Also approach its center
 # from both sides through actual collision movement when the start is clear.
 var tested=0;var approaches=0;var bad=[]
 for room_index in range(app.Rooms.COUNT):
  app.start_room(room_index);await frames(3);app.set_physics_process(false)
  app.world.apply_links(app.room.links.map(func(_l):return 3))
  for pad_index in range(app.room.switches.size()):
   var pad=app.room.switches[pad_index];var center=pad.get_center()
   var support=Rect2()
   for slab in app.room.surfaces:
    if absf(slab.position.y-center.y)<1 and center.x>=slab.position.x and center.x<=slab.end.x:support=slab
   if center.y==1400:support=Rect2(0,1400,863,65)
   for identity in range(2):
    var actor=app.actors[identity];actor.apply_role(true,false);actor.locally_controlled=true
    place(actor,center-Vector2(0,1));await frames(2)
    tested+=1
    if not app.standing_obstacle(actor).is_empty():bad.append("room %d pad %d body %d has blocked headroom"%[room_index+1,pad_index,identity])
    for direction in [-1,1]:
     var x=clampf(center.x+direction*75,support.position.x+actor.half_width+3,support.end.x-actor.half_width-3)
     place(actor,Vector2(x,center.y-1));await frames(2)
     if not app.standing_obstacle(actor).is_empty():continue # An intentional low arch is tested by the rolling regression above.
     for tick in range(120):
      actor.motor=clampf((center.x-actor.position.x)/18,-1,1);actor.step(1.0/120.0);await physics_frame
     actor.motor=0;approaches+=1
     if not app.world.on_pad(actor,pad):bad.append("room %d pad %d body %d approach %d stopped at %s"%[room_index+1,pad_index,identity,direction,actor.position])
  app.set_physics_process(true)
 check(bad.is_empty(),"%d final-switch body clearances and %d physical approaches: %s"%[tested,approaches,str(bad)])
 # A released winch returns the car, even empty. A rider cannot power their
 # own journey, and a missed ride always offers another boarding opportunity.
 for room_index in [11,35,51]:
  for identity in range(2):
   app.start_room(room_index);app.solo_controlled=identity;await frames(5)
   var actor=app.actors[identity];var other=app.actors[1-identity];var f=app.room.ferry
   place(actor,Vector2(f.rect.get_center().x,f.rect.position.y-1));place(other,Vector2(100,1399));await frames(80)
   check(absf(app.world.ferry_body.position.x-f.rect.position.x)<1,"Room %d: rider %d cannot operate their own cable car"%[room_index+1,identity])
   place(other,f.pads[0].get_center()-Vector2(0,1));await frames(240)
   check(absf(app.world.ferry_body.position.x-f.end_x)<2 and absf(actor.position.y-f.rect.position.y)<3,"Room %d: partner pulls rider %d smoothly to the bank"%[room_index+1,identity])
   place(other,Vector2(100,1399));await frames(240)
   check(absf(app.world.ferry_body.position.x-f.rect.position.x)<2 and absf(actor.position.y-f.rect.position.y)<3,"Room %d: release returns rider %d safely"%[room_index+1,identity])
   place(actor,Vector2(350,1399));place(other,f.pads[0].get_center()-Vector2(0,1));await frames(230)
   place(other,Vector2(100,1399));await frames(230)
   check(absf(app.world.ferry_body.position.x-f.rect.position.x)<2,"Room %d: an empty missed car returns for another attempt"%(room_index+1))
 var f=FileAccess.open("res://../../work/v26-quality.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"failures":failures,"goal_body_clearances":tested,"physical_approaches":approaches,"blocked_goals":bad},"  "));f.close()
 print("RESULT ",checks-failures.size(),"/",checks);quit(failures.size())
