extends SceneTree
const Campaign=preload("res://scripts/temple_rooms.gd")
const Hud=preload("res://scripts/temple_hud.gd")
## Fixtures test mechanisms and touch controls; campaign_playthrough proves routes
## separately using movement inputs without moving actors or objective states.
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
 app.actors[who].position=at
 app.actors[who].velocity=Vector2.ZERO
 app.actors[who].reset_physics_interpolation()
func tap(rect:Rect2):
 for down in [true,false]:
  var e=InputEventScreenTouch.new()
  e.position=rect.get_center()+app.position
  e.pressed=down
  app._input(e)
func run():
 app=load("res://main.tscn").instantiate()
 app.test_mode=true
 root.add_child(app)
 app.set_process_input(false)
 await frames(3)
 var seen={}
 for n in range(120):
  var r=Campaign.get_room(n)
  var signature=var_to_str([r.surfaces,r.ceilings,r.lift,r.ferry,r.links,r.flowers,r.hazards,r.toys,r.keys,r.home])
  seen[signature]=true
  if n<60:continue
  var supports=r.surfaces.duplicate()
  supports.append(Rect2(0,1400,863,65))
  for f in r.flowers:
   for at in [f.a,f.b]:
    check(supports.any(func(p):return absf(p.position.y-at.y)<1 and at.x>=p.position.x+35 and at.x<=p.end.x-35),"Room %d: flower sits on a supported landing"%(n+1))
 check(seen.size()==120,"All 120 rooms have distinct geometry and mechanisms")
 app.start_room(90)
 place(0,Vector2(328,1399));place(1,Vector2(50,1399))
 await frames(150)
 check(app.world.toys.bloom_state==0,"Standing on a manual bell never changes the path automatically")
 check(app.hit(Hud.RIDE_CONTROL.get_center())=="ride","Bell rooms expose the normal touch interaction")
 tap(Hud.RIDE_CONTROL)
 await frames(10)
 check(app.world.toys.bloom_state==1,"Tapping Ring changes the blossoms once")
 await frames(150)
 check(app.world.toys.bloom_state==1,"Remaining on a bell keeps the selected path")
 app.start_room(71)
 await frames(3)
 var toys=app.world.toys
 var dock=toys.docks[0]
 var c=toys.crates[int(dock.crate)]
 c.pos=Vector2(dock.x,dock.y);c.vy=0
 await frames(5)
 check(c.get("docked",false),"A crate clicks into its authored socket")
 place(0,c.pos-Vector2(70,1));app.key_direction=1
 await frames(80);app.key_direction=0
 check(c.pos.distance_to(Vector2(dock.x,dock.y))<1,"Walking against a docked crate cannot knock it off its switch")
 app.start_room(60)
 var bed=app.world.hazards.thorn_beds[0]
 place(0,Vector2(bed.get_center().x,1399))
 await frames(8)
 check(app.screen=="knockout" and app.retry_reason=="thorns","A visible bramble starts the appropriate loss animation")
 await frames(150)
 check(app.screen=="retry","A bramble loss reaches a usable retry screen")
 tap(app.Stars.RETRY_BUTTON)
 await frames(8)
 check(app.screen=="play" and app.level==60 and app.passes==0 and app.collected_keys.is_empty(),"Retry rebuilds the same room with clean puzzle state")
 var path="user://hard-migration-%d.json"%OS.get_process_id()
 var saved=app.progress.duplicate(true)
 saved.rules_version=9;saved.completed=[0,60,119]
 saved.bests={"0":10,"60":15};saved.coop_bests={"0":11,"60":16};saved.stars={"0":3,"60":3}
 var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify(saved));f.close()
 app.save_path=path;app.load_progress()
 check(app.progress.bests.has("0") and not app.progress.bests.has("60") and app.progress.stars.has("0") and not app.progress.stars.has("60"),"Rebuilt-room records reset while original room records remain")
 check(app.progress.completed.has(119) and app.progress.collection==saved.collection,"Migration preserves unlocked rooms and the cosmetic collection")
 DirAccess.remove_absolute(path)
 print("RESULT ",checks-failed,"/",checks," hard campaign checks")
 quit(failed)
