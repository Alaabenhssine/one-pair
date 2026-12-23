extends SceneTree
var app
var checks=0
var failures=0
func _initialize():call_deferred("run")
func check(ok:bool,text:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL ",text)
func place(a:Vector2,b:Vector2):
	for i in range(2):
		app.actors[i].position=a if i==0 else b
		app.actors[i].velocity=Vector2.ZERO;app.actors[i].reset_physics_interpolation()
func run():
	app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false);app.set_physics_process(false)
	app.progress.completed=range(app.Rooms.COUNT)
	var milestones=0
	for room in range(app.Rooms.COUNT):
		app.start_bot_room(room)
		await physics_frame
		place(Vector2(415,-500),Vector2(485,-500))
		app.set_boots_owner(0,false);app.transfer_left=0
		app.bot.player_pass()
		check(app.boots_owner==1,"Room %d: the player can request Mint's boots"%(room+1))
		app.transfer_left=0;app.bot.player_pass()
		check(app.boots_owner==0,"Room %d: the player can give the boots at any plan step"%(room+1))
		for phase in range(app.bot.plan.size()):
			var task=app.bot.plan[phase]
			if int(task.owner)!=1 or int(task.key)<0:continue
			milestones+=1;app.collected_keys={int(task.key):1};app.bot.phase=phase
			check(app.bot.player_reached(app.actors[1],task,Vector2(task.point[0],task.point[1])),"Room %d: collected seed %d remains complete away from its waypoint"%[room+1,task.key])
			var mint_position=app.actors[0].position
			app.bot.skip_satisfied()
			check(app.bot.phase>phase,"Room %d: a finished job cannot strand the plan"%(room+1))
			check(app.actors[0].position==mint_position,"Room %d: reconciliation does not teleport Mint"%(room+1))
	print("CAMPAIGN: 120 rooms, ",milestones," completed-player-seed states checked")
	app.start_bot_room(10);await physics_frame
	app.collected_keys={0:0,1:1};app.set_boots_owner(1,false);app.transfer_left=0;app.bot.phase=3
	place(Vector2(250,1250),Vector2(700,800))
	app.bot.step()
	check(app.bot.phase>=4 and app.bot.assist_hint.contains("boots"),"Room 11 screenshot: the completed seed is recognised and Mint asks for the missing handoff")
	var before=app.boots_owner;app.bot.player_pass()
	check(app.boots_owner==before and app.bot.call_until>app.run_seconds,"A distant request calls Mint without teleporting the boots")
	place(Vector2(250,1250),Vector2(310,1100));app.transfer_left=0
	check(app.bot.player_pass_ready(),"The real nearby handoff is enabled even though the old route wanted Coral to keep the boots")
	app.bot.player_pass();app.bot.skip_satisfied()
	check(app.boots_owner==0 and app.bot.phase>=5,"The handoff releases Mint to work on the next pod")
	app.start_bot_room(1);await physics_frame
	place(Vector2(415,-500),Vector2(485,-500));app.set_boots_owner(1,false);app.transfer_left=0
	app.bot.plan=[{"owner":1,"key":-1,"point":[560,1000],"kind":"walk","boots":1}];app.bot.phase=0
	app.bot.player_pass();app.run_seconds+=4;app.transfer_left=0;app.bot.step()
	check(app.boots_owner==0,"Mint does not immediately give back a pair that the player deliberately passed")
	app.bot.player_pass()
	check(app.boots_owner==1,"The player can request the pair back without waiting for the plan")
	app.transfer_left=0;place(Vector2(415,-500),Vector2(800,-500));app.bot.player_pass()
	check(app.boots_owner==1,"Distance checks still protect free-choice handoffs")
	app.start_bot_room(117);await physics_frame
	app.collected_keys={0:1,1:0,2:0,3:1,4:1,5:0};app.bot.phase=33
	place(Vector2(285,532),Vector2(190,640));app.bot.manual_handoff_phase=30
	app.bot.skip_satisfied()
	check(app.bot.phase==33 and app.bot.handoff_index()==-1,"A past handoff cannot skip the player's later climb in another stage")
	app.start_bot_room(13);await physics_frame
	place(Vector2(670,1250),Vector2(690,1090));app.world.ferry_body.position=Vector2(610,1250)
	var bank=app.bot.navigator.stand_surface(app.actors[0])
	check(bank.position.x==610 and bank.size.x==210,"A permanent bank takes priority over a departing ferry under the same feet")
	app.start_bot_room(0);await physics_frame
	place(Vector2(415,-500),Vector2(485,-500));app.set_boots_owner(0,false);app.transfer_left=0
	var height=app.actors[1].standing_height
	app.make_solid(Rect2(455,-500-height*.80,90,height*.25));await physics_frame
	app.bot.player_pass()
	check(app.boots_owner==0 and app.blocked_reason=="space","A requested exchange still respects the receiving friend's headroom")
	print("RESULT ",checks-failures,"/",checks," campaign cooperation checks")
	quit(0 if failures==0 else 1)
