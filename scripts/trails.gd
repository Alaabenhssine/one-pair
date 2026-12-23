extends RefCounted
## Cosmetic trails left behind by moving friends. Purely visual: no collision,
## no gameplay effect, and nothing at all in reduced-motion mode.

const KINDS=["sparkle","leafy","petals","bubbles","hearts","rainbow"]
var particles=[]
var spawn=[0.0,0.0]
var styles=["no-trail","no-trail"]
var random=RandomNumberGenerator.new()

func set_styles(values:Array):styles=values.duplicate()

func update(actors:Array,delta:float,calm:bool,clock:float):
	for p in particles:
		p.age+=delta;p.at+=p.v*delta;p.spin+=p.turn*delta
		match p.kind:
			"leafy","petals":p.v.y=minf(p.v.y+60*delta,80);p.v.x=sin(p.age*4+p.seed)*30
			"bubbles","hearts":p.v.y-=20*delta
	particles=particles.filter(func(p):return p.age<p.life)
	if calm:particles.clear();return
	for actor in actors:
		var id=actor.identity;var kind=styles[id] if id<styles.size() else "no-trail"
		if not kind in KINDS:continue
		spawn[id]=maxf(0,spawn[id]-delta)
		if actor.velocity.length()<45 or spawn[id]>0:continue
		spawn[id]=0.045 if kind=="rainbow" else 0.07
		var base=actor.position-Vector2(0,actor.body_height*(0.25 if kind in ["sparkle","rainbow"] else 0.5))
		emit(kind,base+Vector2(random.randf_range(-14,14),random.randf_range(-10,10)),clock)
	if particles.size()>160:particles=particles.slice(particles.size()-160)

func emit(kind:String,at:Vector2,clock:float):
	var p={"kind":kind,"at":at,"v":Vector2(random.randf_range(-25,25),random.randf_range(-30,10)),"age":0.0,"life":0.9,"spin":random.randf()*TAU,"turn":random.randf_range(-3,3),"seed":random.randf()*10,"hue":fposmod(clock*0.6,1.0)}
	match kind:
		"bubbles":p.v=Vector2(random.randf_range(-15,15),-40);p.life=1.2
		"hearts":p.v=Vector2(random.randf_range(-20,20),-55);p.life=1.0
		"leafy","petals":p.v=Vector2(0,20);p.life=1.3
		"rainbow":p.v=Vector2.ZERO;p.life=0.7
	particles.append(p)

func draw(canvas:CanvasItem):
	for p in particles:draw_particle(canvas,p)

func draw_particle(canvas:CanvasItem,p:Dictionary,origin:=Vector2.ZERO,scale:float=1.0):
	var k=p.age/p.life;var fade=1.0-k
	var at:Vector2=origin+p.at*scale
	match p.kind:
		"sparkle":
			var size=13.0*(1.0-k*0.6)*scale
			var points=PackedVector2Array()
			for n in range(8):points.append(at+Vector2.from_angle(p.spin+n*PI/4)*(size if n%2==0 else size*0.32))
			canvas.draw_colored_polygon(points,Color(1,0.9,0.45,fade))
			canvas.draw_circle(at,2.5*scale,Color(1,1,1,fade))
		"leafy","petals":
			var color=Color("8cc06a") if p.kind=="leafy" and int(p.seed)%3!=0 else Color("e9a54d") if p.kind=="leafy" else Color("f6b3c4") if int(p.seed)%2==0 else Color("fbd2dc")
			canvas.draw_set_transform(at,p.spin,Vector2(1,0.5)*scale)
			canvas.draw_circle(Vector2.ZERO,11,Color(color,fade))
			canvas.draw_line(Vector2(-7,0),Vector2(7,0),Color(color.darkened(0.3),fade*0.8),1.5,true)
			canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		"bubbles":
			var r=(8+k*9)*scale
			canvas.draw_arc(at,r,0,TAU,20,Color(0.75,0.92,1,fade*0.9),maxf(1.0,2*scale),true)
			canvas.draw_circle(at+Vector2(-r*0.35,-r*0.35),r*0.22,Color(1,1,1,fade))
		"hearts":
			var s=10.0*(1+k*0.4)*scale
			var points=PackedVector2Array()
			for n in range(24):
				var t=n/24.0*TAU
				points.append(at+Vector2(16*pow(sin(t),3),-(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t)))*s/16)
			canvas.draw_colored_polygon(points,Color(1,0.42,0.55,fade))
		"rainbow":
			canvas.draw_circle(at,10*(1-k*0.5)*scale,Color.from_hsv(fposmod(p.hue+p.seed*0.02,1.0),0.55,1.0,fade*0.85))
