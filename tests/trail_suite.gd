extends SceneTree
const Driver=preload("res://tests/play_driver.gd")
const Data=preload("res://scripts/collection.gd")
var app
var checks=0
var failed=[]
func _initialize(): call_deferred("run")
func check(ok: bool, message: String):
	checks+=1
	if not ok: failed.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func frames(n: int):
	for i in range(n): await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	for idx in range(8):
		app.start_room(idx);await frames(30)
		if idx in [2,3]:
			app.key_direction=-1
			for tick in range(800):
				await physics_frame
				if app.actors[0].position.x<90: break
			if idx==2:
				app.key_direction=1
				for tick in range(600):
					await physics_frame
					if app.actors[0].position.x>190: break
		for tick in range(2600):
			if app.screen!="play":
				if app.screen=="reunion":await frames(150)
				break
			Driver.move(app,tick,0)
			if idx==6 and app.actors[app.boots_owner].position.x>800: app.key_direction=0
			await physics_frame
		check(app.screen=="clear" and app.collected_leaves.size()==3,"Room %02d: all three leaves and both friends reach home through move/pass input"%(idx+1))
		if app.screen!="clear" or app.collected_leaves.size()!=3: print("TRAIL STATE ",idx," ",app.screen," ",app.collected_leaves," ",app.actors[0].position," ",app.actors[1].position)
	var tokens=app.progress.collection.tokens
	app.start_room(0);await frames(30)
	for tick in range(1000):
		if app.screen!="play":
			if app.screen=="reunion":await frames(150)
			break
		app.key_direction=1;await physics_frame
	check(app.progress.collection.tokens==tokens,"Replaying a completed leaf trail cannot duplicate its tokens")
	check(app.progress.collection.leaf_bests.size()==8,"Leaf records are retained independently for all eight rooms")
	app.start_room(3);await frames(30);app.key_direction=-1;await frames(450)
	check(app.collected_leaves.size()>0,"Detouring to the uphill leaf collects it")
	app.action("restart");await frames(3)
	check(not app.collected_leaves.has(0),"Retry restores uncollected trail leaves")
	var report={"checks":checks,"passed":checks-failed.size(),"failures":failed}
	var f=FileAccess.open("res://../../work/trail-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failed.size(),"/",checks," passed");quit(0 if failed.is_empty() else 1)
