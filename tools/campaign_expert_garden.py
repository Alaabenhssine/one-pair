"""Reciprocal routes for the first expert chapter. Every layout is authored."""
from campaign_expert_rooms import Expert,F

def build():
    r=Expert(13,'The borrowed bloom','A barefoot cap route powers a booted flower crossing; two upper branches require the return of the boots.')
    r.start=[[270,1397],[470,1397]];r.home=[560,620]
    for p in [(140,1230,150),(60,1070,240),(630,1070,200),(400,920,220),(200,770,210),(610,770,220),(400,620,230)]:r.ledge(*p)
    r.cap(770,F,330);r.flower([130,1070],[700,1070],pads=[[760,1070]])
    r.take(0,215,1230);r.bounce(1,[770,F],700,1070);r.take(1,760,1070,'roll')
    r.take(0,130,1070);r.ride(0,'wind',700,1070,boots=0);r.take(0,660,1070)
    r.climb(1,(565,920));r.climb(0,(565,920));r.take(1,280,770)
    r.climb(0,(310,770));r.hold(0,350,770);r.take(1,700,770)
    r.walk(1,560,620);r.climb(0,(500,620));r.wake_after=2;r.finish()

    r=Expert(14,'Last boat to the high gate','The first passenger becomes the far-bank operator: release the boat, let the friend board, then pull it back.')
    r.start=[[85,1397],[160,1397]];r.home=[260,610]
    for p in [(40,1250,210),(610,1250,210),(620,1090,200),(380,930,260),(170,770,260),(150,610,220)]:r.ledge(*p)
    r.set_ferry(210,1250,610,w=160,speed=145,mode='partner',pads=[[145,1250],[725,1250]])
    r.take(0,145,1250);r.climb(1,(215,1250));r.hold(0,145,1250)
    r.ride(1,'ferry',700,1250,boots=0);r.take(1,750,1250,'roll')
    r.roll(1,790,1250);r.walk(0,225,1250);r.ride(0,'board_ferry',290,1250,boots=0)
    r.hold(1,725,1250);r.ride(0,'ferry',690,1250,boots=0);r.take(0,670,1250)
    r.take(1,690,1090);r.climb(0,(680,1090));r.take(0,480,930)
    r.climb(1,(500,930));r.take(1,260,770);r.climb(0,(300,770),(260,610));r.climb(1,(280,610))
    r.wake_after=2;r.finish()

    r=Expert(15,'The passenger is the key','Coral rides a pushed crate, then the friends trade jobs across a twig and climb out before the roots wake.')
    r.start=[[150,1397],[310,1397]];r.home=[430,590]
    for p in [(120,1230,180),(400,1230,130),(630,1070,195),(280,1070,260),(140,910,190),(310,750,320),(300,590,200)]:r.ledge(*p)
    crate=r.crate(240,F);r.cap(370,F,160);r.twig(300,1230,100);r.twig(540,1070,90)
    r.bounce(1,[370,F],240,1328);r.take(1,240,1328,'roll')
    r.push(0,crate,350)
    r.pos[1]=[350,1328] # Rider travels with the crate through normal carry physics.
    r.take(0,274,F,crate_at=[0,350,F]);r.climb(0,(350,1328));r.take(0,220,1230)
    r.climb(1,(220,1230),(450,1230));r.take(1,710,1070)
    r.walk(1,500,1070);r.climb(0,(370,1070));r.take(0,210,910)
    r.climb(1,(230,910));r.take(1,550,750);r.climb(0,(370,750),(430,590));r.climb(1,(450,590))
    r.wake_after=3;r.finish()

    r=Expert(16,'A safe place to change the sky','Two bells exchange blue and pink routes. Mint must reach the stone refuge before Coral changes the sky again.')
    r.start=[[200,1397],[310,1397]];r.home=[610,750]
    for p in [(100,1230,180),(640,1230,190),(100,1070,200),(555,1070,105),(510,750,240)]:r.ledge(*p)
    r.cap(730,F,170)
    r.bloom_platform(0,280,1230,360);r.bloom_platform(0,270,910,330)
    r.bloom_platform(1,300,1070,255)
    right=r.bell(730,1230);left=r.bell(190,1070)
    r.take(0,190,1230);r.bounce(1,[730,F],730,1230);r.take(1,730,1230,'roll',bloom=0)
    r.take(0,690,1230);r.ring(1,right)
    r.climb(0,(600,1070));r.take(0,200,1070,bloom=1);r.walk(0,600,1070)
    r.climb(1,(620,1070));r.take(1,150,1070,bloom=1)
    r.ring(1,left);r.climb(1,(400,910));r.take(1,610,750,bloom=0)
    r.walk(1,590,910);r.climb(0,(590,910),(610,750));r.climb(1,(630,750))
    r.wake_after=2;r.finish()
