extends SceneTree
func _initialize():call_deferred("run")
func run():
	var app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app);app.set_process_input(false)
	app.offer_checked=true;app.open_online_room(0)
	var started=Time.get_ticks_msec();app.coop.find_partner()
	while Time.get_ticks_msec()-started<23000 and app.bot==null:await process_frame
	var seconds=(Time.get_ticks_msec()-started)/1000.0
	var good=app.bot!=null and app.screen=="play" and app.run_context.get("match_fallback",false) and seconds>=20.0 and seconds<22.0 and app.coop.socket==null
	print("RESULT ",1 if good else 0,"/1 real-time fallback at ",seconds," seconds")
	quit(0 if good else 1)
