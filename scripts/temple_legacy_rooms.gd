extends RefCounted
## Each chamber uses the full portrait playfield. Coordinates are physics units.
const TITLES=["First steps","Your turn","Borrowed balance","A place to wait","Wait for it","Open for a friend","Fewer handoffs","Together, home","Step by step","Canopy crossing","Lantern stairs","One way up","Mushroom grove","Rainy relay","Meet in the middle","Festival of two","Fern cascade","Sunbeam steps","Dewdrop crossing","The patient lift","Twin toadstools","Petal crown","Hidden terraces","Moonbeam climb","Raincloud ride","A little higher","Bloom balconies","Skyward garden","Amber waterfall","Winding branches","Firefly ferry","Take turns rising","Bouncy orchard","Cloud crown","Willow descent","Starlight steps","Across the mist","Meet at the top","Mossy trampolines","Two to the summit","Last light trail","Golden switchback","The long crossing","Lift a friend","Blossom reunion","Our way home"]
const COUNT=46
const PAGE_COUNT=6
static func slab(r: Dictionary,x: float,y: float,w: float,h: float=58):
 r.surfaces.append(Rect2(x,y,w,h))
static func pad(x: float,y: float)->Rect2:return Rect2(x-55,y-30,110,60)
static func get_room(index: int)->Dictionary:
 var r={"temple":true,"name":TITLES[index],"scale":0.60,"initial_owner":0,"initial_speed":0.0,"edge_inset":0.0,
 "floor":PackedVector2Array([Vector2(0,1400),Vector2(863,1400)]),"surfaces":[],"platforms":[],"ceilings":[],
 "mint":Vector2(120,357),"coral":Vector2(260,357),"home":Rect2(667,1140,196,278),"home_label":Vector2(765,1150),
 "gate":Rect2(),"switches":[],"pad_roles":[],"keys":[],"key_owners":[0,1],"leaves":[],"spring":Rect2(),"springs":[],
 "lift":{},"ferry":{},"biome":0,"hint":"Switch friends. Bring both friends home.","mechanic":"relay","hud_y":1465.0,"buttons_y":1580.0}
 match index:
  0:
   slab(r,0,360,620);slab(r,230,700,633);slab(r,0,1050,600)
   r.keys=[Vector2(440,185),Vector2(500,985)]
   r.switches=[pad(80,360),pad(790,700)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(530,310),Vector2(350,650),Vector2(470,1000)]
   r.hint="Mint's seed is high. Jump, then park on a button."
  1:
   slab(r,0,330,350);slab(r,200,650,663);slab(r,0,1010,620)
   slab(r,570,530,140,42);r.ceilings=[Rect2(570,530,140,42)]
   r.mint=Vector2(115,327);r.coral=Vector2(270,327)
   r.keys=[Vector2(640,440),Vector2(640,615)]
   r.switches=[pad(275,650),pad(785,650)];r.pad_roles=["roller","walker"];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(345,270),Vector2(760,600),Vector2(160,955)]
   r.mechanic="tunnel";r.hint="Share the boots. Roll under; jump over."
  2:
   slab(r,280,350,583);slab(r,0,700,635);slab(r,240,1040,623)
   r.mint=Vector2(740,347);r.coral=Vector2(595,347)
   r.keys=[Vector2(470,175),Vector2(110,635)]
   r.switches=[pad(790,350),pad(70,700)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(365,290),Vector2(510,635),Vector2(735,980)]
   r.hint="Start to the left. Leave a friend on each button."
  3,6:
   r.mechanic="lift";r.mint=Vector2(180,1388);r.coral=Vector2(730,1397)
   slab(r,300,390,370);slab(r,450,730,413);slab(r,320,1070,300)
   r.lift={"rect":Rect2(100,1390,160,26),"top":390.0,"pads":[pad(730,1400),pad(355,390)]}
   r.keys=[Vector2(520,215),Vector2(690,660)]
   r.leaves=[Vector2(350,330),Vector2(520,670),Vector2(480,1015)]
   r.hint="One rides. One holds a leaf switch. Return the favor."
   if index==6:
    r.mint=Vector2(683,1388);r.coral=Vector2(133,1397)
    r.surfaces=[];slab(r,193,350,370);slab(r,0,710,413);slab(r,243,1070,300)
    r.lift={"rect":Rect2(603,1390,160,26),"top":350.0,"pads":[pad(133,1400),pad(508,350)]}
    r.keys=[Vector2(330,175),Vector2(170,645)]
    r.leaves=[Vector2(480,290),Vector2(320,650),Vector2(370,1010)]
    r.hint="Trade places on the lift. Both seeds, both friends."
  4,7:
   r.mechanic="spring";r.mint=Vector2(160,1397);r.coral=Vector2(750,1397)
   slab(r,330,1080,270);slab(r,650,760,213)
   r.springs=[Rect2(175,1387,90,13),Rect2(480,1067,80,13)]
   r.keys=[Vector2(745,605),Vector2(430,1010)]
   r.leaves=[Vector2(260,1190),Vector2(590,875),Vector2(760,700)]
   r.hint="JUMP on a spring pad, then steer toward the next ledge."
   if index==7:
    r.mint=Vector2(703,1397);r.coral=Vector2(350,1397)
    r.surfaces=[];slab(r,263,1080,270);slab(r,0,760,213)
    r.springs=[Rect2(598,1387,90,13),Rect2(303,1067,80,13)]
    r.keys=[Vector2(118,605),Vector2(433,1010)]
    r.leaves=[Vector2(603,1190),Vector2(273,875),Vector2(100,700)]
    r.switches=[pad(120,760),pad(430,1080)];r.gate=Rect2(218,1160,62,240)
    r.home=Rect2(0,1140,195,278);r.home_label=Vector2(100,1150)
    r.hint="Hold the two high buttons. Open the way home together."
  5:
   slab(r,0,310,640);slab(r,220,620,643);slab(r,0,960,590)
   r.mint=Vector2(120,307);r.coral=Vector2(270,307)
   r.keys=[Vector2(450,135),Vector2(130,885)]
   r.switches=[pad(580,620),pad(130,960)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(550,255),Vector2(770,550),Vector2(460,900)]
   r.hint="Different floors. Both buttons. One open door."
  8:
   r.mint=Vector2(100,1397);r.coral=Vector2(370,1397);r.biome=3;r.mechanic="climb"
   for s in [Rect2(60,1260,200,48),Rect2(240,1120,200,48),Rect2(420,980,200,48),Rect2(600,840,263,48),Rect2(420,700,200,48),Rect2(600,560,263,48)]:r.surfaces.append(s)
   r.keys=[Vector2(740,450),Vector2(520,910)];r.switches=[pad(730,560),pad(520,980)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(150,1200),Vector2(330,1060),Vector2(510,640)]
   r.hint="Climb the small steps. Hold the high and middle buttons."
  9:
   r.mint=Vector2(150,897);r.coral=Vector2(720,897);r.biome=1;r.mechanic="ferry"
   slab(r,0,900,230);slab(r,630,900,233)
   r.ferry={"rect":Rect2(190,900,160,28),"end_x":510.0,"speed":115.0}
   r.keys=[Vector2(750,725),Vector2(100,825)];r.switches=[pad(80,900),pad(790,900)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(695,1387,90,13)]
   r.leaves=[Vector2(285,845),Vector2(480,845),Vector2(760,1350)]
   r.hint="Hold both buttons, then ride across for your own seed."
  10:
   r.mint=Vector2(730,1397);r.coral=Vector2(430,1397);r.biome=2;r.mechanic="climb"
   for s in [Rect2(600,1260,263,48),Rect2(420,1120,200,48),Rect2(240,980,200,48),Rect2(60,840,200,48),Rect2(240,700,200,48),Rect2(60,560,200,48)]:r.surfaces.append(s)
   r.keys=[Vector2(150,445),Vector2(330,905)];r.switches=[pad(150,560),pad(330,980)]
   r.home=Rect2(0,1140,195,278);r.gate=Rect2(218,1160,62,240)
   r.leaves=[Vector2(700,1200),Vector2(520,1060),Vector2(330,640)]
   r.hint="Follow the lanterns. Two friends light the way home."
  11:
   r.mint=Vector2(430,1388);r.coral=Vector2(120,1397);r.biome=3;r.mechanic="lift"
   slab(r,550,390,313);slab(r,0,730,320);slab(r,550,1070,313)
   r.lift={"rect":Rect2(350,1390,160,26),"top":390.0,"pads":[pad(120,1400),pad(730,390)]}
   r.keys=[Vector2(730,215),Vector2(120,660)]
   r.leaves=[Vector2(630,330),Vector2(150,670),Vector2(500,1010)]
   r.hint="The lift is shared. Help your friend reach the canopy."
  12:
   r.mint=Vector2(180,1397);r.coral=Vector2(600,1397);r.biome=3;r.mechanic="spring"
   slab(r,0,980,320);slab(r,550,980,313)
   r.springs=[Rect2(180,1387,90,13),Rect2(490,1387,90,13)]
   r.keys=[Vector2(120,815),Vector2(710,815)];r.switches=[pad(120,980),pad(710,980)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(220,1170),Vector2(650,920),Vector2(430,1330)]
   r.hint="JUMP on a spring pad. Meet on the two treetop buttons."
  13:
   r.mint=Vector2(110,497);r.coral=Vector2(110,1047);r.biome=1;r.mechanic="rain"
   slab(r,0,500,230);slab(r,630,500,233);slab(r,230,800,633);slab(r,0,1050,600)
   r.ferry={"rect":Rect2(190,500,160,28),"end_x":510.0,"speed":100.0}
   r.keys=[Vector2(750,335),Vector2(110,975)];r.switches=[pad(760,500),pad(110,1050)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(430,445),Vector2(450,740),Vector2(500,990)]
   r.hint="One crosses above. One waits below. Both unlock home."
  14:
   r.mint=Vector2(120,357);r.coral=Vector2(730,357);r.biome=2;r.mechanic="crossing"
   slab(r,0,360,300);slab(r,563,360,300);slab(r,323,520,217);slab(r,200,950,463)
   r.keys=[Vector2(730,185),Vector2(120,185)];r.switches=[pad(120,360),pad(730,360)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(380,937,90,13)]
   r.leaves=[Vector2(430,455),Vector2(330,890),Vector2(530,890)]
   r.hint="Trade sides for your seeds. The middle ledge joins both paths."
  15:
   r.mint=Vector2(140,1397);r.coral=Vector2(600,1397);r.biome=3;r.mechanic="finale"
   slab(r,0,1040,300);slab(r,563,1040,300);slab(r,250,650,363)
   r.springs=[Rect2(140,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1027,90,13),Rect2(635,1027,90,13)]
   r.keys=[Vector2(365,485),Vector2(500,485)];r.switches=[pad(80,1040),pad(790,1040)];r.gate=Rect2(645,1160,62,240)
   r.leaves=[Vector2(180,985),Vector2(680,985),Vector2(430,590)]
   r.hint="Two routes to the crown. Return to both balcony buttons."
 if index>=16:preload("res://scripts/temple_extra_rooms.gd").apply(index,r)
 # Alternate timed rides with the original partner-powered lift puzzles.
 if index in [6,11,25,37]:
  r.lift.mode="automatic";r.lift.speed=245.0 if index in [6,11] else 270.0
  r.lift.pads=[]
  r.hint="The lift keeps moving. Ride up, jump off, then bring your friend."
  if r.gate.has_area():r.hint="Catch the moving lift. Meet on both balcony buttons."
 return r
