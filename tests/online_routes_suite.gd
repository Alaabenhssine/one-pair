extends SceneTree
const Driver=preload("res://tests/online_route_driver.gd")
var app
var results=[]
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
	app.coop.active=true;app.coop.slot=0;app.coop.local_character=0;app.coop.simulation_only=true
	var selected=-1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--room="):selected=int(arg.trim_prefix("--room="))
	for index in range(46):
		if selected>=0 and selected!=index:continue
		app.coop.local_character=0;app.start_room(index)
		# This fixture runs both independent players in one physics world. Network
		# ownership, synchronization and next-room votes have their own two-peer test.
		for actor in app.actors:actor.network_remote=false
		await frames(30)
		var previous=-1;var idle=0
		for tick in range(20000):
			if app.screen!="play":break
			Driver.move(app);await physics_frame
			var stage=int(app.world.get_meta("test_stage",0))
			if stage!=previous:previous=stage;idle=0
			else:idle+=1
			if idle>2800:break
		var passed=app.screen=="reunion" and app.home_count==2 and app.collected_keys.size()==2 and (app.gate==null or app.gate_open)
		results.append({"room":index+1,"solved":passed,"leaves":app.collected_leaves.size(),"seconds":app.run_seconds,"stage":previous})
		print("ROOM ",index+1," ","PASS" if passed else "FAIL"," stage ",previous," positions ",app.actors[0].position," / ",app.actors[1].position," keys ",app.collected_keys)
	var f=FileAccess.open("res://../../work/online-v19-routes-report.json",FileAccess.WRITE);f.store_string(JSON.stringify(results,"  "));f.close()
	var failures=results.filter(func(r):return not r.solved).size();print("TOTAL ",results.size()-failures,"/",results.size());quit(failures)
