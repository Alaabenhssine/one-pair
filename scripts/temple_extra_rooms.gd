extends RefCounted
## Thirty authored chambers. All surfaces use the same portrait physics scale.
static func apply(index: int,r: Dictionary):
 match index:
  16:
   # Fern cascade
   r.biome=0;r.mechanic="relay"
   r.mint=Vector2(100,337);r.coral=Vector2(245,337)
   r.surfaces=[Rect2(0,340,545,52),Rect2(250,670,613,52),Rect2(0,1030,550,52)]
   r.keys=[Vector2(400,175),Vector2(450,965)];r.leaves=[Vector2(470,285),Vector2(340,615),Vector2(370,975)]
   r.switches=[Rect2(30,310,110,60),Rect2(725,640,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Park above, wait below. Hold both buttons before going home."
  17:
   # Sunbeam steps
   r.biome=3;r.mechanic="climb"
   r.mint=Vector2(130,1397);r.coral=Vector2(370,1397)
   r.surfaces=[Rect2(50,1260,210,44),Rect2(220,1120,210,44),Rect2(395,980,210,44),Rect2(590,840,210,44),Rect2(415,700,210,44),Rect2(615,560,210,44)]
   r.keys=[Vector2(720,435),Vector2(500,905)];r.leaves=[Vector2(155,1205),Vector2(325,1065),Vector2(520,645)]
   r.switches=[Rect2(665,530,110,60),Rect2(445,950,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Follow the winding steps. Leave a friend at the middle button."
  18:
   # Dewdrop crossing
   r.biome=1;r.mechanic="ferry"
   r.mint=Vector2(130,757);r.coral=Vector2(735,757)
   r.surfaces=[Rect2(0,760,230,48),Rect2(630,760,233,48),Rect2(0,1100,530,48)]
   r.keys=[Vector2(755,600),Vector2(105,670)];r.leaves=[Vector2(300,705),Vector2(495,705),Vector2(400,1045)]
   r.switches=[Rect2(30,730,110,60),Rect2(725,730,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(490,1387,90,13),Rect2(75,1087,90,13)]
   r.hint="Open the gate together. Ride across for the seed matching your color."
   r.ferry={"rect":Rect2(190,760,160,28),"end_x":510,"speed":95}
  19:
   # The patient lift
   r.biome=2;r.mechanic="lift"
   r.mint=Vector2(180,1388);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(300,440,370,52),Rect2(450,770,413,52),Rect2(320,1090,300,52)]
   r.keys=[Vector2(510,280),Vector2(690,700)];r.leaves=[Vector2(355,385),Vector2(690,715),Vector2(365,1035)]
   r.switches=[Rect2(300,410,110,60),Rect2(635,740,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Raise your friend, then swap. Meet on the high and middle switches."
   r.lift={"rect":Rect2(100,1390,160,26),"top":440,"pads":[Rect2(535,1370,110,60),Rect2(300,410,110,60)]}
  20:
   # Twin toadstools
   r.biome=3;r.mechanic="spring"
   r.mint=Vector2(180,1397);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(0,1040,300,50),Rect2(565,960,298,50)]
   r.keys=[Vector2(110,885),Vector2(735,815)];r.leaves=[Vector2(195,1210),Vector2(670,905),Vector2(420,1330)]
   r.switches=[Rect2(55,1010,110,60),Rect2(680,930,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(150,1387,90,13),Rect2(485,1387,90,13)]
   r.hint="Bounce to different balconies. Both friends must hold their own button."
  21:
   # Petal crown
   r.biome=2;r.mechanic="finale"
   r.mint=Vector2(145,1397);r.coral=Vector2(600,1397)
   r.surfaces=[Rect2(0,1080,300,48),Rect2(563,1040,300,48),Rect2(270,680,325,48)]
   r.keys=[Vector2(370,525),Vector2(495,525)];r.leaves=[Vector2(190,1025),Vector2(680,985),Vector2(432.5,625)]
   r.switches=[Rect2(25,1050,110,60),Rect2(735,1010,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(145,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1067,90,13),Rect2(635,1027,90,13)]
   r.hint="Two mushroom routes, one high garden. Return together to the balcony buttons."
  22:
   # Hidden terraces
   r.biome=3;r.mechanic="relay"
   r.mint=Vector2(100,427);r.coral=Vector2(245,427)
   r.surfaces=[Rect2(0,430,610,52),Rect2(290,740,573,52),Rect2(0,1090,490,52)]
   r.keys=[Vector2(465,265),Vector2(390,1025)];r.leaves=[Vector2(535,375),Vector2(380,685),Vector2(310,1035)]
   r.switches=[Rect2(85,400,110,60),Rect2(725,710,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Park above, wait below. Hold both buttons before going home."
  23:
   # Moonbeam climb
   r.biome=1;r.mechanic="climb"
   r.mint=Vector2(733,1397);r.coral=Vector2(430,1397)
   r.surfaces=[Rect2(588,1250,210,44),Rect2(418,1100,210,44),Rect2(233,950,210,44),Rect2(43,800,210,44),Rect2(223,650,210,44),Rect2(33,500,210,44)]
   r.keys=[Vector2(138,375),Vector2(338,875)];r.leaves=[Vector2(693,1195),Vector2(523,1045),Vector2(328,595)]
   r.switches=[Rect2(83,470,110,60),Rect2(283,920,110,60)];r.gate=Rect2(218,1160,62,240)
   r.springs=[]
   r.hint="Follow the winding steps. Leave a friend at the middle button."
   r.home=Rect2(0,1140,195,278);r.home_label=Vector2(100,1150)
  24:
   # Raincloud ride
   r.biome=2;r.mechanic="rain"
   r.mint=Vector2(130,437);r.coral=Vector2(735,437)
   r.surfaces=[Rect2(0,440,230,48),Rect2(630,440,233,48),Rect2(230,720,633,48),Rect2(0,1010,560,48)]
   r.keys=[Vector2(755,280),Vector2(105,350)];r.leaves=[Vector2(300,385),Vector2(495,385),Vector2(400,955)]
   r.switches=[Rect2(30,410,110,60),Rect2(725,410,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(490,1387,90,13),Rect2(75,997,90,13),Rect2(690,707,90,13)]
   r.hint="Open the gate together. Ride across for the seed matching your color."
   r.ferry={"rect":Rect2(190,440,160,28),"end_x":510,"speed":110}
  25:
   # A little higher
   r.biome=3;r.mechanic="lift"
   r.mint=Vector2(430,1388);r.coral=Vector2(120,1397)
   r.surfaces=[Rect2(550,340,313,52),Rect2(0,710,320,52),Rect2(550,1060,313,52)]
   r.keys=[Vector2(730,180),Vector2(120,640)];r.leaves=[Vector2(730,285),Vector2(120,655),Vector2(520,1330)]
   r.switches=[Rect2(675,310,110,60),Rect2(65,680,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Raise your friend, then swap. Meet on the high and middle switches."
   r.lift={"rect":Rect2(350,1390,160,26),"top":340,"pads":[Rect2(65,1370,110,60),Rect2(675,310,110,60)]}
  26:
   # Bloom balconies
   r.biome=2;r.mechanic="spring"
   r.mint=Vector2(180,1397);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(0,940,340,50),Rect2(550,1040,313,50)]
   r.keys=[Vector2(110,785),Vector2(735,895)];r.leaves=[Vector2(200,1210),Vector2(670,985),Vector2(420,1330)]
   r.switches=[Rect2(55,910,110,60),Rect2(680,1010,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(155,1387,90,13),Rect2(485,1387,90,13)]
   r.hint="Bounce to different balconies. Both friends must hold their own button."
  27:
   # Skyward garden
   r.biome=0;r.mechanic="finale"
   r.mint=Vector2(145,1397);r.coral=Vector2(600,1397)
   r.surfaces=[Rect2(0,1020,300,48),Rect2(563,1100,300,48),Rect2(235,620,390,48)]
   r.keys=[Vector2(335,465),Vector2(525,465)];r.leaves=[Vector2(190,965),Vector2(680,1045),Vector2(430.0,565)]
   r.switches=[Rect2(25,990,110,60),Rect2(735,1070,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(145,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1007,90,13),Rect2(635,1087,90,13)]
   r.hint="Two mushroom routes, one high garden. Return together to the balcony buttons."
  28:
   # Amber waterfall
   r.biome=1;r.mechanic="relay"
   r.mint=Vector2(100,297);r.coral=Vector2(245,297)
   r.surfaces=[Rect2(0,300,500,52),Rect2(200,640,663,52),Rect2(0,970,590,52)]
   r.keys=[Vector2(355,135),Vector2(490,905)];r.leaves=[Vector2(425,245),Vector2(290,585),Vector2(410,915)]
   r.switches=[Rect2(55,270,110,60),Rect2(725,610,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Park above, wait below. Hold both buttons before going home."
  29:
   # Winding branches
   r.biome=2;r.mechanic="climb"
   r.mint=Vector2(130,1397);r.coral=Vector2(370,1397)
   r.surfaces=[Rect2(40,1270,210,44),Rect2(210,1140,210,44),Rect2(385,1010,210,44),Rect2(575,880,210,44),Rect2(405,750,210,44),Rect2(590,620,210,44),Rect2(410,490,210,44)]
   r.keys=[Vector2(515,365),Vector2(490,935)];r.leaves=[Vector2(145,1215),Vector2(315,1085),Vector2(695,565)]
   r.switches=[Rect2(460,460,110,60),Rect2(435,980,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Follow the winding steps. Leave a friend at the middle button."
  30:
   # Firefly ferry
   r.biome=3;r.mechanic="ferry"
   r.mint=Vector2(130,677);r.coral=Vector2(735,677)
   r.surfaces=[Rect2(0,680,230,48),Rect2(630,680,233,48),Rect2(0,1120,530,48)]
   r.keys=[Vector2(755,520),Vector2(105,590)];r.leaves=[Vector2(300,625),Vector2(495,625),Vector2(400,1065)]
   r.switches=[Rect2(30,650,110,60),Rect2(725,650,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(490,1387,90,13),Rect2(75,1107,90,13)]
   r.hint="Open the gate together. Ride across for the seed matching your color."
   r.ferry={"rect":Rect2(190,680,160,28),"end_x":510,"speed":125}
  31:
   # Take turns rising
   r.biome=2;r.mechanic="lift"
   r.mint=Vector2(683,1388);r.coral=Vector2(330,1397)
   r.surfaces=[Rect2(190,420,373,52),Rect2(0,760,413,52),Rect2(240,1110,300,52)]
   r.keys=[Vector2(330,260),Vector2(170,690)];r.leaves=[Vector2(510,365),Vector2(170,705),Vector2(505,1055)]
   r.switches=[Rect2(455,390,110,60),Rect2(115,730,110,60)];r.gate=Rect2(218,1160,62,240)
   r.springs=[]
   r.hint="Raise your friend, then swap. Meet on the high and middle switches."
   r.home=Rect2(0,1140,195,278);r.home_label=Vector2(100,1150)
   r.lift={"rect":Rect2(603,1390,160,26),"top":420,"pads":[Rect2(275,1370,110,60),Rect2(455,390,110,60)]}
  32:
   # Bouncy orchard
   r.biome=0;r.mechanic="spring"
   r.mint=Vector2(180,1397);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(0,1080,280,50),Rect2(590,980,273,50)]
   r.keys=[Vector2(110,925),Vector2(735,835)];r.leaves=[Vector2(205,1210),Vector2(670,925),Vector2(420,1330)]
   r.switches=[Rect2(55,1050,110,60),Rect2(680,950,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(160,1387,90,13),Rect2(485,1387,90,13)]
   r.hint="Bounce to different balconies. Both friends must hold their own button."
  33:
   # Cloud crown
   r.biome=3;r.mechanic="finale"
   r.mint=Vector2(145,1397);r.coral=Vector2(600,1397)
   r.surfaces=[Rect2(0,1110,300,48),Rect2(563,1050,300,48),Rect2(290,710,300,48)]
   r.keys=[Vector2(390,555),Vector2(490,555)];r.leaves=[Vector2(190,1055),Vector2(680,995),Vector2(440.0,655)]
   r.switches=[Rect2(25,1080,110,60),Rect2(735,1020,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(145,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1097,90,13),Rect2(635,1037,90,13)]
   r.hint="Two mushroom routes, one high garden. Return together to the balcony buttons."
  34:
   # Willow descent
   r.biome=2;r.mechanic="relay"
   r.mint=Vector2(100,387);r.coral=Vector2(245,387)
   r.surfaces=[Rect2(0,390,580,52),Rect2(260,720,603,52),Rect2(0,1060,520,52)]
   r.keys=[Vector2(435,225),Vector2(420,995)];r.leaves=[Vector2(505,335),Vector2(350,665),Vector2(340,1005)]
   r.switches=[Rect2(125,360,110,60),Rect2(725,690,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Park above, wait below. Hold both buttons before going home."
  35:
   # Starlight steps
   r.biome=3;r.mechanic="climb"
   r.mint=Vector2(733,1397);r.coral=Vector2(430,1397)
   r.surfaces=[Rect2(603,1260,210,44),Rect2(428,1120,210,44),Rect2(253,980,210,44),Rect2(58,840,210,44),Rect2(233,700,210,44),Rect2(48,560,210,44),Rect2(223,420,210,44)]
   r.keys=[Vector2(328,295),Vector2(358,905)];r.leaves=[Vector2(708,1205),Vector2(533,1065),Vector2(153,505)]
   r.switches=[Rect2(273,390,110,60),Rect2(303,950,110,60)];r.gate=Rect2(218,1160,62,240)
   r.springs=[]
   r.hint="Follow the winding steps. Leave a friend at the middle button."
   r.home=Rect2(0,1140,195,278);r.home_label=Vector2(100,1150)
  36:
   # Across the mist
   r.biome=2;r.mechanic="rain"
   r.mint=Vector2(130,547);r.coral=Vector2(735,547)
   r.surfaces=[Rect2(0,550,230,48),Rect2(630,550,233,48),Rect2(230,830,633,48),Rect2(0,1040,560,48)]
   r.keys=[Vector2(755,390),Vector2(105,460)];r.leaves=[Vector2(300,495),Vector2(495,495),Vector2(400,985)]
   r.switches=[Rect2(30,520,110,60),Rect2(725,520,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(490,1387,90,13),Rect2(75,1027,90,13),Rect2(690,817,90,13)]
   r.hint="Open the gate together. Ride across for the seed matching your color."
   r.ferry={"rect":Rect2(190,550,160,28),"end_x":510,"speed":100}
  37:
   # Meet at the top
   r.biome=0;r.mechanic="lift"
   r.mint=Vector2(200,1388);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(320,510,370,52),Rect2(450,840,413,52),Rect2(320,1150,300,52)]
   r.keys=[Vector2(530,350),Vector2(690,770)];r.leaves=[Vector2(375,455),Vector2(690,785),Vector2(365,1095)]
   r.switches=[Rect2(320,480,110,60),Rect2(635,810,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Raise your friend, then swap. Meet on the high and middle switches."
   r.lift={"rect":Rect2(120,1390,160,26),"top":510,"pads":[Rect2(535,1370,110,60),Rect2(320,480,110,60)]}
  38:
   # Mossy trampolines
   r.biome=3;r.mechanic="spring"
   r.mint=Vector2(180,1397);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(0,990,320,50),Rect2(540,1090,323,50)]
   r.keys=[Vector2(110,835),Vector2(735,945)];r.leaves=[Vector2(210,1210),Vector2(670,1035),Vector2(420,1330)]
   r.switches=[Rect2(55,960,110,60),Rect2(680,1060,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(165,1387,90,13),Rect2(485,1387,90,13)]
   r.hint="Bounce to different balconies. Both friends must hold their own button."
  39:
   # Two to the summit
   r.biome=1;r.mechanic="finale"
   r.mint=Vector2(145,1397);r.coral=Vector2(600,1397)
   r.surfaces=[Rect2(0,1060,300,48),Rect2(563,1090,300,48),Rect2(250,665,370,48)]
   r.keys=[Vector2(350,510),Vector2(520,510)];r.leaves=[Vector2(190,1005),Vector2(680,1035),Vector2(435.0,610)]
   r.switches=[Rect2(25,1030,110,60),Rect2(735,1060,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(145,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1047,90,13),Rect2(635,1077,90,13)]
   r.hint="Two mushroom routes, one high garden. Return together to the balcony buttons."
  40:
   # Last light trail
   r.biome=3;r.mechanic="relay"
   r.mint=Vector2(100,352);r.coral=Vector2(245,352)
   r.surfaces=[Rect2(0,355,620,52),Rect2(230,685,633,52),Rect2(0,1025,565,52)]
   r.keys=[Vector2(475,190),Vector2(465,960)];r.leaves=[Vector2(545,300),Vector2(320,630),Vector2(385,970)]
   r.switches=[Rect2(35,325,110,60),Rect2(725,655,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Park above, wait below. Hold both buttons before going home."
  41:
   # Golden switchback
   r.biome=2;r.mechanic="climb"
   r.mint=Vector2(130,1397);r.coral=Vector2(370,1397)
   r.surfaces=[Rect2(60,1255,210,44),Rect2(235,1110,210,44),Rect2(415,965,210,44),Rect2(605,820,210,44),Rect2(425,675,210,44),Rect2(615,530,210,44)]
   r.keys=[Vector2(720,405),Vector2(520,890)];r.leaves=[Vector2(165,1200),Vector2(340,1055),Vector2(530,620)]
   r.switches=[Rect2(665,500,110,60),Rect2(465,935,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Follow the winding steps. Leave a friend at the middle button."
  42:
   # The long crossing
   r.biome=0;r.mechanic="ferry"
   r.mint=Vector2(130,817);r.coral=Vector2(735,817)
   r.surfaces=[Rect2(0,820,230,48),Rect2(630,820,233,48),Rect2(0,1160,530,48)]
   r.keys=[Vector2(755,660),Vector2(105,730)];r.leaves=[Vector2(300,765),Vector2(495,765),Vector2(400,1105)]
   r.switches=[Rect2(30,790,110,60),Rect2(725,790,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(75,1387,90,13),Rect2(490,1387,90,13),Rect2(75,1147,90,13)]
   r.hint="Open the gate together. Ride across for the seed matching your color."
   r.ferry={"rect":Rect2(190,820,160,28),"end_x":510,"speed":120}
  43:
   # Lift a friend
   r.biome=3;r.mechanic="lift"
   r.mint=Vector2(430,1388);r.coral=Vector2(120,1397)
   r.surfaces=[Rect2(550,460,313,52),Rect2(0,805,320,52),Rect2(550,1120,313,52)]
   r.keys=[Vector2(730,300),Vector2(120,735)];r.leaves=[Vector2(730,405),Vector2(120,750),Vector2(520,1330)]
   r.switches=[Rect2(675,430,110,60),Rect2(65,775,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[]
   r.hint="Raise your friend, then swap. Meet on the high and middle switches."
   r.lift={"rect":Rect2(350,1390,160,26),"top":460,"pads":[Rect2(65,1370,110,60),Rect2(675,430,110,60)]}
  44:
   # Blossom reunion
   r.biome=1;r.mechanic="spring"
   r.mint=Vector2(180,1397);r.coral=Vector2(590,1397)
   r.surfaces=[Rect2(0,1010,310,50),Rect2(570,930,293,50)]
   r.keys=[Vector2(110,855),Vector2(735,785)];r.leaves=[Vector2(215,1210),Vector2(670,875),Vector2(420,1330)]
   r.switches=[Rect2(55,980,110,60),Rect2(680,900,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(170,1387,90,13),Rect2(485,1387,90,13)]
   r.hint="Bounce to different balconies. Both friends must hold their own button."
  45:
   # Our way home
   r.biome=2;r.mechanic="finale"
   r.mint=Vector2(145,1397);r.coral=Vector2(600,1397)
   r.surfaces=[Rect2(0,1040,300,48),Rect2(563,1010,300,48),Rect2(220,600,420,48)]
   r.keys=[Vector2(320,445),Vector2(540,445)];r.leaves=[Vector2(190,985),Vector2(680,955),Vector2(430.0,545)]
   r.switches=[Rect2(25,1010,110,60),Rect2(735,980,110,60)];r.gate=Rect2(645,1160,62,240)
   r.springs=[Rect2(145,1387,90,13),Rect2(490,1387,90,13),Rect2(145,1027,90,13),Rect2(635,997,90,13)]
   r.hint="Two mushroom routes, one high garden. Return together to the balcony buttons."
