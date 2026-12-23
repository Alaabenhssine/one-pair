extends SceneTree
func _initialize():call_deferred("run")
func run():
 var app=load("res://main.tscn").instantiate();app.test_mode=true;root.add_child(app)
 for i in range(3):await physics_frame
 var good=0
 for index in range(120):
  var texture=app.collection_ui.thumbnail(index)
  if texture!=null and texture.get_width()>0 and texture.resource_path.contains("temple-preview-%02d.png"%(index+1)):good+=1
 print("RESULT ",good,"/120 current room thumbnails")
 quit(0 if good==120 else 1)
