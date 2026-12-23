extends SceneTree
var app
var checks=0
var failures=[]
var capture=false
var folder="res://../../work/mechanisms-v15-review"
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func check(ok: bool,message: String):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func place(id: int,at: Vector2):
 app.actors[id].position=at;app.actors[id].velocity=Vector2.ZERO;app.actors[id].reset_physics_interpolation()
func shot(name: String):
 if not capture:return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+name+".png")
func run():
 capture="--capture-mechanisms" in OS.get_cmdline_user_args()
 if capture:DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 for idx in [6,11,25,37]:
  app.start_room(idx);await frames(15);var world=app.world
  place(0,Vector2(50,1398));place(1,Vector2(820,1398));await frames(20)
  var low=world.lift_position;var high=world.lift_position;var reversals=0;var direction=world.lift_direction
  var stopped=0;var max_stopped=0;var previous=world.lift_position
  for tick in range(3600):
   await physics_frame
   low=minf(low,world.lift_position);high=maxf(high,world.lift_position)
   if direction!=world.lift_direction:reversals+=1;direction=world.lift_direction
   stopped=stopped+1 if absf(world.lift_position-previous)<0.0005 else 0
   max_stopped=maxi(max_stopped,stopped);previous=world.lift_position
  check(low<app.room.lift.top+1 and high>app.room.lift.rect.position.y-1 and reversals>=3,"Room %d empty lift cycles repeatedly through both endpoints"%(idx+1))
  check(max_stopped<3 and app.room.lift.pads.is_empty(),"Room %d automatic lift has no switch dependency or endpoint wait"%(idx+1))
 app.start_room(11);await frames(15)
 var world=app.world;var max_gap=0.0;var max_feet=0.0;var descending_seen=false
 for tick in range(1750):
  await physics_frame
  max_gap=maxf(max_gap,absf(app.actors[0].position.y-world.lift_position))
  max_feet=maxf(max_feet,maxf(absf(app.actors[0].foot_local[0].y),absf(app.actors[0].foot_local[1].y)))
  if world.lift_direction>0:descending_seen=true
 check(descending_seen and max_gap<4,"Mint stays grounded through a complete up/down ride")
 check(max_feet<9 and app.actors[0].shows_boots,"Mint's boot soles remain planted on the cycling deck")
 await shot("automatic-lift")
 var phase=world.lift_phase;var pos=world.lift_position;app.action("pause");await frames(70)
 check(world.lift_phase==phase and world.lift_position==pos,"Pause freezes both lift position and cycle phase")
 app.action("resume");await frames(50)
 check(world.lift_phase!=phase,"Resume continues the same lift cycle")
 app.progress.reduced_motion=true;pos=world.lift_position;await frames(50)
 check(absf(world.lift_position-pos)>10,"Reduced motion retains the lift's essential gameplay movement")
 app.progress.reduced_motion=false
 app.start_room(11);await frames(20);app.try_pass();await frames(140)
 check(app.actors[0].shows_boots and app.actors[0].position.y<1350,"Switching control does not stop an automatic lift or remove Mint's boots")
 # Jump off, then board the returning lift using ordinary player inputs.
 app.start_room(11);await frames(20);place(0,Vector2(720,1398));place(1,Vector2(430,1398));app.try_pass();await frames(15)
 var boarded=false
 for tick in range(2300):
  if app.actors[1].is_on_floor() and app.world.lift_position>1260:app.jump_requested=true
  await physics_frame
  if app.world.lift_riders.has(1) and app.actors[1].position.y<1200:boarded=true;break
 check(boarded,"Coral can board a returning automatic lift from ground level")
 app.start_room(11);await frames(20)
 place(1,Vector2(app.actors[0].position.x,app.actors[0].position.y-140));await frames(90)
 var pair_y=app.world.lift_position;var pair_gap=app.actors[0].position.y-app.actors[1].position.y
 await frames(130)
 check(app.world.lift_riders.size()==2 and app.world.lift_position<pair_y-80 and absf(pair_gap)<4 and absf(app.actors[0].position.y-app.actors[1].position.y)<4,"Coral falls through Mint onto the deck and both ride without supporting or blocking each other")
 var stable_pair=true;var pair_down=false
 for tick in range(1700):
  await physics_frame
  stable_pair=stable_pair and absf(app.actors[0].position.y-app.world.lift_position)<4 and absf(app.actors[0].position.y-app.actors[1].position.y-pair_gap)<4
  pair_down=pair_down or app.world.lift_direction>0
 check(stable_pair and pair_down,"Both overlapping friends stay on the deck through a full shuttle reversal and descent")
 app.try_pass();app.jump_requested=true;await frames(12)
 check(app.actors[1].velocity.y<0 and app.actors[0].is_on_floor() and absf(app.actors[0].position.y-app.world.lift_position)<4,"Coral jumps through Mint while Mint remains supported by the moving deck")
 app.start_room(11);await frames(30)
 var roof_y=app.actors[0].position.y-app.actors[0].body_height-6
 app.make_solid(Rect2(350,roof_y-20,160,20))
 var safe_reverse=false
 for tick in range(100):
  await physics_frame
  if app.world.lift_direction>0:safe_reverse=true;break
 check(safe_reverse and app.actors[0].position.y-app.actors[0].body_height>=roof_y-1,"A blocked rising shuttle reverses safely instead of crushing a rider or stopping forever")
 app.start_room(3);await frames(80);pos=app.world.lift_position;place(1,Vector2(550,1398));await frames(55)
 check(app.world.lift_position>=pos and app.room.lift.get("mode","partner")=="partner","Partner lifts still require the other friend to hold their switch")
 var placed=true;var springs=0
 for idx in range(app.Rooms.COUNT):
  var room=preload("res://scripts/temple_rooms.gd").get_room(idx)
  for spring in room.springs:
   springs+=1;var supported=absf(spring.end.y-1400)<0.1
   for surface in room.surfaces:
    if absf(surface.position.y-spring.end.y)<0.1 and surface.position.x<=spring.position.x and surface.end.x>=spring.end.x:supported=true
   placed=placed and supported and spring.position.x>=0 and spring.end.x<=863
 check(placed and springs>30,"Every jump pad is fully supported by its visible platform across all 46 rooms")
 app.start_room(12);await frames(20);place(0,Vector2(225,1398));await frames(15)
 check(app.world.on_mushroom(app.actors[0])==0,"A character standing on the drawn spring activates that exact pad")
 await shot("spring-ready")
 app.jump_requested=true;await frames(8);await shot("spring-release")
 check(app.actors[0].velocity.y < -1000 and app.world.spring_pulses[0]>0,"Spring compression and release accompany the actual boosted jump")
 app.start_room(15);await frames(25);await shot("spring-balconies")
 var f=FileAccess.open("res://../../work/mechanisms-report.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
