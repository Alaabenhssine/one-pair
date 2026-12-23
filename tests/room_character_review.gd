extends SceneTree
var app
var captures=[]
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
class Board extends Node2D:
	var captures=[]
	var font=load("res://assets/fonts/Nunito-ExtraBold.ttf")
	func _draw():
		draw_rect(Rect2(0,0,1720,920),Color("f7f4eb"))
		draw_string(font,Vector2(24,42),"ONE PAIR · Character placement across all eight rooms · v0.4",HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color("193f38"))
		for index in range(8):
			var origin=Vector2(24+(index%4)*424,105+(index/4)*390)
			draw_string(font,origin-Vector2(0,14),"ROOM %02d"%(index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("193f38"))
			draw_texture_rect_region(captures[index],Rect2(origin,Vector2(400,348)),Rect2(0,430,864,752))
		draw_string(font,Vector2(24,894),"Live desktop captures at each room's starting state. Phone performance still requires device testing.",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("6a8f83"))
func run():
	root.size=Vector2i(864,1824)
	app=load("res://main.tscn").instantiate();root.add_child(app);await frames(3)
	for index in range(8):
		app.start_room(index)
		if app.actors.size()!=2:quit(1);return
		await frames(40);await RenderingServer.frame_post_draw
		var capture=root.get_texture().get_image()
		capture.save_png("res://../../work/room-v04-%02d.png"%(index+1))
		captures.append(ImageTexture.create_from_image(capture))
	root.remove_child(app);app.queue_free();await frames(2)
	root.size=Vector2i(1720,920);root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var board=Board.new();board.captures=captures;root.add_child(board)
	await frames(2);await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../One-Pair-Room-Review.png")
	quit()
