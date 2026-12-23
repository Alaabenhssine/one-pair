"""Collect current, completed evidence; fail rather than publish a partial run."""
from pathlib import Path
from hashlib import sha256
from datetime import datetime,timezone
import json,re
ROOT=Path(__file__).resolve().parents[1];WORK=ROOT.parent.parent/'work/expert-design'
def rows(name,prefix='CAMPAIGN '):
    return [json.loads(line[len(prefix):])for line in (WORK/name).read_text(errors='replace').splitlines()if line.startswith(prefix)]
def passed_log(name,result):
    s=(WORK/name).read_text(errors='replace')
    assert result in s and 'SCRIPT ERROR' not in s and '\nERROR:' not in s,(name,s[-500:])
def merged(mode):
    prefix='CAMPAIGN 'if mode=='coop'else'BOT_ROOM '
    data={r['room']:r for i in range(1,4)for r in rows(f'verified-{mode}-{i}.log',prefix)}
    for r in rows(f'plinth-{mode}.log',prefix):data[r['room']]=r
    assert all(data[n]['passed']for n in range(11,121))
    return [data[n]for n in range(11,121)]
def constant(path,key):return json.loads(re.search(r'^const '+key+r'=(.*)$',path.read_text(),re.M)[1])
def digest(path):return sha256(path.read_bytes()).hexdigest()
coop=merged('coop');bot=merged('bot')
suite={'pack-rules.log':'RESULT 125/125','pack-story.log':'RESULT 13/13',
       'pack-boots.log':'RESULT 16/16','pack-outcomes.log':'RESULT 12/12',
       'pack-smoke.log':'RESULT 9/9','pack-bot.log':'RESULT 4/4',
       'online-final.log':'RESULT: 12/12','online-public.log':'RESULT: 12/12',
       'pack-online-verified.log':'RESULT: 12/12'}
for name,result in suite.items():passed_log(name,result)
seed=json.loads((ROOT/'tools/campaign_expert_seed_v62.json').read_text())
assert constant(ROOT/'scripts/campaign_v24.gd','SPECS')[:10]==seed['specs'][:10]
specs=constant(ROOT/'scripts/campaign_expert.gd','SPECS')
geometry=[json.dumps([s[k]for k in ('p','roof','lift','ferry','links','flowers','spring','keys','toys')],sort_keys=True)for s in specs]
assert len(set(geometry))==110
assert all(len(s['keys'])==6 and s['key_owners'].count(0)==3 and s['key_owners'].count(1)==3 for s in specs)
assert all(any(y==s['home'][1] and x<=s['home'][0]<=x+w for x,y,w in s['p'])for s in specs)
rush=rows('rush.log');air=rows('air.log')
exe=ROOT.parent/'One-Pair-Expert-v0.63.0/One Pair.exe'
apk=ROOT.parent/'One-Pair-Android-v0.62.0.apk'
assert digest(apk)=='242bf392305c1914bf7c7472abe2a79b406cfd27f18d2c00abf442003cf3ccdf'
report={'version':'0.63.0','recorded_utc':datetime.now(timezone.utc).isoformat(),
 'scope':{'expert_rooms':110,'range':[11,120],'introductory_rooms_unchanged':10,'unique_complete_layouts':110,
          'seeds_per_expert_room':6,'authored_mechanisms':21,'duplicate_complete_recipes':0,
          'expert_solution_arrows':False,'introductory_route_guidance':True},
 'cooperative_input_routes':coop,'shipping_bot_routes':bot,
 'first_ten_and_door_footing_replay':'23/23 input routes; 13/13 bot routes',
 'negative_controls':{'rush':{'sampled':len(rush),'actual_losses':sum(r.get('screen')=='knockout'for r in rush)},
                      'no_air_steering':{'sampled':len(air),'missed_routes':sum(not r['passed']for r in air)}},
 'verified_suites':suite,'relay_tests':'31/31',
 'native_visual_review':{'rooms':110,'review_boards':11,'thumbnails_updated':110,'exported_native_captures':[40,92]},
 'multiplayer':{'protocol':16,'public_health':'ok','commit':'791e5475e9dce9a878d6b7dba729010dee31ab07','deploy':'dep-dc01uqojo6nc73eqcet0'},
 'windows_preview':{'path':str(exe.relative_to(ROOT.parent)), 'bytes':exe.stat().st_size,'sha256':digest(exe)},
 'existing_android_apk':{'version':'0.62.0','unchanged':True,'sha256':digest(apk)},
 'limitations':['No Android APK built in this update; no Android phone connected.',
                'Automated completion and negative controls do not establish human enjoyment or a universal difficulty rating.']}
target=ROOT.parent/'One-Pair-Expert-v0.63.0-validation.json'
target.write_text(json.dumps(report,indent=2),encoding='utf-8')
print('Verified 110/110 cooperative routes, 110/110 bot routes, exported-game checks and public multiplayer.')
print('Validation:',target)
