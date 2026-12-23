"""Independent teamwork puzzles for rooms 61–120. No original room is copied."""

from campaign_v50 import FLOOR, Room

F = FLOOR
ROOMS = []


class Trial(Room):
    def _give(self, who):
        self.begin()
        if self.wearer == who:
            return
        giver = self.wearer
        here, there = self.pos[giver], self.pos[who]
        landings = self.p + self.hz.get("crumble", []) + self.toys.get("planks", [])
        landings += self.toys.get("blooms", {}).get("sets", [[], []])[self.bloom]
        handoff_distance = 178 if abs(here[1]-there[1])>150 else 160
        if ((here[0]-there[0])**2 + (here[1]-there[1])**2)**0.5 < handoff_distance:
            self.wearer = who
            self.passes += 1
            return
        if abs(here[1]-there[1]) <= 170:
            receiver_supports = [(0, 863)] if there[1] >= F-5 else [
                (x,x+w) for x,y,w in landings
                if abs(y-there[1])<5 and x-15<=there[0]<=x+w+15
            ]
            for left,right in receiver_supports:
                meeting_x=max(max(40,left+15),min(min(823,right-15),here[0]))
                blocked=any(
                    pool["owner"]!=who and
                    min(there[0],meeting_x)<pool["rect"][0]+pool["rect"][2] and
                    max(there[0],meeting_x)>pool["rect"][0]
                    for pool in self.hz.get("pools",[])
                ) if there[1]>=F-5 else False
                if not blocked and ((meeting_x-here[0])**2+(there[1]-here[1])**2)**0.5<179:
                    self._step(who,meeting_x,there[1],"roll",giver)
                    self.wearer=who
                    self.passes+=1
                    return
        if abs(here[1] - there[1]) <= 170:
            supports = [(0, 863)] if here[1] >= F - 5 else [
                (x, x+w) for x, y, w in landings
                if abs(y-here[1]) < 5 and x-20 <= here[0] <= x+w+20
            ]
            for left, right in supports:
                reach = max(0, 160**2-(here[1]-there[1])**2)**0.5
                meeting_x = max(max(40,left+15), min(min(823,right-15), max(there[0]-reach,min(there[0]+reach,here[0]))))
                if ((meeting_x-there[0])**2 + (here[1]-there[1])**2)**0.5 < 179:
                    if abs(meeting_x-here[0]) > 3:
                        self._step(giver, meeting_x, here[1], "walk", giver)
                    self.wearer = who
                    self.passes += 1
                    return
            for lower_left,lower_right in receiver_supports:
                for upper_left,upper_right in supports:
                    giver_x=max(max(40,upper_left+15),min(min(823,upper_right-15),there[0]))
                    receiver_x=max(max(40,lower_left+15),min(min(823,lower_right-15),giver_x))
                    if ((giver_x-receiver_x)**2+(here[1]-there[1])**2)**0.5 >= 179:
                        continue
                    if here[1]>=F-5 or there[1]>=F-5:
                        continue
                    self._step(giver,giver_x,here[1],"walk",giver)
                    self._step(who,receiver_x,there[1],"roll",giver)
                    self.wearer=who
                    self.passes+=1
                    return
        super()._give(who)
    def climb(self, who, *points):
        for x, y in points:
            self.walk(who, x, y)

    def crossing(self, who, link, x, y):
        self.ride(who, "cross", x, y, boots=self.wearer)
        self.steps[-1]["link"] = link

    def hop(self, who, start, x, y):
        self._give(who)
        self._step(who,x,y,"hop",who,via=list(start))

    def hold(self, who, x, y):
        self._step(who, x, y, "hold", self.wearer)

    def home_together(self):
        self.go_home()
        for step in self.steps[-2:]:
            step["kind"] = "home"


def room(name, hint, intent):
    result = Trial(name, hint, intent)
    ROOMS.append(result)
    return result


def crossed_routes():
    r = room("Borrowed courage",
             "Pass the boots at each sheltered landing. The beetle patrol guards the floor.",
             "Four boot handoffs climb opposite sides of a broken stair and finish at an upper door.")
    r.start = [[355, 1397], [246, 1397]]
    r.home = [710, 740]
    r.ledge(62, 1235, 245)
    r.ledge(254, 1070, 214)
    r.ledge(438, 905, 191)
    r.ledge(594, 740, 239)
    r.beetle(F, 515, 800, 113)
    r.seed(0, 540, 905)
    r.seed(1, 601, 740)
    r.leaf(96, 1235)
    r.leaf(293, 1070)
    r.leaf(589, 905)
    r.climb(0, (246,1235))
    r.climb(1, (235,1235), (315,1070))
    r.climb(0, (400,1070), (495,905))
    r.roll(1, 411,1070)
    r.climb(1, (491,905), (667,740))
    r.roll(0, 600,905)
    r.walk(0, 540,905,key=0)
    r.climb(0, (641,740), (690,740))
    r.walk(1, 601,740,key=1)
    r.home_together()


    r = room("The opposite switch",
             "Coral holds the tunnel open. Mint carries the boots back through the upper passage.",
             "A floor tunnel, upper vine alcove and reversed handoff require two separate operators.")
    r.start = [[540,1227],[325,1397]]
    r.home = [760,F]
    r.tunnel(40,F,265)
    r.ledge(450,1230,180)
    r.ledge(235,1060,255)
    r.ledge(42,890,200)
    r.roof.append([40,700,202,34])
    r.vine([410,F],[200,734,32,156],[45,830,150,60])
    r.seed(0,111,F)
    r.seed(1,92,890)
    r.leaf(561,1230)
    r.leaf(353,1060)
    r.leaf(181,890)
    r.climb(0,(530,1230),(370,1060))
    r.climb(0,(492,F))
    r.roll(1,370,F)
    r.climb(1,(524,1230),(370,1060),(244,890))
    r.hold(0,410,F)
    r.walk(1,92,890,key=1)
    r.walk(1,350,1060)
    r.walk(1,376,F)
    r.roll(0,111,F,key=0)
    r.roll(0,350,F)
    r.climb(0,(583,1230))
    r.climb(0,(780,F))
    r.roll(1,740,F)
    r.home_together()

    r = room("A bridge in each direction",
             "Cross the lower bridge, climb together and return across the upper one.",
             "A serpentine two-bank route reverses who holds the bridge and ends away from the start.")
    r.start = [[320,1397],[125,1397]]
    r.home = [129,760]
    r.ledge(40,1240,165)
    r.ledge(40,1080,170)
    r.ledge(40,930,190)
    r.ledge(40,760,193)
    r.ledge(625,1080,238)
    r.ledge(631,920,205)
    r.bridge([102,1080],[210,1080,415,30],[690,1020,140,60])
    r.bridge([777,920],[230,920,401,30],[45,860,150,60])
    r.seed(0,712,920)
    r.seed(1,210,760)
    r.leaf(151,1240)
    r.leaf(465,1080)
    r.leaf(421,920)
    r.climb(0,(127,1240))
    r.climb(1,(147,1240),(143,1080))
    r.climb(0,(118,1080))
    r.hold(0,102,1080)
    r.crossing(1,0,756,1080)
    r.climb(0,(768,1080))
    r.walk(0,712,920,key=0)
    r.climb(1,(718,920))
    r.hold(1,777,920)
    r.crossing(0,1,114,920)
    r.walk(1,125,920)
    r.climb(0,(155,760))
    r.walk(1,210,760,key=1)
    r.climb(1,(129,760))
    r.home_together()

    r = room("Weight in the wrong place",
             "Push the crate away from the cap, then drop it onto the remote flower switch.",
             "One crate first blocks a bounce and then powers an escape flower from a different floor.")
    r.start = [[170,1397],[650,1397]]
    r.home = [465,820]
    r.ledge(392,1235,210)
    r.ledge(42,1060,210)
    r.ledge(380,820,483)
    r.cap(302,F,350)
    crate=r.crate(302,F)
    r.flower([151,1060],[701,820],pads=[[537,F]])
    r.seed(0,505,1235)
    r.seed(1,96,1060)
    r.leaf(448,1235)
    r.leaf(199,1060)
    r.leaf(811,820)
    r.push(0,crate,537)
    r.walk(0,505,1235,key=0)
    r.roll(1,302,F)
    r.bounce(1,[302,F],145,1060)
    r.roll(1,96,1060,key=1)
    r.roll(1,151,1060)
    r.walk(0,229,1060)
    r.ride(1,"wind",701,820,boots=1)
    r.roll(0,220,F)
    r.bounce(0,[302,F],145,1060)
    r.ride(0,"wind",701,820,boots=1)
    r.home_together()

    r = room("The rooftop porter",
             "Send Coral onto the roof. She drops the crate so Mint can reach the high bell.",
             "A seesaw passenger makes a crate step for her operator, who then builds her return walkway.")
    r.start=[[490,1397],[95,1397]]
    r.home=[748,F]
    r.ledge(43,1000,220)
    r.ledge(390,1170,184)
    r.ledge(590,1010,233)
    r.ledge(614,850,210)
    sw=r.seesaw(300,F,240,left_to=[140,1000])
    crate=r.crate(208,1000)
    r.bloom_platform(1,263,1000,327)
    bell=r.bell(677,850)
    r.seed(1,87,1000)
    r.seed(0,769,850)
    r.cap(141,F,450)
    r.leaf(466,1170)
    r.leaf(659,1010)
    r.leaf(421,1000)
    r.roll(1,*r.end(sw,-1))
    r.walk(0,*r.end(sw,1))
    r.stomp(0,sw,1)
    r.roll(1,87,1000,key=1)
    r.roll(1,119,1000)
    r.push(1,crate,320,F,stop=225)
    r.roll(1,141,F)
    r.bounce(1,[141,F],155,1000)
    r.climb(0,(320,1328),(473,1170),(676,1010),(681,850))
    r.ring(0,bell)
    r.walk(0,769,850,key=0)
    r.roll(1,700,1010)
    r.walk(0,772,F)
    r.roll(1,726,F)
    r.home_together()

    r = room("The tunnel trades",
             "Neither friend can wear the boots under the roots. Meet outside each tunnel to trade.",
             "Three alternating low passages and climbing pockets force the boots to travel around the stage.")
    r.start=[[390,1397],[470,1397]]
    r.home=[735,720]
    r.ledge(40,1230,260)
    r.ledge(210,1060,260)
    r.ledge(389,890,260)
    r.ledge(568,720,270)
    r.tunnel(48,F,230)
    r.seed(0,119,F)
    r.seed(1,586,720)
    r.leaf(98,1230)
    r.leaf(278,1060)
    r.leaf(451,890)
    r.walk(1,441,F)
    r.roll(0,119,F,key=0)
    r.roll(0,340,F)
    r.hop(0,[350,F],195,1230)
    r.roll(1,331,F)
    r.walk(0,291,1230)
    r.hop(1,[350,F],203,1230)
    r.climb(1,(280,1060))
    r.climb(0,(405,1060),(470,890))
    r.roll(1,404,1060)
    r.climb(1,(469,890),(649,720))
    r.roll(0,615,890)
    r.climb(0,(640,720),(711,720))
    r.walk(1,586,720,key=1)
    r.home_together()

    r = room("The two landing bells",
             "The first bell changes Coral's bridge. Pass the boots at the middle island to reach the second.",
             "Two separate bells at different heights are reached in opposing character roles.")
    r.start=[[386,1397],[87,1027]]
    r.home=[735,720]
    r.ledge(40,1030,180)
    r.ledge(390,1030,192)
    r.ledge(408,1200,160)
    r.ledge(618,880,199)
    r.ledge(585,720,250)
    r.bloom_platform(1,220,1030,170)
    r.bloom_platform(0,582,1030,156)
    a=r.bell(565,F)
    b=r.bell(702,880)
    r.seed(0,472,1030)
    r.seed(1,610,720)
    r.cap(192,F,376)
    r.leaf(139,1030)
    r.leaf(506,1200)
    r.leaf(787,880)
    r.ring(0,a)
    r.roll(1,477,1030)
    r.climb(0,(482,1200))
    r.walk(0,472,1030,key=0)
    r.climb(1,(695,880))
    r.ring(1,b)
    r.climb(1,(700,720))
    r.roll(0,640,1030)
    r.climb(1,(692,880))
    r.climb(0,(658,880),(695,720))
    r.walk(1,610,720,key=1)
    r.home_together()

    r = room("The patient passenger",
             "Coral holds the lift above. Mint must bring the boots back before she can leave her switch.",
             "An upper switch leaves the operator stranded until the passenger returns with the boots.")
    r.start=[[283,1397],[580,1397]]
    r.home=[735,650]
    r.set_lift(361,1000,w=158,pads=[[180,F],[651,1000]])
    r.ledge(519,1000,328)
    r.ledge(640,825,190)
    r.ledge(580,650,265)
    r.ledge(43,1000,218)
    r.twig(261,1000,258)
    r.flower([132,1000],[619,650],pads=[[762,825]])
    r.seed(0,603,650)
    r.seed(1,721,825)
    r.leaf(202,1000)
    r.leaf(786,1000)
    r.leaf(321,F)
    r.hold(0,180,F)
    r.ride(1,"board",440,1390,boots=0)
    r.ride(1,"ride",440,1000,boots=0)
    r.hold(1,651,1000)
    r.ride(0,"board",440,1390,boots=0)
    r.ride(0,"ride",440,1000,boots=0)
    r.climb(0,(636,1000))
    r.walk(1,721,825,key=1)
    r.hold(1,762,825)
    r.roll(0,170,1000)
    r.ride(0,"wind",619,650,boots=1)
    r.climb(1,(710,650))
    r.walk(1,700,650)
    r.walk(0,603,650,key=0)
    r.home_together()

    r = room("Cross the colour line",
             "Wade your own water. The shared dry island is the only safe place to pass.",
             "Both colour lakes must be crossed twice before an alternating stair is available.")
    r.start=[[112,1397],[739,1397]]
    r.home=[433,890]
    r.pool(0,170,205)
    r.pool(1,491,203)
    r.ledge(37,1218,150)
    r.ledge(696,1202,146)
    r.ledge(227,1260,98)
    r.ledge(539,1260,100)
    r.ledge(379,1230,104)
    r.ledge(332,1060,185)
    r.ledge(293,890,290)
    r.seed(0,771,1202)
    r.seed(1,97,1218)
    r.leaf(275,1260)
    r.leaf(589,1260)
    r.leaf(549,890)
    r.climb(0,(434,F))
    r.walk(1,434,F)
    r.climb(1,(275,1260))
    r.walk(1,97,1218,key=1)
    r.roll(0,434,F)
    r.climb(1,(275,1260),(434,F))
    r.climb(0,(589,1260))
    r.walk(0,771,1202,key=0)
    r.climb(0,(589,1260),(434,F),(434,1230))
    r.climb(1,(434,1230),(434,1060))
    r.climb(0,(434,1060),(434,890))
    r.climb(1,(434,890))
    r.home_together()

    r = room("The returning catapult",
             "Coral flings Mint first. Mint reaches a second seesaw to send Coral over the lake.",
             "A high seesaw and a low seesaw reverse launcher roles before a shared boot climb.")
    r.start=[[120,1397],[650,1397]]
    r.home=[735,670]
    r.ledge(45,1225,205)
    r.ledge(490,1000,350)
    r.ledge(600,835,215)
    r.ledge(591,670,251)
    low=r.seesaw(322,F,238,right_to=[570,1000])
    high=r.seesaw(638,1000,240,left_to=[675,835])
    r.cap(144,F,256)
    r.seed(0,619,670)
    r.seed(1,738,835)
    r.leaf(107,1225)
    r.leaf(808,1000)
    r.leaf(562,F)
    r.walk(0,*r.end(low,1))
    r.bounce(1,[144,F],157,1225)
    r.roll(1,r.end(low,-1)[0],1225)
    r.stomp(1,low,-1)
    r.climb(0,(530,1000))
    r.bounce(1,[144,F],171,1225)
    r.flower([171,1225],[565,1000])
    r.ride(1,"wind",565,1000,boots=0)
    r.roll(1,*r.end(high,-1))
    r.walk(0,*r.end(high,1))
    r.stomp(0,high,1)
    r.roll(1,738,835,key=1)
    r.climb(0,(733,835),(730,670))
    r.climb(0,(733,835))
    r.climb(1,(730,670))
    r.roll(0,733,835)
    r.walk(0,619,670,key=0)
    r.home_together()

def clockwork_routes():
    r = room("The missing lift key",
             "Roll through the roots to power the lift. Send the boots back before leaving the upper switch.",
             "Coral opens a lift from a low tunnel; the passenger returns the boots down a split landing.")
    r.start=[[540,1397],[90,1397]]
    r.home=[698,660]
    r.tunnel(42,F,244)
    r.set_lift(351,990,w=154,pads=[[192,F],[617,990]])
    r.ledge(505,990,334)
    r.ledge(602,825,214)
    r.ledge(557,660,282)
    r.seed(0,591,660)
    r.seed(1,770,825)
    r.leaf(72,F)
    r.leaf(807,990)
    r.leaf(789,660)
    r.hold(1,192,F)
    r.ride(0,"board",428,1390,boots=0)
    r.ride(0,"ride",428,990,boots=0)
    r.hold(0,617,990)
    r.ride(1,"board",428,1390,boots=0)
    r.ride(1,"ride",428,990,boots=0)
    r.walk(1,770,825,key=1)
    r.climb(0,(737,825),(710,660))
    r.climb(1,(745,660))
    r.walk(0,591,660,key=0)
    r.home_together()

    r = room("The crate courier",
             "Unload the crate onto the ferry switch. Bring Coral back to the far bank before you ride home.",
             "A crate falls off an elevated dock to hold a partner ferry while both friends change banks.")
    r.start=[[195,1397],[690,1397]]
    r.home=[108,890]
    r.ledge(35,1230,220)
    r.ledge(35,1060,242)
    r.ledge(35,890,213)
    r.ledge(664,1060,199)
    r.ledge(650,895,181)
    r.set_ferry(277,1060,504,w=160,speed=145,mode="automatic")
    crate=r.crate(195,1060)
    r.spring.append([107,1060])
    r.seed(0,757,895)
    r.seed(1,227,1060)
    r.cap(682,F,345)
    r.leaf(90,1230)
    r.leaf(794,1060)
    r.leaf(213,890)
    r.climb(0,(155,1230),(107,1060))
    r.push(0,crate,463,F,stop=247)
    r.bounce(1,[682,F],740,1060)
    r.roll(1,705,1060)
    r.climb(0,(155,1230),(151,1060))
    r.ride(0,"ferry",730,1060,boots=0)
    r.walk(0,757,895,key=0)
    r.walk(0,717,1060)
    r.ride(1,"ferry",227,1060,key=1,boots=0)
    r.ride(0,"ferry",135,1060,boots=0)
    r.pad(0,463,F)
    r.pad(1,190,890)
    r.launch(0,190,890)
    r.hold(0,220,890)
    r.gate()
    r.launch(1,145,890)
    r.home_together()

    r = room("A bell between stops",
             "Ring blue to reach the seed. Ring pink to clear the lift shaft before riding up again.",
             "An automatic lift needs a passenger to disembark midway and rebuild a higher route.")
    r.start=[[299,1397],[550,1397]]
    r.home=[741,650]
    r.set_lift(358,650,w=150,mode="automatic")
    r.lift["stops"]=[1000,815]
    r.ledge(508,1000,303)
    r.ledge(43,815,315)
    r.ledge(508,650,340)
    r.bloom_platform(1,358,815,150)
    bell=r.bell(693,1000)
    r.seed(1,564,1000)
    r.seed(0,139,815)
    r.leaf(772,1000)
    r.leaf(284,815)
    r.leaf(578,650)
    r.ride(1,"board",433,1390,boots=0)
    r.ride(1,"ride",433,1000,boots=0)
    r.roll(1,564,1000,key=1)
    r.ring(1,bell)
    r.ride(0,"board",433,1390,boots=0)
    r.ride(0,"ride",433,815,boots=0)
    r.walk(0,139,815,key=0)
    r.ring(1,bell)
    r.ride(0,"board",433,815,boots=0)
    r.ride(0,"ride",433,650,boots=0)
    r.walk(0,682,650)
    r.ride(1,"board",433,1000,boots=0)
    r.ride(1,"ride",433,650,boots=0)
    r.roll(1,704,650)
    r.home_together()

    r = room("The hanging see-saw",
             "Leave Mint on the high seesaw. Coral rides above it and drops onto the other end.",
             "The lift is a falling weight: the roller flings the boot wearer into a separate locked tower.")
    r.start=[[658,1397],[42,1397]]
    r.home=[171,610]
    r.ledge(598,1230,230)
    r.ledge(540,1060,302)
    r.ledge(40,775,207)
    r.ledge(40,610,260)
    r.set_lift(320,870,w=154,pads=[[192,F]])
    high=r.seesaw(686,1060,220,right_to=[166,775])
    r.seed(1,395,870)
    r.seed(0,73,610)
    r.leaf(766,1230)
    r.leaf(804,1060)
    r.leaf(252,610)
    r.climb(0,(703,1230))
    r.walk(0,*r.end(high,1))
    r.roll(1,50,F)
    # A crate takes over the switch before the operator boards.
    crate=r.crate(130,F)
    r.push(1,crate,192)
    r.ride(1,"board",397,1390,boots=0)
    r.ride(1,"ride",397,870,key=1,boots=0)
    r.stomp(1,high,-1)
    r.walk(0,73,610,key=0)
    r.walk(0,175,775)
    r.flower([780,1060],[216,610])
    r.roll(1,780,1060)
    r.ride(1,"wind",216,610,boots=0)
    r.climb(0,(164,610))
    r.home_together()

    r = room("Ferry under the roots",
             "Coral rolls off the ferry into the tunnel. She opens the far switch so Mint can cross above.",
             "A low ferry disembarkation is paired with a gated upper return.")
    r.start=[[177,1397],[88,1397]]
    r.home=[741,F]
    r.ledge(36,1200,204)
    r.ledge(36,1040,214)
    r.ledge(640,1040,220)
    r.set_ferry(250,1040,480,w=160,speed=142)
    r.roof.append([640,920,223,32])
    r.vine([756,F],[400,1232,34,168],[470,1340,170,60])
    r.roof.append([340,1200,161,32])
    r.cap(180,F,400)
    r.seed(1,792,1040)
    r.seed(0,561,F)
    r.leaf(83,1200)
    r.leaf(432,1040)
    r.leaf(687,F)
    r.bounce(1,[180,F],115,1040)
    r.ride(1,"ferry",792,1040,key=1,boots=0)
    r.roll(1,756,F)
    r.hold(1,756,F)
    r.walk(0,561,F,key=0)
    r.climb(0,(788,F))
    r.home_together()

    r = room("The load that stays",
             "Park one crate on the lift switch. Carry the boots to Coral at the upper landing.",
             "The crate frees the operator, but a second switch on a different floor forces a return trip.")
    r.start=[[45,1397],[584,1397]]
    r.home=[117,660]
    r.set_lift(362,990,w=151,pads=[[259,F]])
    r.ledge(42,990,320)
    r.ledge(42,825,198)
    r.ledge(42,660,252)
    r.ledge(513,990,320)
    r.twig(362,990,151)
    crate=r.crate(135,F)
    r.flower([737,990],[187,660],pads=[[134,825]])
    r.seed(0,733,990)
    r.seed(1,78,825)
    r.leaf(308,990)
    r.leaf(784,990)
    r.leaf(253,660)
    r.push(0,crate,259)
    r.ride(1,"board",438,1390,boots=0)
    r.ride(1,"ride",438,990,boots=0)
    r.roll(1,291,990)
    r.ride(0,"board",438,1390,boots=0)
    r.ride(0,"ride",438,990,boots=0)
    r.walk(0,733,990,key=0)
    r.walk(0,295,990)
    r.walk(1,78,825,key=1)
    r.hold(1,134,825)
    r.ride(0,"wind",187,660,boots=1)
    r.climb(1,(143,660))
    r.home_together()

    r = room("Switchback cable car",
             "The far operator releases the carriage to bring it back. Trade jobs at the middle station.",
             "A partner ferry is used in both directions to carry boots between two disconnected towers.")
    r.start=[[165,1397],[762,1397]]
    r.home=[152,680]
    r.ledge(42,1230,204)
    r.ledge(42,1060,204)
    r.ledge(642,1060,218)
    r.ledge(643,890,190)
    r.ledge(40,850,218)
    r.ledge(42,680,271)
    r.set_ferry(246,1060,484,w=158,speed=165,mode="partner",pads=[[744,1060]])
    r.cap(743,F,390)
    r.seed(1,751,890)
    r.seed(0,80,680)
    r.leaf(87,1230)
    r.leaf(689,890)
    r.leaf(272,680)
    r.bounce(1,[743,F],744,1060)
    r.roll(1,805,1060)
    r.climb(0,(151,1230),(153,1060))
    r.ride(0,"board_ferry",325,1060,boots=0)
    r.hold(1,744,1060)
    r.ride(0,"ferry",715,1060,boots=0)
    r.walk(1,751,890,key=1)
    r.climb(1,(744,1060))
    r.ride(0,"board_ferry",563,1060,boots=1)
    r.climb(1,(744,890))
    r.ride(0,"ferry",153,1060,boots=1)
    r.climb(1,(744,890))
    r.flower([153,1060],[153,680],pads=[[744,890]])
    r.ride(0,"wind",153,680,boots=1)
    r.roll(0,80,680,key=0)
    r.flower([758,890],[210,680])
    r.ride(1,"wind",210,680,boots=1)
    r.home_together()

    r = room("The clock's third hand",
             "Ride the lift to open the bridge. Bring both friends back aboard before the final climb.",
             "An automatic lift connects a low bridge operator, a remote seed and a second boarding point.")
    r.start=[[190,1397],[596,1397]]
    r.home=[738,590]
    r.set_lift(356,760,w=150,mode="automatic")
    r.ledge(36,1000,211)
    r.ledge(632,1000,230)
    r.ledge(506,760,323)
    r.ledge(599,590,235)
    r.bridge([114,1000],[247,1000,385,30],[689,940,120,60])
    r.flower([788,1000],[573,760])
    r.seed(0,633,590)
    r.seed(1,778,1000)
    r.leaf(202,1000)
    r.leaf(433,1000)
    r.leaf(794,590)
    r.ride(0,"board",431,1390,boots=0)
    r.ride(0,"ride",431,1000,boots=0)
    r.hold(0,114,1000)
    r.ride(1,"board",431,1390,boots=0)
    r.ride(1,"ride",431,1000,boots=0)
    r.roll(1,172,1000)
    r.crossing(1,0,778,1000)
    r.ride(1,"wind",573,760,boots=0)
    r.crossing(0,0,710,1000)
    r.ride(0,"wind",573,760,boots=0)
    r.climb(0,(684,590))
    r.climb(1,(690,590))
    r.walk(0,633,590,key=0)
    r.home_together()

    r = room("Stop on the shadow",
             "Acorns guard the upper lift exits. Keep moving after landing, then call the carriage back.",
             "The automatic deck opens opposite exit routes with different acorn timings and a boot exchange.")
    r.start=[[160,1397],[700,1397]]
    r.home=[743,690]
    r.set_lift(358,1020,w=145,mode="automatic")
    r.ledge(42,1020,316)
    r.ledge(503,1020,330)
    r.twig(358,1020,145)
    r.ledge(623,855,195)
    r.ledge(593,690,240)
    r.acorn(242,600,3.3)
    r.acorn(620,590,3.7,1.5)
    r.seed(1,105,1020)
    r.seed(0,632,690)
    r.leaf(292,1020)
    r.leaf(783,855)
    r.leaf(807,690)
    r.ride(1,"board",430,1390,boots=0)
    r.ride(1,"ride",430,1020,boots=0)
    r.roll(1,105,1020,key=1)
    r.ride(0,"board",430,1390,boots=0)
    r.ride(0,"ride",430,1020,boots=0)
    r.climb(0,(712,1020))
    r.roll(1,730,1020)
    r.climb(1,(714,855))
    r.climb(0,(714,855),(698,690))
    r.climb(1,(716,690))
    r.walk(0,632,690,key=0)
    r.home_together()

    r = room("Orchard engine room",
             "The crate lifts Coral. She rings the high bell, then Mint trades places to reach the roof.",
             "A crate, partner lift, colour bridge and flower return form a loop with two operators.")
    r.start=[[120,1397],[600,1397]]
    r.home=[128,660]
    r.set_lift(357,1000,w=151,pads=[[230,F]])
    r.ledge(42,1000,315)
    r.ledge(508,1000,325)
    r.ledge(44,830,230)
    r.ledge(42,660,255)
    r.bloom_platform(1,274,830,340)
    crate=r.crate(141,F)
    bell=r.bell(713,1000)
    r.ledge(614,830,188)
    r.flower([666,830],[188,660],pads=[[157,830]])
    r.seed(0,241,660)
    r.seed(1,573,1000)
    r.leaf(93,1000)
    r.leaf(446,830)
    r.leaf(788,1000)
    r.push(0,crate,230)
    r.ride(1,"board",432,1390,boots=0)
    r.ride(1,"ride",432,1000,boots=0)
    r.roll(1,573,1000,key=1)
    r.ring(1,bell)
    r.ride(0,"board",432,1390,boots=0)
    r.ride(0,"ride",432,1000,boots=0)
    r.climb(0,(171,1000),(157,830))
    r.walk(0,575,830)
    r.climb(1,(639,1000),(570,830))
    r.hold(0,157,830)
    r.ride(1,"wind",188,660,boots=1)
    r.climb(0,(153,660))
    r.walk(0,241,660,key=0)
    r.home_together()

