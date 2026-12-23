extends SceneTree
## Controls only: two local input streams exercise the same physics as two peers.
## No teleportation, velocity edits, ownership edits or forced objective states.
const Navigator=preload("res://scripts/campaign_navigator.gd")
const Plans=preload("res://scripts/campaign_routes.gd")
var app
var results=[]
var phase=0
var age=0
var debug=false
var imperfect=false
func _initialize():call_deferred("run")
func frames(n):
 for i in range(n):await physics_frame
func run():
 # Eight physics ticks per render tick, each still the shipping 1/120 second.
 if DisplayServer.get_name()=="headless":Engine.physics_ticks_per_second=960;Engine.time_scale=8;Engine.max_physics_steps_per_frame=16
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
 await frames(3)
 var solo="--solo" in OS.get_cmdline_user_args()
 app.coop.active=not solo;app.coop.slot=0;app.coop.local_character=0;app.coop.simulation_only=true
 var selected=[]
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--rooms="):
   for n in arg.trim_prefix("--rooms=").split(","):selected.append(int(n)-1)
  if arg=="--verbose":debug=true
  if arg=="--human":imperfect=true
 if selected.is_empty():selected=range(app.Rooms.COUNT)
 for index in selected:
  app.start_room(index)
  for actor in app.actors:actor.network_remote=false;actor.locally_controlled=true
  await frames(8)
  if index==selected[0]:print("PHYSICS DELTA ",app.get_physics_process_delta_time())
  phase=0;age=0
  var nav=Navigator.new(app)
  nav.imperfect=imperfect
  var plan=Plans.for_room(index);var elapsed=0
  while phase<plan.size() and age<2800 and elapsed<30000 and app.screen=="play":
   var step=plan[phase];var actor=app.actors[int(step.owner)]
   app.coop.local_character=int(step.owner)
   for a in app.actors:a.motor=0
   app.key_direction=0
   nav.begin_frame()
   nav.age=age
   var desired_owner=1-int(step.owner) if step.kind in ["roll","balance"] else int(step.owner)
   if step.has("boots"):desired_owner=app.boots_owner if int(step.boots)<0 or step.kind=="gate" else int(step.boots)
   if app.boots_owner!=desired_owner:app.pass_requested=true
   elif solo and app.solo_controlled!=step.owner:app.action("swap_control")
   elif ("--rush" in OS.get_cmdline_user_args() or not nav.should_wait(actor,step)) and nav.drive(actor,step):
    if debug:print("STEP ",index+1,"/",phase," ",step," at ",actor.position," keys ",app.collected_keys," links ",app.world.link_states)
    phase+=1;age=0;nav.direction_input=0
   nav.finish_frame()
   if "--no-air-steering" in OS.get_cmdline_user_args() and actor.windborne:nav.direction_input=0
   app.key_direction=nav.direction_input
   app.jump_requested=nav.jump_requested
   app.drop_requested=nav.drop_requested
   app.ride_requested=nav.ride_requested
   age+=1;elapsed+=1
   await physics_frame
  app.key_direction=0
  if phase>=plan.size():await frames(200)
  var passed=app.screen in ["reunion","clear"]
  var detail={"room":index+1,"name":app.room.name,"passed":passed,"phase":phase,"steps":plan.size(),"frames":elapsed,"passes":app.passes,"keys":app.collected_keys.keys(),"links":app.world.link_states.duplicate(),"gate":app.gate_open,"seconds":snappedf(app.run_seconds,0.1),"stars":app.last_stars,"flies":app.world.hazards.collected_flies.size(),"hit":app.world.hazards.knock_reason}
  if not passed:
   detail.target=plan[mini(phase,plan.size()-1)]
   detail.positions=[str(app.actors[0].position),str(app.actors[1].position)]
   detail.velocities=[str(app.actors[0].velocity),str(app.actors[1].velocity)]
   detail.grounded=[app.actors[0].grounded(),app.actors[1].grounded()]
   detail.blocked=app.blocked_reason
   detail.boots=app.boots_owner
   detail.charge=app.world.seals.charge
   detail.trigger_times=app.world.hazards.trigger_times
   detail.thorns=app.world.playful.thorn_states
   detail.screen=app.screen
   detail.toys=app.world.toys.shared_state()
   detail.flowers=app.world.playful.flower_power
   detail.lift=app.world.lift_position
  results.append(detail);print("CAMPAIGN ",JSON.stringify(detail))
 if "--report=none" in OS.get_cmdline_user_args():
  var bad=results.filter(func(r):return not r.passed).size()
  print("RESULT ",results.size()-bad,"/",results.size()," complete input-only routes");quit(bad);return
 var report="res://../../work/v25-imperfect-routes.json" if imperfect else "res://../../work/campaign-v24-solo-report.json" if solo else "res://../../work/campaign-v24-report.json"
 var file=FileAccess.open(report,FileAccess.WRITE);file.store_string(JSON.stringify(results,"  "));file.close()
 var failed=results.filter(func(r):return not r.passed).size()
 print("RESULT ",results.size()-failed,"/",results.size()," complete input-only routes");quit(failed)
