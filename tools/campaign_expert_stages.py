"""Authored co-op mechanisms with compatible entrances/exits.

The campaign compiler composes different interaction graphs, not mirrored maps
or random traps. Each mechanism advances both friends 300 artwork units and
has one genuine owner-coloured seed job for each friend.
"""
from campaign_expert_rooms import F

NAMES=['Split branches','Borrowed steps','Cap rescue','Weight of a throw',
       'A powered crossing','The light path','Under the keeper','A useful crate',
       'The far-bank wheel','Clockwork lift','Partner lift','Borrowed balance',
       'The returning boat','Changing the sky','Two breathing roots','Acorn passage',
       'A reverse throw','Golden rescue','The falling stair','The roof keeper','The two-colour crossing']

class Stage:
    def __init__(self,r,index):
        self.r=r;self.index=index
        profile=getattr(r,'profile',[300,300,300])
        self.e=F-sum(profile[:index]);self.t=self.e-profile[index];self.m=(self.e+self.t)//2
        self.hub(self.e);r._give(0)
    def hub(self,y):
        if y==F:return
        floors=self.r.p+self.r.toys.get('blooms',{}).get('sets',[[],[]])[self.r.bloom]
        if not any(py==y and x<=330 and x+w>=530 for x,py,w in floors):self.r.ledge(330,y,200)
    def end(self):
        self.hub(self.t);self.r._give(0)
        self.r.hold(0,411,self.t);self.r.hold(1,451,self.t)

def build_piece(r,kind,index):
    s=Stage(r,index);e,m,t=s.e,s.m,s.t
    if kind==0: # Two branches; the climber must return the boots from above.
        r.ledge(180,m,180);r.ledge(500,m,230);s.hub(t)
        r.take(0,250,m);r.take(1,600,m)
        r.climb(1,(430,t));r.climb(0,(420,t))
    elif kind==1: # Short steps force additional exchanges rather than a long hop.
        r.ledge(170,e-100,240);r.ledge(470,e-200,220);s.hub(t)
        r.take(0,260,e-100);r.climb(1,(270,e-100));r.take(1,570,e-200)
        r.climb(0,(570,e-200),(430,t));r.climb(1,(450,t))
    elif kind==2:
        r.ledge(150,t,400);r.ledge(500,m,230);r.cap(450,e,310)
        r.bounce(1,[450,e],250,t);r.take(1,250,t,'roll')
        r.climb(0,(600,m));r.take(0,320,t)
    elif kind==3:
        r.ledge(150,t,400);r.ledge(500,m,230)
        saw=r.seesaw(430,e,240,left_to=[230,t])
        r.walk(0,512,e);r.roll(1,348,e);r.stomp(0,saw,1);r.take(1,230,t,'roll')
        r.climb(0,(600,m));r.take(0,320,t)
    elif kind==4:
        r.ledge(180,m,190);r.ledge(610,m,185);r.ledge(520,t,280);s.hub(t)
        r.ledge(330,e,270);r.cap(550,e,180);r.flower([250,m],[680,m],pads=[[745,m]])
        r.bounce(1,[550,e],680,m);r.take(1,680,m,'roll');r.roll(1,745,m)
        r.take(0,250,m);r.ride(0,'wind',680,m,boots=0)
        r.climb(1,(650,t));r.climb(0,(640,t))
    elif kind==5:
        r.ledge(170,m,210);r.ledge(560,m,240);r.twig(380,m,180)
        r.ledge(520,t,280);s.hub(t);r.cap(390,e,180)
        r.bounce(1,[390,e],270,m);r.take(1,270,m,'roll');r.take(0,650,m)
        r.roll(1,730,m);r.climb(1,(665,t));r.climb(0,(650,t))
    elif kind==6:
        r.ledge(150,m,650);s.hub(t)
        r.roof.append([440,m-110,360,28])
        r.vine([300,m],[440,m-82,30,82],[650,m-60,110,60])
        r.cap(390,e,160)
        r.climb(0,(300,m));r.bounce(1,[390,e],300,m)
        r.take(1,700,m,'roll',links=[len(r.links)-1]);r.take(0,200,m)
        r.roll(1,365,m);r.climb(0,(370,t));r.climb(1,(350,t),(450,t))
    elif kind==7:
        r.ledge(140,e,540);r.ledge(500,m,250);s.hub(t)
        crate=r.crate(330,e);r.cap(600,e,160)
        r.roll(1,600,e);r.walk(0,250,e);r.push(0,crate,460);r.hold(0,384,e)
        r.bounce(1,[600,e],460,e-72);r.take(1,460,e-72,'roll')
        r.climb(0,(460,e-72));r.take(0,590,m,crate_at=[crate,460,e])
        r.climb(1,(600,m),(430,t));r.climb(0,(440,t))
    elif kind==8:
        r.ledge(150,m,200);r.ledge(620,m,200);r.ledge(520,t,280);s.hub(t)
        r.ledge(330,e,270);r.cap(550,e,180);link=len(r.links)
        r.bridge([720,m],[350,m,270,30],[650,m-60,110,60])
        r.bounce(1,[550,e],700,m);r.take(1,700,m,'roll');r.hold(1,720,m)
        r.climb(0,(230,m));r.crossing(0,link,680,m);r.take(0,680,m,links=[link])
        r.climb(1,(650,t));r.climb(0,(640,t))
    elif kind in [9,10]:
        r.ledge(330,e,270);r.ledge(400,m,160);r.ledge(750,t,80);s.hub(t);r.ledge(530,t,70)
        r.set_lift(600,t,w=150,mode='automatic' if kind==9 else 'partner',pads=[] if kind==9 else [[430,e]])
        r.lift['bottom']=e;r.lift['await_rider']=True;r.cap(500,e,160)
        if kind==10:r.hold(1,430,e)
        r.ride(0,'board',675,e,boots=0);r.ride(0,'ride',675,t,boots=0);r.take(0,790,t)
        r.walk(0,550,t);r.bounce(1,[500,e],480,m);r.climb(1,(430,t));r.take(1,410,t)
    elif kind==11:
        r.ledge(40,m,140);r.ledge(750,t,80);s.hub(t)
        r.bloom_platform(0,530,t,220);r.blooms_start(1);bell=r.bell(790,t)
        r.set_lift(180,t,w=150,mode='balance');r.lift['bottom']=e
        r.set_ferry(600,m,600,w=150,mode='balance');r.ledge(330,e,270);r.cap(560,e,160)
        r.ride(0,'balance_board',255,m,boots=0);r.bounce(1,[560,e],675,m)
        r.ride(1,'balance',675,t,boots=0);r.pos[0]=[255,e]
        r.take(1,675,t,'balance');r.take(0,255,e,'balance')
        r.roll(1,790,t);r.ring(1,bell);r.pos[0]=[255,m]
        r.ride(0,'balance',255,m,boots=0);r.climb(0,(430,t));r.roll(1,451,t)
    elif kind==12:
        r.ledge(150,m,200);r.ledge(620,m,200);r.ledge(520,t,280);s.hub(t)
        r.set_ferry(350,m,620,w=150,speed=150,mode='partner',pads=[[760,m]])
        r.ledge(330,e,270);r.cap(550,e,180)
        r.bounce(1,[550,e],700,m);r.take(1,700,m,'roll');r.hold(1,760,m)
        r.climb(0,(230,m));r.ride(0,'ferry',700,m,boots=0);r.take(0,700,m)
        r.climb(1,(650,t));r.climb(0,(640,t))
    elif kind==13:
        r.ledge(150,m,230);r.ledge(620,m,200);r.ledge(640,t,180)
        r.bloom_platform(0,380,m,240);r.bloom_platform(1,330,t,200);r.twig(530,t,110)
        bell=r.bell(730,m);r.ledge(330,e,270);r.cap(550,e,180)
        r.bounce(1,[550,e],700,m);r.take(1,700,m,'roll',bloom=0)
        r.climb(0,(230,m));r.walk(0,680,m);r.ring(1,bell)
        r.climb(0,(700,t));r.take(0,430,t,bloom=1);r.walk(0,680,t)
        r.climb(1,(700,t));r.roll(0,451,t);r.walk(1,451,t)
    elif kind==14:
        r.ledge(150,m,650);s.hub(t);r.roof.append([420,m-110,380,28])
        r.cap(360,e,160);r.spring_at(500,e)
        r.hedge(445,m,h=82,period=2.8,opening=1.15,phase=.2)
        r.hedge(635,m,h=82,period=3.1,opening=1.1,phase=1.4)
        for hazard in r.brambles[-2:]:hazard.update(after=index*2-1,until=index*2+1)
        r.climb(0,(260,m));r.bounce(1,[360,e],260,m)
        r.take(1,740,m,'roll');r.launch(0,700,m-110);r.take(0,680,m-110)
        r.roll(1,365,m);r.climb(0,(370,t));r.climb(1,(350,t),(450,t))
    elif kind==15:
        r.ledge(140,m,680);s.hub(t);r.ledge(230,e,300);r.cap(240,e,185)
        r.acorn(300,m-180,2.8,0);r.acorn(650,m-180,3.1,1.35)
        for hazard in r.hz['acorns'][-2:]:hazard.update(after=index*2-1,until=index*2+1)
        r.climb(0,(180,m));r.bounce(1,[240,e],180,m)
        r.take(1,760,m,'roll');r.take(0,730,m)
        r.climb(1,(430,t));r.climb(0,(440,t))
    elif kind==16:
        r.ledge(150,m,210);r.ledge(490,t,330);s.hub(t)
        saw=r.seesaw(430,e,240,right_to=[680,t])
        r._give(1);r.roll(0,512,e);r.walk(1,348,e);r.stomp(1,saw,-1)
        r.take(0,680,t,'roll');r.climb(1,(250,m),(550,t));r.take(1,730,t)
    elif kind==17:
        r.ledge(500,m,250);r.ledge(520,t,280);s.hub(t)
        r.spring_at(380,e);r.cap(480,e,160)
        r.launch(0,640,t);r.take(0,640,t)
        r.bounce(1,[480,e],600,m);r.take(1,600,m,'roll');r.climb(1,(650,t))
    elif kind==18:
        r.hz.setdefault('crumble',[]).append([160,m,190,5.4]);r.ledge(350,m,80)
        r.ledge(470,t,300);s.hub(t)
        r.take(0,290,m);r.climb(1,(300,m));r.walk(0,390,m);r.take(1,600,t)
        r.climb(0,(610,t))
    elif kind==19:
        r.ledge(140,m,680);s.hub(t);r.ledge(140,e,390)
        r.roof.append([260,m-108,500,28]);r.cap(240,e,185);r.spring_at(430,e)
        r.beetle(m-108,570,650,106,60)
        r.hz['beetles'][-1].update(after=index*2-1,until=index*2+1,stompable=True)
        r.climb(0,(180,m));r.bounce(1,[240,e],180,m)
        r.take(1,760,m,'roll');r.launch(0,280,m-108);r.take(0,730,m-108)
        r.roll(1,190,m);r.walk(0,285,m-108)
        r.climb(1,(350,t));r.climb(0,(430,t))
    elif kind==20:
        r.ledge(140,m,680);r.ledge(530,t,280);s.hub(t)
        r.ledge(230,e,300);r.cap(240,e,185)
        r.hz.setdefault('pools',[]).extend([{'rect':[300,m,150],'owner':1},{'rect':[500,m,150],'owner':0}])
        r.climb(0,(180,m));r.bounce(1,[240,e],180,m)
        r.take(1,400,m,'roll');r.hop(0,[265,m],495,m);r.take(0,610,m)
        r.walk(0,480,m);r.hop(1,[465,m],695,m);r.roll(0,610,m)
        r.climb(1,(650,t));r.climb(0,(640,t))
    else:raise ValueError(kind)
    s.end()
