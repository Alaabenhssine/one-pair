"""Authored campaign geometry and input-only playtest routes; no randomized rooms."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[1]
rooms=[]
def R(name,p,a,b,*,spring=(),lift=None,ferry=None,start=None,roof=(),links=(),pre=(),roles=None,keys=None,finish=None,flowers=(),brambles=(),hint='',intent=''):
 d=dict(name=name,p=p,a=a,b=b,spring=list(spring),lift=lift,ferry=ferry,start=start,roof=list(roof),links=list(links),pre=list(pre),roles=roles,keys=keys,finish=finish,flowers=list(flowers),brambles=list(brambles),hint=hint,intent=intent)
 rooms.append(d)
# Platforms are (left, top, width). Paths reference platform indices; -1 is
# floor. Special points, rides and launches are explicit in each route.
def P(x,y,kind='walk'):return dict(point=[x,y],kind=kind)
def L(x,top,w=170,mode='partner',pads=None):return dict(x=x,top=top,w=w,mode=mode,pads=pads or [[730,1400],[x+240,top]])
def F(x,y,end,w=160,speed=100,mode='automatic',pads=()):return dict(x=x,y=y,end=end,w=w,speed=speed,mode=mode,pads=list(pads))
def C(pad,rect,goal,kind='vine'):return dict(pad=pad,rect=rect,goal=goal,kind=kind)

# 1–6: learn one thing at a time, then need the other friend to finish.
R('A pair of first steps',[(65,1260,250),(515,1240,270)],[0],[1],hint='Pass the boots. Jump to your seed. Hold both leaf switches.',intent='Two reachable ledges teach boot ownership and simultaneous switches.')
R('Take the high road',[(60,1260,230),(270,1120,240),(480,980,230),(650,840,213)],[0,1,2],[0,1,2,3],hint='Leave one friend on the middle ledge. Pass the boots upward.',intent='Shared staircase splits into a middle parking point and an upper objective.')
R('Under and over',[(70,1200,280),(500,1200,300),(275,1040,300)],[0,2],[1],roof=[(585,1110,125,32)],keys=[[425,970],[640,1165]],roles=['walker','roller'],finish=[0,2],hint='The round friend fits under the arch. Pass the boots outside it.',intent='A low tunnel requires barefoot Coral; booted Mint takes the lintel route.')
R('Lift a friend',[(305,460,360),(495,800,330),(280,1120,280)],[P(185,460,'ride'),0],[P(185,1390,'board'),P(185,460,'ride'),0,1],lift=L(100,460,pads=[[730,1400],[365,460]]),start=[[185,1388],[730,1397]],finish=[P(365,460),1],hint='Hold the leaf switch, ride up, then return the favor.',intent='Partner-powered lift and an upper return switch require a deliberate swap.')
R('Your jump, your choice',[(45,1000,290),(555,860,280)],[P(170,1400),P(170,1000,'launch'),0],[P(620,1400),P(690,860,'launch'),1],spring=[(170,1400),(620,1400)],hint='Gold pads launch only when the boot wearer taps JUMP.',intent='Two spring heights teach intentional launches and steering.')
R('Across the pond',[(0,1080,250),(610,1080,253),(275,1230,210)],[P(180,1400),0,P(730,1080,'ferry'),1],[P(700,1400),1,P(110,1080,'ferry'),0],spring=[(180,1400),(700,1400)],ferry=F(210,1080,490),hint='Ride the crossing for your own seed, then hold the far switch.',intent='A moving ferry carries friends to opposite banks and matching seeds.')

# 7–14: first linked paths and routes that double back.
R('Hold the amber vine',[(0,1160,335),(525,1160,338),(265,990,260)],[0,2],[1],spring=[(140,1400),(720,1400)],links=[C([125,1160],[440,940,34,220],[570,1120,170,50])],pre=[(0,P(140,1400)),(0,P(125,1160,'launch')),(1,P(720,1400)),(1,P(650,1160,'launch'))],hint='Hold switch 1 while your friend reaches the matching landing.',intent='The first amber path adds a hold-and-cross objective before the exit pads.')
R('Three garden pockets',[(55,1230,210),(340,1130,190),(605,1230,205),(205,965,220),(500,835,225)],[0,1,3],[2,1,3,4],hint='Meet in the middle pocket, then split toward two different heights.',intent='A Y-shaped route uses a shared central pocket and two asymmetric final stations.')
R('A lift and a leap',[(315,680,235),(590,390,240),(30,1050,230)],[P(170,680,'ride'),0,P(430,680),P(710,390,'launch'),1],[2,P(170,1390,'board'),P(170,680,'ride'),0],lift=L(85,680,pads=[[730,1400],[385,680]]),spring=[(430,680),(140,1400)],start=[[170,1388],[730,1397]],finish=[1,P(385,680)],hint='Raise your friend to the gold launch pad. The return switch is below.',intent='Partner lift feeds a spring balcony instead of another staircase.')
R('The hollow tower',[(70,1250,205),(305,1090,245),(570,930,220),(280,760,240),(40,590,220)],[0,1,2],[0,1,2,3,4],roof=[(355,1000,125,32)],hint='Climb around the tower. Leave a friend at the middle fork.',intent='Clockwise tower path with an offset middle fork and a return-side summit.')
R('Two banks, one canopy',[(0,930,240),(620,930,243),(460,1090,190),(225,1245,210),(260,610,310)],[3,2,1,P(110,930,'ferry'),0],[3,2,1,P(705,930),P(410,610,'launch'),4],ferry=F(200,930,500,speed=115),spring=[(705,930)],hint='One crosses the water. One launches to the canopy.',intent='One route uses the ferry while its partner makes a vertical spring detour.')
R('Grow a bridge',[(0,1120,270),(590,1120,273),(160,950,200),(510,790,230)],[0,2],[1,3],spring=[(130,1400),(720,1400),(675,1120)],links=[C([135,1120],[270,1120,320,30],[620,1080,170,50],'bridge')],pre=[(0,P(130,1400)),(0,P(135,1120,'launch')),(1,P(720,1400)),(1,P(710,1120,'launch'))],hint='Hold the numbered switch. A bridge grows for your friend.',intent='A planted bridge forms between banks; the far landing keeps it open for return.')
R('Petal slalom',[(90,1050,230),(535,805,245),(240,495,230),(0,820,190)],[P(185,1400),P(205,1050,'launch'),P(205,1050),P(660,805,'launch'),1],[P(185,1400),P(205,1050,'launch'),P(205,1050),P(660,805,'launch'),P(660,805),P(355,495,'launch'),2],spring=[(185,1400),(205,1050),(660,805)],hint='Tap each gold pad once. Steer through the alternating balconies.',intent='A three-launch slalom changes direction twice with a side recovery ledge.')
R('Open the way back',[(55,1240,200),(275,1080,230),(565,1080,245),(460,910,210),(180,750,220)],[0,1,3,4],[0,1,2],links=[C([365,1080],[520,850,30,230],[600,1040,160,50])],pre=[(0,0),(0,P(365,1080)),(1,0),(1,1),(1,2)],hint='One holds the vine. One crosses. The path stays open after teamwork.',intent='A horizontal return gate interrupts the route before the path bends up and back.')

# 15–24: different combinations, longer decisions, fewer broad landing zones.
R('The branching oak',[(330,1250,220),(80,1090,205),(570,1090,205),(25,920,195),(635,920,195),(250,760,300)],[0,1,3],[0,2,4,5],spring=[(115,920),(730,920)],hint='Choose different branches. Share the boots before the final ascent.',intent='A broad central trunk splits into two unequal branches with a shared crown.')
R('Trade the round path',[(0,1100,300),(440,1100,300),(225,940,190),(570,770,220),(35,760,190)],[P(140,1400),P(140,1100,'launch'),0,2,4],[P(620,1400),P(620,1100,'launch'),1,3],spring=[(140,1400),(620,1400)],roof=[(480,1010,150,32)],keys=[[130,690],[565,1065]],roles=['walker','roller'],finish=[0,4],hint='Roll into the seed alcove. Give the boots back for the high route.',intent='Low seed alcove is independent from the high paired exit switches.')
R('Rainwater elevator',[(15,1060,235),(580,1060,235),(300,740,245),(30,410,220)],[P(430,740,'ride'),2,P(415,740),P(140,410,'launch'),3],[P(430,1390,'board'),P(430,1060,'ride'),1],lift=L(345,410,mode='automatic',pads=[]),spring=[(415,740),(125,1400),(700,1400)],start=[[430,1388],[700,1397]],hint='Catch the cycling lift at different floors; launch from the middle.',intent='Automatic lift has three staggered stops and an optional spring shortcut.')
R('Canopy switchback',[(0,1200,210),(255,1045,180),(510,890,185),(680,720,183),(425,550,190),(155,395,205)],[0,1,2,3],[0,1,2,3,4,5],spring=[(105,1400)],hint='Keep a friend on the outer balcony while the other turns toward the crown.',intent='Six-ledge climb bends across the entire screen, then returns toward the left.')
R('Ferry to the bloom',[(0,1010,235),(630,1010,233),(455,650,215),(150,485,220),(280,1210,220)],[P(110,1400),P(110,1010,'launch'),P(745,1010,'ferry'),1],[P(740,1400),P(745,1010,'launch'),P(745,1010),P(560,650,'launch'),2,3],spring=[(110,1400),(740,1400),(745,1010)],ferry=F(200,1010,510,speed=130),hint='Take the ferry first, then pass the boots to the flower route.',intent='Crossing and a high reverse spring route share a single right-hand launch bank.')
R('An amber favor',[(55,1240,205),(300,1080,220),(590,1080,225),(570,750,225),(300,580,210)],[0,1,4],[0,1,2,3],spring=[(410,1080),(700,1080)],links=[C([390,1080],[545,840,32,240],[625,1040,160,50])],pre=[(0,0),(0,P(390,1080)),(1,0),(1,1),(1,2)],hint='Open the amber path, then split between the upper springs.',intent='A vine handoff opens two different spring heights instead of symmetrical towers.')
R('The hanging orchard',[(50,1050,210),(320,870,190),(600,690,210),(315,505,205),(0,720,200)],[P(155,1400),P(155,1050,'launch'),0,1,2],[P(155,1400),P(155,1050,'launch'),0,1,2,3],spring=[(155,1400),(155,1050),(415,870),(700,690)],hint='Use the spring pads carefully. The upper turn needs a short landing.',intent='Launch-to-step transitions trace a hanging arch rather than a repeating zigzag.')
R('The quiet crossing',[(0,1180,245),(615,1180,248),(385,1010,200),(135,840,200),(445,670,200)],[P(120,1400),P(120,1180,'launch'),0,3],[P(735,1400),P(735,1180,'launch'),1,2,4],spring=[(120,1400),(735,1400),(120,1180),(720,1180)],links=[C([120,1180],[245,1180,370,30],[650,1140,150,50],'bridge')],pre=[(0,P(120,1400)),(0,P(120,1180,'launch')),(1,P(735,1400)),(1,P(735,1180,'launch'))],hint='Grow the crossing, then take different branches above it.',intent='The first bridge leads to interlocking upper paths with distinct end heights.')
R('Carry the favor upward',[(300,960,250),(30,610,225),(600,610,230),(360,440,200)],[P(185,960,'ride'),0,P(425,960),P(140,610,'launch'),1],[P(185,1390,'board'),P(185,960,'ride'),0,P(425,960),P(710,610,'launch'),2,3],lift=L(100,960,pads=[[730,1400],[365,960]]),spring=[(425,960)],start=[[185,1388],[730,1397]],hint='Share the lift first. Choose a side when launching from its landing.',intent='Short partner lift unlocks a tall central launch to split upper balconies.')
R('A window in the wall',[(0,1210,220),(285,1050,240),(615,1050,220),(510,880,200),(250,710,210),(20,545,195)],[0,1,4,5],[0,1,2,3],roof=[(340,960,130,32)],links=[C([385,1050],[555,780,32,270],[650,1010,150,50])],pre=[(0,0),(0,P(330,1050)),(1,0),(1,1),(1,2)],hint='Unfold outside the arch. Hold the amber path for the other friend.',intent='A low window and a separate tall vine gate demand different boot decisions.')

# 25–36: recovery loops and multi-stage combinations.
R('Around the waterwheel',[(0,1100,210),(650,1100,213),(470,770,190),(160,610,200),(405,445,195),(265,1260,210)],[P(100,1400),P(100,1100,'launch'),P(750,1100,'ferry'),1,2],[P(750,1400),P(750,1100,'launch'),1,2,3,4],spring=[(100,1400),(750,1400),(750,1100)],ferry=F(180,1100,520,w=150,speed=140),hint='Cross low, climb high, then turn back through the wheel.',intent='Lower ferry and upper counter-clockwise loop make crossing order matter.')
R('A bridge above a lift',[(305,800,230),(610,800,235),(365,470,200),(50,470,210)],[P(185,800,'ride'),0,P(420,800),P(465,470,'launch'),2],[P(185,1390,'board'),P(185,800,'ride'),0,1],lift=L(100,800,pads=[[730,1400],[365,800]]),spring=[(420,800)],links=[C([380,800],[535,800,75,30],[660,760,140,50],'bridge')],start=[[185,1388],[730,1397]],pre=[(0,P(185,800,'ride')),(0,P(365,800)),(1,P(185,1390,'board')),(1,P(185,800,'ride')),(1,1)],hint='Hold the landing switch so your friend can cross above the lift.',intent='Partner lift feeds a switched bridge and a different vertical escape route.')
R('Two numbered promises',[(45,1240,210),(285,1080,220),(590,1080,230),(520,770,230),(220,770,200),(40,600,180)],[0,1,4,5],[0,1,2,3],spring=[(700,1080),(400,1080)],links=[C([365,1080],[540,825,32,255],[625,1040,155,50]),C([635,770],[445,520,30,250],[250,730,140,50])],pre=[(0,0),(0,P(365,1080)),(1,0),(1,1),(1,2),(1,P(700,1080)),(1,P(635,770,'launch')),(0,1),(0,P(400,1080)),(0,P(320,770,'launch'))],hint='Open path 1 for Coral, then path 2 for Mint. Return the favor.',intent='Two vine handoffs reverse which friend holds and which friend crosses.')
R('The winding trellis',[(55,1250,175),(255,1080,180),(480,910,175),(675,740,175),(450,570,175),(215,400,180),(0,730,170)],[0,1,2,3],[0,1,2,3,4,5],roof=[(505,820,105,32)],spring=[(85,1400),(85,730)],hint='Take the winding path; share boots before the narrow top turns.',intent='Narrow trellis route has an extra left recovery ledge and spring.')
R('High tide, low tide',[(0,960,210),(650,960,213),(435,1190,190),(225,1040,180),(330,600,205),(610,430,205)],[P(100,1400),P(100,960,'launch'),P(750,960,'ferry'),1],[2,3,0,P(100,960),P(430,600,'launch'),4,5],spring=[(100,1400),(100,960),(750,1400)],ferry=F(180,960,530,w=145,speed=145),hint='One takes the ferry; the other climbs through the lower garden.',intent='A low stair loop enters the crossing from below before a long diagonal launch.')
R('Sky bridge relay',[(0,1070,240),(620,1070,243),(450,730,205),(120,560,205),(360,390,205)],[P(120,1400),P(120,1070,'launch'),0,3,4],[P(740,1400),P(740,1070,'launch'),1,2],spring=[(120,1400),(740,1400),(120,1070),(735,1070)],links=[C([120,1070],[240,1070,380,30],[655,1030,150,50],'bridge')],pre=[(0,P(120,1400)),(0,P(120,1070,'launch')),(1,P(740,1400)),(1,P(735,1070,'launch'))],hint='Keep the sky bridge open, then split through the upper loop.',intent='Wide switched bridge below two asymmetric launch routes and a cross-over crown.')
R('The traveling garden',[(0,920,215),(650,920,213),(330,580,200),(40,400,200),(540,1240,190)],[P(425,920,'ride'),P(750,920),1],[P(425,1390,'board'),P(425,920,'ride'),P(110,920),0,P(110,920),P(430,580,'launch'),2,3],lift=L(340,580,mode='automatic',pads=[]),ferry=F(180,920,530,w=145,speed=150),spring=[(110,920),(745,1400)],start=[[425,1388],[745,1397]],hint='Change from the lift to the crossing at the middle floor.',intent='A vertical shuttle and horizontal ferry intersect at a genuine transfer station.')
R('The upside-down favor',[(0,1060,230),(610,1060,250),(360,720,205),(55,545,205),(565,385,205)],[P(430,720,'ride'),2,3],[P(430,1390,'board'),P(430,720,'ride'),2,P(462,720),P(665,385,'launch'),4],lift=L(345,720,pads=[[120,1400],[415,720]]),spring=[(462,720),(120,1400),(735,1400)],start=[[430,1388],[120,1397]],hint='Hold below, swap above, then split to opposite upper gardens.',intent='Central partner lift reaches a junction with one short hop and one long launch.')
R('Amber and blue',[(35,1240,185),(260,1080,205),(595,1080,225),(585,760,215),(240,760,205),(25,575,190)],[0,1,4,5],[0,1,2,3],spring=[(695,1080),(365,1080)],links=[C([340,1080],[465,1080,130,30],[630,1040,140,50],'bridge'),C([680,760],[485,510,32,250],[275,720,140,50])],pre=[(0,0),(0,P(340,1080)),(1,0),(1,1),(1,2),(1,P(695,1080)),(1,P(680,760,'launch')),(0,1),(0,P(365,1080)),(0,P(340,760,'launch'))],hint='Grow the amber crossing, then open the blue vine for your partner.',intent='Bridge-to-vine sequence reverses support roles and ends on different floors.')
R('Borrowed wings',[(40,1010,200),(320,820,185),(650,635,190),(385,320,200),(75,485,190)],[P(140,1400),P(140,1010,'launch'),0,1,2],[P(140,1400),P(140,1010,'launch'),0,1,2,P(745,635),P(485,320,'launch'),3,4],spring=[(140,1400),(140,1010),(410,820),(745,635)],hint='Pass the boots at each resting ledge. The last launch turns back.',intent='Tall launch chain contains a descending final branch and unequal end stations.')
R('The narrow return',[(650,1220,190),(410,1050,180),(160,880,175),(385,710,180),(650,540,180),(295,370,205)],[0,1,2,3],[0,1,2,3,4,5],spring=[(745,1400),(460,710)],roof=[(205,790,105,32)],hint='Turn left at the middle ledge, then climb back toward the start.',intent='Right-start serpentine route with a left turn and a spring-assisted crown.')
R('Stop at the right floor',[(35,1090,200),(620,850,220),(30,610,205),(600,350,220),(300,1180,190)],[P(425,850,'ride'),1],[P(425,1390,'board'),P(425,610,'ride'),2,P(135,610),P(710,350,'launch'),3],lift=L(340,350,mode='automatic',pads=[]),spring=[(135,610),(720,1400)],start=[[425,1388],[720,1397]],hint='Leave the moving lift at different floors. Wait for the next ride.',intent='Four-stop alternating lift requires different exits and a high cross-room launch.')

# 37–46: multi-stage teamwork with narrower targets and recoverable mistakes.
R('The two-way canopy',[(0,1120,215),(650,1120,213),(340,800,190),(45,630,190),(640,470,190),(330,300,190)],[P(105,1400),P(105,1120,'launch'),P(750,1120,'ferry'),1,P(750,1120),P(435,800,'launch'),2,3],[P(750,1400),P(750,1120,'launch'),1,P(750,1120),P(435,800,'launch'),2,P(435,800),P(735,470,'launch'),4,5],spring=[(105,1400),(750,1400),(750,1120),(435,800)],ferry=F(180,1120,535,w=140,speed=155),hint='Cross together, then pass through the two upper launch routes.',intent='Ferry enters a central spring hub which splits into different upper paths.')
R('Two bridges to grow',[(30,1220,205),(285,1060,205),(630,1060,205),(610,740,205),(255,740,200),(35,550,185)],[0,1,4,5],[0,1,2,3],spring=[(725,1060),(390,1060)],links=[C([370,1060],[490,1060,140,30],[665,1020,135,50],'bridge'),C([700,740],[455,740,155,30],[285,700,135,50],'bridge')],pre=[(0,0),(0,P(370,1060)),(1,0),(1,1),(1,2),(1,P(725,1060)),(1,P(700,740,'launch')),(0,1),(0,P(390,1060)),(0,P(355,740,'launch'))],hint='Two crossings, two favors. Each friend grows one path for the other.',intent='Two bridge mechanisms reverse direction on successive floors.')
R('Above the amber gate',[(305,920,220),(600,920,220),(430,585,190),(120,410,200),(5,1140,200)],[P(180,920,'ride'),0,2,3],[P(180,1390,'board'),P(180,920,'ride'),0,1],lift=L(95,920,pads=[[730,1400],[365,920]]),spring=[(415,920),(100,1400)],links=[C([365,920],[550,670,32,250],[640,880,140,50])],pre=[(0,P(180,920,'ride')),(0,P(365,920)),(1,P(180,1390,'board')),(1,P(180,920,'ride')),(1,1)],start=[[180,1388],[730,1397]],hint='Help your friend off the lift and through the amber gate.',intent='Lift handoff must happen before a second gate handoff and the high branch.')
R('The looping lanterns',[(0,1200,190),(235,1030,175),(505,860,175),(680,690,175),(420,520,175),(160,350,185),(20,690,170)],[0,1,2,3],[0,1,2,3,4,5],spring=[(90,1400),(105,690)],links=[C([320,1030],[435,770,30,260],[540,820,130,50])],pre=[(0,0),(0,P(320,1030)),(1,0),(1,1),(1,2)],hint='Open the lantern path, then climb the long loop together.',intent='A gate interrupts the lower spiral; a recovery ledge closes the visual loop.')
R('One lift, two promises',[(305,820,220),(610,820,210),(585,490,205),(265,490,200),(35,315,190)],[P(180,820,'ride'),0,3,4],[P(180,1390,'board'),P(180,820,'ride'),0,1,2],lift=L(95,820,pads=[[730,1400],[365,820]]),spring=[(710,820),(405,820)],links=[C([365,820],[555,570,30,250],[645,780,140,50]),C([685,490],[465,490,120,30],[290,450,140,50],'bridge')],pre=[(0,P(180,820,'ride')),(0,P(365,820)),(1,P(180,1390,'board')),(1,P(180,820,'ride')),(1,1),(1,P(710,820)),(1,P(685,490,'launch')),(0,0),(0,P(405,820)),(0,P(360,490,'launch'))],start=[[180,1388],[730,1397]],hint='Lift, amber vine, blue bridge. Take turns opening the next path.',intent='Three dependent mechanisms alternate support roles before a narrow final ascent.')
R('Crosswinds garden',[(0,1040,210),(650,1040,213),(365,710,190),(65,535,190),(590,350,200)],[P(105,1400),P(105,1040,'launch'),P(750,1040,'ferry'),1,2,3],[P(750,1400),P(750,1040,'launch'),1,2,P(460,710),P(690,350,'launch'),4],spring=[(105,1400),(750,1400),(750,1040),(460,710)],ferry=F(180,1040,535,w=140,speed=160),links=[C([110,1040],[410,810,30,230],[685,1000,130,50])],pre=[(0,P(105,1400)),(0,P(110,1040,'launch')),(1,P(750,1400)),(1,P(750,1040,'launch'))],hint='Hold the amber path before crossing; launch toward opposite corners.',intent='Moving ferry, long gate link and asymmetric two-stage upper launches.')
R('The glasshouse window',[(30,1230,180),(250,1060,190),(565,1060,235),(530,730,200),(200,730,200),(25,550,175),(420,370,185)],[0,1,4,5],[0,1,2,3,6],spring=[(685,1060),(350,1060),(625,730)],roof=[(290,970,105,32)],links=[C([300,1060],[475,810,30,250],[610,1020,150,50]),C([620,730],[440,480,30,250],[225,690,140,50])],pre=[(0,0),(0,P(300,1060)),(1,0),(1,1),(1,2),(1,P(685,1060)),(1,P(620,730,'launch')),(0,1),(0,P(350,1060)),(0,P(300,730,'launch'))],hint='Open amber, then blue. Reverse roles before the final launch.',intent='Two reciprocal vine puzzles lead to split upper paths and a final diagonal launch.')
R('The clockwork canopy',[(0,1050,205),(650,1050,213),(35,720,190),(605,485,205),(300,315,195)],[P(425,1050,'ride'),P(105,1050,'ferry'),0,P(105,1050),P(130,720,'launch'),2],[P(425,1390,'board'),P(425,485,'ride'),3,4],lift=L(340,315,mode='automatic',pads=[]),ferry=F(175,1050,540,w=140,speed=165),spring=[(105,1050),(750,1400)],start=[[425,1388],[750,1397]],hint='Time the lift-to-ferry transfer. Your friend takes the higher stop.',intent='Automatic lift, ferry transfer, spring detour and a narrow top step form separate jobs.')
R('The last favor',[(35,1220,180),(245,1050,190),(605,1050,210),(595,720,205),(235,720,195),(40,530,175),(450,355,190)],[0,1,4,5],[0,1,2,3,6],spring=[(700,1050),(345,1050),(695,720)],links=[C([330,1050],[435,1050,170,30],[645,1010,135,50],'bridge'),C([695,720],[460,460,30,260],[265,680,135,50])],pre=[(0,0),(0,P(330,1050)),(1,0),(1,1),(1,2),(1,P(700,1050)),(1,P(695,720,'launch')),(0,1),(0,P(345,1050)),(0,P(330,720,'launch'))],hint='Grow the crossing, open the vine, then take opposite final routes.',intent='Alternating mechanisms lead to a short precision descent and a tall final launch.')
R('Our way, together',[(305,960,200),(620,960,205),(595,635,200),(255,635,190),(35,455,180),(430,300,190),(25,1160,190)],[P(180,960,'ride'),0,3,4],[P(180,1390,'board'),P(180,960,'ride'),0,1,2,5],lift=L(95,960,pads=[[730,1400],[365,960]]),spring=[(715,960),(405,960),(695,635),(115,1400)],links=[C([365,960],[550,690,30,270],[655,920,135,50]),C([685,635],[445,635,150,30],[285,595,130,50],'bridge')],pre=[(0,P(180,960,'ride')),(0,P(365,960)),(1,P(180,1390,'board')),(1,P(180,960,'ride')),(1,1),(1,P(715,960)),(1,P(685,635,'launch')),(0,0),(0,P(405,960)),(0,P(350,635,'launch'))],start=[[180,1388],[730,1397]],hint='One pair, three favors. Lift, open, cross—then bring both friends home.',intent='Final partner lift, reciprocal vine/bridge, split precision routes and shared return.')

assert len(rooms)==46,len(rooms)

# Keep every lift shaft clear of fixed ledges. Translate details with their
# supporting ledge, so no spring or switch floats where a platform used to be.
def shift_detail(d,old,new):
 dx=new[0]-old[0]
 def shift_xy(q):
  if abs(q[1]-old[1])<1 and old[0]<=q[0]<=old[0]+old[2]:q[0]+=dx
 for group in ['a','b']:
  for n in d[group]:
   if isinstance(n,dict) and n['kind'] not in ['ride','board']:shift_xy(n['point'])
 for owner,n in d['pre']:
  if isinstance(n,dict) and n['kind'] not in ['ride','board']:shift_xy(n['point'])
 d['spring']=[list(p) for p in d['spring']]
 for p in d['spring']:shift_xy(p)
 for p in d['lift']['pads']:shift_xy(p)
 for link in d['links']:shift_xy(link['pad'])
 if d['finish']:
  for n in d['finish']:
   if isinstance(n,dict):shift_xy(n['point'])
for d in rooms:
 if d['lift']:
  lift=d['lift'];left=lift['x']-40;right=lift['x']+lift['w']+40
  for j,p in enumerate(d['p']):
   if p[0]<right and p[0]+p[2]>left:
    if p[0]+p[2]/2<lift['x']+lift['w']/2 and left>175:new=(max(0,left-p[2]),p[1],min(p[2],left))
    else:new=(right,p[1],min(p[2],863-right))
    shift_detail(d,p,new);d['p'][j]=new

# The return switch must remain occupied while the second rider climbs.
rooms[3]['finish']=[P(365,460),1]
rooms[8]['pre']=[(0,P(170,680,'ride')),(0,P(385,680)),(1,P(170,1390,'board')),(1,P(170,680,'ride')),(1,0)]
rooms[8]['b']=[0]
rooms[8]['a']=[0,P(430,680),P(710,390,'launch'),1]
# Enter the low alcoves in rolling form, after landing outside the lintel.
rooms[2]['b']=[P(540,1200),P(640,1200,'roll')]
rooms[15]['b']=[P(620,1400),P(690,1100,'launch'),P(565,1100,'roll')]
for i,d in enumerate(rooms):
 if i in [2,15]:d['roof']=[(p[0],p[1]-26,p[2],p[3]) for p in d['roof']]
 else:d['roof']=[]
# Late lift routes keep a real stepping/launch landing within reach.
rooms[31]['p'][3]=(250,545,205)
rooms[35]['p'][3]=(520,350,255)
rooms[35]['spring'].append([235,610])
rooms[35]['b'][3]=P(235,610)
rooms[21]['spring'].append([485,1010])
rooms[23]['spring'].append([405,1050])
rooms[23]['pre'][1]=(0,P(385,1050))
rooms[23]['name']='The amber staircase'
rooms[23]['hint']='Hold the amber path, then choose the high spring or the outer steps.'
rooms[23]['intent']='A tall vine gate separates a spring shortcut from a longer stair route.'
rooms[30]['p'][0]=(0,920,300);rooms[30]['p'][1]=(565,920,298)
rooms[30]['p'][2]=(80,580,220)
rooms[30]['b']=[P(425,1390,'board'),P(425,920,'ride'),P(110,920),0,P(110,920),P(190,580,'launch'),2,3]
rooms[35]['p'][2]=(30,610,270)
rooms[43]['p'][0]=(0,1050,300);rooms[43]['p'][2]=(605,720,205)
rooms[43]['a']=[P(425,1050,'ride'),P(105,1050),0,P(750,1050,'ferry'),1,P(750,1050),P(705,720,'launch'),2]
rooms[43]['spring']=[[750,1050],[750,1400],[110,1400]]
for d in rooms:
 if d['lift'] and d['lift']['mode']=='partner':
  lift=d['lift'];center=lift['x']+lift['w']/2
  if not d['pre'] and len(d['a'])>2:
   pad=lift['pads'][1]
   d['pre']=[(0,P(center,lift['top'],'ride')),(0,P(*pad)),(1,P(center,1390,'board')),(1,P(center,lift['top'],'ride')),(1,P(*pad))]
  if d['pre']:
   for route in ['a','b']:
    d[route]=[node for node in d[route] if not isinstance(node,dict) or node['kind'] not in ['board','ride']]
def point(d,node):
 if isinstance(node,dict):return node['point']
 x,y,w=d['p'][node];return [x+w/2,y]
def action(d,owner,node,key=-1):
 a=node.copy() if isinstance(node,dict) else {'point':point(d,node),'kind':'walk'}
 return dict(owner=owner,key=key,**a)

def move_waypoint(d,old,new,walk_only=False):
 nodes=d['a']+d['b']+[n for owner,n in d['pre']]+(d['finish'] or [])
 for n in nodes:
  if isinstance(n,dict) and (not walk_only or n['kind']=='walk') and abs(n['point'][0]-old[0])<2 and abs(n['point'][1]-old[1])<2:n['point']=list(new)

def space_markers(d):
 # A spring and a hold switch use separate, visibly anchored spots on a ledge.
 for x,y,w in d['p']:
  springs=[p for p in d['spring'] if abs(p[1]-y)<1 and x<=p[0]<=x+w]
  anchors=[p for p in d['pads'] if abs(p[1]-y)<1 and x<=p[0]<=x+w]
  anchors += [link['pad'] for link in d['links'] if abs(link['pad'][1]-y)<1 and x<=link['pad'][0]<=x+w]
  if d['lift']:anchors += [p for p in d['lift']['pads'] if abs(p[1]-y)<1 and x<=p[0]<=x+w]
  if d['ferry']:anchors += [p for p in d['ferry'].get('pads',[]) if abs(p[1]-y)<1 and x<=p[0]<=x+w]
  if len(springs)!=1 or not anchors or min(abs(springs[0][0]-p[0]) for p in anchors)>=112:continue
  spring=springs[0];old=list(spring);direction=-1 if old[0]>431 else 1
  for route in [d['a'],d['b']]:
   for a,b in zip(route,route[1:]):
    if isinstance(a,dict) and isinstance(b,dict) and a['kind']=='walk' and b['kind']=='launch' and a['point']==old:direction=1 if b['point'][0]>old[0] else -1
  spring_x=x+w-40 if direction>0 else x+40
  pad_x=x+40 if direction>0 else x+w-40
  # Move switch waypoints first; the seed and final hold stay independently placed.
  moved=set()
  for pad in anchors:
   previous=tuple(pad)
   if previous not in moved:
    move_waypoint(d,previous,[pad_x,y]);moved.add(previous)
   pad[0]=pad_x
  spring[0]=spring_x
  move_waypoint(d,old,spring,True)

# Windflowers are deliberate, two-way journeys. A leaf holder powers outward
# travel; returning is always available, so a missed handoff cannot strand anyone.
def W(a,b,pads=()):return dict(a=a,b=b,pads=list(pads))
def B(x,y,h=270,period=6.0,opening=3.2,phase=0):return dict(rect=[x,y-h,34,h],period=period,opening=opening,phase=phase)

R('A ride on the breeze',[(40,900,280),(535,1240,270),(535,1080,230)],
 [P(150,1400),P(150,900,'wind'),0],[1,2],flowers=[W([150,1400],[150,900])],
 hint='Stand in the blue flower. Tap RIDE to float to its matching bloom.',intent='A manual windflower ride introduces a new route; the other friend uses the short stair.')
R('Hold my flower',[(35,740,350),(570,740,260),(300,900,300)],
 [0],[0,2,1],flowers=[W([150,1400],[150,740],[[710,1400],[300,740]])],
 pre=[(1,P(710,1400)),(0,P(150,1400)),(0,P(150,740,'wind')),(0,P(300,740)),(1,P(150,1400)),(1,P(150,740,'wind'))],
 finish=[P(300,740),1],hint='Hold the blue leaf for a friend. Swap jobs at the upper flower.',intent='Two friends power a tall windflower relay, then split along a descending side loop.')
R('The sleepy hedge',[(35,1250,235),(0,1090,863)],
 [0,P(180,1090),P(700,1090)],[0,P(180,1090)],brambles=[B(415,1090,280,6.0,3.5)],
 hint='The hedge folds away on GO. Wait on the wide landing, then cross.',intent='A full-width garden walk teaches a safe timed crossing with a readable countdown.')
R('Windmill picnic',[(25,1000,260),(585,650,250),(315,830,200)],
 [P(135,1400),P(135,1000,'wind'),0],[P(135,1400),P(135,1000,'wind'),P(135,1000),P(705,650,'wind'),1],
 flowers=[W([135,1400],[135,1000]),W([135,1000],[705,650])],
 hint='Two flower colors, two destinations. Choose the upper bloom for Coral.',intent='A two-leg windflower network changes direction and height; Mint parks at the picnic junction.')
R('The orchard hourglass',[(0,1180,863),(25,1340,205),(610,1020,220),(290,850,260)],
 [1,P(130,1180),P(735,1180),2],[1,P(130,1180),P(735,1180),2,3],
 brambles=[B(305,1180,280,6.4,3.5),B(530,1180,280,6.4,3.5,2.8)],
 hint='Cross one hedge at a time. The pocket between them is always safe.',intent='Two offset clocks create a stop-and-go journey before the branches split.')
R('A favor in the clouds',[(0,850,330),(560,850,303),(300,690,260)],
 [0,2],[1],flowers=[W([145,1400],[145,850],[[740,1400],[275,850]]),W([275,850],[700,850])],
 pre=[(1,P(740,1400)),(0,P(145,1400)),(0,P(145,850,'wind')),(0,P(275,850)),(1,P(145,1400)),(1,P(145,850,'wind')),(1,P(275,850)),(1,P(700,850,'wind'))],
 hint='Power the first flower together. Send Coral across; Mint climbs the crown.',intent='A shared ascent divides into a horizontal flower crossing and a precise middle climb.')
R('The lantern promenade',[(0,1130,863),(620,1290,210),(25,970,210),(285,805,225)],
 [1,P(730,1130),P(120,1130),2],[1,P(730,1130),P(120,1130),2,3],
 brambles=[B(545,1130,290,5.4,2.9),B(300,1130,290,5.4,2.9,2.2)],
 hint='Watch the lanterns. Go left through both windows, then share the climb.',intent='Right-to-left timed promenade reverses the approach and puts the taller branch beyond the gates.')
R('Petals over the hedge',[(0,930,863),(45,765,230),(600,600,220)],
 [P(140,1400),P(140,930,'wind'),P(700,930),P(700,600,'launch'),2],
 [P(140,1400),P(140,930,'wind'),0,1],flowers=[W([140,1400],[140,930])],spring=[(700,930)],
 brambles=[B(405,930,290,5.6,3.1)],finish=[2,1],
 hint='Ride the bloom, time the hedge, then split: short hop or tall launch.',intent='A flower entrance leads to a timed barrier and two different exit branches.')
R('The kite exchange',[(0,1020,280),(590,600,270),(310,440,240),(0,690,220)],
 [P(130,1400),P(130,1020,'wind'),P(130,1020),P(710,600,'wind'),1,2],
 [P(130,1400),P(130,1020,'wind'),P(130,1020),P(100,690,'launch'),3],
 flowers=[W([130,1400],[130,1020]),W([130,1020],[710,600],[[240,1020],[800,600]])],spring=[(65,1020)],
 pre=[(1,P(130,1400)),(1,P(130,1020,'wind')),(1,P(240,1020)),(0,P(130,1400)),(0,P(130,1020,'wind')),(0,P(710,600,'wind'))],
 hint='One holds the kite flower. One flies across. Then pass the boots back.',intent='A friend must stay at the wind junction while their partner flies to a different tower.')
R('The firefly lock',[(0,780,863),(20,610,210),(620,450,220)],
 [0,P(730,780),P(730,450,'launch'),2],
 [P(120,1400),P(120,780,'wind'),P(120,780),1],
 flowers=[W([120,1400],[120,780],[[740,1400],[260,780]])],spring=[(730,780)],
 pre=[(1,P(740,1400)),(0,P(120,1400)),(0,P(120,780,'wind')),(0,P(260,780)),(1,P(120,1400)),(1,P(120,780,'wind'))],
 brambles=[B(405,780,300,5.0,2.8)],hint='Raise your friend, cross on GO, and share the high launch.',intent='A reciprocal flower lift feeds a timed firefly gate and separated high objectives.')
R('The ferry flower',[(0,1040,250),(610,1040,253),(550,660,260),(80,500,240)],
 [P(130,1400),P(130,1040,'wind'),P(730,1040,'ferry'),P(730,1040),P(680,660,'wind'),2],
 [P(130,1400),P(130,1040,'wind'),P(730,1040,'ferry'),P(730,1040),P(680,660,'wind'),P(680,660),P(200,500,'wind'),3],
 flowers=[W([130,1400],[130,1040]),W([730,1040],[680,660]),W([680,660],[200,500])],ferry=F(210,1040,490,w=150,speed=150),
 hint='Ride the ferry to the next flower. The top bloom takes you back across.',intent='A windflower–ferry–windflower circuit uses three distinct travel directions and a final branch.')
R('The midnight greenhouse',[(0,1080,863),(30,910,220),(610,740,220),(300,570,240)],
 [P(130,1400),P(130,1080,'wind'),P(735,1080),P(735,740,'launch'),2,3],
 [P(130,1400),P(130,1080,'wind'),P(130,1080),1],
 flowers=[W([130,1400],[130,1080])],spring=[(735,1080)],
 brambles=[B(325,1080,300,5.2,2.7),B(540,1080,300,5.2,2.7,2.6)],
 hint='Two moonlit windows. Rest between them; save the boots for the high branch.',intent='A staggered double gate guards a tall launch while the other friend takes the quiet lower balcony.')
R('Three wishes on the wind',[(0,960,305),(560,660,303),(280,330,290)],
 [P(790,660)],[1,P(685,660),P(425,330,'launch'),2],flowers=[W([125,1400],[125,960],[[740,1400],[250,960]]),W([250,960],[685,660],[[125,960],[790,660]])],
 pre=[(1,P(740,1400)),(0,P(125,1400)),(0,P(125,960,'wind')),(0,P(250,960)),(1,P(125,1400)),(1,P(125,960,'wind')),(1,P(125,960)),(0,P(250,960)),(0,P(685,660,'wind')),(0,P(790,660)),(1,P(250,960)),(1,P(685,660,'wind'))],
 spring=[(685,660)],finish=[P(790,660),2],keys=[[790,555],[425,225]],
 hint='Trade the flower switches twice. One stays above; one launches to the crown.',intent='Two dependent powered journeys force reversed support roles before the final shared-boot ascent.')
R('The garden of tomorrow',[(0,1040,330),(530,1040,333),(0,710,863),(40,540,220),(610,380,220)],
 [0,P(160,1040),P(160,710,'wind'),P(730,710),P(730,380,'launch'),4],
 [1,P(700,1040),P(700,710,'wind'),P(130,710),3],
 flowers=[W([150,1400],[150,1040],[[740,1400],[280,1040]]),W([160,1040],[160,710]),W([700,1040],[700,710])],
 pre=[(1,P(740,1400)),(0,P(150,1400)),(0,P(150,1040,'wind')),(0,P(280,1040)),(1,P(150,1400)),(1,P(150,1040,'wind')),(1,P(700,1040,'ferry'))],
 ferry=F(285,1040,455,w=150,speed=155),spring=[(730,710)],brambles=[B(360,710,300,5.0,2.7),B(550,710,300,5.0,2.7,2.1)],
 hint='Power the flowers, cross by ferry, time the hedges. Bring both friends home.',intent='Finale combines a powered flower, ferry handoff, twin ascents, opposite timed crossings and unequal summit routes.')

# Leave clear stone between a flower, a launch pad and a hold switch.
d=rooms[54]
d['p'][0]=(0,1020,360)
for route in ['a','b']:
 for node in d[route]:
  if isinstance(node,dict) and node['point']==[130,1020]:node['point']=[185,1020]
for owner,node in d['pre']:
 if isinstance(node,dict) and node['point']==[130,1020]:node['point']=[185,1020]
 if isinstance(node,dict) and node['point']==[240,1020]:node['point']=[310,1020]
d['flowers'][0]['b']=[185,1020];d['flowers'][1]['a']=[185,1020];d['flowers'][1]['pads'][0]=[310,1020]
d=rooms[58];d['p'][0]=(0,960,430);d['p'][1]=(423,660,440)
d['flowers'][0]['pads'][1]=[350,960];d['flowers'][1]['pads'][0]=[350,960];d['flowers'][1]['b']=[650,660]
d['pre']=[(1,P(740,1400)),(0,P(125,1400)),(0,P(125,960,'wind')),(0,P(350,960)),(1,P(125,1400)),(1,P(125,960,'wind')),(1,P(350,960)),(0,P(250,960)),(0,P(650,660,'wind')),(0,P(790,660)),(1,P(250,960)),(1,P(650,660,'wind'))]
d['b']=[1,P(470,660),P(425,330,'launch'),2];d['spring']=[[470,660]]
d=rooms[59];d['flowers'][2]['b']=[620,710]
for node in d['b']:
 if isinstance(node,dict) and node['point']==[700,710]:node['point']=[620,710]

# Rebuilt routes replace the most similar tower climbs. Stable IDs preserve
# completion and collectible history; each has a specific cooperative job.
def replace_room(index,*args,home=None,home_routes=None,**kwargs):
 R(*args,**kwargs)
 d=rooms.pop();d['home']=home;d['home_routes']=home_routes
 rooms[index]=d

replace_room(7,'The rooftop picnic',[(35,1240,235),(310,1090,245),(585,1240,240)],
 [0,1],[2],home=[430,1090],home_routes=[[1],[2,1]],
 hint='Share the boots to reach the rooftop house after holding both leaves.',
 intent='A central rooftop exit makes the low friend borrow the boots for a final reunion climb.')
replace_room(9,'The acorn underpass',[(0,1210,863),(315,1040,245),(35,1360,225)],
 [2,P(150,1210),1],[2,P(150,1210),P(510,1210),P(690,1210,'roll')],
 roof=[(570,1090,175,30)],roles=['walker','roller'],keys=[[435,935],[680,1170]],finish=[1,P(680,1210)],
 home=[150,1210],home_routes=[[P(150,1210)],[P(790,1210,'roll'),P(150,1210,'roll')]],
 hint='Roll through the acorn arch. Mint holds the roof; meet at the left house.',
 intent='Long low rolling passage and an upper lookout form two different jobs, then a leftward return.')
replace_room(17,'The balcony post',[(0,1200,300),(560,1200,303),(300,1040,260),(35,880,235)],
 [0,2,3],[1],links=[C([180,1200],[300,1200,260,30],[615,1160,150,50],'bridge')],
 pre=[(0,0),(0,P(180,1200)),(1,1)],
 home=[430,1040],home_routes=[[2],[1,2]],
 hint='Grow the bridge for your friend. Deliver both seeds to the balcony house.',
 intent='A bridge joins the lower banks while a side lookout and central house replace the long staircase.')
replace_room(21,'The bell garden',[(0,1130,863),(30,970,240),(585,810,240)],
 [P(130,1400),P(130,1130,'launch'),P(720,1130),P(720,810,'launch'),2],
 [P(130,1400),P(130,1130,'launch'),P(140,1130),1],
 spring=[(130,1400),(720,1130)],brambles=[B(410,1130,280,6.8,4.0)],
 home=[430,1130],home_routes=[[P(720,1130),P(430,1130)],[P(140,1130),P(430,1130)]],
 hint='Cross on GO for the high bell. Your friend takes the low lookout. Meet in the middle.',
 intent='A timed garden promenade splits into unequal towers, then rejoins at the central clock house.')
replace_room(27,'The three leaf crossing',[(0,1090,270),(590,1090,273),(0,760,280),(580,600,283)],
 [0,P(135,1090),P(140,760,'launch'),2],[1,P(715,1090),P(715,600,'launch'),3],
 spring=[(130,1400),(730,1400),(135,1090),(715,1090)],
 links=[C([210,1090],[270,1090,320,30],[625,1050,160,50],'bridge')],
 pre=[(0,P(130,1400)),(0,P(130,1090,'launch')),(0,P(210,1090)),(1,P(730,1400)),(1,P(730,1090,'launch'))],
 home=[145,1090],home_routes=[[P(145,1090)],[P(715,1090),P(145,1090)]],
 hint='Grow the crossing, share the springs, then return across the bridge together.',
 intent='Two different launch heights lead back across a permanently grown bridge to the left bank house.')
replace_room(35,'The lantern docks',[(0,990,300),(570,990,293),(0,660,300),(575,500,288)],
 [P(130,1400),P(130,990,'wind'),P(130,990),P(145,660,'launch'),2],
 [P(130,1400),P(130,990,'wind'),P(715,990,'ferry'),P(715,990),P(715,500,'launch'),3],
 flowers=[W([130,1400],[130,990])],spring=[(240,990),(715,990)],ferry=F(250,990,460,w=160,speed=125),
 home=[155,990],home_routes=[[P(155,990)],[P(715,990),P(155,990,'ferry')]],
 hint='Take the ferry for the distant lantern. Return to the left dock together.',
 intent='Windflower entry and opposite-height lantern towers make a deliberate out-and-back ferry trip.')
replace_room(39,'The secret greenhouse',[(0,1060,863),(25,900,235),(600,740,235),(295,580,270)],
 [P(140,1400),P(140,1060,'wind'),P(720,1060),P(720,740,'launch'),2,3],
 [P(140,1400),P(140,1060,'wind'),P(140,1060),1],
 flowers=[W([140,1400],[140,1060])],spring=[(720,1060)],
 links=[C([145,900],[480,790,34,270],[600,1020,220,50])],
 pre=[(1,P(140,1400)),(1,P(140,1060,'wind')),(1,1),(1,P(145,900)),(0,P(140,1400)),(0,P(140,1060,'wind')),(0,P(710,1060))],
 home=[430,1060],home_routes=[[P(710,1060),P(430,1060)],[P(145,1060),P(430,1060)]],
 hint='Coral opens the secret vine from the lookout. Mint retrieves the high seed.',
 intent='A high support switch unlocks the other friend’s launch route, then both descend to a middle greenhouse.')
replace_room(42,'The moonlit rendezvous',[(0,1100,863),(25,930,245),(590,760,245),(290,590,270)],
 [P(260,1100),P(730,1100),P(730,760,'launch'),2,3],
 [P(130,1400),P(130,1100,'wind'),P(145,1100),1],
 flowers=[W([130,1400],[130,1100],[[730,1400],[260,1100]])],
 pre=[(1,P(730,1400)),(0,P(130,1400)),(0,P(130,1100,'wind')),(0,P(260,1100)),(1,P(130,1400)),(1,P(130,1100,'wind'))],
 spring=[(730,1100)],brambles=[B(390,1100,280,6.0,3.6),B(540,1100,280,6.0,3.6,2.4)],
 home=[150,1100],home_routes=[[P(730,1100),P(150,1100)],[P(150,1100)]],
 hint='Trade flower duties, cross the moon gates, then reunite at the left house.',
 intent='A reciprocal entry, staggered gates and high branch end with a timed return rather than a floor drop.')

# Each visible flower is one destination. Shared junctions used to hide the
# return trip behind the outward interaction; separate their real footprints.
rooms[43]['p'][3]=(65,485,235) # same-side staircase; no frame-perfect lift catch.
rooms[49]['flowers'][1]['a']=[235,1000]
rooms[54]['p'][0]=(0,1020,480)
rooms[54]['flowers'][1]['a']=[310,1020]
rooms[54]['flowers'][1]['pads'][0]=[440,1020]
for who,node in rooms[54]['pre']:
 if isinstance(node,dict) and node['point']==[310,1020]:node['point']=[440,1020]
rooms[56]['flowers'][2]['a']=[585,660]

# Quality pass: independently authored cooperative set pieces, plus clear
# recovery and goal placement. This runs before route compilation.
from quality_rooms import refine
refine(rooms,replace_room,P,L,F,C,W,B)
from world_rooms import refine as refine_worlds
refine_worlds(rooms,replace_room,P,L,F,C,W,B)
from cooperation_rooms import refine as refine_cooperation
refine_cooperation(rooms,replace_room,P,L,F,C,W,B)
from opening_rooms import refine as refine_opening
refine_opening(rooms,replace_room,P,L,F,C,W,B)

plans=[];catalog=[]
for i,d in enumerate(rooms):
 d['chapter']=min(5,i//8);d['difficulty']=i+1
 ends=[d['a'][-1],d['b'][-1]]
 # Fixed pads can differ from the seed route; finish explicitly restores the
 # requested boot holder for role-constrained puzzles.
 if not d['keys']:d['keys']=[[point(d,n)[0],point(d,n)[1]-105] for n in ends]
 d['pads']=[list(point(d,n)) for n in ends]
 if d['finish'] and not d['roles']:d['pads']=[list(point(d,n)) for n in d['finish']]
 if i==2 and d['roles']:d['pads']=[[425,1040],[760,1200]]
 if i==15:d['pads']=[[130,760],[700,1100]]
 d['start']=d['start'] or [[110,1397],[745,1397]]
 if d['lift'] and d['lift']['mode']=='automatic':d['lift']['pads']=[]
 d['spring']=[list(p) for p in d['spring']]
 space_markers(d)
 steps=[action(d,owner,node) for owner,node in d['pre']]
 for owner,path in enumerate([d['a'],d['b']]):
  prior=[node for who,node in d['pre'] if who==owner]
  if prior:
   at=point(d,prior[-1]);reached=-1
   for k,node in enumerate(path):
    q=point(d,node)
    if isinstance(node,int):
     p=d['p'][node]
     if abs(at[1]-p[1])<2 and p[0]<=at[0]<=p[0]+p[2]:reached=k
    elif abs(at[1]-q[1])<2 and abs(at[0]-q[0])<25:reached=k
   if reached>=0:path=path[reached:]
  steps += [action(d,owner,node,owner if j==len(path)-1 else -1) for j,node in enumerate(path)]
  steps.append(action(d,owner,P(*d['pads'][owner],'roll' if d['roles'] and owner==1 else 'walk')))
 if d['roles']:
  steps.append(action(d,0,P(*d['pads'][0],'pass')))
 steps.append(action(d,0,P(*d['pads'][0],'gate')))
 if d['roles']:steps.append(action(d,1,P(760 if i==2 else 700,d['pads'][1][1],'roll')))
 if d.get('home_routes'):
  for owner,path in enumerate(d['home_routes']):
   steps += [action(d,owner,node) for node in path]
   steps.append(action(d,owner,P(d['home'][0]+(20 if owner==0 else -20),d['home'][1])))
 else:steps += [action(d,0,P(785,1400,'drop')),action(d,1,P(745,1400,'drop'))]
 plans.append(steps)
 catalog.append(f"| {i+1:02d} | {d['name']} | {d['intent']} |")

# Introduce each new object before combining it with harder routes.
old_order=list(range(46));inserts={8:46,11:47,14:48,17:49,20:50,23:51,26:52,29:53,32:54,35:55,38:56,41:57,44:58,46:59}
order=[]
for old in old_order:
 order.append(old)
 if old+1 in inserts:order.append(inserts[old+1])
rooms=[rooms[j] for j in order];plans=[plans[j] for j in order]
for i,d in enumerate(rooms):
 d['chapter']=i//6;d['difficulty']=i+1;d['stable_id']=order[i]
 # Early side trips make the descending cellar, spring post and ferry bank
 # visibly distinct before the longer garden chapters.
 d['place']={2:3,4:1,5:2}.get(i,0 if i<12 else 1 if i<26 else 2 if i<42 else 3)
 d['material']=[0,1,2,1][d['place']]
 if d.get('balance'):d['lift']['pads']=[]
catalog=[f"| {i+1:02d} | {d['name']} | {d['intent']} |" for i,d in enumerate(rooms)]

# JSON-compatible literals are also valid GDScript; every layout is explicit.
header='extends RefCounted\n## 60 authored routes. Chapter difficulty adds decisions before precision.\n'
data=json.dumps(rooms,ensure_ascii=False,separators=(',',':'))
titles=json.dumps([d['name'] for d in rooms],ensure_ascii=False)
(ROOT/'scripts/campaign_v24.gd').write_text(header+'const TITLES='+titles+'\nconst PREVIOUS_INDICES='+json.dumps([order.index(i) for i in range(46)])+'\nconst SPECS='+data+'\n'+'''static func get_room(index: int)->Dictionary:
 var s=SPECS[index]
 var r={"temple":true,"name":s.name,"scale":0.60,"initial_owner":0,"initial_speed":0.0,"edge_inset":0.0,
 "floor":PackedVector2Array([Vector2(0,1400),Vector2(863,1400)]),"surfaces":[],"platforms":[],"ceilings":[],
 "mint":Vector2(s.start[0][0],s.start[0][1]),"coral":Vector2(s.start[1][0],s.start[1][1]),
 "door_lock":true,"home":Rect2(667,1140,196,278),"home_label":Vector2(765,1150),"gate":Rect2(645,1160,48,240),
 "switches":[],"pad_roles":s.roles if s.roles!=null else [],"keys":[],"key_owners":[0,1],"leaves":[],"spring":Rect2(),"springs":[],
 "lift":{},"ferry":{},"links":[],"biome":s.chapter%4,"hint":s.hint,"mechanic":"campaign","difficulty":s.difficulty,"chapter":s.chapter,
 "flowers":[],"brambles":[],"hud_y":1465.0,"buttons_y":1580.0}
 r.puzzle=s.get("puzzle","");r.challenge=s.get("challenge","");r.relay=s.get("relay",false)
 r.place=s.place;r.material=s.material
 for p in s.p:r.surfaces.append(Rect2(p[0],p[1],p[2],46))
 if s.get("home")!=null:
  r.home_y=float(s.home[1]);r.home=Rect2(s.home[0]-90,s.home[1]-260,180,278);r.home_label=Vector2(s.home[0],s.home[1]-250)
 for p in s.roof:
  var roof=Rect2(p[0],p[1],p[2],p[3]);r.surfaces.append(roof);r.ceilings.append(roof)
 for p in s.pads:r.switches.append(Rect2(p[0]-55,p[1]-30,110,60))
 for p in s.keys:r.keys.append(Vector2(p[0],p[1]))
 for p in s.spring:r.springs.append(Rect2(p[0]-52,p[1]-16,104,16))
 if s.lift!=null:
  var lift=s.lift;r.lift={"rect":Rect2(lift.x,1390,lift.w,26),"top":float(lift.top),"mode":lift.mode,"speed":220.0+index*1.1,"pads":[]}
  for p in lift.pads:r.lift.pads.append(Rect2(p[0]-55,p[1]-30,110,60))
 if s.ferry!=null:
  var ferry=s.ferry;r.ferry={"rect":Rect2(ferry.x,ferry.y,ferry.w,28),"end_x":float(ferry.end),"speed":float(ferry.speed),"mode":ferry.get("mode","automatic"),"pads":[]}
  for p in ferry.get("pads",[]):r.ferry.pads.append(Rect2(p[0]-50,p[1]-25,100,50))
 for link in s.links:
  r.links.append({"pad":Rect2(link.pad[0]-55,link.pad[1]-30,110,60),"rect":Rect2(link.rect[0],link.rect[1],link.rect[2],link.rect[3]),"goal":Rect2(link.goal[0],link.goal[1],link.goal[2],link.goal[3]),"kind":link.kind,"requires":link.get("requires",[])})
 for flower in s.flowers:
  r.flowers.append({"a":Vector2(flower.a[0],flower.a[1]),"b":Vector2(flower.b[0],flower.b[1]),"pads":flower.pads.map(func(p):return Rect2(p[0]-45,p[1]-25,90,50))})
 for thorn in s.brambles:
  r.brambles.append({"rect":Rect2(thorn.rect[0],thorn.rect[1],thorn.rect[2],thorn.rect[3]),"period":float(thorn.period),"opening":float(thorn.opening),"phase":float(thorn.phase)})
 # Optional leaves trace different corners instead of sitting in a straight row.
 var candidates=[0,int(s.p.size()/2),s.p.size()-1]
 for j in range(3):
  var p=s.p[candidates[j]];r.leaves.append(Vector2(p[0]+p[2]*(0.26 if j%2==0 else 0.74),p[1]-52))
 if s.has("leaves"):r.leaves=s.leaves.map(func(p):return Vector2(p[0],p[1]))
 return r
''',encoding='utf-8')
(ROOT/'scripts/temple_rooms.gd').write_text('''extends RefCounted
const Campaign=preload("res://scripts/campaign_v24.gd")
const TITLES=Campaign.TITLES
const COUNT=60
const PAGE_COUNT=8
static func get_room(index: int)->Dictionary:return Campaign.get_room(clampi(index,0,COUNT-1))
''',encoding='utf-8')
(ROOT/'scripts/campaign_routes.gd').write_text('extends RefCounted\nconst PLANS='+json.dumps(plans,separators=(',',':'))+'\n',encoding='utf-8')
(ROOT/'ROOM-CATALOG.md').write_text('# ONE PAIR — campaign 0.23.0\n\n60 distinct authored layouts, ordered from introductions to multi-stage cooperation. Difficulty is a design progression, not a human playtest rating.\n\n| Room | Name | Cooperation and route |\n|---|---|---|\n'+'\n'.join(catalog)+'\n',encoding='utf-8')
print('Authored',len(rooms),'rooms and their real-input test plans.')





