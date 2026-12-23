extends SceneTree
const Campaign=preload("res://scripts/temple_rooms.gd")
var app
var checks=0
var failed=0
func _initialize():call_deferred("run")
func frames(n:int):
 for i in range(n):await physics_frame
func check(ok:bool,message:String):
 checks+=1
 if not ok:failed+=1
 print("PASS " if ok else "FAIL ",message)
func place(who:int,at:Vector2):
 app.actors[who].position=at;app.actors[who].velocity=Vector2.ZERO;app.actors[who].reset_physics_interpolation()
func run():
 app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
 await frames(4)
 var ordinary=true;var revised=true;var geometry={}
 for i in range(120):
  var room=Campaign.get_room(i)
  geometry[var_to_str([room.surfaces,room.links,room.lift,room.ferry,room.hazards,room.toys,room.home,room.flowers])]=true
  if i<10:ordinary=ordinary and not room.expert
  else:revised=revised and room.challenge_rules and room.revision==63 and room.expert
 check(ordinary and revised,"The first ten rooms retain their introduction; Rooms 11–120 use expert cooperation rules")
 check(geometry.size()==120,"The complete game still contains 120 distinct room layouts")
 app.start_room(5);await frames(12)
 var actor=app.actors[0];var before=actor.position;var velocity=actor.velocity
 var shape=actor.collider.shape;var height=shape.height;var radius=shape.radius
 actor.react("wonder",.8)
 app.world.delight.burst(actor.position,70)
 app.world.delight.wisp(Vector2(100,900),Vector2(700,700))
 app.world.delight.update(.016)
 check(actor.position==before and actor.velocity==velocity and actor.collider.shape.height==height and actor.collider.shape.radius==radius,"Wonder reactions and celebratory effects preserve the actor's physical body and movement")
 check(app.world.delight.particles.size()<=48 and app.world.delight.wisps.size()<=5,"Celebration effects have bounded particle counts for phones")
 app.action("pause");var frozen=actor.reaction_time;await frames(40)
 check(actor.reaction_time==frozen,"Pausing freezes character reaction animation")
 app.action("resume");await frames(110)
 check(actor.reaction=="" and app.world.delight.particles.is_empty(),"Reaction poses settle and celebration particles clear naturally")
 app.progress.reduced_motion=true;app.world.delight.burst(actor.position,12);app.world.delight.wisp(Vector2.ZERO,Vector2.ONE);app.world.delight.update(.05)
 check(app.world.delight.particles.is_empty() and app.world.delight.wisps.is_empty(),"Reduced motion suppresses bursts and travelling sparkle effects")
 app.progress.reduced_motion=false
 app.start_room(10);await frames(8)
 for i in range(6):app.collected_keys[i]=true
 place(0,Vector2(300,499));place(1,Vector2(315,499));await frames(100)
 check(app.gate_open and app.world.playful.exit_bloom>0,"A six-seed room opens and animates its door when both friends arrive")
 app.progress.completed=range(120)
 app.start_bot_room(5);await frames(8)
 var mint=app.actors[0];var stopped=mint.position
 app.bot.progress_clock=10.0;app.bot.progress_anchor=mint.position
 app.bot.watch_progress(mint,{"kind":"walk","key":-1},Vector2(800,700),.1)
 check(mint.position==stopped,"The revised bot cannot teleport past a difficult section")
 app.fail_room(1,"fall");await frames(95)
 check(app.screen=="retry","The new loss animation reaches Retry promptly")
 var key=InputEventKey.new();key.keycode=KEY_R;key.pressed=true;app._input(key);await frames(8)
 check(app.screen=="play" and app.level==5 and app.bot!=null,"A single Retry key restarts the same room with the bot preserved")
 var path="user://story-migration-%d.json"%OS.get_process_id()
 var saved=app.progress.duplicate(true);saved.rules_version=10;saved.completed=range(120)
 saved.rules_version=11
 saved.stars={"0":3,"4":2,"5":3,"59":3,"60":2,"119":3};saved.bests={"0":10,"5":10,"59":10,"60":15};saved.coop_bests=saved.bests.duplicate()
 var file=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(saved));file.close()
 app.save_path=path;app.load_progress()
 check(app.progress.stars.has("0") and app.progress.stars.has("4") and app.progress.stars.has("5") and not app.progress.stars.has("60") and not app.progress.stars.has("119") and not app.progress.stars.has("59"),"Migration resets only the 110 rebuilt room scores")
 check(app.progress.completed.size()==10 and app.latest_room()==10 and app.unlocked_room()==119 and app.progress.collection==saved.collection,"The expert journey restarts at room 11 while unlocked access and cosmetics survive")
 DirAccess.remove_absolute(path)
 print("RESULT ",checks-failed,"/",checks," story and animation checks")
 quit(failed)
