"""Set pieces built around a distinct route decision, not shifted staircases."""
def refine(rooms,R,P,L,F,C,W,B):
    # Counterweights start at a shared middle station. Only two separate riders
    # engage the pulley. Empty baskets always recover to the boarding station.
    for stable,title,top,left_height,right_height in [
        (46,'The acorn counterweights',790,790,790),
        (24,'The rainwater balance',570,400,570),
        (55,'The moon clock',490,490,680)]:
        middle=(1390+top)/2
        platforms=[(300,middle,263),(0,top,110),(755,right_height,108)]
        left_key=65;left_route=P(65,top,'roll')
        pre=[(0,P(430,1400)),(0,P(430,middle,'launch')),(0,P(200,middle,'balance_board')),
             (1,P(430,1400)),(1,P(430,middle,'launch')),(1,P(665,middle,'balance_board')),
             (0,P(200,top,'balance')),(0,P(65,top,'roll'))]
        if left_height!=top:
            platforms.append((15,left_height,220));left_key=125
            pre.extend([(0,P(125,left_height)),(0,P(65,top))])
        pre.extend([(0,P(200,middle,'balance_return')),(1,P(665,right_height,'balance')),
                    (1,P(805,right_height,'roll')),(0,P(200,middle,'balance_wait'))])
        lift=L(110,top,w=180,mode='balance',pads=[])
        ferry=F(575,middle,575,w=180,speed=170,mode='balance')
        R(stable,title,platforms,[P(355,middle)],[P(510,middle)],spring=[(430,1400)],
          lift=lift,ferry=ferry,pre=pre,keys=[[left_key,left_height-52],[805,right_height-52]],
          home=[430,middle],home_routes=[[P(410,middle)],[P(450,middle)]],
          hint='One friend in each basket. The boots lower one side and lift the other.',
          intent='Shared boot weight reverses two baskets; collect opposite seeds and recover to the middle station together.')
        rooms[stable]['balance']=True
        rooms[stable]['leaves']=[[430,middle-65],[65,top-95],[805,right_height-95]]
        rooms[stable]['challenge']='COUNTERWEIGHTS · trade height with the boots'

    R(13,'Down the rabbit roots',[(0,410,300),(0,740,280),(460,740,403),(100,1080,260),(500,1240,330)],
      [2],[P(500,740),3],start=[[140,409],[730,739]],
      links=[C([730,740],[350,430,34,310],[490,700,140,50])],
      pre=[(1,P(730,740)),(0,1),(0,2)],flowers=[W([140,1400],[140,410])],
      home=[665,1240],home_routes=[[4],[4]],
      hint='Start in the treetops. Open the root passage, then find different ways down.',
      intent='A descending room starts on two different floors; the right friend opens the middle crossing before both descend to the hollow house.')

    R(20,'The peach post office',[(0,1100,290),(580,1100,283),(285,930,290),(0,580,290),(580,760,283)],
      [2,P(430,930),P(140,580,'wind'),3],[1,4],
      flowers=[W([130,1400],[130,1100]),W([430,930],[140,580],[[720,760]])],
      ferry=F(250,1100,460,w=165,speed=125),
      pre=[(1,P(130,1400)),(1,P(130,1100,'wind')),(1,P(720,1100,'ferry')),(1,4),
           (0,P(130,1400)),(0,P(130,1100,'wind')),(0,2)],
      spring=[(700,1100)],home=[430,930],home_routes=[[P(430,930,'wind')],[1,2]],
      hint='Coral takes the post boat. The high bell powers Mint’s flight to the peach loft.',
      intent='A low ferry job unlocks a diagonal flight; the courier returns to the middle sorting balcony.')

    R(29,'The folded orchard',[(0,1200,350),(550,1200,313),(0,870,255),(580,700,283),(280,530,280)],
      [0,P(125,1200),P(125,870,'wind'),2],[1,P(720,1200),P(720,700,'wind'),3,4],
      flowers=[W([125,1200],[125,870],[[700,1200]]),W([720,1200],[720,700],[[125,870]])],
      pre=[(1,1),(1,P(700,1200)),(0,0),(0,P(125,1200)),(0,P(125,870,'wind')),
           (1,P(720,1200)),(1,P(720,700,'wind'))],
      roof=[(45,754,120,30)],keys=[[105,835],[420,425]],
      home=[165,1200],home_routes=[[P(125,1200,'wind')],[P(620,1200),P(165,1200)]],
      hint='Unfold the orchard one flower at a time. Mint rolls into the low seed nook.',
      intent='Two powered flowers reverse support roles; a rolling nook and a return flight replace the usual spring tower.')
    rooms[29]['flowers'][0]['b']=[215,870]
    rooms[29]['flowers'][1]['pads']=[[215,870]]
    rooms[29]['pre'][4]=(0,P(215,870,'wind'))
    rooms[29]['pre'][5:5]=[(0,P(105,870,'roll')),(0,P(215,870,'roll'))]
    rooms[29]['a']=[0,P(125,1200),P(215,870,'wind'),P(105,870,'roll'),P(215,870,'roll')]

    R(33,'The rain bell corridor',[(0,1130,863),(0,800,260),(600,630,263),(295,460,270)],
      [P(125,1130),P(125,800,'wind'),1],[P(740,1130),P(740,630,'wind'),2,3],
      flowers=[W([125,1130],[125,800],[[740,1130]]),W([740,1130],[740,630],[[125,800]])],
      pre=[(1,P(690,1400)),(1,P(740,1130,'launch')),(0,P(160,1400)),(0,P(125,1130,'launch')),
           (0,P(125,800,'wind')),(1,P(740,630,'wind'))],
      spring=[(160,1400),(690,1400)],brambles=[B(410,1130,h=180,period=6,opening=3.8)],
      home=[430,1130],home_routes=[[P(125,1130,'wind'),P(430,1130)],[P(430,1130)]],
      hint='Trade the flower power. Return through the sleepy garden gate when its bud glows.',
      intent='Two separated flower jobs reunite in a timed lower corridor with generous waiting space and reversible travel.')

    R(34,'The lantern descent',[(0,370,300),(560,540,303),(230,710,400),(0,1040,300),(565,1210,298)],
      [0,2,P(120,1040,'wind'),3],[1,P(590,540),2,4],start=[[145,369],[710,539]],
      flowers=[W([390,710],[120,1040],[[710,540]]),W([120,1400],[145,370])],
      pre=[(1,P(710,540)),(0,2),(0,P(120,1040,'wind'))],
      home=[710,1210],home_routes=[[P(390,710,'wind'),4],[4]],
      hint='The house is below. One holds the lantern loft while the other takes the hidden flower.',
      intent='Players descend from opposite heights; a held downward flight collects a side seed before a middle return and low reunion.')

    R(38,'The greenhouse crossbar',[(0,1150,310),(555,1150,308),(275,980,290),(0,650,270),(590,480,273)],
      [0,P(140,1150),P(135,650,'wind'),3],[1,2,P(430,980),P(720,480,'wind'),4],
      flowers=[W([140,1150],[135,650],[[730,1150]]),W([430,980],[720,480],[[135,650]])],
      spring=[(130,1400),(730,1400)],
      pre=[(1,P(730,1400)),(1,P(730,1150,'launch')),(0,P(130,1400)),(0,P(140,1150,'launch')),
           (0,P(135,650,'wind')),(1,2),(1,P(720,480,'wind'))],
      home=[430,980],home_routes=[[P(140,1150,'wind'),2],[P(430,980,'wind')]],
      hint='Keep the lower power on until Mint reaches the crossbar. Then trade the job.',
      intent='Two long powered flights cross at different heights; each player opens the other’s ascent and returns to the shared crossbar.')

    # Physical presentation is assigned after final ordering by the generator.
    for stable in [46,24,55,13,20,29,33,34,38]:rooms[stable]['puzzle']=rooms[stable]['intent']
