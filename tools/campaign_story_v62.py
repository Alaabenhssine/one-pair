"""Progression pass: tutorial 1–5 stays exact; 6–60 gains shared jobs and risk.

Placement is derived from authored routes and then physics-tested. A trap may
not cover a spawn, an interaction stop or the door. Crossing warnings precede
danger; retry reconstructs the complete puzzle. No random runtime placement.
"""
from pathlib import Path
from copy import deepcopy
import json,math,re
from campaign_story_puzzles import build as new_puzzles
from campaign_trials import safe_starts,geometry

ROOT=Path(__file__).resolve().parents[1]
F=1400


def routes(spec,plan):
    positions=deepcopy(spec['start']);out=[]
    for step in plan:
        who=step['owner'];a=positions[who];b=step['point']
        boots=step.get('boots',-1)
        out.append((a,b,who,boots,step))
        positions[who]=list(b)
        if step['kind']=='stomp':positions[step['flyer']]=list(step['to'])
    return out


def standing_stops(spec,plan):
    points=list(spec['start'])+list(spec.get('leaves',[]))
    points+=list(spec['keys'])
    points+=[step['point'] for step in plan if step['kind']!='stomp']
    if spec.get('home'):points.append(spec['home'])
    else:points.append([765,F])
    return points


def acorn(spec,plan,number):
    """An exposed crossing, with room to wait on either side of its shadow."""
    stops=standing_stops(spec,plan)
    candidates=[]
    for a,b,who,boots,step in routes(spec,plan):
        if step['kind'] not in ('walk','roll','cross') or abs(a[1]-b[1])>18 or abs(a[0]-b[0])<180:continue
        y=b[1]
        if y<620:continue
        for t in [.4,.55,.7]:
            x=round(a[0]+(b[0]-a[0])*t)
            if x<100 or x>765:continue
            if any(abs(x-p[0])<80 and y-320<p[1]<y+150 for p in stops):continue
            if any(left-20<x<left+w+20 and y-170<py<y-10 for left,py,w in spec['p']):continue
            land=min([py for left,py,w in spec['p']+spec['hazards'].get('crumble',[]) if left<=x<=left+w and py>y-170]+[F])
            if any(abs(x-p[0])<85 and y-305<p[1]<land+150 for p in stops):continue
            candidates.append((abs(a[0]-b[0]),x,y))
    if not candidates:return False
    _,x,y=max(candidates)
    spec['hazards'].setdefault('acorns',[]).append({'x':x,'top':y-170,'period':4.3 if number<30 else 3.8,'phase':0.0})
    return True


def wind(spec,plan,number):
    links=[link for link in spec['links'] if link['kind']=='bridge']
    if links:
        rect=links[-1]['rect'];x=rect[0]+rect[2]*.43;y=rect[1]
    else:
        options=[(abs(a[0]-b[0]),a,b) for a,b,who,boots,step in routes(spec,plan)
                 if step['kind'] in ('walk','roll') and abs(a[1]-b[1])<20 and abs(a[0]-b[0])>230 and b[1]<1320]
        if not options:return False
        _,a,b=max(options);x=(a[0]+b[0])*.5;y=b[1]
    width=78 if number<35 else 96
    spec['hazards'].setdefault('gusts',[]).append({'rect':[round(x-width/2),y-180,width,185],
        'push':100 if number<30 else 135,'period':4.5 if number<35 else 3.9,'on':.8 if number<35 else 1.1,'phase':1.4})
    return True


def crumble(spec,plan,number):
    candidates=[]
    for i,(x,y,w) in enumerate(spec['p']):
        if w<95 or w>230 or y<650:continue
        if any(abs(p[1]+3-y)<12 and x-35<p[0]<x+w+35 for p in spec['start']):continue
        if any(x-40<a['x']<x+w+40 and a['top']<y for a in spec['hazards'].get('acorns',[])):continue
        visits=[s for s in plan if abs(s['point'][1]-y)<15 and x-25<s['point'][0]<x+w+25]
        if not visits or len({s['owner'] for s in visits})>1:continue
        if any(s['key']>=0 or s['kind'] not in ('walk','hop') for s in visits):continue
        if any(abs(p[1]+55-y)<8 and x-30<p[0]<x+w+30 for p in spec['keys']):continue
        if any(abs(p[1]+52-y)<8 and x-30<p[0]<x+w+30 for p in spec['leaves']):continue
        if spec.get('home') and abs(spec['home'][1]-y)<15 and x-80<spec['home'][0]<x+w+80:continue
        props=list(spec['spring'])+spec['toys'].get('crates',[])+spec['hazards'].get('caps',[])
        props+=spec['toys'].get('blooms',{}).get('bells',[])
        props+=[point for f in spec['flowers'] for point in [f['a'],f['b']]+f['pads']]
        props+=[link['pad'] for link in spec['links']]+list(spec.get('pads',[]))
        if any(abs(p[1]-y)<20 and x-60<p[0]<x+w+60 for p in props if p):continue
        candidates.append((y,i))
    if not candidates:return False
    _,index=max(candidates);ledge=spec['p'].pop(index)
    spec['hazards'].setdefault('crumble',[]).append(ledge)
    return True


def beetle(spec,plan,number):
    paths=routes(spec,plan);stops=standing_stops(spec,plan)
    for a,b,who,boots,step in sorted(paths,key=lambda row:-abs(row[0][0]-row[1][0])):
        if step['kind']!='walk' or boots!=who or abs(a[1]-b[1])>18 or abs(a[0]-b[0])<200:continue
        x=round((a[0]+b[0])/2);y=b[1]
        if any(abs(p[0]-x)<92 and abs(p[1]-y)<30 for p in stops):continue
        if any(other_boots!=actor and abs(c[1]-y)<20 and abs(d[1]-y)<20 and min(c[0],d[0])-55<x<max(c[0],d[0])+55 for c,d,actor,other_boots,s in paths if s['kind'] in ('roll','walk')):continue
        if not any(abs(py-y)<8 and left+85<x<left+w-85 for left,py,w in spec['p']+[[0,F,863]]):continue
        spec['hazards'].setdefault('beetles',[]).append({'y':y,'x0':x-22,'x1':x+22,'speed':85+number*.6,'phase':0})
        return True
    return False


def pod(spec,plan,number):
    if number not in [9,10,12,18,20,26,29,34,36,38,41,46,54,58]:return False
    # A grounded seed approach is readable; airborne seed catches remain free.
    for who in [number%2,1-number%2]:
        if str(who) in spec['pods']:continue
        found=[(a,b,s) for a,b,owner,boots,s in routes(spec,plan) if s['key']==who and owner==who]
        if not found:continue
        a,b,step=found[0]
        if step['kind'] not in ('roll','walk') or abs(a[1]-b[1])>20:continue
        spec['pods'][str(who)]=[2.4 if number<30 else 2.0,1.0 if number<40 else 1.35,.3,'roots' if number<36 else 'snap']
        return True
    return False


def add_risk(spec,plan,number):
    choices={0:[crumble,acorn,pod,wind],1:[wind,pod,acorn,crumble],2:[beetle,acorn,pod,crumble],3:[pod,crumble,wind,acorn]}[number%4]
    required=1 if number<21 else 2 if number<46 else 3
    added=[]
    if number<8:return added
    for choose in choices:
        if len(added)>=required:break
        if choose(spec,plan,number):added.append(choose.__name__)
    return added


def load_reused_core(r,old_plan):
    r.steps=deepcopy(old_plan[:-2]);r.pos=deepcopy(r.start);r.wearer=0;r.passes=0
    for step in r.steps:
        if step['boots']>=0 and r.wearer!=step['boots']:r.passes+=1;r.wearer=step['boots']
        r.pos[step['owner']]=list(step['point'])
        if step['kind']=='stomp':r.pos[step['flyer']]=list(step['to'])


def build():
    seed=json.loads((ROOT/'tools/campaign_story_seed_v61.json').read_text())
    specs=deepcopy(seed['specs']);plans=deepcopy(seed['plans'])
    new=new_puzzles(specs)
    for number,r in new.items():
        if getattr(r,'reuse_core',False):
            load_reused_core(r,plans[number-1])
            if number==17:
                r.name='Over the wall, up together';r.hint='Coral opens the wall. Mint passes the boots down so she can reach the high door.'
                r.intent='The thrown operator opens the wall, then becomes the climber for the return climb.'
                r.p=[[540,1240,270]];r.home=[740,1240]
                r.hold(0,665,1240);r.climb(1,(730,1240));r.home_together()
            elif number==23:
                r.name='The lift delivers a turn';r.hint='The crate holds the lift. Mint collects the low seed, then lends the boots to Coral for the upper one.'
                r.intent='A crate frees both friends to ride; the delivered boots change the final seed collector.'
                r.keys=[deepcopy(seed['specs'][22]['keys'][1]),deepcopy(seed['specs'][22]['keys'][0])]
                r.steps=deepcopy(plans[22][:6]);r.steps[3]['key']=-1
                r.pos=[[465,800],[660,800]];r.wearer=0;r.passes=0
                r.walk(0,660,800,key=0);r.walk(1,620,650,key=1);r.home_together()
            elif number==28:
                r.name='A turn across the pond';r.hint='Coral parks the crate and borrows the boots. Send them back before Mint crosses the pink water.'
                r.intent='The water-safe operator becomes the upper climber; the boots must return to the friend who cannot wade.'
                r.steps=[];r.pos=None;r.wearer=0;r.passes=0
                r.seed(0,110,F);r.seed(1,770,1240)
                r.push(1,0,495);r.roll(1,710,F);r.walk(0,690,F)
                r.walk(1,770,1240,key=1);r.hold(1,750,1240)
                r.climb(0,(680,F),(495,1328));r.walk(0,250,F);r.walk(0,110,F,key=0)
                r.roll(1,70,F);r.home_together()
            elif number==32:
                r.name='Catch my landing';r.hint='Mint sends Coral up. Her high switch opens his return flower; picking the seed wakes the pond.'
                r.intent='The operator and traveler exchange jobs across two flower routes as the low floor floods.'
                r.steps=[];r.pos=None;r.wearer=0;r.passes=0
                r.hold(0,420,F);r.ride(1,'wind',200,780,boots=0)
                r.roll(1,390,780,key=1);r.hold(1,200,780)
                r.walk(0,600,F);r.ride(0,'wind',315,780,boots=0);r.walk(0,315,780,key=0);r.home_together()
            elif number==57:
                r.name='The landing you saved';r.hint='Mint opens the landing flower. Coral follows, then takes the boots for the final shelf.'
                r.intent='Crate, lift and seesaw become a reciprocal rescue at a two-friend summit.'
                r.home=[180,530];r.ledge(42,530,280)
                r.flower([658,1100],[180,700],pads=[[180,700]])
                r.hold(0,180,700);r.ride(1,'wind',180,700,boots=0)
                r.climb(1,(180,530));r.climb(0,(190,530));r.home_together()
            else:
                r.name='The garden answers';r.hint='The first seed wakes the pond. Bring both friends above the last acorn shadow.'
                r.intent='A launch, crate, colour change and rising water culminate in a last mutual boot handoff.'
                r.home=[520,530];r.ledge(360,530,320)
                r.acorn(375,570,3.8,1.0)
                r.climb(1,(500,530));r.climb(0,(540,530));r.home_together()
        spec=r.spec(number-1,(number-1)//10,validate_layout=False)
        spec['par']=specs[number-1].get('par',45)
        specs[number-1]=spec;plans[number-1]=deepcopy(r.steps)
    measurements=ROOT/'tools/campaign_story_v62_par.json'
    seconds=json.loads(measurements.read_text()) if measurements.exists() else {}
    changes=[]
    for i in range(5,60):
        spec=specs[i];plan=plans[i];number=i+1
        spec.update(revision=62,challenge_rules=True,door_hold=.45+number*.004)
        spec['pad_radius']=36 if number<21 else 33 if number<41 else 29
        spec.setdefault('pods',{})
        for f in spec['flowers']:
            if f['pads']:f.setdefault('latch',True)
        if spec['lift']:spec['lift']['bottom']=F
        if spec['ferry'] and spec['ferry'].get('mode')=='partner':spec['ferry']['await_rider']=True
        if spec['toys'].get('blooms'):spec['toys']['blooms']['manual']=True
        jobs={s['crate']:s for s in plan if s['kind']=='push'}
        if jobs:spec['toys']['docks']=[{'crate':c,'x':s['point'][0],'y':s['point'][1]}for c,s in jobs.items()]
        added=add_risk(spec,plan,number)
        if number==8:
            for ledge in spec['p'][:-1]:ledge[0]+=10;ledge[2]-=20
            added.append('precise_leapfrog_landings')
        if number==9:
            for ledge in spec['p']:
                if ledge[2]<100:ledge[0]+=7;ledge[2]-=14
            added.append('narrow_water_stones')
        if number==30:
            spec['home']=[760,450]
            for step in plan[-2:]:step['point'][1]=450;step['kind']='home'
            added.append('summit_finish')
        if number==48:
            spec['pods']['0']=[1.9,1.15,.35,'roots']
            for a in spec['hazards'].get('acorns',[]):a['period']*=.94
            added.append('upper_seed_window')
        if number==49 and spec['toys'].get('flood'):
            spec['toys']['flood']['speed']*=1.12;spec['toys']['flood']['delay']=max(.8,spec['toys']['flood']['delay']-.3)
            added.append('prepared_escape_race')
        if number==50:added.append('precise_split_switches')
        if number==15:
            goal=next(p for p in spec['p'] if p[1]==1090)
            spec['p'].remove(goal);spec['hazards'].setdefault('crumble',[]).append(goal);added.append('crate_summit_crumble')
        if number==59:
            spec['toys']['flood']={'after':0,'speed':18,'top':1320,'delay':5.0};added.append('last_crate_water_race')
        # Candidate hazard placement is stable between builds. No randomness.
        spec['difficulty_band']=1+(number-6)//10
        spec['par']=math.ceil(float(seconds.get(str(number),spec.get('par',40)))*(1.5-number*.003)) if str(number) in seconds else spec.get('par',45)
        changes.append({'room':number,'name':spec['name'],'new_shared_route':number in new,'new_risk':added,'steps':len(plan),'intent':spec['intent']})
    assert specs[:5]==seed['specs'][:5] and plans[:5]==seed['plans'][:5]
    assert len({json.dumps(geometry(s),sort_keys=True)for s in specs})==60
    trials=json.loads(next(line[12:]for line in (ROOT/'scripts/campaign_trials.gd').read_text().splitlines()if line.startswith('const SPECS=')))
    assert len({json.dumps(geometry(s),sort_keys=True)for s in specs+trials})==120
    return specs,plans,changes


def write():
    specs,plans,changes=build()
    current=(ROOT/'scripts/campaign_v24.gd').read_text(encoding='utf-8')
    loader=current[current.index('static func get_room'):]
    header='extends RefCounted\n## Tutorial 1–5 retained; story progression authored in tools/campaign_story_v62.py.\n'
    header+='const TITLES='+json.dumps([s['name'] for s in specs],ensure_ascii=False)+'\n'
    header+='const PREVIOUS_INDICES='+json.dumps(list(range(46)))+'\n'
    header+='const SPECS='+json.dumps(specs,separators=(',',':'),ensure_ascii=False)+'\n'
    (ROOT/'scripts/campaign_v24.gd').write_text(header+loader,encoding='utf-8')
    (ROOT/'scripts/campaign_routes.gd').write_text('extends RefCounted\n## Physical movement plans, authored alongside the room geometry.\nconst PLANS='+json.dumps(plans,separators=(',',':'))+'\n\nstatic func for_room(index:int)->Array:\n\tif index<PLANS.size():return PLANS[index]\n\treturn preload("res://scripts/campaign_trials.gd").PLANS[index-PLANS.size()]\n',encoding='utf-8')
    level_file=ROOT/'scripts/levels.gd';text=level_file.read_text(encoding='utf-8')
    targets=[]
    for plan in plans:
        wearer=0;passes=0
        for step in plan:
            if step['boots']>=0 and step['boots']!=wearer:wearer=step['boots'];passes+=1
        targets.append(max(1,passes))
    text=re.sub(r'const TARGETS = \[[^\]]*\]','const TARGETS = '+json.dumps(targets),text)
    level_file.write_text(text,encoding='utf-8')
    (ROOT/'STORY-PROGRESSION-v62.json').write_text(json.dumps(changes,indent=2)+'\n')
    print('Preserved the first 5 rooms exactly. Reworked 55 rooms,',sum(c['new_shared_route']for c in changes),'new shared routes,',sum(len(c['new_risk'])for c in changes),'curated risk beats.')


if __name__=='__main__':write()
