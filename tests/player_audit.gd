extends SceneTree
var app
var audit={"version":"v0.7 baseline","hold_right_only":[],"next_room_taps":[]}
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
func tap(id: String):
	for hit in app.hitboxes:
		if hit.id==id:
			for pressed in [true,false]:
				var e=InputEventScreenTouch.new();e.index=42;e.position=app.position+hit.rect.get_center();e.pressed=pressed;app._input(e)
			return
func run():
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(3)
	for index in range(8):
		app.start_room(index);await frames(30);app.key_direction=1
		for tick in range(1440):
			if app.screen!="play":break
			await physics_frame
		audit.hold_right_only.append({"room":index+1,"cleared":app.screen=="clear","passes":app.passes})
	app.start_room(0)
	for i in range(8):
		app.complete_room();var before=app.level;tap("next")
		audit.next_room_taps.append({"before":before+1,"after":app.level+1,"screen":app.screen})
	print(JSON.stringify(audit))
	var file=FileAccess.open("res://../../work/player-audit-v07.json",FileAccess.WRITE);file.store_string(JSON.stringify(audit,"  "));file.close()
	quit()
