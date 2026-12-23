"""Compose hand-authored cooperation mechanisms into distinct room circuits.

Recipes are deterministic editorial data. No runtime procedural platforms or
randomly positioned traps. Every room is subsequently played through by input.
"""
from itertools import permutations
from campaign_expert_rooms import Expert,F
from campaign_expert_stages import build_piece,NAMES

MACHINES={3,4,9,10,11,12,16,17}
RISKS={14,15,18}
LOGIC={0,1,2,5,6,7,8,13}
PREFIX=['The amber','The hush','The impatient','The crooked','The moonlit','The last',
        'The tangled','The daring','The whispered','The stormbound','The hidden']
SUFFIX=['promise','handoff','crossing','bargain','rescue','detour','homecoming','secret','escape','dance']
PROFILES=[(280,300,320),(320,280,300),(300,320,280),(310,310,280),
          (290,320,290),(320,300,280),(280,320,300),(300,280,320)]

def recipes():
    pool=[]
    for triple in permutations(range(19),3):
        if not any(k in RISKS for k in triple) or not any(k in MACHINES for k in triple) or not any(k in LOGIC for k in triple):continue
        if sum(k in {9,10,11}for k in triple)>1 or sum(k in {11,12}for k in triple)>1:continue
        if sum(k in {11,13}for k in triple)>1:continue
        if any(a in {3,16} and b==1 for a,b in zip(triple,triple[1:])):continue
        pool.append(triple)
    chosen=[];use={k:0 for k in range(19)};pairs={}
    for n in range(104):
        previous=set(chosen[-1])if chosen else set()
        def score(t):
            # Different tools in successive rooms; spread component and pair use.
            return (len(previous.intersection(t)),sum(pairs.get((a,b),0)*8 for a,b in zip(t,t[1:])),
                    sum(use[k]for k in t),sum(abs((k*17+n*11)%53-i*19)for i,k in enumerate(t)),t)
        picked=min(pool,key=score);pool.remove(picked);chosen.append(picked)
        for k in picked:use[k]+=1
        for a,b in zip(picked,picked[1:]):pairs[a,b]=pairs.get((a,b),0)+1
    varied=[];seen=set()
    for n,triple in enumerate(chosen):
        replacement=19 if n%5==1 else 20 if n%5==3 else None
        t=tuple(replacement if replacement is not None and k in RISKS else k for k in triple)
        if any(a==19 and b in {6,7} for a,b in zip(t,t[1:])):t=tuple(5 if k in {6,7} else k for k in t)
        if t in seen:
            for logic in sorted(LOGIC):
                candidate=tuple(logic if k in LOGIC else k for k in t)
                if candidate not in seen and not any(a==19 and b in {6,7} for a,b in zip(candidate,candidate[1:])):
                    t=candidate;break
        assert t not in seen,t
        varied.append(t);seen.add(t)
    return varied

def build(bench=False):
    choices=[(k,0 if k!=0 else 1,1 if k not in {0,1}else 2)for k in range(21)]if bench else recipes()
    for offset,recipe in enumerate(choices):
        number=17+offset
        title=f'{PREFIX[offset//10%11]} {SUFFIX[offset%10]}'
        r=Expert(number,title,' → '.join(NAMES[k]for k in recipe))
        r.profile=[300,300,300] if bench else PROFILES[offset%len(PROFILES)]
        r.start=[[411,1397],[451,1397]];r.home=[431,500]
        for index,kind in enumerate(recipe):build_piece(r,kind,index)
        for stone in r.hz.get('crumble',[]):stone[3]=round(5.4-min(.5,offset*.005),2)
        for root in r.brambles:root['opening']=round(root['opening']-min(.12,offset*.0012),2)
        r.wake_after=1
        if not bench and offset%3==1 and recipe[2] not in RISKS|{19,20}:
            r.pods['4']=[round(1.7-min(.4,offset*.004),2),round(1.5+min(.7,offset*.007),2),(offset*.29)%2,'snap']
        # The last third is an escape rather than a safe floor reset.
        r.flood(after=3,speed=36+min(12,offset*.13),top=815-min(150,offset),delay=1.8)
        r.finish()
        r.recipe=recipe
    return choices
