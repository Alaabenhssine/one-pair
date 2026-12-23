extends RefCounted
## Geometry is expressed in the supplied 863 Ãƒâ€” 1823 artwork coordinates.
## Arch posts are background decoration; the lintel is the low passage collider.

static var NAMES = preload("res://scripts/temple_rooms.gd").TITLES
const COUNT = preload("res://scripts/temple_rooms.gd").COUNT
const ORIGINAL_COUNT = preload("res://scripts/temple_rooms.gd").ORIGINAL_COUNT
const PAGE_COUNT = preload("res://scripts/temple_rooms.gd").PAGE_COUNT
const PAGE_SIZE = preload("res://scripts/temple_rooms.gd").PAGE_SIZE
const RECORD_PAGES = preload("res://scripts/temple_rooms.gd").RECORD_PAGES
static var CHAPTER_NAMES = preload("res://scripts/temple_rooms.gd").CHAPTER_NAMES
static var TARGETS = [1, 1, 1, 1, 1, 1, 1, 4, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]+preload("res://scripts/campaign_trials.gd").TARGETS

static func get_room(index: int) -> Dictionary:
	var room = {
		"name": NAMES[index], "scale": 1.0, "floor": PackedVector2Array(),
		"ceilings": [], "mint": Vector2.ZERO, "coral": Vector2.ZERO,
		"home": Rect2(610, 700, 249, 480), "gate": Rect2(),
		"switches": [], "hud_y": 1200.0, "buttons_y": 1410.0,
		"home_label": Vector2(776, 781), "hint": "Get BOTH friends home.",
		"platforms": [], "initial_speed": 0.0, "edge_inset": 0.0,
		"keys": [], "pad_roles": [], "spring": Rect2(), "mechanic":"push"
	}
	match index:
		0:
			room.scale = 1.5
			room.floor = PackedVector2Array([Vector2(0,1125),Vector2(863,1125)])
			room.mint = Vector2(175,1120); room.coral = Vector2(465,1120)
			room.home = Rect2(510,600,350,540)
			room.hud_y = 1250.0; room.buttons_y = 1460.0
			room.home_label = Vector2(744,644)
			room.hint = "Hold an arrow to walk. Release to brake."
		1:
			room.scale = 1.15
			room.floor = PackedVector2Array([Vector2(0,928),Vector2(334,1104),Vector2(863,1104)])
			room.ceilings = [Rect2(252,803,404,103)]
			room.mint = Vector2(105,980); room.coral = Vector2(300,1075)
			room.home = Rect2(578,700,282,430)
			room.home_label = Vector2(776,734)
			room.hint = "Roll clear of the arch, then pass."
		2:
			room.floor = PackedVector2Array([Vector2(0,851),Vector2(120,851),Vector2(123,940),Vector2(435,1080),Vector2(863,1080)])
			room.ceilings = [Rect2(462,899,140,61)]
			room.mint = Vector2(230,985); room.coral = Vector2(685,1077)
			room.hint = "Coral is clear. Pass to help them stop."
		3:
			room.scale = 1.2
			room.floor = PackedVector2Array([Vector2(0,963),Vector2(90,963),Vector2(130,1034),Vector2(175,1070),Vector2(340,1070),Vector2(390,1052),Vector2(435,1022),Vector2(460,1018),Vector2(485,1025),Vector2(548,1096),Vector2(863,1096)])
			room.mint = Vector2(345,1065); room.coral = Vector2(695,1093)
			room.gate = Rect2(520,790,102,306)
			room.switches=[Rect2(160,1035,170,70),Rect2(690,1061,130,70)]
			room.pad_roles=["roller","walker"]
			room.mechanic="cradle"
			room.home = Rect2(570,700,290,430)
			room.home_label = Vector2(782,653)
			room.hint = "Curl in the cradle. Stand on the leaf."
		4:
			room.floor = PackedVector2Array([Vector2(0,866),Vector2(363,1058),Vector2(583,1058),Vector2(610,1091),Vector2(650,1110),Vector2(711,1110),Vector2(750,1090),Vector2(779,1058),Vector2(863,1058)])
			room.ceilings = [Rect2(350,841,152,68)]
			room.mint = Vector2(140,933); room.coral = Vector2(570,1055)
			room.home = Rect2(595,700,265,440)
			room.home_label = Vector2.ZERO
			room.hint = "Catch the bounce. Pass beyond the arch."
			room.spring=Rect2(627,1091,77,23)
			room.mechanic="bounce"
		5:
			room.scale = 1.1
			room.floor = PackedVector2Array([Vector2(0,1090),Vector2(863,1090)])
			room.mint = Vector2(255,1087); room.coral = Vector2(620,1087)
			room.gate = Rect2(323,698,226,392)
			room.switches = [Rect2(75,1052,185,70),Rect2(612,1052,185,70)]
			room.home = Rect2(590,650,270,470)
			room.home_label = Vector2(783,747)
			room.hud_y = 1225.0; room.buttons_y = 1430.0
			room.hint = "One friend on each button. Unlock together."
		6:
			room.scale = 0.78
			room.edge_inset = 26.0
			# The bridge is a separate solid, leaving a real passage beneath it.
			# Walking off its left edge reaches the sloped scenic route. Rollers
			# fit the low entry; passes let the two friends take turns descending.
			room.floor = PackedVector2Array([Vector2(0,865),Vector2(244,940),Vector2(320,984),Vector2(400,1020),Vector2(520,1047),Vector2(650,1052),Vector2(730,1030),Vector2(800,1008),Vector2(863,1008)])
			room.platforms = [PackedVector2Array([Vector2(130,735),Vector2(220,735),Vector2(350,695),Vector2(470,669),Vector2(540,679),Vector2(630,728),Vector2(708,747),Vector2(708,800),Vector2(630,780),Vector2(540,731),Vector2(470,721),Vector2(350,747),Vector2(220,787),Vector2(130,787)])]
			room.mint = Vector2(145,732); room.coral = Vector2(245,724)
			room.home = Rect2(610,700,250,430)
			room.home_label = Vector2(785,779)
			room.hint = "One seed above. One below. Both friends home."
			room.keys=[Vector2(490,605),Vector2(310,907)]
			room.mechanic="two_routes"
		7:
			room.scale = 0.82
			room.floor = PackedVector2Array([Vector2(0,918),Vector2(320,1051),Vector2(863,1051)])
			room.ceilings = [Rect2(292,869,128,61)]
			room.mint = Vector2(95,952); room.coral = Vector2(815,1048)
			room.gate = Rect2(522,812,145,239)
			room.switches = [Rect2(427,1010,120,62),Rect2(690,1010,90,62)]
			room.home = Rect2(640,700,220,380)
			room.home_label = Vector2.ZERO
			room.hint = "Roll to the first button. Coral holds the other."
	# Completion includes the wall boundary and is tolerant of subpixel contact.
	room.home.size.x=864.0-room.home.position.x
	room.leaves=[
		[Vector2(310,1055),Vector2(610,1055),Vector2(780,1055)],
		[Vector2(75,902),Vector2(470,1035),Vector2(780,1035)],
		[Vector2(78,785),Vector2(350,975),Vector2(750,1015)],
		[Vector2(85,898),Vector2(458,952),Vector2(760,1030)],
		[Vector2(80,842),Vector2(660,1045),Vector2(800,995)],
		[Vector2(160,1025),Vector2(525,1025),Vector2(770,1025)],
		[Vector2(300,655),Vector2(610,665),Vector2(770,950)],
		[Vector2(85,888),Vector2(487,985),Vector2(735,985)]
	][index]
	return room

