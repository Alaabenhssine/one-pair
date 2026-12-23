extends SceneTree
var app
func _initialize():call_deferred("run")
func frames(n: int):
	for i in range(n):await physics_frame
class Comparison extends Node2D:
	var before: Texture2D
	var after: Texture2D
	var client_before=load("res://assets/screens/06-before-pass.png")
	var client_after=load("res://assets/screens/07-after-pass.png")
	var font=load("res://assets/fonts/Nunito-ExtraBold.ttf")
	func _draw():
		draw_rect(Rect2(0,0,1440,1050),Color("f7f4eb"))
		draw_string(font,Vector2(35,48),"ONE PAIR · Character comparison · v0.4",HORIZONTAL_ALIGNMENT_LEFT,-1,32,Color("193f38"))
		draw_string(font,Vector2(35,88),"Client reference",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("193f38"))
		draw_string(font,Vector2(755,88),"Updated game",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("193f38"))
		var region=Rect2(115,710,675,395)
		for row in range(2):
			var y=130+row*430
			draw_texture_rect_region(client_before if row==0 else client_after,Rect2(35,y,675,395),region)
			draw_texture_rect_region(before if row==0 else after,Rect2(755,y,675,395),region)
			draw_string(font,Vector2(35,y-12),"Before the pass" if row==0 else "After the pass / reaction",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("6a8f83"))
			draw_string(font,Vector2(755,y-12),"Live game capture" if row==0 else "Live game capture · 0.1 seconds after passing",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("6a8f83"))
		draw_string(font,Vector2(35,1014),"Comparison for visual review. Derived from flattened client screens; exact pixel identity is not certified.",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("6a8f83"))
func run():
	root.size=Vector2i(864,1824)
	app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true
	await frames(4);app.start_room(2);await frames(36)
	await RenderingServer.frame_post_draw
	var before=root.get_texture().get_image();before.save_png("res://../../work/characters-before-v04.png")
	app.try_pass();await frames(12)
	await RenderingServer.frame_post_draw
	var after=root.get_texture().get_image();after.save_png("res://../../work/characters-after-v04.png")
	root.remove_child(app);app.queue_free();await frames(2)
	root.size=Vector2i(1440,1050);root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var comparison=Comparison.new();comparison.before=ImageTexture.create_from_image(before);comparison.after=ImageTexture.create_from_image(after)
	root.add_child(comparison);await frames(2);await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../One-Pair-Character-Comparison.png")
	quit()
