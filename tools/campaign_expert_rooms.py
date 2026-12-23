"""Expert campaign: authored spatial circuits, not a random hazard overlay."""
from copy import deepcopy
from math import dist,sqrt
from campaign_hard_rooms import Trial,F

ROOMS={}

class Expert(Trial):
    def __init__(self,number,name,intent):
        super().__init__(name,'Wake the numbered pods together. Trade the boots; protect your partner.',intent)
        self.number=number;self.keys=[];self.key_owners=[];self.seed_locks={}
        self.wake_after=None
        ROOMS[number]=self

    def ledge(self,x,y,w):
        # Joined banks are one sculpted surface, never overlapping props.
        same=[p for p in self.p if p[1]==y and x<=p[0]+p[2]+1 and p[0]<=x+w+1]
        for p in same:
            right=max(x+w,p[0]+p[2]);x=min(x,p[0]);w=right-x;self.p.remove(p)
        self.p.append([x,y,w]);return len(self.p)-1

    def spring_at(self,x,y):self.spring.append([x,y])

    def _give(self,who):
        self.begin()
        if self.wearer==who:return
        giver=self.wearer;here=self.pos[giver];there=self.pos[who]
        dy=abs(here[1]-there[1])
        if dy>=175:raise ValueError(f'{self.name}: no fair handoff between floors {here}, {there}')
        reach=min(130,sqrt(175**2-dy**2)-24)
        if abs(here[0]-there[0])<=reach:self.wearer=who;self.passes+=1;return
        def supports(actor):
            x,y=self.pos[actor]
            if y>=F-5:return [(40,823)]
            floors=list(self.p)+self.hz.get('crumble',[])
            floors+=self.toys.get('blooms',{}).get('sets',[[],[]])[self.bloom]
            if actor!=self.wearer:floors+=self.toys.get('planks',[])
            floors += [[c[0]-36,c[1]-72,72]for c in self.crate_at]
            return [(max(40,p[0]+25),min(823,p[0]+p[2]-25))for p in floors if abs(p[1]-y)<5 and p[0]-10<=x<=p[0]+p[2]+10]
        candidates=[]
        for ga,gb in supports(giver):
            for ra,rb in supports(who):
                for gx in [max(ga,min(gb,there[0])),ga,gb,here[0]]:
                    if not ga<=gx<=gb:continue
                    rx=max(ra,min(rb,gx))
                    if abs(gx-rx)<=reach:
                        candidates.append((abs(gx-here[0])+abs(rx-there[0]),gx,rx))
                for rx in [max(ra,min(rb,here[0])),ra,rb,there[0]]:
                    if not ra<=rx<=rb:continue
                    gx=max(ga,min(gb,rx))
                    if abs(gx-rx)<=reach:
                        candidates.append((abs(gx-here[0])+abs(rx-there[0]),gx,rx))
        if not candidates:raise ValueError(f'{self.name}: no buffered physical rendezvous {here}, {there}')
        _,gx,rx=min(candidates)
        if abs(gx-here[0])>3:self._step(giver,gx,here[1],'walk',giver)
        if abs(rx-there[0])>3:self._step(who,rx,there[1],'roll',giver)
        self.wearer=who;self.passes+=1

    def take(self,who,x,y,mode='walk',partner=True,requires=None,**conditions):
        if mode=='walk':self.walk(who,x,y)
        elif mode=='roll':self.roll(who,x,y)
        else:self._step(who,x,y,mode,self.wearer)
        index=len(self.keys);self.keys.append([x,y-55]);self.key_owners.append(who)
        self.steps[-1]['key']=index
        rule={'seeds':list(requires)if requires is not None else ([index-1]if index else []),
              'boots':self.wearer==who,'hold':.3}
        other=1-who
        if partner:
            rule.update(partner=other,pad=list(self.pos[other]),pad_boots=self.wearer==other)
        rule.update(conditions);self.seed_locks[str(index)]=rule
        return index

    def stomp(self,who,s,side):
        super().stomp(who,s,side)
        flyer=1-who;target=self.steps[-1]['to']
        # The flyer must really steer and land before the next puzzle job.
        self._step(flyer,*target,'land',self.wearer)

    def finish(self):
        self.home_together()
        # The house always has a permanent stone footing, even while the
        # coloured approach is asleep. Its seed still requires the bell state.
        hx,hy=self.home
        if not any(y==hy and x<=hx-52 and x+w>=hx+52 for x,y,w in self.p):self.ledge(hx-52,hy,104)
        assert len(self.keys)>=6,self.name
        assert self.key_owners.count(0)>=3 and self.key_owners.count(1)>=3,self.name
        for i in range(3):
            platform=self.p[min(len(self.p)-1,1+i*2)]
            self.leaf(platform[0]+platform[2]*.6,platform[1])

    def export(self):
        s=self.spec(self.number-1,(self.number-11)//10%6,validate_layout=False)
        s.update(expert=True,revision=63,challenge_rules=True,flight_skill=True,
                 key_owners=self.key_owners,seed_locks=self.seed_locks,
                 chapter=(self.number-1)//10,difficulty=self.number,door_hold=.6,
                 pad_radius=31,par=75)
        if self.wake_after is not None:
            s['hazards']['awakening_beds']=[[35,F,793]]
            s['hazards']['floor_wake']={'after':self.wake_after,'delay':1.8}
        if self.toys.get('blooms'):self.toys['blooms']['manual']=True
        for flower in self.flowers:
            if flower['pads']:flower['latch']=True
        if self.lift:self.lift.setdefault('bottom',F)
        if self.ferry and self.ferry.get('mode')=='partner':self.ferry['await_rider']=True
        last={step['crate']:step for step in self.steps if step['kind']=='push'}
        if last:s['toys']['docks']=[{'crate':i,'x':step['point'][0],'y':step['point'][1]}for i,step in last.items()]
        return s

def build():
    ROOMS.clear()
    r=Expert(11,'The roots remember','A six-pod ascent alternates the boot wearer at every landing; the first pod wakes the fatal floor.')
    r.start=[[190,1397],[290,1397]];r.home=[300,500]
    for p in [(100,1250,175),(285,1100,165),(465,950,135),(605,800,205),(390,650,210),(220,500,155)]:r.ledge(*p)
    r.take(0,205,1250)
    r.climb(1,(215,1250));r.take(1,347,1100)
    r.climb(0,(352,1100));r.take(0,525,950)
    r.climb(1,(535,950));r.take(1,700,800)
    r.climb(0,(680,800));r.take(0,470,650)
    r.climb(1,(480,650));r.take(1,300,500)
    r.climb(0,(310,500));r.wake_after=0;r.finish()

    r=Expert(12,'Two throws, one promise','Two steerable launches, a weight-sensitive crossing and a reciprocal high handoff protect a six-pod circuit.')
    r.start=[[552,1397],[388,1397]];r.home=[610,450]
    for p in [(500,1230,140),(500,1070,190),(120,1030,190),(460,1030,320),(460,860,170),(640,700,140),(600,610,220),(480,450,270)]:r.ledge(*p)
    r.hz['thorn_beds']=[[260,F,90]]
    lower=r.seesaw(470,F,240,left_to=[230,1030])
    upper=r.seesaw(610,1030,240,right_to=[680,610])
    r.twig(310,1030,150)
    r.walk(0,552,F);r.take(1,388,F,'roll');r.stomp(0,lower,1)
    r.take(1,230,1030,'roll');r.roll(1,140,1030)
    r.climb(0,(570,1230),(550,1070));r.take(0,265,1030)
    r.roll(1,692,1030);r.climb(0,(290,1030));r.walk(0,528,1030);r.roll(0,692,1030)
    r.walk(1,528,1030);r.stomp(1,upper,-1)
    r.take(0,720,610,'roll')
    r.climb(1,(530,860),(710,700));r.take(1,790,610)
    r.take(0,610,450);r.climb(1,(600,450));r.wake_after=2;r.finish()
    from campaign_expert_garden import build as garden
    garden()
    return ROOMS
