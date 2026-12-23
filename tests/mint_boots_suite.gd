extends SceneTree
var app
var checks=0
var failures=[]
var capture=false
var folder="res://../../work/boots-v14-review"
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func check(ok: bool,message: String):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func shot(name: String):
 if not capture:return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+name+".png")
func start():
 app.start_room(8);await frames(30)
 app.actors[0].position=Vector2(180,1398);app.actors[0].velocity=Vector2.ZERO
 app.actors[1].position=Vector2(430,1398);app.actors[1].velocity=Vector2.ZERO
 await frames(20)
func run():
 capture="--capture-boots" in OS.get_cmdline_user_args()
 if capture:DirAccess.make_dir_recursive_absolute(folder)
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 await start();var mint=app.actors[0];var coral=app.actors[1]
 var shape=mint.collider.shape;var height=mint.body_height;var anchors=mint.foot_anchor.duplicate()
 check(mint.shows_boots and not mint.rolling and shape is CapsuleShape2D,"Selected Mint wears boots on a standing body")
 await shot("before-pass")
 check(app.try_pass(),"PASS selects Coral")
 check(mint.collider.shape==shape and mint.body_height==height and mint.foot_anchor==anchors,"Switching control preserves Mint's body and planted foot anchors")
 await frames(1);await shot("during-pass")
 var held=true
 for i in range(50):
  held=held and mint.shows_boots and not mint.rolling and mint.collider.shape==shape and not coral.shows_boots
  await frames(1)
 check(held,"Boots remain on Mint throughout every handoff frame; Coral stays barefoot")
 check(mint.feet_ready and absf(mint.foot_local[0].y)<8 and absf(mint.foot_local[1].y)<8,"Waiting Mint keeps both soles supported by the floor")
 await shot("coral-selected")
 for style in ["classic","raincloud","confetti","garden"]:
  mint.boot_style=style;coral.boot_style=style
  check(mint.shows_boots and not coral.shows_boots,"Waiting Mint retains the "+style+" boots")
 app.key_direction=1;await frames(65);app.key_direction=0;await frames(30)
 check(mint.shows_boots and coral.rolling and coral.position.x>490,"Coral rolls independently while Mint waits in its boots")
 check(app.try_pass() and mint.collider.shape==shape,"Returning control to Mint does not regrow or replace its body")
 await frames(45);app.key_direction=1;await frames(45);app.key_direction=0;var x=mint.position.x
 app.try_pass();await frames(90)
 check(absf(mint.velocity.x)<1 and mint.position.x-x<35,"Deselected Mint finishes its step and brakes without rolling away")
 app.progress.reduced_motion=true;app.apply_cosmetics();app.try_pass();await frames(45);app.try_pass();await frames(45)
 check(mint.shows_boots and not mint.rolling and not coral.shows_boots,"Reduced motion also keeps boots exclusively on Mint")
 await start();mint=app.actors[0];app.jump_requested=true;await frames(20);app.try_pass();await frames(20)
 check(mint.position.y<1370 and mint.shows_boots and mint.collider.shape is CapsuleShape2D,"Passing in midair keeps Mint's boots and standing shape")
 app.progress.reduced_motion=false;app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(30)
 var practice=app.control_preview.actors[0];shape=practice.collider.shape;app.pass_requested=true;await frames(1);await shot("practice-during-pass");await frames(45)
 check(not practice.wearer and practice.shows_boots and not practice.rolling and practice.collider.shape==shape,"Practice retains Mint's boots after switching to Coral")
 check(app.control_preview.actors[1].wearer and app.control_preview.actors[1].rolling and not app.control_preview.actors[1].shows_boots,"Practice Coral remains the barefoot rolling friend")
 await shot("practice-coral-selected")
 app.start_room(0);await frames(20);app.gate_open=true;app.gate.collision_layer=0;app.collected_keys={0:0,1:1}
 app.actors[0].position=Vector2(790,1398);app.actors[0].velocity=Vector2.ZERO
 app.actors[1].position=Vector2(735,1180);app.actors[1].velocity=Vector2.ZERO
 await frames(300)
 check(app.screen=="clear","Coral falls past booted Mint and both complete home on the doorway floor")
 app.start_room(0);await frames(20);app.gate_open=true;app.gate.collision_layer=0;app.collected_keys={0:0,1:1}
 app.actors[0].position=Vector2(500,1398);app.actors[0].velocity=Vector2.ZERO
 app.actors[1].position=Vector2(500,1180);app.actors[1].velocity=Vector2.ZERO
 await frames(150)
 check(app.screen=="play" and app.home_count==0 and absf(app.actors[0].position.y-app.actors[1].position.y)<2,"Friends overlap on the floor outside the doorway without completing the room")
 var f=FileAccess.open("res://../../work/mint-boots-report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
