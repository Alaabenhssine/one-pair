extends SceneTree
## Drives Coral with normal controls while the shipping bot controls Mint.
const Navigator=preload("res://scripts/campaign_navigator.gd")
var app

func _initialize():
	call_deferred("run")

func run():
	if DisplayServer.get_name()=="headless":
		Engine.physics_ticks_per_second=960
		Engine.time_scale=8
		Engine.max_physics_steps_per_frame=16
	app=load("res://main.tscn").instantiate()
	app.test_mode=true
	root.add_child(app)
	app.set_process_input(false)
	app.progress.completed=range(app.Rooms.COUNT)
	var selected=[]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rooms="):
			for value in arg.trim_prefix("--rooms=").split(","):selected.append(int(value)-1)
	if selected.is_empty():selected=range(app.Rooms.COUNT)
	var passed=0
	var reports=[]
	for index in selected:
		app.open_online_room(index)
		app.action(app.hit(app.coop_ui.BOT_ROOM.get_center()))
		if not app.bot or app.coop.active or app.solo_controlled!=1:
			printerr("Play with Bot did not start as Coral")
			quit(1)
			return
		var navigator=Navigator.new(app)
		navigator.imperfect="--human" in OS.get_cmdline_user_args()
		var elapsed=0
		var stall=0
		var phase=-1
		var human_air_task={}
		while app.screen=="play" and elapsed<18000 and stall<2600:
			var bot=app.bot
			var task=bot.current_step()
			if phase!=bot.phase:
				stall=0
				phase=bot.phase
				if "--trace" in OS.get_cmdline_user_args():print("P ",phase," ",bot.current_step()," links ",app.world.link_states," ent ",app.world.bridge_entrants," cr ",app.world.bridge_crossers," pos ",app.actors[0].position," ",app.actors[1].position," boots ",app.boots_owner)
			app.key_direction=0
			navigator.begin_frame()
			navigator.age=stall
			if not task.is_empty():
				var desired=bot.boots_needed(task)
				if not app.actors[1].grounded() and not human_air_task.is_empty():
					navigator.drive(app.actors[1],human_air_task);app.key_direction=navigator.direction_input
				elif app.boots_owner==1 and desired==0 and app.actors[1].grounded() and app.actors[0].grounded():
					if app.pass_in_range():app.pass_requested=true
					else:
						# Respond to the physical request, including returning from
						# a higher landing. A far tap is only a call, not a transfer.
						var meeting=app.actors[0].position
						if app.bot.assist_marker.is_finite():
							var marked=app.bot.assist_marker+Vector2(0,22)
							if absf(marked.y-app.actors[1].position.y)<20:meeting=marked
						var help={"owner":1,"key":-1,"kind":"walk","point":[meeting.x,meeting.y]}
						human_air_task=help;navigator.drive(app.actors[1],help);app.key_direction=navigator.direction_input
				elif int(task.owner)==1 and desired==app.boots_owner and not navigator.should_wait(app.actors[1],task):
					human_air_task=task
					if not navigator.drive(app.actors[1],task):app.key_direction=navigator.direction_input
				elif int(task.owner)==0 and int(task.key)>=0 and app.room.get("expert",false):
					# Respond to the actual leaf requested by the companion, as a
					# player would; pod collection can happen before its centre.
					var rule=app.world.seals.rules(int(task.key))
					if int(rule.get("partner",-1))==1 and rule.has("pad") and not app.world.seals.held(int(task.key)):
						var support={"owner":1,"key":-1,"kind":"walk","boots":app.boots_owner,"point":rule.pad}
						human_air_task=support;navigator.drive(app.actors[1],support);app.key_direction=navigator.direction_input
			navigator.finish_frame()
			app.jump_requested=navigator.jump_requested
			app.drop_requested=navigator.drop_requested
			if "--trace" in OS.get_cmdline_user_args() and elapsed%120==0:print("T ",elapsed," coral ",app.actors[1].position," mint ",app.actors[0].position," intent ",bot.policy.intent if "policy" in bot else "old"," hint ",bot.assist_hint," rec ",bot.recovery.path if "recovery" in bot else []," ferry ",app.world.ferry_body.position if app.world.ferry_body else null," lift ",[app.world.lift_position,app.world.lift_active,app.world.lift_riders] if app.world.lift_body else []," dir ",navigator.direction_input," g ",app.actors[1].grounded())
			app.ride_requested=navigator.ride_requested
			elapsed+=1
			stall+=1
			await physics_frame
		var cleared=app.screen in ["reunion","clear"]
		if cleared:passed+=1
		var report={"room":index+1,"passed":cleared,"phase":phase,"seconds":snappedf(app.run_seconds,0.1)}
		if not cleared:
			report["task"]=app.bot.current_step()
			report["positions"]=app.actors.map(func(actor):return str(actor.position))
			report["seeds"]=app.collected_keys.keys()
			report["links"]=app.world.link_states.duplicate()
			report["reason"]=app.retry_reason
		print("BOT_ROOM ",JSON.stringify(report))
		reports.append(report)
	print("RESULT ",passed,"/",selected.size()," rooms with Mint as bot")
	# Release executables may not expose their script prints to a parent shell.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			var file=FileAccess.open(arg.trim_prefix("--report="),FileAccess.WRITE)
			if file:file.store_string(JSON.stringify({"passed":passed,"total":selected.size(),"results":reports}));file.close()
	quit(0 if passed==selected.size() else 1)
