extends SceneTree
var app
var checks=0
var failures=[]
func _initialize():call_deferred("run")
func frames(n: int):
 for i in range(n):await physics_frame
func check(ok: bool,message: String):
 checks+=1
 if not ok:failures.append(message)
 print("PASS: " if ok else "FAIL: ",message)
func start():
 app.start_room(8);await frames(30)
 app.actors[0].position=Vector2(100,1398);app.actors[0].velocity=Vector2.ZERO
 app.actors[1].position=Vector2(350,1398);app.actors[1].velocity=Vector2.ZERO
 await frames(5)
func run():
 app=load("res://main.tscn").instantiate();root.add_child(app);app.test_mode=true;app.set_process_input(false);await frames(3)
 await start();var coral=app.actors[1]
 check(coral.rolling and not coral.shows_boots and coral.collider.shape is CircleShape2D,"Waiting Coral is a barefoot round body")
 var before=coral.position;app.try_pass();await frames(45)
 check(coral.rolling and not coral.shows_boots and coral.collider.shape is CircleShape2D,"Active Coral remains barefoot and round after PASS")
 check(absf(coral.body_height-coral.radius*2)<0.01 and coral.position.distance_to(before)<1,"Passing to Coral does not grow or lift its collision body")
 app.key_direction=1;await frames(30)
 var x=coral.position.x;var angle=coral.roll_angle;await frames(80)
 check(coral.position.x>x+80 and absf((coral.roll_angle-angle)-(coral.position.x-x)/coral.radius)<0.03,"Rightward rolling rotation matches ground distance without sliding")
 check(coral.gait==0 and not coral.feet_ready,"Coral never runs a walking or footstep animation")
 app.key_direction=-1;await frames(35);x=coral.position.x;angle=coral.roll_angle;await frames(65)
 check(coral.position.x<x-60 and coral.roll_angle<angle,"Reversing direction reverses the rolling animation")
 app.key_direction=0;await frames(90)
 check(absf(coral.velocity.x)<1,"Controlled Coral eases to a stop after release")
 check(absf(wrapf(coral.roll_angle+coral.rest_turn,-PI,PI))<0.03,"After stopping, Coral settles its face upright")
 var pose=coral.roll_angle+coral.rest_turn;app.try_pass();await frames(2)
 check(absf(angle_difference(pose,coral.roll_angle+coral.rest_turn))<0.05,"Passing away preserves Coral's resting orientation without a snap")
 await frames(42);app.try_pass();await frames(42);app.key_direction=1;await frames(35)
 angle=coral.roll_angle;app.jump_requested=true;await frames(25)
 check(coral.position.y<1300 and coral.roll_angle>angle and coral.rolling and not coral.shows_boots,"Coral bounces through a jump while retaining its rolling spin")
 app.key_direction=0;await frames(170)
 check(coral.position.y<=1401 and coral.is_on_floor(),"Coral lands safely after the bounce")
 # Direct support-plane check of the actual rendered rolling silhouette.
 var support_ok=true
 for turn in [0.0,0.7,1.6,2.7,4.1,5.5]:
  var scale=Vector2.ONE*coral.unit
  var center=coral.rolling_center(turn,scale);var support=-INF
  for p in coral.ROLL_OUTLINES[1]:support=maxf(support,center.y+(p*scale).rotated(turn).y)
  support_ok=support_ok and absf(support)<0.15
 check(support_ok,"The rolling artwork touches the floor at every sampled angle")
 app.start_room(1);await frames(30);coral=app.actors[1]
 coral.position=Vector2(640,648);coral.velocity=Vector2.ZERO;app.actors[0].position=Vector2(350,648);await frames(20)
 check(app.try_pass() and coral.collider.shape is CircleShape2D,"Coral can receive control inside the low passage without standing up")
 for style in ["classic","raincloud","confetti","garden"]:
  coral.boot_style=style;check(not coral.shows_boots and coral.rolling,"Boot style "+style+" never puts shoes on Coral")
 app.action("reduced_motion");await frames(20)
 check(coral.rolling and not coral.shows_boots and coral.reduced_motion,"Reduced motion preserves Coral's barefoot rolling form")
 app.action("pause");app.action("settings");app.action("access");app.action("preview");await frames(20)
 app.pass_requested=true;await frames(45);var practice=app.control_preview.actors[1]
 check(practice.wearer and practice.rolling and not practice.shows_boots and practice.collider.shape is CircleShape2D,"Practice uses the same barefoot Coral after passing")
 var f=FileAccess.open("res://../../work/coral-report.json",FileAccess.WRITE);f.store_string(JSON.stringify({"checks":checks,"passed":checks-failures.size(),"failures":failures},"  "));f.close()
 print("RESULT: ",checks-failures.size(),"/",checks);quit(failures.size())
