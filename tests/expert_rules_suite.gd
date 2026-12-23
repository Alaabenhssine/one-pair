extends SceneTree
## Contract fixtures intentionally place bodies; campaign_playthrough separately
## proves reachability entirely through shipping movement and action inputs.
var app
var checks=0
var failed=0
func _initialize():call_deferred("run")
func frames(n):
 for i in range(n):await physics_frame
func check(ok,message):
 checks+=1
 if not ok:failed+=1
 print("PASS " if ok else "FAIL ",message)
func place(who,at):
 var actor=app.actors[who];actor.position=at;actor.velocity=Vector2.ZERO;actor.feet_ready=false;actor.reset_physics_interpolation()
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
 await frames(3)
 var source=preload("res://scripts/campaign_expert.gd")
 check(source.ACTIVE.size()==110 and source.ACTIVE==range(10,120),"Exactly rooms 11–120 use the expert campaign")
 var layouts={};var circuits={};var count=0
 for i in source.ACTIVE:
  var r=preload("res://scripts/temple_rooms.gd").get_room(i)
  var layout=var_to_str([r.surfaces,r.toys,r.lift,r.ferry,r.flowers,r.links,r.hazards,r.keys])
  var circuit=var_to_str([r.seed_locks,r.key_owners,preload("res://scripts/campaign_routes.gd").for_room(i)])
  check(not layouts.has(layout) and not circuits.has(circuit),"Room %d has a distinct layout and objective route"%(i+1))
  layouts[layout]=true;circuits[circuit]=true
  if r.keys.size()==6 and r.key_owners.count(0)==3 and r.key_owners.count(1)==3:count+=1
 check(count==110,"Every expert room gives three real seed jobs to each friend")
 app.start_room(10);await frames(5)
 place(0,Vector2(205,1249));place(1,Vector2(780,1399));await frames(20)
 check(not app.world.seals.available(0) and app.collected_keys.is_empty(),"The collector cannot open a seed without the partner")
 place(1,Vector2(290,1399));await frames(5)
 app.screen="probe";app.world.seals.update(.4,true)
 check(app.world.seals.available(0),"The grounded partner powers the matching seed")
 app.set_boots_owner(1,false)
 check(not app.world.seals.available(0),"The wrong boot wearer cannot collect a powered seed")
 app.set_boots_owner(0,false)
 place(1,Vector2(780,1399))
 check(not app.world.seals.available(0),"Leaving a plate immediately closes its seed")
 check(not app.world.seals.prerequisites(1),"A later seed cannot skip the circuit order")
 app.world.seals.apply_shared({"charge":[.5,.8,0,0,0,0],"floor_at":12.5,"triggers":[10.7,-1,-1,-1,-1,-1]})
 check(app.world.seals.charge[1]==.8 and app.world.hazards.floor_wake_at==12.5 and app.world.hazards.trigger_times[0]==10.7,"Shared state preserves charge, floor warning and hazard clocks")
 app.start_room(10);await frames(5)
 app.collected_keys[0]=true;await frames(5)
 check(not app.world.hazards.thorns_awake(),"Fatal floor gives a visible warning before activation")
 place(0,Vector2(205,1249));place(1,Vector2(215,1249));await frames(250)
 check(app.world.hazards.thorns_awake() and app.screen=="play","The awakened floor does not hurt friends on the high route")
 var before=app.run_seconds;app.set_screen("pause");await frames(25)
 check(is_equal_approx(app.run_seconds,before),"Pause freezes expert hazard time")
 app.set_screen("play");place(1,Vector2(790,1399));await frames(10)
 check(app.screen=="knockout" and app.retry_reason=="thorns","A missed high route causes a proper retry, not a safe floor reset")
 app.action("restart");await frames(6)
 check(app.level==10 and app.screen=="play" and app.collected_keys.is_empty() and app.world.hazards.floor_wake_at<0,"Retry resets the same circuit and its warning")
 app.progress.expert_unlocked=119
 app.start_bot_room(10);await frames(5)
 check(not app.bot.route_guidance_enabled(),"Expert bot mode keeps route destinations and solution instructions hidden")
 app.start_bot_room(0);await frames(5)
 check(app.bot.route_guidance_enabled(),"Introductory rooms retain their teaching guidance")
 print("RESULT ",checks-failed,"/",checks," expert rules checks");quit(failed)
