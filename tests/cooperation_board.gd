extends SceneTree
class Board extends Node2D:
	var images=[]
	var names=["Hold it for a friend","Share the only boots","Two routes. Two seeds.","Make it home together"]
	var font=load("res://assets/fonts/Nunito-ExtraBold.ttf")
	var heading=load("res://assets/fonts/LilitaOne-Regular.ttf")
	func _draw():
		draw_rect(Rect2(0,0,1280,820),Color("f7f4eb"))
		draw_string(heading,Vector2(40,70),"ONE PAIR",HORIZONTAL_ALIGNMENT_LEFT,-1,50,Color("193f38"))
		draw_string(font,Vector2(310,65),"Two friends who need each other.",HORIZONTAL_ALIGNMENT_LEFT,-1,29,Color("6a8f83"))
		for i in range(4):
			draw_string(font,Vector2(40+i*310,125),names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("193f38"))
			draw_texture_rect(images[i],Rect2(40+i*310,148,270,570),false)
		draw_string(font,Vector2(40,775),"Actual game captures • v0.8 desktop preview • No new APK built",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("6a8f83"))
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(1280,820);root.content_scale_size=Vector2i(1280,820)
	var board=Board.new()
	for name in ["room-04","boot-flight","room-07","reunion"]:
		var image=Image.load_from_file("res://../../work/v08-review/"+name+".png")
		board.images.append(ImageTexture.create_from_image(image))
	root.add_child(board);await process_frame;await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../One-Pair-Cooperation-v08.png");quit()
