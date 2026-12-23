extends SceneTree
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
	await frames(2)
	var unique={}
	for day in range(298,322):
		var d=Data.daily(day);unique[d.variant]=true
		check(Data.decode(d.code)==d,"Daily code preserves arrangement %d"%d.variant)
		app.start_room(d.index,d);await frames(30)
		var initial=app.boots_owner
		var start_positions=[app.actors[0].position,app.actors[1].position]
		app.action("restart");await frames(30)
		check(app.boots_owner==initial and app.actors[0].position.distance_to(start_positions[0])<1 and app.actors[1].position.distance_to(start_positions[1])<1,"Retry restores arrangement %d"%d.variant)
		for tick in range(3000):
			if app.screen!="play":
				if app.screen=="reunion":await frames(150)
				break
			preload("res://tests/play_driver.gd").move(app,tick,initial,d.variant)
			await physics_frame
		check(app.screen=="clear","Arrangement %d completes through real move/pass input"%d.variant)
		if app.screen!="clear": print("STATE ",d.variant," ",app.boots_owner," ",app.passes," ",app.actors[0].position," ",app.actors[1].position)
	check(unique.size()==24,"Every arrangement appears once in a 24-day cycle")
	var legacy=true
	for day in range(291,298):
		if Data.daily(day).index!=posmod(day*5+3,8) or Data.daily(day).variant!=-1: legacy=false
	check(legacy,"Previously shared daily codes retain their original rooms")
	var report={"checks":checks,"passed":checks-failed.size(),"failures":failed}
	var f=FileAccess.open("res://../../work/daily-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
	print("RESULT: ",checks-failed.size(),"/",checks," passed");quit(0 if failed.is_empty() else 1)
