"""Inspect exported launcher pixels and verify an icon-only Android update."""
from pathlib import Path
from PIL import Image, ImageChops
import argparse, datetime, hashlib, io, json, re, zipfile

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT.parent
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--apk',type=Path,default=OUT/'One-Pair-Android-v0.68.1.apk')
parser.add_argument('--previous',type=Path,default=OUT/'One-Pair-Android-v0.68.0.apk')
parser.add_argument('--work-dir',type=Path,default=OUT.parent/'work/android-v68-icon')
args=parser.parse_args()
report=json.loads((args.work_dir/'package-checks.json').read_text())
report['zip_alignment_16k_verified']=bool(re.search(r'Verification succes+ful',(args.work_dir/'alignment.log').read_text()))
assert report['zip_alignment_16k_verified']
report['recorded_utc']=datetime.datetime.now(datetime.timezone.utc).isoformat()
report['icon_only_update']=True
report['previous_gameplay_version']='0.68.0'
report['launcher_checks']={}
with zipfile.ZipFile(args.apk) as archive,zipfile.ZipFile(args.previous) as previous:
    for name,source in [('icon','launcher-192.png'),('icon_foreground','launcher-foreground-432.png'),('icon_background','launcher-background-432.png')]:
        path=f'res/mipmap-xxxhdpi-v4/{name}.webp'
        actual=Image.open(io.BytesIO(archive.read(path))).convert('RGBA')
        expected=Image.open(ROOT/'assets/branding'/source).convert('RGBA')
        assert actual.size==expected.size
        alpha_equal=ImageChops.difference(actual.getchannel('A'),expected.getchannel('A')).getbbox() is None
        assert alpha_equal
        opaque_errors=[]
        for a,b in zip(actual.get_flattened_data(),expected.get_flattened_data()):
            if a[3]>=250:opaque_errors.append(max(abs(a[i]-b[i]) for i in range(3)))
        mean_error=sum(opaque_errors)/max(1,len(opaque_errors))
        report['launcher_checks'][name]={'apk_resource':path,'size':list(actual.size),'alpha_matches_source':alpha_equal,'opaque_mean_channel_error':mean_error,'opaque_max_channel_error':max(opaque_errors,default=0)}
        assert mean_error<2,(name,mean_error)
    names=archive.namelist()
    assert not any('characters-master' in name or name.startswith('assets/artwork/') for name in names)
    report['master_art_excluded']=True
    # Compare every previously exported script payload, not version metadata.
    scripts=[name for name in previous.namelist() if name.startswith('assets/') and (name.endswith('.gdc') or name.startswith('assets/scripts/'))]
    changed=[name for name in scripts if name not in names or archive.read(name)!=previous.read(name)]
    report['runtime_script_payloads_compared']=len(scripts)
    report['changed_previous_runtime_script_payloads']=changed
    assert len(scripts)>100 and not changed,changed
report['icon_asset_checks']=json.loads((OUT.parent/'work/app-icon-v1/asset-checks.json').read_text())
report['verification_scope']='Package integrity, launcher asset inspection and exact script comparison with 0.68.0; no new gameplay campaign or physical Android execution.'
report['gameplay_validation_reference']='One-Pair-Android-v0.68.0-validation.json'
assert report['sha256']==hashlib.sha256(args.apk.read_bytes()).hexdigest()
(OUT/'One-Pair-Android-v0.68.1-validation.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
(OUT/'One-Pair-Android-v0.68.1.apk.sha256').write_text(report['sha256']+'  '+args.apk.name+'\n',encoding='ascii')
print(json.dumps({'launcher_checks':report['launcher_checks'],'identical_previous_script_payloads':len(scripts),'apk_bytes':report['bytes'],'sha256':report['sha256']},indent=2))
