#!/usr/bin/env python3
"""EN: Draw every app icon from one description of the artwork (option B3, chosen
    2026-12-24): a route shaped like an S between two places, with a dot for each day.
    Edit the numbers below and run it again; never edit the image files by hand.
FR: Dessiner toutes les icônes à partir d'une seule description (option B3, choisie le
    2026-12-24) : une route en forme de S entre deux lieux, avec un point par jour.
    Modifier les nombres ci-dessous et relancer ; ne jamais retoucher les images à la main.

    python3 tools/make_icons.py        # needs Pillow / exige Pillow
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
GREEN, LIME, WHITE = "#0E4A08", "#D6E017", "#FFFFFF"

# EN: The artwork, on a 1024 square centred on 512.
# FR: Le dessin, sur un carré de 1024 centré sur 512.
CURVE = [(676, 340), (630, 250), (352, 240), (352, 392), (352, 520), (672, 504),
         (672, 632), (672, 784), (394, 774), (348, 684)]
STOPS = [CURVE[0], CURVE[-1]]
WIDTH, RING, HOLE, DOT, DOTS = 112, 94, 38, 14, 15
# EN: iOS fills more of the square; Android may cut everything outside the middle circle.
# FR: iOS remplit davantage le carré ; Android peut couper tout ce qui sort du cercle central.
IOS_SCALE, ANDROID_SCALE = 1.12, 0.92
# EN: Below this many pixels the dots are only noise, so they are left out.
# FR: Sous ce nombre de pixels, les points ne sont que du bruit ; on les omet.
DOTS_FROM = 58


def polyline():
    out = []
    for i in range(0, 9, 3):
        a, b, c, d = CURVE[i:i + 4]
        for n in range(400):
            t = n / 400
            u = 1 - t
            out.append(tuple(u**3 * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t**3 * d[k]
                             for k in (0, 1)))
    return out + [CURVE[-1]]


ROUTE = polyline()


def clear_of_stops(gap):
    return [p for p in ROUTE if all(math.dist(p, s) > gap for s in STOPS)]


def day_dots():
    pts = clear_of_stops(RING + 30)
    along = [0.0]
    for a, b in zip(pts, pts[1:]):
        along.append(along[-1] + math.dist(a, b))
    return [pts[min(range(len(pts)), key=lambda i: abs(along[i] - along[-1] * n / (DOTS - 1)))]
            for n in range(DOTS)]


def draw(size, scale, rounded=False):
    big = max(size * 4, 1024)
    im = Image.new("RGB", (big, big), GREEN)
    pen = ImageDraw.Draw(im)
    k = big / 1024

    def disc(p, r, colour):
        x, y = ((512 + (v - 512) * scale) * k for v in p)
        r *= scale * k
        pen.ellipse((x - r, y - r, x + r, y + r), fill=colour)

    for p in ROUTE:
        disc(p, WIDTH / 2, WHITE)
    if size >= DOTS_FROM:
        for p in day_dots():
            disc(p, DOT, GREEN)
    for p in STOPS:
        disc(p, RING, LIME)
        disc(p, HOLE, GREEN)
    im = im.resize((size, size), Image.LANCZOS)
    if rounded:
        mask = Image.new("L", (size * 4, size * 4), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), size * 0.8, fill=255)
        im.putalpha(mask.resize((size, size), Image.LANCZOS))
    return im


def save(im, path):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path, optimize=True)


NOTE = """<!-- EN: Made by tools/make_icons.py; do not edit by hand. {en}
     FR: Produit par tools/make_icons.py ; ne pas modifier à la main. {fr} -->
"""


def vector(path, box, scale, mono, en, fr):
    """EN: An Android vector. One colour only (mono) needs gaps, not colours, to show the rings.
    FR: Un vecteur Android. En une seule couleur (mono), ce sont des vides qui montrent les anneaux."""
    def at(p):
        return tuple(512 + (v - 512) * scale for v in p)

    def circle(p, r):
        (x, y), r = at(p), r * scale
        return "M%.1f,%.1fa%.1f,%.1f 0 1,0 %.1f,0a%.1f,%.1f 0 1,0 %.1f,0z" % (x - r, y, r, r, 2 * r, r, r, -2 * r)

    route = clear_of_stops(RING + WIDTH / 2 + 16)[::12] if mono else ROUTE[::12] + [ROUTE[-1]]
    line = "M" + "L".join("%.1f,%.1f" % at(p) for p in route)
    parts = ['    <path android:pathData="%s"\n        android:strokeColor="%s" android:strokeWidth="%.1f"\n'
             '        android:strokeLineCap="round" android:strokeLineJoin="round" />' % (line, WHITE, WIDTH * scale)]

    def fill(data, colour):
        parts.append('    <path android:pathData="%s"\n        android:fillColor="%s" android:fillType="evenOdd" />'
                     % (data, colour))

    if mono:
        fill("".join(circle(p, RING) + circle(p, HOLE) for p in STOPS), WHITE)
    else:
        fill("".join(circle(p, DOT) for p in day_dots()), GREEN)
        fill("".join(circle(p, RING) for p in STOPS), LIME)
        fill("".join(circle(p, HOLE) for p in STOPS), GREEN)
    out = ROOT / "android/app/src/main/res" / path
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text('<?xml version="1.0" encoding="utf-8"?>\n' + NOTE.format(en=en, fr=fr)
                   + '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
                   '    android:width="%ddp" android:height="%ddp"\n'
                   '    android:viewportWidth="1024" android:viewportHeight="1024">\n%s\n</vector>\n'
                   % (box, box, "\n".join(parts)), encoding="utf-8")


def main():
    ios = "ios/Runner/Assets.xcassets/AppIcon.appiconset/"
    for item in json.loads((ROOT / ios / "Contents.json").read_text())["images"]:
        size = round(float(item["size"].split("x")[0]) * int(item["scale"][0]))
        save(draw(size, IOS_SCALE), ios + item["filename"])
    # EN: The iPhone launch screen: the rounded icon, 120 points wide, on the system's own
    #     background, so it suits light and dark. Android shows the app icon by itself.
    # FR: L'écran de lancement de l'iPhone : l'icône arrondie, large de 120 points, sur le
    #     fond du système, donc adaptée au clair et au sombre. Android montre l'icône seul.
    for scale, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
        save(draw(120 * scale, IOS_SCALE, rounded=True),
             "ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage%s.png" % suffix)
    for name, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(draw(size, IOS_SCALE, rounded=True), "android/app/src/main/res/mipmap-%s/ic_launcher.png" % name)
    vector("drawable/ic_launcher_foreground.xml", 108, ANDROID_SCALE, False,
           "The icon's front layer.", "La couche avant de l'icône.")
    vector("drawable/ic_launcher_monochrome.xml", 108, ANDROID_SCALE, True,
           "The one-colour icon for Android 13 themes.", "L'icône d'une couleur pour les thèmes d'Android 13.")
    vector("drawable/ic_notification.xml", 24, 1.4, True,
           "Alerts: Android keeps only the shape, so a full icon would be a plain block.",
           "Alertes : Android ne garde que la forme ; une icône pleine serait un simple bloc.")
    out = ROOT / "android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml"
    out.parent.mkdir(exist_ok=True)
    out.write_text('<?xml version="1.0" encoding="utf-8"?>\n' + NOTE.format(
        en="Android 8 and later.", fr="Android 8 et plus récent.")
        + '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />\n</adaptive-icon>\n', encoding="utf-8")
    (ROOT / "android/app/src/main/res/values/colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n' + NOTE.format(en="The icon's back layer.", fr="Le fond de l'icône.")
        + '<resources>\n    <color name="ic_launcher_background">%s</color>\n</resources>\n' % GREEN, encoding="utf-8")
    save(draw(256, IOS_SCALE, rounded=True), "assets/icon/app_icon.png")
    save(draw(512, IOS_SCALE), "store/play-icon-512.png")


if __name__ == "__main__":
    main()
