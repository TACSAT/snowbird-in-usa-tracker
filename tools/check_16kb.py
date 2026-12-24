#!/usr/bin/env python3
# EN: Fails unless every 64-bit native library in an APK or app bundle is built for
#     16 KB memory pages, which Google Play requires. Reads the ELF headers directly,
#     so it needs no Android tools. Usage: tools/check_16kb.py <file.apk|file.aab>
# FR: Échoue sauf si chaque bibliothèque native 64 bits d'un APK ou d'un app bundle est
#     construite pour des pages mémoire de 16 Ko, ce qu'exige Google Play. Lit directement
#     les en-têtes ELF, donc sans outil Android.
#     Usage : tools/check_16kb.py <fichier.apk|fichier.aab>
import re
import struct
import sys
import zipfile

PT_LOAD = 1
found, bad = 0, []
with zipfile.ZipFile(sys.argv[1]) as package:
    for name in package.namelist():
        if not re.search(r"(^|/)lib/(arm64-v8a|x86_64)/[^/]+\.so$", name):
            continue
        found += 1
        data = package.read(name)
        assert data[:5] == b"\x7fELF\x02", f"not a 64-bit ELF file: {name}"
        offset = struct.unpack_from("<Q", data, 32)[0]
        size, count = struct.unpack_from("<HH", data, 54)
        for i in range(count):
            at = offset + i * size
            if struct.unpack_from("<I", data, at)[0] != PT_LOAD:
                continue
            if struct.unpack_from("<Q", data, at + 48)[0] % 16384:
                bad.append(name)
                break
# EN: Finding no library means the check looked in the wrong place, not success.
# FR: Ne trouver aucune bibliothèque veut dire que la vérification s'est trompée
#     d'endroit, et non qu'elle a réussi.
if bad or not found:
    sys.exit("Not ready for 16 KB pages: " + (", ".join(bad) or "no 64-bit library found"))
print(f"16 KB pages OK ({found} libraries).")
