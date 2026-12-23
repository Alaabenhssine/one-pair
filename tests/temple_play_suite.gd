extends SceneTree
const Driver=preload("res://tests/temple_driver.gd")
var app
var results=[]
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false)
 await frames(3)
 var first=0;var selected=-1;var daily="--daily" in OS.get_cmdline_user_args()
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--from="):first=int(arg.trim_prefix("--from="))
  if arg.begins_with("--room="):selected=int(arg.trim_prefix("--room="))
 for variant in range(24 if daily else app.Rooms.COUNT):
  var idx=variant%8 if daily else variant
  var context=app.Collection.story(idx)
  if daily:context=app.Collection.daily(298+variant);idx=context.index
  if selected>=0 and idx!=selected:continue
  if idx<first:continue
  app.start_room(idx,context);await frames(30)
  var last=-1;var idle=0
  for tick in range(20000):
   if app.screen!="play":break
   Driver.move(app,app.room.initial_owner);await physics_frame
   var stage=int(app.world.get_meta("test_stage",0))
   if stage!=last:
    print("STEP ",idx+1," ",stage," poses ",app.actors[0].position," / ",app.actors[1].position," keys ",app.collected_keys," gate ",app.gate_open);last=stage;idle=0
   else:idle+=1
   if idle>2800:break
  if app.screen=="reunion":await frames(150)
  var passed=app.screen=="clear"
  results.append({"room":idx+1,"variant":variant,"leaves":app.collected_leaves.size(),"cleared":passed,"passes":app.passes,"keys":app.collected_keys.size(),"seconds":app.run_seconds,"stage":app.world.get_meta("test_stage",0)})
  print("RESULT ROOM ",idx+1," ",app.screen," owner ",app.boots_owner," positions ",app.actors[0].position," / ",app.actors[1].position," velocities ",app.actors[0].velocity," / ",app.actors[1].velocity," gate ",app.gate_open," pads ",app.pad_owners)
 var f=FileAccess.open("res://../../work/temple-daily-report.json" if daily else "res://../../work/temple-play-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(results,"  "));f.close()
 var failures=results.filter(func(r):return not r.cleared).size();print("TOTAL ",results.size()-failures,"/",results.size());quit(failures)
