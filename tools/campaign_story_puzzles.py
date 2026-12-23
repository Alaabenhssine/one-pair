"""New shared jobs for the weakest early-campaign rooms.

These are authored layouts and boot routes, rather than reskins of Trials.
The other story rooms keep their individual toys and receive curated timing
and landing challenges in campaign_story_v62.py.
"""
from copy import deepcopy
from campaign_hard_rooms import Trial,F


def build(originals):
    rooms={}
    def make(number,name,hint,intent):
        r=Trial(name,hint,intent);rooms[number]=r;return r

    r=make(6,"The second shelf","Free the cap with the crate. Meet on the middle shelf to trade the boots.",
           "The crate frees Coral's route; both friends then need a turn climbing to the upper door.")
    r.start=[[220,1397],[510,1397]];r.home=[735,1070]
    c=r.crate(330,F);r.cap(210,F,330)
    r.ledge(410,1230,220);r.ledge(180,1070,220);r.ledge(650,1070,185)
    r.seed(0,495,1230);r.seed(1,783,1070)
    r.leaf(235,1070);r.leaf(608,1230);r.leaf(691,1070)
    r.push(0,c,365);r.climb(0,(365,1328));r.walk(0,495,1230,key=0)
    r.bounce(1,[210,F],280,1070);r.roll(1,375,1070)
    r.climb(0,(435,1230));r.climb(1,(490,1230),(713,1070));r.walk(1,783,1070,key=1)
    r.climb(0,(711,1070));r.home_together()

    r=make(7,"A little courage","Coral drops onto the seesaw to launch Mint. Bring the boots back down for her.",
           "A reverse seesaw launch becomes a rescue: the high friend must return to the cap landing with the boots.")
    r.start=[[640,1397],[580,1397]];r.home=[740,900]
    sw=r.seesaw(300,F,240,right_to=[660,900]);r.ledge(150,1190,260)
    r.ledge(600,1070,240);r.ledge(560,900,280);r.tunnel(30,F,130)
    r.cap(500,F,210);r.cap(760,F,330)
    r.seed(1,90,F);r.seed(0,787,900)
    r.leaf(230,1190);r.leaf(807,1070);r.leaf(605,900)
    r.roll(1,90,F,key=1);r.walk(0,r.end(sw,1)[0],F)
    r.bounce(1,[500,F],320,1190);r.roll(1,r.end(sw,-1)[0],1190);r.stomp(1,sw,-1)
    r.walk(0,787,900,key=0);r.climb(0,(690,1070))
    r.bounce(1,[760,F],730,1070);r.climb(1,(729,900))
    r.climb(0,(710,900));r.home_together()

    r=make(11,"The waiting bank","Grow the bridge together, then pass the boots up to the friend who crossed first.",
           "The bridge operator follows only after the roller lands; the upper exit then reverses the boot wearer.")
    r.start=[[300,1397],[160,1097]];r.home=[750,960]
    r.ledge(42,1100,205);r.ledge(110,1250,150);r.ledge(627,1100,213);r.ledge(623,960,215)
    r.bridge([93,1100],[247,1100,380,30],[662,1040,125,60])
    r.seed(1,790,1100);r.seed(0,680,960)
    r.leaf(180,1250);r.leaf(433,1100);r.leaf(807,960)
    r.climb(0,(185,1250),(93,1100));r.hold(0,93,1100)
    r.crossing(1,0,735,1100);r.roll(1,790,1100,key=1)
    r.climb(0,(717,1100));r.walk(0,680,960,key=0)
    r.hold(0,775,960);r.climb(1,(736,960));r.home_together()

    r=make(13,"Light feet, warm welcome","Coral takes the twig and prepares Mint's flower landing on the far bank.",
           "A weight-sensitive crossing opens a separate partner-powered route for the boots.")
    r.start=[[450,1397],[520,1397]];r.home=[750,1000]
    r.ledge(42,1000,200);r.twig(242,1000,378);r.ledge(620,1000,223)
    r.ledge(240,1270,130);r.ledge(60,1140,182);r.cap(130,F,400)
    r.flower([130,1000],[690,1000],pads=[[755,1000]])
    r.seed(0,88,1000);r.seed(1,794,1000)
    r.leaf(295,1270);r.leaf(426,1000);r.leaf(805,1000)
    r.climb(0,(295,1270),(130,1140));r.walk(0,88,1000,key=0)
    r.bounce(1,[130,F],140,1000);r.roll(1,794,1000,key=1);r.hold(1,755,1000)
    r.ride(0,"wind",690,1000,boots=0);r.home_together()

    r=make(16,"The lake's upper secret","Coral reaches the switch by cap. The boots must cross the bridge before the upper seed can be taken.",
           "Water, a held bridge and a two-way upper handoff make both friends change jobs.")
    r.start=[[135,1397],[690,1397]];r.home=[740,900]
    r.pool(1,260,330);r.cap(735,F,330)
    r.ledge(42,1230,205);r.ledge(42,1070,205);r.ledge(620,1070,220);r.ledge(600,900,240)
    r.bridge([744,1070],[247,1070,373,30],[652,1010,120,60])
    r.seed(0,88,1070);r.seed(1,789,900)
    r.leaf(166,1230);r.leaf(430,1070);r.leaf(657,900)
    r.bounce(1,[735,F],744,1070);r.hold(1,744,1070)
    r.climb(0,(153,1230));r.walk(0,88,1070,key=0)
    r.crossing(0,0,690,1070);r.climb(1,(729,900));r.walk(1,789,900,key=1)
    r.climb(0,(710,900));r.home_together()

    r=make(21,"The lift's other passenger","Let Coral off at the switch. Mint follows, then sends the boots to the upper shelf.",
           "The lift's operator changes floors; the roller crosses a light deck to collect the return seed.")
    r.start=[[210,1397],[650,1397]];r.home=[738,880]
    r.set_lift(340,1040,w=158,pads=[[180,F],[600,1040]])
    r.ledge(42,1040,298);r.twig(340,1040,158);r.ledge(498,1040,337);r.ledge(612,880,220)
    r.flower([145,1040],[685,880],pads=[[752,880]])
    r.seed(0,88,1040);r.seed(1,790,880)
    r.leaf(269,1040);r.leaf(803,1040);r.leaf(649,880)
    r.hold(0,180,F);r.ride(1,"board",419,F,boots=0);r.ride(1,"ride",419,1040,boots=0)
    r.hold(1,600,1040);r.ride(0,"board",419,F,boots=0);r.ride(0,"ride",419,1040,boots=0)
    r.climb(0,(560,1040));r.walk(1,790,880,key=1);r.hold(1,752,880)
    r.roll(0,88,1040,key=0);r.ride(0,"wind",685,880,boots=1);r.home_together()

    r=make(24,"Down to help, up together","Mint springs up, returns by flower and passes the boots so Coral can climb.",
           "A fast solo launch is only the opening move; reaching home needs three shared climbing turns.")
    r.start=[[150,1397],[730,1397]];r.home=[740,730]
    r.spring.append([145,F]);r.cap(730,F,330)
    r.ledge(42,900,230);r.ledge(620,1070,215);r.ledge(620,900,215);r.ledge(600,730,235)
    r.flower([150,900],[705,1070])
    r.seed(0,89,900);r.seed(1,786,900)
    r.leaf(228,900);r.leaf(805,1070);r.leaf(651,730)
    r.launch(0,145,900);r.walk(0,89,900,key=0);r.ride(0,"wind",705,1070,boots=0)
    r.bounce(1,[730,F],735,1070);r.walk(1,786,900,key=1)
    r.climb(0,(704,900),(715,730));r.climb(1,(738,730));r.home_together()

    r=make(25,"Blue at the middle stop","Coral rings blue at the first stop. Mint collects the left seed before bringing the boots back.",
           "A moving lift serves two landings; a changed path lets the climber deliver the boots above the bell operator.")
    r.start=[[300,1397],[650,1397]];r.home=[741,700]
    r.set_lift(410,700,w=150,mode="automatic");r.lift["stops"]=[1000,850]
    r.ledge(560,1000,275);r.ledge(42,850,368);r.ledge(600,700,235)
    r.bloom_platform(1,560,850,170);bell=r.bell(700,1000)
    r.seed(1,785,1000);r.seed(0,90,850)
    r.leaf(803,850);r.leaf(303,850);r.leaf(642,700)
    r.ride(1,"board",485,F,boots=0);r.ride(1,"ride",485,1000,boots=0)
    r.roll(1,785,1000,key=1);r.ring(1,bell)
    r.ride(0,"board",485,F,boots=0);r.ride(0,"ride",485,850,boots=0)
    r.walk(0,90,850,key=0);r.climb(0,(650,850));r.hold(0,650,850)
    r.climb(1,(701,850),(735,700));r.climb(0,(700,700));r.home_together()

    r=make(27,"Take my place at the wheel","Mint grows the high bridge. Coral crosses to take over the switch before Mint rolls back.",
           "An operator handover in the middle of an unfinished crossing fixes the bridge from the opposite direction.")
    r.start=[[700,1397],[140,1397]];r.home=[143,850]
    r.spring.append([730,F]);r.cap(140,F,330);r.cap(140,1070,220)
    r.ledge(42,1070,218);r.ledge(42,850,218);r.ledge(620,850,220)
    r.bridge([752,850],[260,850,360,30],[82,790,150,60])
    r.seed(0,790,850);r.seed(1,89,850)
    r.leaf(200,1070);r.leaf(437,850);r.leaf(208,850)
    r.launch(0,730,850);r.walk(0,790,850,key=0);r.hold(0,752,850)
    r.bounce(1,[140,F],140,1070);r.bounce(1,[140,1070],140,850);r.roll(1,89,850,key=1)
    r.ride(1,"cross",700,850,boots=0);r.walk(1,752,850);r.hold(1,752,850)
    r.crossing(0,0,145,850);r.walk(1,185,850);r.home_together()

    r=make(31,"The flower's promise","Coral powers Mint's route. Meet at the high landing so she can borrow the boots.",
           "A two-leg flower journey reaches a meeting ledge; the next climb reverses the travelers' roles.")
    r.start=[[190,1397],[650,1397]];r.home=[143,730]
    r.ledge(42,900,240);r.ledge(610,1050,225);r.ledge(600,880,235);r.ledge(42,730,260)
    r.cap(730,F,350)
    r.flower([145,F],[145,900],pads=[[730,1050]])
    r.flower([190,900],[700,880],pads=[[730,1050]])
    r.flower([700,880],[170,730])
    r.seed(0,88,900);r.seed(1,790,880)
    r.leaf(227,900);r.leaf(800,1050);r.leaf(84,730)
    r.bounce(1,[730,F],730,1050);r.hold(1,730,1050)
    r.ride(0,"wind",145,900,boots=0);r.walk(0,88,900,key=0);r.ride(0,"wind",700,880,boots=0)
    r.walk(1,790,880,key=1);r.ride(0,"wind",170,730,boots=1);r.ride(1,"wind",170,730,boots=1)
    r.home_together()

    r=make(33,"The ferry owes you a turn","Coral pulls the ferry. Once Mint lands, the boots must reach her upper seed and come back.",
           "The ferry operator is the next climber; returning the boots is necessary to rescue the passenger.")
    r.start=[[150,1397],[700,1397]];r.home=[741,890]
    r.ledge(42,1220,220);r.ledge(42,1050,220);r.ledge(620,1050,220);r.ledge(610,890,230)
    r.set_ferry(262,1050,462,w=158,speed=162,mode="partner",pads=[[735,1050]])
    r.cap(735,F,350);r.seed(0,88,1050);r.seed(1,790,890)
    r.leaf(200,1220);r.leaf(435,1050);r.leaf(658,890)
    r.bounce(1,[735,F],735,1050);r.hold(1,735,1050)
    r.climb(0,(155,1220));r.walk(0,88,1050,key=0);r.ride(0,"ferry",710,1050,boots=0)
    r.walk(1,790,890,key=1);r.climb(0,(708,890));r.home_together()

    r=make(37,"The return bloom","Ride the lift, climb for Mint's seed, then return with the boots for Coral.",
           "The lift delivery ends on the wrong side; a reversible flower reunites the pair before a barefoot cap escape.")
    r.start=[[160,1397],[650,1397]];r.home=[150,660]
    r.set_lift(330,1000,w=158,pads=[[170,F],[710,1000]])
    r.ledge(42,1000,288);r.ledge(488,1000,347);r.ledge(42,830,240);r.ledge(610,830,225);r.ledge(42,660,270)
    r.flower([195,830],[700,1000]);r.cap(140,830,170)
    r.seed(0,89,830);r.seed(1,790,830)
    r.leaf(270,1000);r.leaf(806,1000);r.leaf(236,660)
    r.hold(0,170,F);r.ride(1,"board",409,F,boots=0);r.ride(1,"ride",409,1000,boots=0)
    r.hold(1,710,1000);r.ride(0,"board",409,F,boots=0);r.ride(0,"ride",409,1000,boots=0)
    r.climb(0,(175,1000));r.walk(0,89,830,key=0);r.ride(0,"wind",700,1000,boots=0)
    r.walk(1,790,830,key=1);r.ride(0,"wind",195,830,boots=1)
    r.bounce(0,[140,830],150,660);r.climb(1,(700,1000));r.ride(1,"wind",195,830,boots=1)
    r.climb(1,(184,660));r.home_together()

    r=make(42,"The brave way under","Coral crosses the twig while Mint hops the beetle. Trade the boots at the far island.",
           "A safe high roller route and an exposed booted route converge for a two-floor leapfrog escape.")
    r.start=[[155,1397],[98,1047]];r.home=[741,710]
    r.ledge(42,1050,190);r.twig(232,1050,388);r.ledge(620,1050,220)
    r.ledge(380,1220,180);r.ledge(610,880,225);r.ledge(600,710,235)
    r.beetle(F,280,330,106);r.seed(0,460,1220);r.seed(1,790,880)
    r.leaf(126,1050);r.leaf(435,1050);r.leaf(654,710)
    r.roll(1,735,1050);r.walk(0,460,1220,key=0);r.climb(0,(711,1050))
    r.walk(1,790,880,key=1);r.climb(0,(714,880),(711,710));r.climb(1,(735,710));r.home_together()

    r=make(47,"One crate, two rescues","Coral drops the crate through the twig. Mint uses it to bring the boots to the far landing.",
           "A falling crate becomes the boot wearer's missing step before two reciprocal climbing turns.")
    r.start=[[700,1397],[100,1047]];r.home=[740,880]
    r.ledge(42,1050,195);r.twig(237,1050,373);r.ledge(610,1050,223)
    r.ledge(390,1230,180);r.ledge(600,880,235)
    c=r.crate(185,1050);r.seed(0,660,1050);r.seed(1,85,1050);r.cap(140,F,350)
    r.leaf(441,1230);r.leaf(428,1050);r.leaf(805,880)
    r.roll(1,85,1050,key=1);r.push(1,c,327,F,stop=220)
    r.climb(0,(327,1328),(481,1230));r.walk(0,660,1050,key=0)
    r.roll(1,140,F);r.bounce(1,[140,F],145,1050)
    r.roll(1,730,1050);r.climb(1,(729,880));r.climb(0,(710,880));r.home_together()

    r=make(53,"The seed that wakes the pond","Set up the twig crossing before Mint takes his seed. The flood will make you commit.",
           "A water race joins split routes at one boot exchange and a teammate-powered final flower.")
    r.start=[[700,1397],[160,1397]];r.home=[741,730]
    r.ledge(42,1070,210);r.twig(252,1070,358);r.ledge(610,1070,223)
    r.ledge(610,1230,220);r.ledge(410,900,190);r.ledge(600,730,235)
    r.cap(140,F,330);r.flower([730,1070],[690,730],pads=[[490,900]])
    r.seed(1,89,1070);r.seed(0,790,1070);r.flood(after=0,speed=34,top=930,delay=5)
    r.leaf(144,1070);r.leaf(804,1230);r.leaf(653,730)
    r.bounce(1,[140,F],140,1070);r.roll(1,89,1070,key=1)
    r.climb(0,(730,1230));r.walk(0,790,1070,key=0)
    r.roll(1,720,1070);r.climb(1,(490,900));r.hold(1,490,900)
    r.ride(0,"wind",690,730,boots=1);r.climb(1,(701,730));r.home_together()

    r=make(55,"Ring, drop, trade","The bell drops the crate. Build the first step, then trade the boots on the two upper shelves.",
           "The bell rearranges a weight puzzle; the escape requires three successive boot exchanges.")
    r.start=[[150,1397],[630,1397]];r.home=[741,730]
    r.ledge(260,1230,180);r.ledge(570,1070,260);r.ledge(390,900,220);r.ledge(600,730,235)
    r.bloom_platform(0,390,1160,120);c=r.crate(430,1160);bell=r.bell(640,F)
    r.cap(700,F,330);r.seed(0,790,1070);r.seed(1,432,900)
    r.leaf(306,1230);r.leaf(806,1070);r.leaf(653,730)
    r.ring(1,bell);r.climb(0,(430,1328),(350,1230));r.walk(0,790,1070,key=0)
    r.bounce(1,[700,F],720,1070);r.walk(1,432,900,key=1)
    r.climb(0,(550,900),(710,730));r.climb(1,(730,730));r.home_together()

    r=make(56,"The bell above the clouds","Mint springs to the bell. The blue bridge brings Coral close enough to borrow the boots.",
           "The springer opens the roller's approach, then the two friends exchange roles for an upper escape.")
    r.start=[[380,1397],[140,1397]];r.home=[741,710]
    r.spring.append([380,F]);r.cap(140,F,350)
    r.ledge(42,1050,205);r.ledge(560,1050,275);r.ledge(560,880,275);r.ledge(600,710,235)
    r.bloom_platform(1,247,1050,313);bell=r.bell(700,880)
    r.seed(0,790,880);r.seed(1,654,710)
    r.leaf(93,1050);r.leaf(430,1050);r.leaf(804,710)
    r.launch(0,660,880);r.ring(0,bell);r.walk(0,790,880,key=0)
    r.bounce(1,[140,F],145,1050);r.roll(1,690,1050)
    r.hold(0,690,880);r.climb(1,(690,880));r.walk(1,654,710,key=1)
    r.climb(0,(710,710));r.home_together()

    # Preserve two particularly good multi-toy chains and add a shared summit.
    for number in [17,23,28,32,57,60]:
        old=deepcopy(originals[number-1])
        r=Trial(old['name'],old['hint'],old['intent']);rooms[number]=r
        for key,attr in [('p','p'),('roof','roof'),('spring','spring'),('links','links'),('flowers','flowers'),('brambles','brambles'),('lift','lift'),('ferry','ferry'),('keys','keys'),('pads','pads'),('home','home'),('start','start'),('hazards','hz'),('leaves','leaves'),('toys','toys'),('pods','pods')]:
            setattr(r,attr,deepcopy(old.get(key)))
        r.pads=old['pads'] or [None,None]
        r.crate_at=deepcopy(r.toys.get('crates',[]))
        r.reuse_core=True
    r=rooms[32];r.p=[[80,780,340]];r.home=[170,780]
    r.flowers[0]['latch']=False
    r.flowers.append({'a':[600,F],'b':[315,780],'pads':[[200,780]]})
    r.seed(0,315,780);r.seed(1,390,780)
    r.leaves=[[90,728],[330,728],[470,1348]]
    r.flood(after=1,speed=22,top=950,delay=6)
    return rooms
