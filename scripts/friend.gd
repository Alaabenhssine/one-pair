extends CharacterBody2D
## A single shared pair determines shape and jumping. Online control stays with
## the chosen character independently of who currently wears the boots.
var identity: int = 0
var wearer: bool = false
var locally_controlled: bool = false
var controlled: bool:
	get: return wearer or locally_controlled
var unit: float = 1.0
var terrain_mask: int = 1
var motor: float = 0.0
var pace: float = 1.0
var jump_enabled: bool = false
var jump_buffer: float = 0.0
var coyote: float = 0.0
var jump_speed: float = 700.0
var step_lift_left: float = 0.0
var drop_left=0.0
var drop_bodies=[]
const WALK_SPEED=195.0
var running: bool = true
var reduced_motion: bool = false
var art: Texture2D
var boot_art: Texture2D
var boot_style: String = "classic"
var scarf: bool = false
var scarf_style="scarf"
var scarf_variant_art:Texture2D
const SCARF_REGIONS={"sky-scarf":Rect2(80,70,1125,550),"rose-scarf":Rect2(80,635,1125,550)}
var new_boot_art:Texture2D
var dye_art:Texture2D
var scarf_art: Texture2D = preload("res://assets/game/coral-scarf-v1.png")
var collider: CollisionShape2D
var gait: float = 0.0
var roll_angle: float = 0.0
var facing: float = 1.0
var body_heading: float = 0.0
var previous_body_heading: float = 0.0
const TURN_TIME = 0.16
var role_pulse: float = 0.0
var landing_pulse: float = 0.0
var landed_speed: float = 0.0 # downward speed of this frame's landing (0 otherwise)
var was_grounded: bool = false
var idle_time: float = 0.0
var previous_gait: float = 0.0
var previous_roll_angle: float = 0.0
var angular_velocity: float = 0.0
var travelled: Vector2 = Vector2.ZERO
var ground_speed: float = 0.0
var walk_blend: float = 0.0
var shadow_alpha: float = 0.13
var shadow_local: Vector2 = Vector2.ZERO
var old_shadow_local: Vector2 = Vector2.ZERO
var shadow_angle: float = 0.0
var shadow_visible: bool = true
var blink_art: Texture2D
var relief_art: Texture2D
var alert_art: Texture2D
var at_home: bool = false
var celebrating: bool = false
var celebration_time: float = 0.0
var rest_turn: float = 0.0
var was_at_home: bool = false
var relief_time: float = 0.0
var relief_delay: float = 0.0
var relief_weight: float = 0.0
var worry_weight: float = 0.0
var blink_clock: float = 0.0
var blink_weight: float = 0.0
var body_lean: float = 0.0
var feet_ready: bool = false
var foot_local: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var old_foot_local: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var foot_anchor: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var foot_anchor_angle: Array[float] = [0.0,0.0]
var foot_angle: Array[float] = [0.0,0.0]
var old_foot_angle: Array[float] = [0.0,0.0]
var foot_phase: Array[float] = [0.0,0.5]
var foot_planted: Array[bool] = [false,false]
var foot_has_ground: Array[bool] = [false,false]
var foot_swing: Array[float] = [1.0,1.0]
var foot_duration: Array[float] = [0.2,0.2]
var foot_from: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var foot_to: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var foot_goal_angle: Array[float] = [0.0,0.0]
var foot_heading: Array[float] = [0.0,0.0]
var old_foot_heading: Array[float] = [0.0,0.0]
var foot_start_heading: Array[float] = [0.0,0.0]
var foot_goal_heading: Array[float] = [0.0,0.0]
var foot_lift: Array[float] = [20.0,20.0]
var was_walking: bool = false
var windborne=false
var air_stretch=0.0
var stop_sway=0.0
var last_visual_speed=0.0
var dust_clock=0.0
var dust=[]
var takeoff_pulse=0.0
var landing_strength=1.0
var network_remote=false
var network_floor=false
var network_normal=Vector2.UP
var knock_progress=-1.0
var network_support=0
var network_support_x=0.0
var ground_query=PhysicsRayQueryParameters2D.new()
var face_meshes={}
var reaction=""
var reaction_time=0.0
var reaction_duration=1.0
const REACTION_STAR=preload("res://assets/icons/star.png")

func react(kind:String,duration:float=.6):
	if knock_progress>=0:return
	reaction=kind;reaction_time=duration;reaction_duration=duration
	if kind=="joy":relief_time=maxf(relief_time,.28);relief_delay=0
var rise_wall=KinematicCollision2D.new()
var rise_landing=KinematicCollision2D.new()

func grounded()->bool:return false if windborne else (network_floor if network_remote else is_on_floor())
func surface_normal()->Vector2:return network_normal if network_remote else get_floor_normal()

func network_pose()->Array:
	var normal=surface_normal()
	return [position.x,position.y,velocity.x,velocity.y,gait,roll_angle,body_heading,facing,1 if grounded() else 0,normal.x,normal.y,
		foot_local[0].x,foot_local[0].y,foot_local[1].x,foot_local[1].y,foot_angle[0],foot_angle[1],foot_heading[0],foot_heading[1],
		ground_speed,walk_blend,body_lean,shadow_local.x,shadow_local.y,shadow_angle,shadow_alpha,1 if shadow_visible else 0,rest_turn,
		landing_pulse,role_pulse,1 if at_home else 0,1 if celebrating else 0,network_support,network_support_x]

func apply_network_pose(data: Array):
	previous_gait=gait;previous_roll_angle=roll_angle;previous_body_heading=body_heading
	old_foot_local=foot_local.duplicate();old_foot_angle=foot_angle.duplicate();old_foot_heading=foot_heading.duplicate();old_shadow_local=shadow_local
	position=Vector2(data[0],data[1]);velocity=Vector2(data[2],data[3]);gait=data[4];roll_angle=data[5];body_heading=data[6];facing=data[7]
	network_floor=data[8]>0.5;network_normal=Vector2(data[9],data[10]);foot_local=[Vector2(data[11],data[12]),Vector2(data[13],data[14])]
	foot_angle=[float(data[15]),float(data[16])];foot_heading=[float(data[17]),float(data[18])];ground_speed=data[19];walk_blend=data[20]
	body_lean=data[21];shadow_local=Vector2(data[22],data[23]);shadow_angle=data[24];shadow_alpha=data[25];shadow_visible=data[26]>0.5
	rest_turn=data[27];landing_pulse=data[28];role_pulse=data[29];at_home=data[30]>0.5;celebrating=data[31]>0.5
	network_support=int(data[32]);network_support_x=float(data[33])

const BODY_REGIONS = [Rect2(55,25,466,501),Rect2(623,184,393,348),Rect2(75,571,404,417),Rect2(620,624,395,360)]
const FACE_REGIONS = [Rect2(203,160,257,216),Rect2(730,215,250,235),Rect2(210,685,245,239),Rect2(730,660,250,250)]
const BOOT_REGIONS = [Rect2(1140,678,354,287),Rect2(1165,231,330,296)]
const BODY_TARGETS = [Rect2(-94,-209,188,209),Rect2(-79,-125,158,125),Rect2(-66,-74,132,132),Rect2(-72.5,-67,145,125)]
const CORAL_SMILE = Rect2(789,337,120,96)
const COSMETIC_REGIONS = {
	"raincloud":[Rect2(91,552,418,387),Rect2(84,76,414,379)],
	"confetti":[Rect2(589,556,412,382),Rect2(587,76,416,379)],
	"garden":[Rect2(1093,556,403,384),Rect2(1091,76,407,379)]
}
const NEW_BOOT_REGIONS={
	"honeybee":[Rect2(72,560,433,388),Rect2(72,70,433,388)],
	"strawberry":[Rect2(568,560,435,388),Rect2(568,70,435,388)],
	"moonflower":[Rect2(1060,560,438,388),Rect2(1060,70,438,388)]}
# Support contours measured from the unchanged base atlas alpha. They follow
# the visible curl/hands as the sprite rolls, instead of letting them sink
# through the circular physics contact. Coordinates use BODY_TARGETS above.
const ROLL_OUTLINES = [
	[Vector2(64.53,23.02),Vector2(64.2,28.72),Vector2(63.55,30.62),Vector2(61.59,33.47),Vector2(58.32,36.32),Vector2(25.32,52.46),Vector2(14.87,55.31),Vector2(-7.02,56.26),Vector2(-13.56,55.31),Vector2(-26.63,51.51),Vector2(-33.82,47.71),Vector2(-42.31,41.06),Vector2(-50.48,30.62),Vector2(-53.75,23.97),Vector2(-64.2,-1.67),Vector2(-64.53,-7.37),Vector2(-64.2,-9.27),Vector2(-63.88,-10.22),Vector2(-62.9,-12.12),Vector2(-61.59,-14.01),Vector2(-29.57,-39.65),Vector2(22.38,-70.99),Vector2(25,-71.94),Vector2(38.06,-71.94),Vector2(43.95,-69.09),Vector2(46.23,-67.19),Vector2(47.87,-65.29),Vector2(48.85,-63.4),Vector2(50.15,-59.6)],
	[Vector2(70.85,20.67),Vector2(70.11,25.88),Vector2(69.75,26.92),Vector2(68.65,29.01),Vector2(67.91,30.05),Vector2(62.77,34.22),Vector2(28.27,50.88),Vector2(13.95,55.05),Vector2(-13.22,56.09),Vector2(-20.92,55.05),Vector2(-40.38,48.8),Vector2(-45.52,45.67),Vector2(-52.86,40.47),Vector2(-62.77,29.01),Vector2(-66.08,22.76),Vector2(-69.38,13.38),Vector2(-70.85,-4.33),Vector2(-69.75,-12.66),Vector2(-66.44,-23.08),Vector2(-59.1,-36.62),Vector2(-52.86,-43.91),Vector2(-41.85,-53.28),Vector2(-27.9,-60.58),Vector2(-17.25,-63.7),Vector2(-11.38,-64.74),Vector2(15.05,-63.7),Vector2(27.9,-59.53),Vector2(35.97,-55.37),Vector2(47.35,-45.99),Vector2(55.43,-35.58),Vector2(60.2,-26.2),Vector2(70.48,18.59)]
]
var radius: float:
	get: return 57.0 * unit
var rolling: bool:
	get: return not wearer
var shows_boots: bool:
	get: return wearer
var standing_height: float:
	get: return (225.0 if identity==0 else 167.0)*unit
var half_width: float:
	get: return 57.0 * unit
var body_height: float:
	get: return standing_height if wearer else radius*2.0

func _ready() -> void:
	ground_query.exclude=[get_rid()]
	# Friends share the stage but never collide with or move one another.
	collision_layer = 2; collision_mask = 1
	motion_mode = MOTION_MODE_GROUNDED
	floor_snap_length = 24 * unit
	floor_constant_speed = true
	max_slides = 8
	floor_max_angle = deg_to_rad(65)
	floor_stop_on_slope = true
	safe_margin = 0.12
	collider = CollisionShape2D.new()
	add_child(collider)
	blink_clock=1.1 if identity==0 else 2.6
	apply_role(wearer, false)

func standing_shape() -> CapsuleShape2D:
	var s = CapsuleShape2D.new()
	s.radius = radius; s.height = standing_height
	return s

func apply_role(next_wearer: bool, animate: bool = true) -> void:
	wearer = next_wearer
	if collider == null: return
	if shows_boots:
		collider.shape = standing_shape()
		collider.position = Vector2(0,-standing_height/2.0)
	else:
		var s = CircleShape2D.new(); s.radius = radius
		collider.shape = s
		collider.position = Vector2(0,-radius)
	# Keep the soles/contact point and velocity continuous through a transfer.
	# Replant the new pair locally rather than reusing the previous walk's anchors.
	feet_ready=false;foot_planted=[false,false];jump_buffer=0;coyote=0
	for leg in range(2):
		foot_local[leg]=Vector2((-30 if leg==0 else 30)*unit,0)
		foot_angle[leg]=0;foot_heading[leg]=body_heading
	if rolling and animate and grounded():angular_velocity=velocity.x/radius
	floor_stop_on_slope = shows_boots or locally_controlled
	floor_constant_speed = shows_boots or locally_controlled
	step_lift_left=0
	role_pulse=0.32 if animate else 0.0
	if shows_boots:rest_turn=0;roll_angle=0;previous_roll_angle=0
	if wearer:
		if animate: relief_time=0.30;relief_delay=0.14
	else:
		relief_time=0;relief_delay=0;relief_weight=0;worry_weight=0
	previous_gait=gait; previous_roll_angle=roll_angle
	previous_body_heading=body_heading
	old_foot_local=foot_local.duplicate(); old_foot_angle=foot_angle.duplicate()
	old_foot_heading=foot_heading.duplicate()
	old_shadow_local=shadow_local
	reset_physics_interpolation()

func drop_through()->bool:
	if not grounded() or drop_left>0:return false
	for body in get_parent().get_children():
		if not body is PhysicsBody2D or body==self or body is CharacterBody2D:continue
		for shape in body.get_children():
			if not shape is CollisionShape2D or not shape.one_way_collision or not shape.shape is RectangleShape2D:continue
			var box=Rect2(shape.global_position-shape.shape.size/2,shape.shape.size)
			if absf(global_position.y-box.position.y)<22 and global_position.x>box.position.x-half_width-8 and global_position.x<box.end.x+half_width+8:
				add_collision_exception_with(body);drop_bodies.append(body)
	if drop_bodies.is_empty():return false
	drop_left=0.60;floor_snap_length=0;velocity.y=90;step_lift_left=0;jump_buffer=0;coyote=0
	return true

func remember_foot_pose() -> void:
	for leg in range(2):
		old_foot_local[leg]=foot_local[leg]
		old_foot_angle[leg]=foot_angle[leg]
		old_foot_heading[leg]=foot_heading[leg]

func step(delta: float) -> void:
	if not running: return
	if drop_left>0:
		drop_left=maxf(0,drop_left-delta)
		if drop_left==0:
			for body in drop_bodies:
				if is_instance_valid(body):remove_collision_exception_with(body)
			drop_bodies.clear();floor_snap_length=24*unit
	remember_foot_pose()
	old_shadow_local=shadow_local
	previous_gait=gait; previous_roll_angle=roll_angle
	previous_body_heading=body_heading
	was_grounded = grounded()
	landed_speed=0.0
	jump_buffer=maxf(0,jump_buffer-delta)
	coyote=0.14 if was_grounded else maxf(0,coyote-delta)
	if controlled:
		var acceleration=1600.0 if motor==0 or motor*velocity.x<0 else 1350.0
		velocity.x = move_toward(velocity.x, motor * WALK_SPEED * unit * pace, acceleration * unit * pace * delta)
		if absf(motor)>0.01: facing = signf(motor)
		if shows_boots and jump_enabled and jump_buffer>0 and coyote>0 and drop_left==0:
			velocity.y=-jump_speed;jump_buffer=0;coyote=0;step_lift_left=0;was_grounded=false;takeoff_pulse=0.16
	else:
		if grounded():
			if shows_boots:
				# Finish the current step and brake on planted boots when deselected.
				velocity.x=move_toward(velocity.x,0,900.0*unit*pace*delta)
			else:
				var n = surface_normal()
				velocity.x += -n.x * n.y * 1200.0 * delta
				velocity.x = move_toward(velocity.x,0,9.0*unit*delta)
		velocity.x = clampf(velocity.x,-340.0*unit,340.0*unit)
	velocity.y += 1200.0 * delta
	var drive=motor if controlled else 0.0
	if shows_boots and absf(drive)>0.01: facing=signf(drive)
	if was_grounded and velocity.y>=0 and absf(drive)>0.01 and step_lift_left<=0 and drop_left==0:
		step_lift_left=step_rise(signf(drive)*maxf(absf(velocity.x)*delta,8*unit))
	if step_lift_left>0:
		if absf(drive)<0.01: step_lift_left=0
		else: velocity.y=-minf(360*unit,step_lift_left/delta)
	var before=position
	var fall_speed=velocity.y
	move_and_slide()
	travelled=position-before
	if step_lift_left>0:
		step_lift_left=maxf(0,step_lift_left+minf(0,travelled.y))
		if travelled.y>=-0.001: step_lift_left=0
	ground_speed=absf(travelled.x)/delta if grounded() else 0.0
	if not was_grounded and grounded():
		landing_pulse=0.18;landing_strength=clampf(fall_speed/900.0,0.35,1.2);landed_speed=fall_speed
		if not reduced_motion and fall_speed>200:
			for side in [-1,1]:dust.append({"at":global_position+Vector2(side*half_width*0.7,-2),"age":0.0})
	if shows_boots and grounded() and absf(travelled.x)>0.001:
		gait+=travelled.length()/(14*unit)
	if rolling:
		if grounded():
			var turn=travelled.length()*signf(travelled.x)/radius
			roll_angle+=turn; angular_velocity=turn/delta
		else:
			# Leaving a ledge retains spin; falling straight down does not add spin.
			roll_angle+=angular_velocity*delta
	if shows_boots:
		var heading_target=0.0 if facing>0 else PI
		body_heading=heading_target if reduced_motion else move_toward(body_heading,heading_target,PI*delta/TURN_TIME)
		update_feet(delta)
	var shadow_hit=ground_at(0)
	shadow_visible=not shadow_hit.is_empty()
	if shadow_visible:
		shadow_local=shadow_hit.position-global_position
		shadow_angle=atan2(shadow_hit.normal.x,-shadow_hit.normal.y)
	if was_walking and ground_speed<5 and grounded(): relief_time=0.25;relief_delay=0.06
	was_walking=ground_speed>25 and wearer and absf(motor)>0.01

func step_rise(forward: float) -> float:
	# A short, collision-tested clamber: never climb friends, arches or tall gates.
	var wall=rise_wall
	if not test_move(global_transform,Vector2(forward,0),wall,0.08): return 0
	if not wall.get_collider() is StaticBody2D or wall.get_normal().y<=-cos(floor_max_angle): return 0
	for n in range(1,21 if shows_boots else 11):
		var lift=n*(6.0 if shows_boots else 2.4)*unit
		if test_move(global_transform,Vector2(0,-lift),null,0.08): return 0
		var raised=global_transform.translated(Vector2(0,-lift))
		if test_move(raised,Vector2(forward,0),null,0.08): continue
		var landing=rise_landing
		if not test_move(raised.translated(Vector2(forward,0)),Vector2(0,lift+3*unit),landing,0.08): continue
		if not landing.get_collider() is StaticBody2D or landing.get_normal().y>-cos(floor_max_angle): continue
		var rise=lift-landing.get_travel().y
		if rise>2*unit: return rise+2*unit
	return 0

func ground_at(local_x: float, above: float=85.0, below: float=110.0) -> Dictionary:
	var from=global_position+Vector2(local_x,-above*unit)
	var to=global_position+Vector2(local_x,below*unit)
	ground_query.from=from;ground_query.to=to;ground_query.collision_mask=terrain_mask
	return get_world_2d().direct_space_state.intersect_ray(ground_query)

func foot_surface(local_x: float) -> Dictionary:
	# The shadow may find a floor far below us. A boot can only plant within reach.
	var hit=ground_at(local_x,31,22)
	if not hit.is_empty() and hit.normal.y<=-cos(floor_max_angle):return hit
	return {}

func foot_target(local_x: float, leg: int) -> Dictionary:
	# Keep the full tilted boot inside the stage, including the toe and shaft.
	# This limits only the next visual step, never the physical body or input.
	var hit=foot_surface(local_x)
	for attempt in range(2):
		var normal: Vector2=hit.get("normal",Vector2.UP)
		var bounded=keep_boot_inside(local_x,atan2(normal.x,-normal.y),leg)
		if is_equal_approx(bounded,local_x):break
		local_x=bounded
		hit=foot_surface(local_x)
	if hit.is_empty():hit={"position":global_position+Vector2(local_x,0),"normal":Vector2.UP,"missing":true}
	return hit

func keep_boot_inside(local_x: float, angle: float, leg: int) -> float:
	var world_x=global_position.x
	var origin=get_parent().global_position.x
	var from_left=world_x+local_x-origin
	if from_left>=125*unit and from_left<=863-125*unit:return local_x
	var size=boot_size(leg)*unit
	var half=absf(cos(angle))*size.x*0.5
	var shaft=sin(angle)*size.y
	return clampf(from_left,half-minf(0,shaft)+2*unit,863-half-maxf(0,shaft)-2*unit)+origin-world_x

func update_airborne_boots(delta: float) -> void:
	var span=30.0 if identity==0 else 24.0
	var rise=clampf(-velocity.y/740.0,0,1)
	var fall=clampf(velocity.y/420.0,0,1)
	var steer=clampf(velocity.x/(WALK_SPEED*unit*pace),-1,1)
	var blend=1.0-exp(-delta*24)
	for leg in range(2):
		var side=-1.0 if leg==0 else 1.0
		var trailing=side*facing<0.0
		var lift=lerpf(9.0,2.0,fall)+rise*(25.0 if trailing else 15.0)
		var target=Vector2(side*(span-5*rise)+steer*9*fall,-lift)*unit
		foot_local[leg]=foot_local[leg].lerp(target,blend)
		var pitch=(rise*(0.26 if trailing else -0.16)-fall*0.09)*facing
		foot_angle[leg]=lerp_angle(foot_angle[leg],pitch,blend)
		foot_local[leg].x=keep_boot_inside(foot_local[leg].x,foot_angle[leg],leg)
		foot_planted[leg]=false;foot_has_ground[leg]=false
		foot_heading[leg]=body_heading
	feet_ready=false

func update_feet(delta: float) -> void:
	if not grounded():
		update_airborne_boots(delta)
		return
	var span=30.0 if identity==0 else 24.0
	# At rest, finish one small recovery step at a time. Do not drag both
	# planted feet towards the body or leave an overextended final stride.
	var settle_leg=-1
	if feet_ready and ground_speed<5 and foot_swing[0]>=1 and foot_swing[1]>=1:
		var largest=10.0*unit
		for leg in range(2):
			var base=(-span if leg==0 else span)*unit
			var target=foot_target(base,leg)
			var error=absf(foot_anchor[leg].x-target.position.x)
			if not foot_has_ground[leg] and not target.get("missing",false):error+=12*unit
			if cos(foot_heading[leg])*facing<0: error+=20*unit
			if error>largest: largest=error;settle_leg=leg
	for leg in range(2):
		var phase=fposmod(gait/TAU+leg*0.5,1.0)
		var base=(-span if leg==0 else span)*unit
		if not feet_ready:
			var hit=foot_target(base,leg)
			foot_anchor[leg]=hit.get("position",global_position+Vector2(base,0))
			var normal: Vector2=hit.get("normal",Vector2.UP)
			foot_anchor_angle[leg]=atan2(normal.x,-normal.y)
			foot_has_ground[leg]=not hit.get("missing",false);foot_planted[leg]=foot_has_ground[leg]
			foot_swing[leg]=1.0
			foot_heading[leg]=0.0 if facing>0 else PI
		var phase_lift=phase>=0.6 and foot_phase[leg]<0.6
		var overreach=absf(foot_anchor[leg].x-global_position.x-base)>72*unit
		var recovering=leg==settle_leg
		if feet_ready and foot_swing[leg]>=1.0 and ((ground_speed>5 and (phase_lift or overreach)) or recovering):
			var surface_speed=travelled.length()/maxf(delta,0.001)
			foot_duration[leg]=0.18 if recovering else clampf(TAU*14*unit*0.4/maxf(surface_speed,1),0.12,0.32)
			var forward=26.4*unit*absf(surface_normal().y)+ground_speed*foot_duration[leg]
			var step_direction=facing if recovering else signf(travelled.x)
			var hit=foot_target(base if recovering else base+forward*step_direction,leg)
			var normal: Vector2=hit.get("normal",Vector2.UP)
			foot_from[leg]=foot_anchor[leg]
			foot_to[leg]=hit.get("position",global_position+Vector2(base if recovering else base+forward*step_direction,0))
			foot_goal_angle[leg]=atan2(normal.x,-normal.y)
			foot_has_ground[leg]=not hit.get("missing",false);foot_planted[leg]=false
			foot_lift[leg]=(10.0 if recovering else lerpf(14.0,25.0,walk_blend))*unit;foot_swing[leg]=0.0
			foot_start_heading[leg]=foot_heading[leg]
			foot_goal_heading[leg]=0.0 if step_direction>0 else PI
		if foot_swing[leg]<1.0:
			foot_swing[leg]=minf(1,foot_swing[leg]+delta/foot_duration[leg])
			var t=foot_swing[leg];var ease=smoothstep(0,1,t)
			foot_local[leg]=swing_sole(leg)-global_position
			# Roll off the toe, then lead with the heel before the next planted step.
			foot_angle[leg]=lerp_angle(foot_anchor_angle[leg],foot_goal_angle[leg],ease)+swing_pitch(t)*cos(foot_goal_heading[leg])
			foot_local[leg].x=keep_boot_inside(foot_local[leg].x,foot_angle[leg],leg)
			# Turn the lifted boot; a stance boot keeps its existing orientation.
			foot_heading[leg]=lerp_angle(foot_start_heading[leg],foot_goal_heading[leg],ease)
			if t>=1:
				foot_anchor[leg]=foot_to[leg];foot_anchor_angle[leg]=foot_goal_angle[leg]
				foot_planted[leg]=foot_has_ground[leg]
		else:
			# A stance foot never changes its world anchor or surface angle.
			foot_local[leg]=foot_anchor[leg]-global_position
			foot_angle[leg]=foot_anchor_angle[leg]
		# Replant when a ledge edge or changing support leaves an old anchor
		# below the body. A boot must never become a stretched ribbon.
		if absf(foot_local[leg].y)>56*unit or absf(foot_local[leg].x)>110*unit:
			var safe=foot_target(base,leg)
			foot_local[leg]=safe.position-global_position
			foot_anchor[leg]=global_position+foot_local[leg];foot_from[leg]=foot_anchor[leg];foot_to[leg]=foot_anchor[leg]
			foot_swing[leg]=1.0;foot_has_ground[leg]=not safe.get("missing",false);foot_planted[leg]=foot_has_ground[leg]
			foot_anchor_angle[leg]=atan2(safe.normal.x,-safe.normal.y);foot_angle[leg]=foot_anchor_angle[leg]
		foot_phase[leg]=phase
	if not feet_ready:
		old_foot_local=foot_local.duplicate();old_foot_angle=foot_angle.duplicate()
		old_foot_heading=foot_heading.duplicate()
	feet_ready=true

func swing_sole(leg: int) -> Vector2:
	var t=foot_swing[leg]
	var clearance=sin(t*PI)*foot_lift[leg]+boot_size(leg).x*0.5*unit*absf(sin(swing_pitch(t)))
	return foot_from[leg].lerp(foot_to[leg],smoothstep(0,1,t))-Vector2(0,clearance)

func swing_pitch(t: float) -> float:
	return sin(clampf(t/0.42,0,1)*PI)*0.22-sin(clampf((t-0.34)/0.66,0,1)*PI)*0.16

func _process(delta: float) -> void:
	if not is_visible_in_tree():return
	if running:
		reaction_time=maxf(0,reaction_time-delta)
		if reaction_time==0:reaction=""
		idle_time+=delta
		role_pulse = maxf(0,role_pulse-delta)
		landing_pulse = maxf(0,landing_pulse-delta)
		takeoff_pulse=maxf(0,takeoff_pulse-delta)
		var target=clampf(ground_speed/(WALK_SPEED*unit),0,1) if shows_boots and grounded() else 0.0
		walk_blend=move_toward(walk_blend,target,delta*9.0)
		var shadow_target=0.10*clampf(1.0-absf(shadow_local.y)/110.0,0,1) if shadow_visible else 0.0
		shadow_alpha=move_toward(shadow_alpha,shadow_target,delta*0.5)
		if at_home and not was_at_home: relief_time=0.42;relief_delay=0.12
		if celebrating: celebration_time+=delta;relief_time=0.3;relief_delay=0
		# Render-only spring settling, aerial stretch and small contact puffs.
		var air_target=clampf(absf(velocity.y)/1250.0,0,1)*0.07 if not grounded() else 0.0
		air_stretch=lerpf(air_stretch,air_target,1-exp(-delta*10))
		stop_sway=lerpf(stop_sway,clampf((last_visual_speed-velocity.x)/250.0,-1,1)*0.045,1-exp(-delta*9))
		last_visual_speed=velocity.x
		dust_clock+=delta
		if grounded() and absf(velocity.x)>75 and dust_clock>0.14 and not reduced_motion:
			dust_clock=0;dust.append({"at":global_position+Vector2(-signf(velocity.x)*half_width*0.6,-3),"age":0.0})
		for puff in dust:puff.age+=delta
		dust=dust.filter(func(p):return p.age<0.32)
		# A waiting friend gently rights their face while the collision stays put.
		if rolling and grounded() and absf(velocity.x)<15:
			rest_turn=lerp_angle(rest_turn, -roll_angle,1-exp(-delta*7))
		else: rest_turn=lerp_angle(rest_turn,0,1-exp(-delta*10))
		was_at_home=at_home
		if relief_delay>0: relief_delay=maxf(0,relief_delay-delta)
		else: relief_time=maxf(0,relief_time-delta)
		relief_weight=move_toward(relief_weight,1.0 if relief_time>0 and relief_delay<=0 else 0.0,delta*10)
		worry_weight=move_toward(worry_weight,1.0 if wearer and not grounded() and velocity.y>180 else 0.0,delta*10)
		blink_clock+=delta
		var cycle=fposmod(blink_clock,4.1+identity*0.8)
		blink_weight=0.0
		if cycle<0.08: blink_weight=cycle/0.08
		elif cycle<0.105: blink_weight=1.0
		elif cycle<0.205: blink_weight=1.0-(cycle-0.105)/0.1
		if reduced_motion: blink_weight=0
		var ground_lean=(foot_angle[0]+foot_angle[1])*0.1 if shows_boots and grounded() else 0.0
		body_lean=lerpf(body_lean,velocity.x/(WALK_SPEED*unit)*0.055+ground_lean,1-exp(-delta*12))
	queue_redraw()

func region(source: Rect2, target: Rect2, tint: Color=Color.WHITE) -> void:
	draw_texture_rect_region(art,target,source,tint)

func face_patch(texture: Texture2D, source: Rect2, target: Rect2, weight: float) -> void:
	if texture==null or weight<0.001: return
	# Retain the same feathered grid as one reusable mesh instead of allocating
	# nine polygon arrays on every animated face, every rendered frame.
	var key=str(source)+str(target)+str(texture.get_size())
	if not face_meshes.has(key):
		var knots=[0.0,0.09,0.91,1.0]
		var vertices=PackedVector3Array();var uvs=PackedVector2Array();var colors=PackedColorArray();var indices=PackedInt32Array()
		for row in range(4):
			for col in range(4):
				var uv=Vector2(knots[col],knots[row]);var at=target.position+uv*target.size
				vertices.append(Vector3(at.x,at.y,0));uvs.append((source.position+uv*source.size)/Vector2(texture.get_size()))
				colors.append(Color(1,1,1,0.0 if col==0 or col==3 or row==0 or row==3 else 1.0))
		for row in range(3):
			for col in range(3):
				var a=row*4+col;indices.append_array(PackedInt32Array([a,a+1,a+5,a,a+5,a+4]))
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_TEX_UV]=uvs;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_INDEX]=indices
		var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays);face_meshes[key]=mesh
	draw_mesh(face_meshes[key],texture,Transform2D.IDENTITY,Color(1,1,1,weight))

func draw_body(pose: int, target: Rect2) -> void:
	var source: Rect2=BODY_REGIONS[pose]
	region(source,target)
	var face: Rect2=FACE_REGIONS[pose]
	var face_target=Rect2(target.position+(face.position-source.position)/source.size*target.size,face.size/source.size*target.size)
	# Swap complete facial poses at the blink/response midpoint. Blending two
	# eye/mouth drawings creates doubled features, so opacity is only feathered
	# at the patch edge; movement and body settling remain interpolated.
	var feature_face: Rect2=FACE_REGIONS[2] if pose==0 and worry_weight>0.5 else face
	if reaction=="wonder" and reaction_time>0:
		face_patch(alert_art if identity==1 else art,FACE_REGIONS[identity],face_target,1.0)
	elif reaction=="close" and reaction_time>0:
		face_patch(art,FACE_REGIONS[2+identity],face_target,1.0)
	elif relief_weight>0.5 and worry_weight<=0.5: face_patch(relief_art,face,face_target,1.0)
	elif blink_weight>0.5: face_patch(blink_art,feature_face,face_target,1.0)
	elif pose==0 and worry_weight>0.5: face_patch(art,feature_face,face_target,1.0)
	# The reference's boot-wearing Coral has an alert, open-eyed smile.
	# Patch only the mouth, preserving the original eyes, freckles and clay.
	if pose==1 and relief_weight<=0.5 and worry_weight<=0.5:
		var mouth_target=Rect2(target.position+(CORAL_SMILE.position-source.position)/source.size*target.size,CORAL_SMILE.size/source.size*target.size)
		face_patch(alert_art,CORAL_SMILE,mouth_target,1.0)
	if scarf and identity==1:
		var accessory=Rect2(target.position+target.size*Vector2(0.07,0.75),target.size*Vector2(0.86,0.25))
		if scarf_variant_art and SCARF_REGIONS.has(scarf_style):draw_texture_rect_region(scarf_variant_art,accessory,SCARF_REGIONS[scarf_style])
		else:draw_texture_rect_region(scarf_art,accessory,Rect2(95,402,1108,552))

func boot_size(leg: int) -> Vector2:
	var source: Rect2=BOOT_REGIONS[leg]
	return Vector2(84,84*source.size.y/source.size.x) if identity==0 else Vector2(72,52)

func boot_cuff(boot: Transform2D, size: Vector2) -> Vector2:
	# The shaft is above the heel, and moves with the boot's pitch and turn.
	return boot*Vector2(-size.x*0.17,-size.y*0.85)

func draw_leg(hip: Vector2, cuff: Vector2, bend: float, shade: Color) -> void:
	var axis=cuff-hip
	if axis.length_squared()<1:return
	var normal=axis.normalized().orthogonal()
	var knee=hip.lerp(cuff,0.48)+normal*bend*unit
	var source: Rect2=BODY_REGIONS[identity]
	var patch=Rect2(source.position+source.size*Vector2(0.43,0.80),source.size*Vector2(0.14,0.13))
	var vertices=PackedVector2Array()
	var uvs=PackedVector2Array()
	var atlas_size=Vector2(art.get_size())
	for side in [-1,1]:
		for index in range(5):
			var t=(index if side<0 else 4-index)/4.0
			var center=hip.bezier_interpolate(hip.lerp(knee,0.75),cuff.lerp(knee,0.75),cuff,t)
			var width=lerpf(12.0,7.0,t)*unit
			vertices.append(center+side*width*normal)
			uvs.append((patch.position+patch.size*Vector2(0 if side<0 else 1,t))/atlas_size)
	draw_polygon(vertices,PackedColorArray([shade]),uvs,art)

func rolling_center(angle: float, visual_scale: Vector2) -> Vector2:
	var center=Vector2(0,-radius)
	if not grounded(): return bounded_body_center(center,angle,visual_scale,BODY_TARGETS[identity+2])
	var normal=surface_normal()
	var support=0.0
	for point in ROLL_OUTLINES[identity]:
		support=maxf(support,(point*visual_scale).rotated(angle).dot(-normal))
	center+=normal*(support-radius)
	var bounded=bounded_body_center(center,angle,visual_scale,BODY_TARGETS[identity+2])
	# A sideways presentation correction follows the same supporting plane.
	bounded.y-=normal.x/normal.y*(bounded.x-center.x)
	return bounded

func bounded_body_center(center: Vector2, angle: float, visual_scale: Vector2, target: Rect2) -> Vector2:
	var minimum=INF;var maximum=-INF
	for corner in [target.position,target.position+Vector2(target.size.x,0),target.end,target.position+Vector2(0,target.size.y)]:
		var x=(corner*visual_scale).rotated(angle).x
		minimum=minf(minimum,x);maximum=maxf(maximum,x)
	var origin=get_parent().global_position.x-global_position.x
	center.x=clampf(center.x,origin+2-minimum,origin+861-maximum)
	return center

func body_turn_scale(fraction: float) -> Vector2:
	var heading=lerpf(previous_body_heading,body_heading,fraction)
	var direction=1.0 if heading<PI*0.5 else -1.0
	# A small anticipation/compression hides the sprite flip without collapsing
	# the silhouette. The same transform includes every facial expression.
	var width=1.0 if reduced_motion else 1.0-0.16*pow(sin(heading),2)
	return Vector2(direction*width,1.0)

func displayed_sole(leg:int,fraction:float)->Vector2:
	var sole=old_foot_local[leg].lerp(foot_local[leg],fraction)
	return Vector2(clampf(sole.x,-89.0*unit,89.0*unit),clampf(sole.y,-55.0*unit,22.0*unit))

func align_deck_feet(deck: Rect2) -> void:
	if not shows_boots or not feet_ready:return
	var contact=deck.position.y-global_position.y
	for leg in range(2):
		if foot_swing[leg]<1.0:
			foot_from[leg]=deck_contact(foot_from[leg],deck)
			foot_to[leg]=deck_contact(foot_to[leg],deck)
			foot_local[leg]=swing_sole(leg)-global_position
			foot_local[leg].x=keep_boot_inside(foot_local[leg].x,foot_angle[leg],leg)
		else:
			foot_anchor[leg]=deck_contact(foot_anchor[leg],deck)
			foot_local[leg]=foot_anchor[leg]-global_position
	shadow_local.y=contact

func carry_foot_contacts(deck: Rect2, motion: Vector2) -> void:
	if not shows_boots or not feet_ready:return
	for leg in range(2):
		if is_deck_contact(foot_anchor[leg],deck):foot_anchor[leg]+=motion
		if is_deck_contact(foot_from[leg],deck):foot_from[leg]+=motion
		if is_deck_contact(foot_to[leg],deck):foot_to[leg]+=motion

func is_deck_contact(point: Vector2, deck: Rect2) -> bool:
	return point.x>=deck.position.x and point.x<=deck.end.x and absf(point.y-deck.position.y)<=8*unit

func deck_contact(point: Vector2, deck: Rect2) -> Vector2:
	# Correct stale collision samples near this deck. A boot reaching for the
	# bank keeps its own height, and the swing between contacts stays intact.
	if is_deck_contact(point,deck):point.y=deck.position.y
	return point

func boot_transform(leg: int, fraction: float, hop: float) -> Transform2D:
	var sole=displayed_sole(leg,fraction)-Vector2(0,hop)
	var angle=lerp_angle(old_foot_angle[leg],foot_angle[leg],fraction)
	var yaw=lerp_angle(old_foot_heading[leg],foot_heading[leg],fraction)
	var direction=1.0 if cos(yaw)>=0 else -1.0
	var turn_width=1.0 if reduced_motion else 1.0-0.28*absf(sin(yaw))
	sole.x=keep_boot_inside(sole.x,angle,leg)
	return Transform2D(angle,Vector2(unit*direction*turn_width,unit),0,sole)

func draw_boot(leg: int, size: Vector2, tint: Color) -> void:
	var rect=Rect2(-size.x/2,-size.y,size.x,size.y)
	if dye_art and preload("res://scripts/boot_dyes.gd").has(boot_style):
		draw_texture_rect_region(dye_art,rect,preload("res://scripts/boot_dyes.gd").region(boot_style,leg),tint)
	elif new_boot_art and NEW_BOOT_REGIONS.has(boot_style):
		draw_texture_rect_region(new_boot_art,rect,NEW_BOOT_REGIONS[boot_style][leg],tint)
	elif boot_art and COSMETIC_REGIONS.has(boot_style):
		draw_texture_rect_region(boot_art,rect,COSMETIC_REGIONS[boot_style][leg],tint)
	else:region(BOOT_REGIONS[leg],rect,tint)

func _draw() -> void:
	if art==null: return
	if knock_progress>=0:
		var t=knock_progress
		var fade=1.0-smoothstep(0.52,1.0,t)
		var hop=0.0 if reduced_motion else 520.0*t*t-355.0*t
		var angle=0.0 if reduced_motion else -facing*sin(t*PI)*0.52
		draw_set_transform(Vector2(0,hop-body_height*0.53),angle,Vector2(unit,unit))
		var pose=2+identity
		region(BODY_REGIONS[pose],BODY_TARGETS[pose],Color(1,1,1,fade))
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		return
	if not reduced_motion:
		for puff in dust:
			var t=puff.age/0.32;var at=to_local(puff.at)-Vector2(0,t*12)
			draw_circle(at,2+t*4,Color(0.89,0.84,0.65,(1-t)*0.32))
	var fraction=Engine.get_physics_interpolation_fraction() if running else 1.0
	draw_set_transform(old_shadow_local.lerp(shadow_local,fraction),shadow_angle,Vector2(1,0.16))
	for ring in [[1.12,0.16],[0.94,0.26],[0.74,0.42]]:
		draw_circle(Vector2.ZERO,half_width*ring[0],Color(0.19,0.24,0.19,shadow_alpha*ring[1]))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var phase_gait=lerpf(previous_gait,gait,fraction)
	var phase_roll=lerpf(previous_roll_angle,roll_angle,fraction)
	var impact=clampf(1.0-landing_pulse/0.18,0,1)
	var landing=(smoothstep(0,0.20,impact)*(1.0-smoothstep(0.20,0.86,impact))-0.25*sin(clampf((impact-0.60)/0.40,0,1)*PI))*landing_strength
	var squash=sin(role_pulse/0.32*PI)*0.09+landing*0.15-sin(takeoff_pulse/0.16*PI)*0.061
	if reduced_motion: squash=0
	var stretch=0.0 if reduced_motion else air_stretch
	var visual_scale=Vector2(unit*(1+squash-stretch*0.65),unit*(1-squash+stretch))
	if rolling and grounded() and not reduced_motion:
		# A soft contact patch at speed and a slow resting breath keep the clay
		# weight readable without changing collision size or lifting off the floor.
		var compression=clampf(absf(velocity.x)/(WALK_SPEED*unit*pace),0,1)*0.025
		var breath=sin(idle_time*2.0+identity)*0.004 if absf(velocity.x)<10 else 0.0
		visual_scale*=Vector2(1+compression-breath,1-compression+breath)
	var hop=0.0
	if celebrating and not reduced_motion:
		var beat=clampf((celebration_time-identity*0.12)/0.55,0,1)
		hop=sin(beat*PI)*22*unit
	if shows_boots:
		# The current wearer's body, feet and expressions share the same heading.
		var sole_average=(displayed_sole(0,fraction).y+displayed_sole(1,fraction).y)*0.5
		var baseline=52.0 if identity==0 else 42.0
		var breath=sin(idle_time*2.2)*0.004 if not reduced_motion and walk_blend<0.1 else 0.0
		visual_scale*=Vector2(1-breath,1+breath)
		visual_scale*=body_turn_scale(fraction)
		var bob=sin(phase_gait*2.0-0.5)*4.0*walk_blend if grounded() and not reduced_motion else 0.0
		var foot_offset=clampf(sole_average,-24*unit,18*unit)
		var body_angle=body_lean+stop_sway+sin(phase_gait)*0.018*walk_blend if not reduced_motion else 0.0
		if reaction_time>0 and not reduced_motion:body_angle+=sin((1-reaction_time/reaction_duration)*TAU)*.025*reaction_time/reaction_duration
		var weight_shift=clampf((displayed_sole(0,fraction).x+displayed_sole(1,fraction).x)*0.17,-11*unit,11*unit)
		var body_position=bounded_body_center(Vector2(weight_shift,foot_offset-(baseline+bob)*unit),body_angle,visual_scale,BODY_TARGETS[identity])
		if not reduced_motion:body_position.y+=landing*10*unit
		body_position.y-=hop
		var torso=Transform2D(body_angle,visual_scale,0,body_position)
		for leg in range(2):
			var boot=boot_transform(leg,fraction,hop)
			var size=boot_size(leg)
			var cuff=boot_cuff(boot,size)
			var offset=clampf((cuff.x-body_position.x)/unit*0.55,-39.0,39.0)
			var hip=torso*Vector2(offset*signf(visual_scale.x),-15)
			var tint=Color(0.94,0.96,0.94) if leg==0 else Color.WHITE
			draw_set_transform_matrix(Transform2D.IDENTITY)
			var bend=2.0 if reduced_motion else 3.0+9.0*clampf(-boot.origin.y/(39*unit),0,1)
			draw_leg(hip,cuff,bend*facing,tint)
			draw_set_transform_matrix(boot)
			draw_boot(leg,size,tint)
		draw_set_transform_matrix(torso)
		# Body, curl, freckles and expressions all face the boot direction.
		draw_body(identity,BODY_TARGETS[identity])
	else:
		var angle=phase_roll+rest_turn if not reduced_motion else 0.0
		draw_set_transform(rolling_center(angle,visual_scale)-Vector2(0,hop),angle,visual_scale)
		draw_body(2+identity,BODY_TARGETS[2+identity])
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if reaction in ["wonder","close"] and reaction_time>0 and not reduced_motion:
		var progress=1-reaction_time/reaction_duration
		for n in range(2):
			var side=-1 if n==0 else 1
			var at=Vector2(side*(half_width*.7+progress*8),-body_height-12-sin(progress*PI)*8)
			var size=10.0*(1-progress)*(.7+sin(minf(progress*5,1)*PI/2)*.3)
			draw_texture_rect(REACTION_STAR,Rect2(at-Vector2.ONE*size/2,Vector2.ONE*size),false,Color(1,1,1,1-progress))

