"""Verify the install package and stage its exact assets for desktop checks.

This checks packaging, not execution on an Android device.
"""
from pathlib import Path
import argparse,hashlib,json,re,struct,zipfile
from fix_android_providers import providers
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT.parent
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--version',default=re.search(r'config/version="([^"]+)"',(ROOT/'project.godot').read_text(encoding='utf-8-sig'))[1])
parser.add_argument('--version-code',type=int,default=int(re.search(r'version/code=(\d+)',(ROOT/'export_presets.cfg').read_text(encoding='utf-8-sig'))[1]))
parser.add_argument('--apk',type=Path)
parser.add_argument('--work-dir',type=Path)
parser.add_argument('--reference-report',type=Path)
parser.add_argument('--expected-certificate',default='07306a09026586672d467369b8c22ece9af65192c000a88101198d9ec409dee6')
args=parser.parse_args()
WORK=args.work_dir or OUT.parent/('work/android-v'+args.version.split('.')[1]);WORK.mkdir(parents=True,exist_ok=True)
apk=args.apk or OUT/f'One-Pair-Android-v{args.version}.apk'
sign=(WORK/'signature.log').read_text()
assert 'Verified using v2 scheme (APK Signature Scheme v2): true' in sign
assert 'Verified using v3 scheme (APK Signature Scheme v3): true' in sign
certificate=re.search(r'certificate SHA-256 digest: (\w+)',sign)[1]
expected_certificate=json.loads(args.reference_report.read_text(encoding='utf-8-sig'))['certificate'] if args.reference_report else args.expected_certificate
assert certificate==expected_certificate
badging=(WORK/'badging.log').read_text()
assert "name='com.onepair.game.prototype'" in badging and f"versionCode='{args.version_code}'" in badging and f"versionName='{args.version}'" in badging
assert "sdkVersion:'24'" in badging and "targetSdkVersion:'35'" in badging
def aligned_elf(data):
    assert data[:4]==b'\x7fELF' and data[5]==1
    wide=data[4]==2
    off=struct.unpack_from('<Q'if wide else'<I',data,32 if wide else 28)[0]
    size,count=struct.unpack_from('<HH',data,54 if wide else 42)
    loads=0
    for i in range(count):
        at=off+i*size
        if struct.unpack_from('<I',data,at)[0]!=1:continue
        loads+=1
        fmt='<Q'if wide else'<I'
        offset=struct.unpack_from(fmt,data,at+(8 if wide else 4))[0]
        address=struct.unpack_from(fmt,data,at+(16 if wide else 8))[0]
        alignment=struct.unpack_from(fmt,data,at+(48 if wide else 28))[0]
        # Android's 16 KB ELF requirement applies to 64-bit ABIs.
        # https://developer.android.com/guide/practices/page-sizes
        page=16384 if wide else 4096
        assert alignment>=page and offset%page==address%page
    assert loads>0
with zipfile.ZipFile(apk)as z,zipfile.ZipFile(OUT.parent/'work/toolchain/templates/android_release.apk')as template:
    assert z.testzip()is None
    names=z.namelist();pr=providers(z.read('AndroidManifest.xml'))
    assert len(set(pr.values()))==len(pr)
    assert pr['androidx.startup.InitializationProvider']=='com.onepair.game.prototype.androidx-startup'
    assert pr['androidx.core.content.FileProvider']=='com.onepair.game.prototype.fileprovider'
    native=[n for n in names if n.startswith('lib/')and n.endswith('.so')]
    assert sorted(set(n.split('/')[1]for n in native))==['arm64-v8a','armeabi-v7a']
    for name in native:
        assert z.getinfo(name).CRC==template.getinfo(name).CRC
        aligned_elf(z.read(name))
    assert not any(n.startswith(('assets/tests/','assets/tools/'))or n.endswith(('.keystore','.log','.ps1','.py'))for n in names)
    previews=[n for n in names if 'temple-preview-'in n and n.endswith('.ctex')]
    assert len(previews)==120
    # Strip only the Android asset prefix. Every copied payload stays exact.
    staged=WORK/'apk-resources.zip'
    with zipfile.ZipFile(staged,'w',compression=zipfile.ZIP_STORED)as pack:
        for name in names:
            if name.startswith('assets/')and not name.endswith('/'):pack.writestr(name[7:],z.read(name))
report={'version':args.version,'version_code':args.version_code,'apk':apk.name,'bytes':apk.stat().st_size,
        'sha256':hashlib.sha256(apk.read_bytes()).hexdigest(),'rooms':120,'rebuilt_expert_rooms':110,
        'abis':['arm64-v8a','armeabi-v7a'],'certificate':certificate,
        'signature_v2_v3_verified':True,'zip_integrity_verified':True,'providers_verified':True,
        'native_release_libraries_verified':True,'arm64_elf_alignment_16k_verified':True,'armv7_elf_alignment_4k_verified':True,
        'preview_payloads_verified':120,'development_files_excluded':True,
        'online_protocol':16,'android_device_tested':False,
        'resource_verification_platform':'Windows Godot using the exact exported APK assets; not Android device execution',
        'signing_note':'Existing local testing certificate retained for installation updates.'}
(WORK/'package-checks.json').write_text(json.dumps(report,indent=2))
print(f'Package verified: {apk.name}, {apk.stat().st_size/1e6:.1f} MB; exact assets staged for runtime checks.')
