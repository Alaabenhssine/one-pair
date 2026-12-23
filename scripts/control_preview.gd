extends Node2D
## Separate practice collision layers preserve a paused campaign's exact state.
const Friend=preload("res://scripts/friend.gd")
const BootFlight=preload("res://scripts/boot_flight.gd")
const Trails=preload("res://scripts/trails.gd")
const FLOOR_Y=1125.0
var app
var actors=[]
var boots_owner=0
var passes=0
var transfer_left=0.0
var press_weights={}
var had_transfer=false
var trails=Trails.new()
var trail_clock=0.0
var had_particles=false
func _process(delta:float):
	var transferring=transfer_left>0.0
	if had_transfer or transferring:queue_redraw()
	had_transfer=transferring
	var has_particles=not trails.particles.is_empty()
	if had_particles or has_particles:queue_redraw()
	had_particles=has_particles
	for id in ["left","right","pass","jump"]:
		var target=1.0 if id in app.pointer_ids.values() else 0.0
		var previous:float=press_weights.get(id,0.0)
		var next=target if app.progress.reduced_motion else move_toward(previous,target,delta*13.0)
		if next==previous:continue
		press_weights[id]=next
		app.queue_redraw()
func _draw():
	trails.draw(self)
	if actors.size()==2 and not app.progress.reduced_motion:
		BootFlight.draw(self,actors,boots_owner,transfer_left,1.25)
func _ready():
	z_index=1
	var trail:String=app.progress.collection.equipped.get("trail","no-trail")
	trails.set_styles([trail,trail])
	for rect in [Rect2(0,FLOOR_Y,863,130),Rect2(-80,400,80,900),Rect2(863,400,80,900)]:
		var body=StaticBody2D.new();body.collision_layer=4;body.collision_mask=8
		var collision=CollisionShape2D.new();var shape=RectangleShape2D.new();shape.size=rect.size
		collision.shape=shape;collision.position=rect.get_center();body.add_child(collision);add_child(body)
	for i in range(2):
		var actor=Friend.new();actor.identity=i;actor.wearer=i==0;actor.unit=1.25;actor.jump_enabled=true
		actor.art=app.atlas;actor.boot_art=app.cosmetic_atlas;actor.boot_style=app.progress.collection.equipped.boots;actor.dye_art=app.BootDyes.texture(app.atlas,actor.boot_style)
		actor.blink_art=app.blink_atlas;actor.relief_art=app.relief_atlas;actor.alert_art=app.alert_atlas
		actor.scarf=app.Collection.SCARF_COLORS.has(app.progress.collection.equipped.friend)
		actor.scarf_style=app.progress.collection.equipped.friend
		if Friend.SCARF_REGIONS.has(actor.scarf_style):actor.scarf_variant_art=app.get_scarf_atlas()
		if Friend.NEW_BOOT_REGIONS.has(actor.boot_style):actor.new_boot_art=app.get_boutique_atlas()
		actor.terrain_mask=4
		actor.position=Vector2(210 if i==0 else 535,FLOOR_Y-5);add_child(actor)
		actor.collision_layer=8;actor.collision_mask=4;actors.append(actor)
func step(delta: float):
	transfer_left=maxf(0,transfer_left-delta)
	if app.pass_requested and transfer_left<=0:
		app.pass_requested=false
		actors[boots_owner].apply_role(false);boots_owner=1-boots_owner;actors[boots_owner].apply_role(true);passes+=1;transfer_left=0.32;app.play_sound("pass");app.queue_redraw()
	app.pass_requested=false
	var direction=app.key_direction
	for value in app.pointer_ids.values():
		if value=="left": direction-=1
		elif value=="right": direction+=1
	direction=clampf(direction,-1,1)
	var walker=actors[boots_owner];var roller=actors[1-boots_owner]
	if app.jump_requested:walker.jump_buffer=0.14;app.jump_requested=false
	walker.motor=direction;roller.motor=0
	for actor in actors:
		actor.reduced_motion=app.progress.reduced_motion
	roller.step(delta);walker.step(delta)
	trail_clock+=delta
	trails.update(actors,delta,app.progress.reduced_motion,trail_clock)
