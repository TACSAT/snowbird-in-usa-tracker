#!/usr/bin/env python3
# EN: Makes the store screenshots. "capture" runs integration_test/store_shots_test.dart
#     on one device and takes a picture each time the app prints "SHOT <name>"; the
#     raw pictures go to build/device_pass/store/. "compose" adds a short caption to
#     each one and writes store/screenshots/<device>/<language>/, plus Google's
#     feature graphic. Needs Pillow. The app must be built first (see RELEASING.md).
#     Usage: tools/store_shots.py capture iphone|ipad|android <device id> <built app>
#            tools/store_shots.py compose
# FR: Fabrique les captures d'écran des magasins. « capture » lance
#     integration_test/store_shots_test.dart sur un appareil et prend une image chaque
#     fois que l'appli affiche « SHOT <nom> » ; les images brutes vont dans
#     build/device_pass/store/. « compose » ajoute une courte légende à chacune et écrit
#     store/screenshots/<appareil>/<langue>/, plus l'image de présentation de Google.
#     Exige Pillow. L'appli doit être compilée d'abord (voir RELEASING.md).
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "build/device_pass/store"
OUT = ROOT / "store/screenshots"
GREEN, LIME, WHITE = "#0E4A08", "#D6E017", "#FFFFFF"

# EN: Final sizes in pixels: Apple's 6.9-inch iPhone and 13-inch iPad sizes, and a
#     phone size inside Google's limit (long side at most 2.3 times the short one).
# FR: Tailles finales en pixels : les tailles d'Apple pour l'iPhone de 6,9 po et l'iPad
#     de 13 po, et une taille de téléphone dans la limite de Google (grand côté d'au
#     plus 2,3 fois le petit).
SIZES = {"iphone": (1320, 2868), "ipad": (2064, 2752), "android": (1080, 2340)}

CAPTIONS = {
    "en": {
        "1-record": "A clear record of your stays",
        "2-days": "See your days in each place",
        "3-export": "Check it before you share it",
        "4-plan": "Try a stay before you decide",
        "5-journeys": "Group stays into journeys",
    },
    "fr": {
        "1-record": "Une fiche claire de vos séjours",
        "2-days": "Voyez vos jours dans chaque lieu",
        "3-export": "Vérifiez avant de partager",
        "4-plan": "Essayez un séjour avant de décider",
        "5-journeys": "Regroupez vos séjours en voyages",
    },
    "es": {
        "1-record": "Un registro claro de sus estancias",
        "2-days": "Vea sus días en cada lugar",
        "3-export": "Revise antes de compartir",
        "4-plan": "Pruebe una estancia antes de decidir",
        "5-journeys": "Agrupe sus estancias en viajes",
    },
}
FORMATS = {
    "en": ["PDF", "Image", "Text", "CSV"],
    "fr": ["PDF", "Image", "Texte", "CSV"],
    "es": ["PDF", "Imagen", "Texto", "CSV"],
}
TAGLINE = {"en": "Days by place", "fr": "Jours par lieu", "es": "Días por lugar"}


def capture(device, udid, app):
    raw = RAW / device
    raw.mkdir(parents=True, exist_ok=True)
    adb = [os.path.expanduser("~/Library/Android/sdk/platform-tools/adb"), "-s", udid]
    demo = adb + ["shell", "am", "broadcast", "-a", "com.android.systemui.demo", "-e", "command"]
    # EN: A full battery and signal, and a fixed time, as Apple and Google show them.
    # FR: Batterie et signal pleins, et heure fixe, comme le font Apple et Google.
    if device == "android":
        subprocess.run(adb + ["shell", "settings", "put", "global", "sysui_demo_allowed", "1"], check=True)
        for extra in (["enter"], ["clock", "-e", "hhmm", "0941"],
                      ["battery", "-e", "level", "100", "-e", "plugged", "false"],
                      ["network", "-e", "wifi", "show", "-e", "level", "4", "-e", "fully", "true"],
                      ["network", "-e", "mobile", "hide"],
                      ["notifications", "-e", "visible", "false"]):
            subprocess.run(demo + extra, check=True, stdout=subprocess.DEVNULL)
    else:
        subprocess.run(["xcrun", "simctl", "status_bar", udid, "override", "--time", "9:41",
                        "--batteryState", "charged", "--batteryLevel", "100",
                        "--wifiBars", "3", "--cellularBars", "4"], check=True)
    run = subprocess.Popen(
        ["flutter", "drive", "--driver=test_driver/integration_test.dart",
         "--target=integration_test/store_shots_test.dart",
         f"--use-application-binary={app}", "-d", udid],
        cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    taken = 0
    for line in run.stdout:
        print(line, end="", flush=True)
        match = re.search(r"SHOT (\S+)", line)
        if not match:
            continue
        target = raw / f"{match[1]}.png"
        if device == "android":
            target.write_bytes(subprocess.run(adb + ["exec-out", "screencap", "-p"],
                                              check=True, stdout=subprocess.PIPE).stdout)
        else:
            subprocess.run(["xcrun", "simctl", "io", udid, "screenshot", str(target)],
                           check=True, stderr=subprocess.DEVNULL)
        taken += 1
    code = run.wait()
    if device == "android":
        subprocess.run(demo + ["exit"], stdout=subprocess.DEVNULL)
    else:
        subprocess.run(["xcrun", "simctl", "status_bar", udid, "clear"])
    if code or taken != 12:
        sys.exit(f"{device}: flutter drive ended with {code}, {taken} of 12 pictures taken")


def compose():
    from PIL import Image, ImageDraw, ImageFont

    def font(size):
        return ImageFont.truetype(str(ROOT / "assets/fonts/Roboto-Bold.ttf"), size)

    # EN: Break a caption into at most two balanced lines that fit the width.
    # FR: Couper la légende en deux lignes équilibrées au plus, selon la largeur.
    def lines(text, face, width):
        if face.getlength(text) <= width:
            return [text]
        words = text.split()
        pairs = [(" ".join(words[:i]), " ".join(words[i:])) for i in range(1, len(words))]
        best = min(pairs, key=lambda p: max(face.getlength(x) for x in p))
        assert max(face.getlength(x) for x in best) <= width, text
        return list(best)

    # EN: Rounded corners, drawn large and reduced so that the edge is smooth.
    # FR: Coins arrondis, dessinés en grand puis réduits pour un bord lisse.
    def paste_rounded(canvas, picture, at, radius):
        mask = Image.new("L", (picture.width * 2, picture.height * 2))
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, mask.width - 1, mask.height - 1), radius * 2, fill=255)
        canvas.paste(picture, at, mask.resize(picture.size, Image.LANCZOS))

    for device, (w, h) in SIZES.items():
        for language, captions in CAPTIONS.items():
            folder = OUT / device / language
            folder.mkdir(parents=True, exist_ok=True)
            for name, caption in captions.items():
                canvas = Image.new("RGB", (w, h), GREEN)
                draw = ImageDraw.Draw(canvas)
                face = font(round(w * (0.058 if device == "ipad" else 0.078)))
                # EN: The iPad has room for one line only: shrink a long caption to fit.
                # FR: L'iPad n'a de place que pour une ligne : réduire une longue légende.
                while device == "ipad" and face.getlength(caption) > w * 0.9:
                    face = font(face.size - 2)
                step = round(face.size * 1.2)
                top = round(h * 0.045)
                wrapped = lines(caption, face, w * 0.9)
                # EN: Always leave room for two lines, so every picture lines up.
                # FR: Toujours garder la place de deux lignes, pour que tout s'aligne.
                room = step * (1 if device == "ipad" else 2)
                y = top + (room - step * len(wrapped)) // 2 + step // 2
                for line in wrapped:
                    draw.text((w // 2, y), line, font=face, fill=WHITE, anchor="mm")
                    y += step
                y = top + room + round(h * 0.025)
                raw = Image.open(RAW / device / f"{language}-{name}.png").convert("RGB")
                if name == "1-record":
                    # EN: The page's side margins and empty lower part are cut, so the
                    #     text is larger.
                    # FR: Les marges de côté et le bas vide de la page sont coupés, pour
                    #     un texte plus grand.
                    side = round(raw.width * 0.025)
                    raw = raw.crop((side, 0, raw.width - side, round(raw.height * 0.68)))
                    pw = round(w * 0.95)
                    raw = raw.resize((pw, round(raw.height * pw / raw.width)), Image.LANCZOS)
                    chip = font(round(w * 0.045))
                    high = round(chip.size * 2)
                    space = h - y - raw.height - high
                    y += max(0, space // 3)
                    paste_rounded(canvas, raw, ((w - pw) // 2, y), round(w * 0.015))
                    y += raw.height + max(round(h * 0.02), space // 3)
                    gap = round(w * 0.025)
                    widths = [round(chip.getlength(t) + chip.size * 1.4) for t in FORMATS[language]]
                    x = (w - sum(widths) - gap * 3) // 2
                    for text, wide in zip(FORMATS[language], widths):
                        draw.rounded_rectangle((x, y, x + wide, y + high), high // 2, fill=LIME)
                        draw.text((x + wide // 2, y + high // 2), text, font=chip, fill=GREEN, anchor="mm")
                        x += wide + gap
                    assert y + high < h
                else:
                    # EN: On the iPad, cut the status bar, whose date follows the
                    #     simulator's language and not the app's, and the window handle
                    #     in the bottom corner.
                    # FR: Sur l'iPad, couper la barre d'état, dont la date suit la langue
                    #     du simulateur et non celle de l'appli, et la poignée de fenêtre
                    #     dans le coin du bas.
                    if device == "ipad":
                        raw = raw.crop((0, 64, raw.width, raw.height - 64))
                    sw = round(w * 0.86)
                    raw = raw.resize((sw, round(raw.height * sw / raw.width)), Image.LANCZOS)
                    # EN: The screen runs off the bottom edge; nothing is squeezed.
                    # FR: L'écran dépasse le bord du bas ; rien n'est déformé.
                    paste_rounded(canvas, raw, ((w - sw) // 2, y), round(w * (0.022 if device == "ipad" else 0.05)))
                canvas.save(folder / f"{name}.png", optimize=True)

    icon = Image.open(ROOT / "store/play-icon-512.png").convert("RGB").resize((300, 300), Image.LANCZOS)
    for language, tagline in TAGLINE.items():
        canvas = Image.new("RGB", (1024, 500), GREEN)
        draw = ImageDraw.Draw(canvas)
        canvas.paste(icon, (60, 100))
        draw.text((410, 215), "SENALOVIRA", font=font(84), fill=WHITE, anchor="lm")
        draw.text((412, 305), tagline, font=font(50), fill=LIME, anchor="lm")
        canvas.save(OUT / "android" / language / "feature-graphic.png", optimize=True)


if sys.argv[1:2] == ["capture"] and len(sys.argv) == 5:
    capture(*sys.argv[2:])
elif sys.argv[1:] == ["compose"]:
    compose()
else:
    sys.exit("usage: store_shots.py capture iphone|ipad|android <device id> <app> | compose")
