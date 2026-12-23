"""Campaign revision: asymmetric jobs, ordered relays and different return routes."""

def refine(rooms, R, P, L, F, C, W, B):
    def bell(pad, goal):
        x, y = goal
        return C(pad, [x, y, 0, 0], [x-55, y-38, 110, 48], 'bell')

    R(7, 'The rooftop relay', [(0,1240,280),(580,1240,283),(290,1080,280),(0,920,270)],
      [3], [1], links=[bell([140,1240],[700,1240]), bell([700,1240],[130,920])],
      pre=[(0,0),(0,P(140,1240)),(1,1),(1,P(700,1240)),(0,2),(0,3)],
      keys=[[130,868],[700,1188]], home=[430,1080], home_routes=[[2],[2]],
      hint='Mint holds bell 1. Coral answers, then holds bell 2 for Mint’s rooftop climb.',
      intent='A triangular relay reverses the operator and climber; both return to a raised central home.')

    R(48, 'The hollow-root bargain', [(0,1200,863),(0,880,280),(730,1040,133),(0,1360,260)],
      [1], [P(780,1040)], roof=[(565,1084,130,30)],
      flowers=[W([150,1200],[160,880],[[630,1200]])],
      links=[bell([630,1200],[160,880]),bell([160,880],[780,1040])],
      pre=[(1,3),(1,P(130,1200)),(1,P(520,1200)),(1,P(630,1200,'roll')),
           (0,3),(0,P(150,1200)),(0,P(160,880,'wind')),
           (1,P(780,1200,'roll')),(1,P(780,1040))],
      keys=[[160,828],[780,988]], home=[430,1200], home_routes=[[P(430,1200)],[P(780,1200),P(520,1200,'roll'),P(430,1200)]],
      hint='Roll inside the root to power Mint’s flower. Mint then opens Coral’s balcony bell.',
      intent='A barefoot operator inside a low arch powers a vertical courier; they must roll out before taking the boots back.')

    R(17, 'The balcony switchback', [(0,400,300),(230,720,400),(570,440,293),(570,1050,293),(0,1210,280)],
      [2], [4], start=[[140,399],[710,1049]],
      flowers=[W([430,720],[710,440],[[710,1050]]),W([120,1400],[140,400])],
      links=[bell([710,1050],[710,440]),bell([710,440],[140,1210])],
      pre=[(1,P(710,1050)),(0,P(240,400)),(0,1),(0,P(710,440,'wind')),(1,P(140,1400)),(1,4)],
      keys=[[710,388],[140,1158]], home=[430,720],
      home_routes=[[P(430,720,'wind')],[P(120,1400),P(140,400,'wind'),P(240,400),1]],
      hint='Hold the lower balcony. Your partner flies back up; use the root flower to reunite.',
      intent='Opposite-height starts turn the room into a downward delivery followed by a looping return to the middle.')

    R(19, 'The two keyholes', [(0,1200,863),(290,1040,290),(0,880,863),(290,720,290),(0,1360,260)],
      [P(760,880)], [3], roof=[(150,1084,140,30),(550,764,135,30)],
      links=[bell([220,1200],[120,880]),bell([615,880],[430,720])],
      pre=[(1,4),(1,P(110,1200)),(1,P(220,1200,'roll')),
           (0,P(740,1200)),(0,1),(0,P(120,880)),
           (1,P(350,1200,'roll')),(1,1),(1,P(460,880)),
           (0,P(460,880)),(0,P(615,880,'roll')),(1,3),
           (0,P(760,880,'roll'))],
      keys=[[615,845],[430,668]], home=[100,1200],
      home_routes=[[P(350,1200),P(100,1200,'roll')],[P(350,1200),P(100,1200,'roll')]],
      hint='Coral rolls into the lower keyhole. Later Mint rolls into the upper one. Swap the boots outside.',
      intent='Two different-height keyholes reverse who must stay barefoot; a low home makes the final route a descent.')

    R(21, 'The hanging bell orchard', [(0,1240,863),(0,900,300),(570,740,293),(290,570,290)],
      [2], [3], spring=[(180,1240),(240,900)],
      flowers=[W([100,900],[700,740],[[700,1240]])],
      links=[bell([700,1240],[700,740]),bell([700,740],[430,570])],
      pre=[(1,P(700,1240)),(0,P(180,1240)),(0,P(100,900,'launch')),(0,P(700,740,'wind')),
           (1,P(180,1240)),(1,P(240,900,'launch')),(1,P(430,570,'launch'))],
      keys=[[700,688],[430,518]], home=[130,900], home_routes=[[P(100,900,'wind')],[1]],
      hint='Hold the low bell for the courier. The courier powers the high bell; meet on the left branch.',
      intent='A horizontal flower courier and a two-stage spring climber exchange support before returning by separate routes.')

    R(22, 'The bell in the basement', [(570,450,293),(0,780,280),(285,610,290),(570,1100,293),(285,940,290)],
      [3], [2], start=[[710,449],[140,779]],
      flowers=[W([710,450],[710,1100],[[140,780]]),W([130,1400],[140,780])],
      links=[bell([140,780],[710,1100]),bell([710,1100],[430,610])],
      pre=[(1,P(140,780)),(0,P(710,1100,'wind')),(1,2)],
      keys=[[710,1048],[430,558]], home=[430,940], home_routes=[[4],[4]],
      hint='Send Mint down to the basement. Mint’s low switch unlocks Coral’s high bell.',
      intent='A controlled downward ride reverses the usual ascent; the two branches converge on a middle-floor house.')

    R(26, 'The three-sided bargain', [(0,1220,280),(580,1220,283),(290,1060,290),(0,900,280),(580,740,283),(290,570,290)],
      [3], [5], spring=[(710,1220)],
      links=[bell([140,1220],[710,740]),bell([710,740],[140,900]),bell([140,900],[430,570])],
      pre=[(0,0),(0,P(140,1220)),(1,1),(1,P(710,1220)),(1,P(710,740,'launch')),
           (0,2),(0,3),(1,5)],
      keys=[[140,848],[430,518]], home=[430,1060], home_routes=[[2],[2]],
      hint='Answer the bells in order: right crown, left branch, then the high middle. Swap who waits.',
      intent='Three sides of a triangular room force alternating operator and courier roles instead of one repeated climb.')

    R(31, 'A favor below your feet', [(290,370,290),(580,700,283),(290,870,290),(0,1040,280),(580,1210,283)],
      [0], [4], start=[[430,369],[710,699]],
      flowers=[W([430,870],[430,370],[[710,1210]]),W([130,1400],[140,1040])],
      links=[bell([710,700],[140,1040]),bell([140,1040],[710,1210]),bell([710,1210],[430,370])],
      pre=[(1,P(710,700)),(0,2),(0,P(315,870)),(0,3),(1,P(610,700)),(1,P(530,870)),(1,P(550,870)),(1,4),(0,2),(0,P(430,370,'wind'))],
      keys=[[430,318],[710,1158]], home=[430,870], home_routes=[[P(430,870,'wind')],[2]],
      spring=[(710,1210)],
      hint='Go down to help each other first. The lowest bell powers the return to the highest branch.',
      intent='A descending three-bell spiral ends with a powered ascent and reunion in its centre, not at the floor.')

    R(36, 'The canopy operators', [(0,980,280),(580,980,283),(290,650,290),(580,480,283),(0,310,280)],
      [4], [3], spring=[(140,1400),(520,650)], ferry=F(240,980,445,w=180,speed=150),
      flowers=[W([140,980],[390,650],[[720,980]]),W([720,980],[720,480],[[390,650]])],
      links=[bell([720,980],[390,650]),bell([390,650],[720,480]),bell([720,480],[140,310])],
      pre=[(1,P(140,1400)),(1,P(140,980,'launch')),(1,P(720,980,'ferry')),
           (0,P(140,1400)),(0,P(140,980,'launch')),(0,P(390,650,'wind')),
           (1,P(720,480,'wind')),(0,P(520,650)),(0,P(140,310,'launch'))],
      keys=[[140,258],[720,428]], home=[430,650], home_routes=[[2],[P(610,480),P(530,650),2]],
      hint='Ferry operator, flower operator, then the high launch. Each new perch helps the other friend.',
      intent='Ferry, diagonal flight, vertical flight and leftward launch form four distinct jobs with a shared midair return.')

    R(42, 'The moonlit locksmiths', [(0,1190,863),(0,850,280),(580,690,283),(290,520,290),(580,1030,283)],
      [P(760,1030)], [3], roof=[(560,914,120,30)],
      spring=[(180,1400),(210,1190)],
      flowers=[W([140,850],[720,690],[[640,1030]])],
      links=[bell([640,1030],[720,690]),bell([720,690],[430,520]),bell([430,520],[760,1030])],
      pre=[(1,P(180,1400)),(1,P(180,1190,'launch')),(1,P(760,1190)),(1,P(760,1030)),(1,P(640,1030,'roll')),
           (0,P(180,1400)),(0,P(210,1190,'launch')),(0,P(140,850,'launch')),(0,P(720,690,'wind')),
           (1,P(760,1030,'roll')),(1,P(210,1190)),(1,P(140,850,'launch')),
           (1,P(720,690,'wind')),(1,3),(0,P(760,1030))],
      keys=[[760,978],[430,468]], home=[140,850],
      home_routes=[[P(210,1190),P(140,850,'launch')],[P(720,690),P(140,850,'wind')]],
      hint='Unlock the flower from the low keyhole. Trade the high perch, then return for the last bell.',
      intent='A late-game rolling lock, powered crossing and reverse delivery make both friends revisit a route with a new purpose.')
    # The far flower also powers the courier's second outbound trip.
    rooms[42]['flowers'][0]['pads'].append([720,690])

    R(44, 'The three midnight windows', [(0,1210,863),(0,880,310),(555,880,308),(0,550,300),(555,550,308)],
      [P(140,550)], [P(720,880)], spring=[(160,1400),(710,1210),(280,880)],
      brambles=[B(350,1210,240,5.4,2.4),B(630,880,240,5.8,2.5,2.5),B(630,550,240,5.2,2.3,1.1)],
      links=[C([140,1210],[310,880,245,30],[505,1172,110,48],'bridge'),
             C([560,1210],[300,550,255,30],[85,842,110,48],'bridge'),bell([140,880],[720,550])],
      pre=[(0,P(160,1400)),(0,P(140,1210,'launch')),(1,P(160,1400)),(1,P(140,1210,'launch')),
           (1,P(560,1210)),(0,P(710,1210)),(0,P(710,880,'launch')),(0,P(140,880)),
           (1,P(710,1210)),
           (1,P(710,880,'launch')),(1,P(280,880)),(1,P(160,550,'launch')),(1,P(720,550))],
      keys=[[140,498],[720,828]], home=[150,1210], home_routes=[[P(150,1210)],[P(150,1210)]],
      hint='Three windows, three bells. Leave an operator behind before crossing the next floor.',
      intent='Three staggered clocks and two bridges grown by earlier bells form an upward relay across separated islands; misses have a recovery floor.')

    R(59, 'The garden symphony', [(0,1180,310),(555,1180,308),(0,830,310),(555,650,308),(290,480,290),(0,310,270)],
      [5], [3], spring=[(140,1400),(730,1400)],
      flowers=[W([140,1180],[140,830],[[730,1180]]),W([730,1180],[730,650],[[140,830]]),W([140,830],[430,480],[[730,650]])],
      links=[bell([730,1180],[140,830]),bell([140,830],[730,650]),bell([730,650],[430,480])],
      pre=[(1,P(730,1400)),(1,P(730,1180,'launch')),(0,P(140,1400)),(0,P(140,1180,'launch')),
           (0,P(140,830,'wind')),(1,P(730,650,'wind')),(0,P(430,480,'wind')),(0,5)],
      keys=[[135,258],[730,598]], home=[430,480], home_routes=[[P(230,310),P(350,480),4],[4]],
      hint='Bottom right powers left. Left powers the crown. The crown powers the last flight. Meet at the top.',
      intent='The finale chains three reciprocal flower jobs, a final booted climb and a shared high reunion.')

    rebuilt=[7,48,17,19,21,22,26,31,36,42,44,59]
    # A solved bell unlocks the next one. Players cannot collect all remote
    # targets in an arbitrary solo sweep while the other stays at the start.
    for stable, room in enumerate(rooms):
        if stable in rebuilt or len(room['links']) >= 2:
            room['relay']=True
            for index, link in enumerate(room['links']):
                link['requires']=[index-1] if index else []
        if stable in rebuilt:
            room['puzzle']=room['intent']
            room['revision']=29
    # Floors introduced at different heights also provide distinct silhouettes.
    # At least one known, wide return route exists in every rebuilt room.
