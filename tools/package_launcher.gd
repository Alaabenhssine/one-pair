extends SceneTree
## Package the approved raster artwork into launcher sizes and Android layers.
## This resamples artwork and checks masks; it does not redraw the characters.
const MASTER="res://artwork/launcher-v1/characters-master.png"
const DEST="res://assets/branding/"
var art:Image
var checks={}
func _initialize():call_deferred("run")
func backdrop(size:int)->Image:
	var image=Image.create(size,size,false,Image.FORMAT_RGBA8)
	var center=Color("397a60");var edge=Color("103b32")
	for y in range(size):
		for x in range(size):
			var radius=Vector2(float(x)/size-.4,float(y)/size-.35).length()/0.8
			image.set_pixel(x,y,center.lerp(edge,clampf(radius,0,1)))
	return image
func place(canvas:Image,source:Image,scale:float,offset=Vector2i.ZERO):
	var image=source.duplicate();image.resize(roundi(source.get_width()*scale),roundi(source.get_height()*scale),Image.INTERPOLATE_LANCZOS)
	canvas.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),(canvas.get_size()-image.get_size())/2+offset)
func mask(source:Image,shape:String)->Image:
	var image=source.duplicate();var size=image.get_width()
	for y in range(size):
		for x in range(size):
			var unit=Vector2((x+.5)/size*2-1,(y+.5)/size*2-1)
			var inside=unit.length()<=1 if shape=="circle" else pow(absf(unit.x),5)+pow(absf(unit.y),5)<=1
			if not inside:image.set_pixel(x,y,Color.TRANSPARENT)
	return image
func save(image:Image,name:String):assert(image.save_png(DEST+name)==OK)
func run():
	art=Image.load_from_file(MASTER);assert(art and not art.is_empty());art.convert(Image.FORMAT_RGBA8)
	checks.source_size=[art.get_width(),art.get_height()]
	checks.source_has_alpha=art.detect_alpha()!=Image.ALPHA_NONE
	assert(checks.source_has_alpha)
	art=art.get_region(art.get_used_rect())
	var center=Vector2(art.get_size())*.5;var radius=0.0
	for y in range(art.get_height()):
		for x in range(art.get_width()):
			if art.get_pixel(x,y).a>.25:radius=maxf(radius,Vector2(x,y).distance_to(center))
	# The opaque subject fits the central 66dp circle on a 108dp layer.
	var foreground=Image.create(432,432,false,Image.FORMAT_RGBA8)
	place(foreground,art,130.0/radius)
	save(foreground,"launcher-foreground-432.png")
	var max_radius=0.0
	for y in range(432):
		for x in range(432):
			if foreground.get_pixel(x,y).a>.25:max_radius=maxf(max_radius,Vector2(x-216,y-216).length())
	checks.adaptive_subject_radius_px=max_radius;checks.adaptive_safe_radius_px=132
	assert(max_radius<=132)
	var background=backdrop(432);save(background,"launcher-background-432.png")
	var adaptive=background.duplicate();adaptive.blend_rect(foreground,Rect2i(0,0,432,432),Vector2i.ZERO)
	# Android masks expose the central 72dp of each 108dp layer.
	var visible=adaptive.get_region(Rect2i(72,72,288,288));visible.resize(512,512,Image.INTERPOLATE_LANCZOS)
	save(mask(visible,"squircle"),"app-icon-512.png")
	var legacy=mask(visible,"squircle");legacy.resize(192,192,Image.INTERPOLATE_LANCZOS);save(legacy,"launcher-192.png")
	var review_dir=ProjectSettings.globalize_path("res://../../work/app-icon-v1/")
	var circle=mask(visible,"circle");circle.save_png(review_dir+"icon-circle.png")
	var square=mask(visible,"squircle");square.save_png(review_dir+"icon-rounded.png")
	# A small wallpaper-like proof shows actual launcher reading sizes.
	var proof=Image.create(900,470,false,Image.FORMAT_RGBA8);proof.fill(Color("f5eee1"))
	for item in [[square,48,590,82],[square,64,700,74],[square,96,580,225],[circle,96,710,225]]:
		var image=item[0].duplicate();image.resize(item[1],item[1],Image.INTERPOLATE_LANCZOS)
		proof.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(item[2],item[3]))
	var large=square.duplicate();large.resize(400,400,Image.INTERPOLATE_LANCZOS)
	proof.blend_rect(large,Rect2i(0,0,400,400),Vector2i(35,35));proof.save_png(review_dir+"launcher-preview.png")
	checks.output_sizes={"legacy":[192,192],"adaptive_foreground":[432,432],"adaptive_background":[432,432],"project_icon":[512,512]}
	var file=FileAccess.open(review_dir+"asset-checks.json",FileAccess.WRITE);file.store_string(JSON.stringify(checks,"  "));file.close()
	print("Launcher assets packaged; subject radius ",max_radius," / 132 px safe zone.")
	quit()
