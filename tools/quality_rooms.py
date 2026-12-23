"""Distinct puzzle topologies. Keep stable room IDs and explicit input routes."""
def refine(rooms,R,P,L,F,C,W,B):
    # No exit switch belongs inside a low tunnel. The tunnel seed remains a
    # rolling objective; both entrances and the final hold have open headroom.
    rooms[2]['roles']=None
    rooms[2]['b']=[P(540,1200),P(640,1200,'roll'),P(760,1200,'roll')]
    rooms[2]['keys']=[[425,970],[640,1165]]
    rooms[2]['finish']=[2,P(760,1200)]
    rooms[2]['hint']='Pass the boots to roll under the arch. Both house switches are outside.'
    rooms[15]['roles']=None
    rooms[15]['b']=[P(620,1400),P(690,1100,'launch'),P(565,1100,'roll'),P(700,1100,'roll')]
    rooms[15]['finish']=[4,P(700,1100)]
    rooms[9]['roles']=None
    rooms[9]['b']=[2,P(150,1210),P(510,1210),P(680,1210,'roll'),P(795,1210,'roll')]
    rooms[9]['finish']=[1,P(795,1210)]
    rooms[9]['hint']='Give away the boots to roll through. The house switch is beyond the arch.'
    rooms[9]['home_routes']=[[P(150,1210)],[P(680,1210,'roll'),P(510,1210,'roll'),P(150,1210,'roll')]]

    R(1,'The first garden latch',[(35,1240,260),(555,1240,270)],
      [0],[1],links=[C([210,1400],[425,1110,32,290],[600,1200,185,50])],
      pre=[(0,P(210,1400)),(1,1)],
      hint='Mint holds the amber switch. Coral crosses and rings the landing bell.',
      intent='A floor-level gate introduces hold-and-cross before either friend climbs for a seed.')

    # The first cable ferry has a wide upper route for the booted courier.
    # The courier operates the far-bank winch for the waiting barefoot friend.
    R(10,'The acorn cable car',[(0,1120,260),(610,1120,253),(285,960,260),(595,800,240)],
      [3],[P(730,1120,'ferry')],spring=[(130,1400)],
      ferry=F(235,1120,460,w=175,speed=135,mode='partner',pads=[[740,1120]]),
      links=[C([740,1120],[590,1070,0,0],[625,1080,180,50],'bell')],
      pre=[(1,P(130,1400)),(1,P(130,1120,'launch')),(1,P(325,1120,'ferry')),
           (0,P(130,1400)),(0,P(130,1120,'launch')),(0,2),(0,3),(0,P(740,1120)),(1,P(700,1120,'ferry'))],
      home=[730,1120],home_routes=[[P(730,1120)],[P(730,1120)]],
      hint='Park Coral on the cable car. Mint climbs over and holds the far-bank wheel.',
      intent='An overhead courier route delivers power to a partner-operated ferry; releasing the wheel returns the car.')

    R(12,'The butterfly exchange',[(0,1180,330),(535,1180,328),(35,860,255),(575,690,250)],
      [0,P(160,1180),P(150,860,'wind'),2],[1,P(700,1180),P(700,690,'wind'),3],
      spring=[(120,1400),(735,1400)],
      flowers=[W([160,1180],[150,860],[[720,1180]]),W([700,1180],[700,690],[[150,860]])],
      pre=[(1,P(735,1400)),(1,P(720,1180,'launch')),(0,P(120,1400)),(0,P(160,1180,'launch')),
           (0,P(150,860,'wind')),(1,P(700,1180)),(1,P(700,690,'wind'))],
      home=[150,860],home_routes=[[P(150,860)],[P(700,1180,'wind'),P(160,1180),P(150,860,'wind')]],
      # The upper Mint pad must power Coral's outward journey; the left flower
      # gets a second upper-right switch for the reunion trip.
      hint='Coral sends Mint upward. Mint sends Coral higher. Take turns powering the flowers.',
      intent='Reciprocal powered flights alternate support roles; the far canopy powers the final reunion trip.')
    rooms[12]['flowers'][0]['pads'].append([700,690])
    # Return to the left house via a safe normal jump from the right bank to the
    # low left bank, then use the always-available return from the upper flower.
    rooms[12]['home']=[160,1180]
    rooms[12]['home_routes']=[[P(160,1180,'wind')],[P(700,1180,'wind'),P(160,1180)]]

    R(14,'The orchard drawbridge',[(0,1230,270),(590,1230,273),(65,1060,240),(560,900,270),(290,740,250)],
      [0,2,4],[1,3],spring=[(690,1230),(180,1060)],
      links=[C([170,1230],[270,1230,320,30],[625,1190,175,50],'bridge'),
             C([690,900],[370,790,34,270],[320,700,180,50])],
      pre=[(0,0),(0,P(170,1230)),(1,1),(1,P(690,1230)),(1,P(690,900,'launch')),
           (0,0),(0,2),(0,P(180,1060)),(0,P(420,740,'launch'))],
      home=[170,1230],home_routes=[[P(170,1230)],[P(700,1230),P(170,1230)]],
      hint='Grow the low bridge for Coral. Coral opens Mint’s route to the crown.',
      intent='A low bridge and a high return gate reverse support roles across a triangular orchard.')

    R(18,'The pendulum picnic',[(0,1070,290),(575,1070,288),(40,740,230),(590,575,240),(305,410,250)],
      [P(140,1400),P(140,1070,'wind'),P(135,1070),P(155,740,'launch'),2],
      [P(140,1400),P(140,1070,'wind'),P(700,1070,'ferry'),P(700,1070),P(710,575,'launch'),3,4],
      flowers=[W([140,1400],[140,1070])],ferry=F(245,1070,445,w=175,speed=145),
      spring=[(245,1070),(710,1070)],
      brambles=[B(425,1070,0,7,4)],
      home=[155,740],home_routes=[[2],[3,P(700,1070),P(140,1070,'ferry'),P(245,1070),P(155,740,'launch')]],
      hint='One takes the low lookout. One takes the far crown. Meet at the picnic balcony.',
      intent='Different-height spring routes share a ferry; the return includes a final boot handoff at the raised house.')
    rooms[18]['brambles']=[]

    R(23,'The moon gate relay',[(0,1170,863),(20,1000,250),(590,840,245),(300,680,240)],
      [P(130,1400),P(130,1170,'launch'),P(730,1170),P(710,840,'launch'),2,3],
      [P(130,1400),P(130,1170,'launch'),1],spring=[(130,1400),(730,1170)],
      links=[C([145,1000],[460,900,34,270],[600,1130,220,50])],
      brambles=[B(335,1170,260,6.0,3.6)],
      pre=[(1,P(130,1400)),(1,P(130,1170,'launch')),(1,1),
           (0,P(130,1400)),(0,P(130,1170,'launch')),(0,P(730,1170))],
      home=[155,1170],home_routes=[[P(730,1170),P(155,1170)],[P(155,1170)]],
      hint='Coral holds the high switch. Mint times the moon gate and brings back the crown seed.',
      intent='A sheltered support perch powers a timed corridor; the courier must make a return trip through the clock gate.')

    R(28,'The lantern cableway',[(0,1050,270),(610,1050,253),(295,880,250),(605,710,230),(320,540,240)],
      [2,4],[1,3],flowers=[W([130,1400],[130,1050])],
      ferry=F(235,1050,465,w=170,speed=150,mode='partner',pads=[[735,1050]]),
      links=[C([735,1050],[590,1000,0,0],[630,1010,175,50],'bell')],spring=[(735,1050),(420,880)],
      pre=[(1,P(130,1400)),(1,P(130,1050,'wind')),(1,P(320,1050,'ferry')),
           (0,P(130,1400)),(0,P(130,1050,'wind')),(0,2),(0,P(420,880)),(0,P(720,710,'launch')),
           (0,P(735,1050)),(1,P(710,1050,'ferry'))],
      home=[435,880],home_routes=[[2],[P(735,1050),P(435,880)]],
      hint='Send the cable car for your friend, then share the boots between the two lantern towers.',
      intent='A high bypass powers a low cableway, followed by unequal spring branches and a central reunion balcony.')

    R(32,'The corkscrew post',[(0,1190,280),(540,1190,323),(40,860,255),(555,690,270),(290,520,260)],
      [0,P(160,1190),P(150,860,'wind'),2],[1,P(700,1190),P(690,690,'launch'),3,4],
      spring=[(120,1400),(735,1400),(700,1190)],flowers=[W([160,1190],[150,860],[[720,1190]])],
      links=[C([150,860],[460,900,34,290],[590,1150,220,50])],
      pre=[(1,P(735,1400)),(1,P(720,1190,'launch')),(0,P(120,1400)),(0,P(160,1190,'launch')),
           (0,P(150,860,'wind')),(1,P(700,1190))],
      home=[150,1190],home_routes=[[P(160,1190,'wind')],[P(700,1190),P(150,1190)]],
      hint='Power Mint’s flower. Mint holds the upper vine while Coral takes the long spring route.',
      intent='A flower-to-vine handoff spirals around a central barrier before the two routes rejoin below.')

    R(37,'The three bell orchard',[(0,1200,300),(565,1200,298),(0,880,300),(565,880,298),(285,550,260)],
      [0,P(140,1200),P(140,880,'launch'),2,P(180,880),P(415,550,'launch'),4],
      [1,P(710,1200),P(710,880,'launch'),3],
      spring=[(140,1400),(715,1400),(140,1200),(710,1200),(180,880)],
      links=[C([220,1200],[300,1200,265,30],[610,1160,180,50],'bridge'),
             C([710,880],[300,880,265,30],[40,840,200,50],'bridge'),
             C([140,880],[400,500,0,0],[330,510,170,50],'bell')],
      pre=[(0,P(140,1400)),(0,P(220,1200,'launch')),(1,P(715,1400)),(1,P(710,1200,'launch')),
           (1,P(710,880,'launch')),(0,P(140,1200)),(0,P(140,880,'launch')),
           (1,P(140,880)),(0,P(180,880)),(0,P(415,550,'launch'))],
      home=[415,550],home_routes=[[4],[P(180,880),P(415,550,'launch'),4]],
      hint='Three bells, three favors. Build two bridges, then power the final crown landing.',
      intent='Low crossing, reversed high crossing and a final held landing alternate support duties three times.')

    R(40,'The starlight delivery',[(0,1020,270),(610,1020,253),(295,850,250),(600,680,235),(290,510,250),(15,680,240)],
      [2,P(420,850),P(420,510,'launch'),4],[1,3],flowers=[W([130,1400],[130,1020])],
      ferry=F(235,1020,465,w=170,speed=155,mode='partner',pads=[[735,1020]]),
      spring=[(420,850),(735,1020)],
      links=[C([735,1020],[590,970,0,0],[625,980,190,50],'bell'),
             C([710,680],[550,550,34,300],[320,470,180,50])],
      pre=[(1,P(130,1400)),(1,P(130,1020,'wind')),(1,P(320,1020,'ferry')),
           (0,P(130,1400)),(0,P(130,1020,'wind')),(0,2),(0,P(420,850)),(0,P(710,680,'launch')),
           (0,P(735,1020)),(1,P(710,1020,'ferry')),(1,P(735,1020)),(1,P(710,680,'launch'))],
      home=[130,680],home_routes=[[5],[4,5]],
      hint='Deliver Coral by cable car. Coral opens the final vine for Mint. Meet at the west lookout.',
      intent='A cableway handoff is followed by a reversed upper gate and an off-route reunion on the opposite side.')

    for i in [1,10,12,14,18,23,28,32,37,40]:
        rooms[i]['puzzle']=rooms[i]['intent']
    rooms[10]['a']=[1,2,3]
    rooms[10]['home']=[415,960]
    rooms[10]['home_routes']=[[2],[P(730,1120),2]]
    rooms[18]['spring'][0]=(260,1070)
    # Keep the receiving bell outside the operator's own hold radius. These
    # are two separate jobs even on a small phone screen.
    for i in [10,28,40]:
        d=rooms[i];old=d['ferry']['pads'][0][0];y=d['ferry']['y']
        d['ferry']['pads']=[[805,y]];d['links'][0]['pad']=[805,y]
        d['links'][0]['goal']=[640,y-40,100,50]
        for who,node in d['pre']:
            if isinstance(node,dict) and node['point']==[old,y]:node['point']=[805,y]
        d['spring']=[(665,y) if abs(p[0]-old)<10 and p[1]==y else p for p in d['spring']]
    # The upper shutter must not cut the courier's initial bypass. Its bottom
    # is above that jump's headroom; it only guards the higher crown crossing.
    rooms[40]['links'][1]['rect']=[550,200,34,250]
    rooms[40]['spring']=[p for p in rooms[40]['spring'] if p[1]!=850]
    rooms[40]['a']=[1,2,3,4]
    for i in [10,28,40]:rooms[i]['challenge']='CABLE CAR · hold the far-bank wheel'
    for i in [2,9,15]:rooms[i]['challenge']='LOW ARCH · give away the boots to roll'
