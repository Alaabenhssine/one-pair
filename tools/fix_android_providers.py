"""Repair Godot 4.6 non-Gradle export's duplicate provider authorities.

The exporter rewrites every provider authority to <package>.fileprovider.
Keep FileProvider there and give AndroidX Startup its own authority. Rebuild
only the binary XML string pool/affected attribute, align, sign and verify.
Requires Python 3 and Android SDK build-tools. Never uses a release signing key.
"""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
import zipfile

U32 = lambda b, p: struct.unpack_from("<I", b, p)[0]
U16 = lambda b, p: struct.unpack_from("<H", b, p)[0]

def chunks(data):
    offset = U16(data, 2)
    while offset < len(data):
        size = U32(data, offset + 4)
        if size < 8 or offset + size > len(data):
            raise ValueError("Invalid binary XML chunk")
        yield offset, U16(data, offset), bytearray(data[offset:offset + size])
        offset += size

def length(data, at, utf8):
    value = data[at] if utf8 else U16(data, at)
    step = 1 if utf8 else 2
    marker = 0x80 if utf8 else 0x8000
    if value & marker:
        tail = data[at + step] if utf8 else U16(data, at + step)
        return ((value & (marker - 1)) << (7 if utf8 else 16)) | tail, at + step * 2
    return value, at + step

def string_pool(chunk):
    count, styles, flags, start, style_start = struct.unpack_from("<5I", chunk, 8)
    if styles or style_start:
        raise ValueError("Styled manifest string pools are unsupported")
    utf8 = bool(flags & 0x100)
    strings = []
    for i in range(count):
        at = start + U32(chunk, U16(chunk, 2) + 4 * i)
        units, at = length(chunk, at, utf8)
        if utf8:
            byte_count, at = length(chunk, at, True)
            strings.append(bytes(chunk[at:at + byte_count]).decode("utf-8"))
        else:
            strings.append(bytes(chunk[at:at + units * 2]).decode("utf-16le"))
    return strings

def build_pool(strings):
    # UTF-16 output works regardless of the source pool's encoding.
    offsets, payload = [], bytearray()
    for value in strings:
        offsets.append(len(payload))
        encoded = value.encode("utf-16le")
        units = len(encoded) // 2
        if units >= 0x8000:
            payload.extend(struct.pack("<HH", 0x8000 | (units >> 16), units & 0xffff))
        else:
            payload.extend(struct.pack("<H", units))
        payload.extend(encoded + b"\0\0")
    payload.extend(b"\0" * (-len(payload) % 4))
    start = 28 + 4 * len(strings)
    header = struct.pack("<HH6I", 1, 28, start + len(payload), len(strings), 0, 0, start, 0)
    return header + struct.pack("<" + "I" * len(offsets), *offsets) + payload

def attributes(chunk, strings):
    if U16(chunk, 0) != 0x102:
        return None, {}
    tag = strings[U32(chunk, 20)]
    start = 16 + U16(chunk, 24)
    stride, count = U16(chunk, 26), U16(chunk, 28)
    result = {}
    for n in range(count):
        at = start + n * stride
        key = strings[U32(chunk, at + 4)]
        raw, kind, value = U32(chunk, at + 8), chunk[at + 15], U32(chunk, at + 16)
        index = raw if raw != 0xffffffff else value if kind == 3 else None
        result[key] = (strings[index] if index is not None else value, at)
    return tag, result

def providers(data):
    parts = list(chunks(data))
    strings = string_pool(next(c for _, t, c in parts if t == 1))
    result = {}
    for _, _, chunk in parts:
        tag, attrs = attributes(chunk, strings)
        if tag == "provider":
            result[attrs["name"][0]] = attrs["authorities"][0]
    return result

def repair(data):
    parts = list(chunks(data))
    pool_index = next(i for i, (_, t, _) in enumerate(parts) if t == 1)
    strings = string_pool(parts[pool_index][2])
    package = None
    target = None
    for index, (_, _, chunk) in enumerate(parts):
        tag, attrs = attributes(chunk, strings)
        if tag == "manifest":
            package = attrs["package"][0]
        if tag == "provider" and attrs.get("name", ("",))[0] == "androidx.startup.InitializationProvider":
            target = (index, attrs["authorities"][1])
    if not package or target is None:
        raise ValueError("Expected ONE PAIR manifest and AndroidX Startup provider")
    before = providers(data)
    if before.get("androidx.core.content.FileProvider") != package + ".fileprovider":
        raise ValueError("Unexpected FileProvider authority")
    if before["androidx.startup.InitializationProvider"] == package + ".androidx-startup":
        return data
    strings.append(package + ".androidx-startup")
    index, at = target
    chunk = parts[index][2]
    struct.pack_into("<I", chunk, at + 8, len(strings) - 1)
    struct.pack_into("<I", chunk, at + 16, len(strings) - 1)
    chunk[at + 15] = 3
    parts[pool_index] = (parts[pool_index][0], 1, build_pool(strings))
    body = b"".join(bytes(c) for _, _, c in parts)
    result = struct.pack("<HHI", 3, 8, 8 + len(body)) + body
    after = providers(result)
    if len(set(after.values())) != len(after):
        raise ValueError("Provider authorities remain ambiguous")
    if repair(result) != result:
        raise ValueError("Repair is not idempotent")
    return result

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("apk", type=Path)
    parser.add_argument("--build-tools", type=Path, required=True)
    parser.add_argument("--keystore", type=Path, required=True)
    parser.add_argument("--work-dir", type=Path, required=True)
    args = parser.parse_args()
    args.work_dir.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="provider-fix-", dir=args.work_dir) as scratch:
        unsigned = Path(scratch) / "unsigned.apk"
        aligned = Path(scratch) / "aligned.apk"
        signed = Path(scratch) / "signed.apk"
        with zipfile.ZipFile(args.apk) as source, zipfile.ZipFile(unsigned, "w") as dest:
            old_manifest = source.read("AndroidManifest.xml")
            manifest = repair(old_manifest)
            for entry in source.infolist():
                if entry.filename.upper().startswith("META-INF/") and entry.filename.upper().endswith((".MF", ".SF", ".RSA", ".DSA", ".EC")):
                    continue
                contents = manifest if entry.filename == "AndroidManifest.xml" else source.read(entry.filename)
                dest.writestr(entry, contents, compresslevel=9 if entry.compress_type == zipfile.ZIP_DEFLATED else None)
        subprocess.run([str(args.build_tools / "zipalign.exe"), "-P", "16", "-f", "4", str(unsigned), str(aligned)], check=True)
        signer = str(args.build_tools / "apksigner.bat")
        subprocess.run([signer, "sign", "--ks", str(args.keystore), "--ks-key-alias", "androiddebugkey",
                        "--ks-pass", "pass:android", "--key-pass", "pass:android", "--out", str(signed), str(aligned)], check=True)
        subprocess.run([signer, "verify", "--verbose", str(signed)], check=True)
        with zipfile.ZipFile(args.apk) as source, zipfile.ZipFile(signed) as result:
            for entry in source.infolist():
                if entry.filename == "AndroidManifest.xml" or entry.filename.upper().startswith("META-INF/"):
                    continue
                other = result.getinfo(entry.filename)
                if (entry.CRC, entry.file_size) != (other.CRC, other.file_size):
                    raise ValueError("Unexpected change to " + entry.filename)
            assert providers(result.read("AndroidManifest.xml")) == providers(manifest)
        os.replace(signed, args.apk)
    print("Android providers repaired; all other payloads preserved; aligned signature verified.")

if __name__ == "__main__":
    main()

