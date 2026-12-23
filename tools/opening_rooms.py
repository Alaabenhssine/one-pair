"""A varied opening: support, descent, lift trade, spring relay, crossing."""

def refine(rooms, R, P, L, F, C, W, B):
    def bell(pad, goal):
        x,y=goal
        return C(pad,[x,y,0,0],[x-55,y-38,110,48],'bell')

    R(1,'The bridge between us',[(0,1240,290),(570,1240,293),(0,1080,270)],
      [2],[1],start=[[140,1239],[120,1397]],
      links=[C([140,1240],[290,1240,280,30],[640,1202,150,48],'bridge')],
      pre=[(0,P(140,1240)),(1,0),(1,P(680,1240))],
      keys=[[140,1028],[700,1188]],home=[700,1240],home_routes=[[0,P(700,1240)],[P(700,1240)]],
      hint='Mint holds the leaf. Coral crosses the growing bridge. Trade boots for the last seed.',
      intent='The second room is a horizontal supported crossing followed by a short operator climb, ending on the far bank.')
    R(2,'The root cellar',[(0,650,300),(550,820,313),(270,990,300),(0,1160,300),(450,1240,413)],
      [P(135,1160,'roll'),P(245,1160,'roll')],[P(700,1240)],start=[[140,649],[700,819]],
      roof=[(80,1044,115,30)],roles=None,keys=[[135,1125],[700,1188]],
      pre=[(0,P(140,650)),(0,P(430,990)),(0,P(310,990)),(0,P(245,1160)),(0,P(135,1160,'roll')),
           (1,P(700,1240))],
      home=[690,1240],home_routes=[[P(245,1160,'roll'),P(430,1400),4],[P(690,1240)]],
      hint='Start above the roots. DROP down, pass the boots, and roll into Mint’s seed nook.',
      intent='A downward exploration starts friends at different heights; Mint must become the roller under a root before returning to a lower home.')
    R(3,'One lift, two favors',[(315,840,350),(565,1080,285),(315,1240,270)],
      [0],[1],lift=L(100,840,pads=[[730,1400],[385,840]]),
      start=[[185,1388],[730,1397]],pre=[(0,P(185,840,'ride')),(0,P(385,840)),(1,P(185,1390,'board')),(1,P(185,1080,'ride')),(1,1)],
      keys=[[530,788],[735,1028]],finish=[P(385,840),P(735,1080)],home=[430,1240],
      home_routes=[[2],[P(430,1240)]],
      hint='Hold the leaf for Mint. Mint holds the upper leaf so Coral can ride to the middle stop.',
      intent='A shorter two-stop lift avoids a long wait: an upper operator keeps the car active for a middle-floor delivery and a central reunion.')
    R(4,'The spring post',[(0,1060,280),(580,1060,283),(300,1220,265)],
      [0],[1],spring=[(145,1400),(760,1220)],
      flowers=[W([640,1400],[640,1220],[[140,1060]])],
      links=[bell([140,1060],[720,1060])],
      pre=[(0,P(145,1400)),(0,P(140,1060,'launch')),(1,P(640,1400)),(1,P(640,1220,'wind')),(1,P(760,1220)),(1,P(720,1060,'launch'))],
      keys=[[140,1008],[720,1008]],home=[430,1220],home_routes=[[2],[2]],
      hint='Mint jumps first and powers Coral’s flower. Coral rides, then asks for the boots to jump.',
      intent='A spring operator powers a short flower delivery. The courier still needs an explicit booted jump; the friends return to a middle post office.')
    # The short flower must land on a real shelf, outside the central home.
    rooms[4]['p'].append((600,1220,263))
    R(5,'The far-bank gardener',[(0,1080,280),(580,1080,283),(580,920,283),(0,1240,270)],
      [P(710,920)],[P(135,1080)],ferry=F(200,1080,500,w=165,speed=125),
      flowers=[W([140,1400],[140,1080]),W([720,1400],[720,1080])],
      start=[[140,1079],[710,1079]],
      pre=[(0,P(710,1080,'ferry')),(0,2),(1,P(135,1080,'ferry'))],
      keys=[[710,868],[135,1028]],home=[135,1080],home_routes=[[1,P(135,1080,'ferry')],[P(135,1080)]],
      hint='Cross to opposite banks. Mint climbs for the high seed; meet at the left garden door.',
      intent='Both begin at the ferry stops: opposite crossings, a high far-bank detour, and an out-and-back reunion replace another floor-to-platform climb.')
    for index in [1,2,3,4,5]:
        rooms[index]['revision']=30
        rooms[index]['opening_job']=['bridge operator','descending roller','lift handoff','spring post','ferry gardener'][index-1]
