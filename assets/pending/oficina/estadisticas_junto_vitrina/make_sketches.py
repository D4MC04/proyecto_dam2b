# Bocetos de "estadísticas junto a la vitrina": ejecuta los generadores de la oficina con otras
# constantes y compone las láminas.
import os, sys, types, json, re
from PIL import Image, ImageDraw, ImageFont
OFFICE = sys.argv[1]
OUT = sys.argv[2]
sys.path.insert(0, OFFICE)
import pixkit

def run(name, subs, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    pixkit.OUT_DIR = out_dir
    pixkit.LEDS.clear()
    src = open(os.path.join(OFFICE, name + ".py"), encoding="utf-8").read()
    for a, b in subs:
        assert a in src, a
        src = src.replace(a, b)
    mod = types.ModuleType(name)
    mod.__file__ = os.path.join(OFFICE, name + ".py")
    exec(compile(src, name, "exec"), mod.__dict__)
    return mod.main()

def compose_right(d, meta):
    im = Image.open(os.path.join(d, "right_static.png")).convert("RGBA")
    ids = ["first_win", "flawless", "all_levels", "wins", "kills", "seen", "turrets", "fusions", "powers", "perfect_waves", "hacker"]
    for i, (x, y) in enumerate(meta["medals"]):
        name = "medal_%s.png" % ids[i] if i not in (3, 6, 9) else "medal_empty.png"
        m = Image.open(os.path.join(d, name)).convert("RGBA")
        im.alpha_composite(m, (x - meta["medal"]["w"] // 2, y))
    im.alpha_composite(Image.open(os.path.join(d, "case_glass.png")).convert("RGBA"))
    return im

def compose_left(d):
    im = Image.open(os.path.join(d, "left_static.png")).convert("RGBA")
    for n in ("door_leaf_l.png", "door_leaf_r.png", "door_seam.png"):
        im.alpha_composite(Image.open(os.path.join(d, n)).convert("RGBA"))
    return im

VARIANTS = {
    1: ("Vitrina y monitor", [], []),
    2: ("Monitor y vitrina", [("CASE_X0, CASE_W = 82, 332", "CASE_X0, CASE_W = 546, 332"),
                              ("STATS = (524, 87, 376, 330)", "STATS = (60, 87, 376, 330)")], []),
    3: ("Peana comun", [("CASE_X0, CASE_W = 82, 332", "CASE_X0, CASE_W = 68, 332"),
                         ("CASE_Y0, CASE_Y1 = 80, 408", "CASE_Y0, CASE_Y1 = 104, 432"),
                         ("BASE = (CASE[0] - BASE_OVER, CASE[2] + BASE_OVER, 506)", "BASE = (40, 920, 506)"),
                         ("STATS = (524, 87, 376, 330)", "STATS = (516, 102, 376, 330)")], []),
}
LEFT_SUBS = [("DOOR_X = 93 ", "DOOR_X = 272 ")]
try:
    font = ImageFont.truetype("arial.ttf", 22)
except Exception:
    font = ImageFont.load_default()

def label(im, text):
    dr = ImageDraw.Draw(im)
    dr.rectangle([0, 0, im.width, 30], fill=(0, 0, 0, 255))
    dr.text((8, 3), text, fill=(255, 255, 255, 255), font=font)

# Referencia: la oficina de ahora.
ref_dir = os.path.join(OFFICE, "..", "..", "..", "assets", "sprites", "office")
ref_meta = {"medal": {"w": 46}, "medals": [[381, 132], [447, 132], [513, 132], [579, 132], [414, 215], [480, 215], [546, 215], [381, 298], [447, 298], [513, 298], [579, 298]]}
ref_right = compose_right(ref_dir, ref_meta)
rights = {}
for n, (name, subs, _) in VARIANTS.items():
    d = os.path.join(OUT, "v%d" % n)
    meta = run("gen_right", subs, d)
    run("gen_left", LEFT_SUBS, d)
    right, left = compose_right(d, meta), compose_left(d)
    sx, sy, sw, sh = meta["stats"]["rect"]
    cx0, cy0, cx1, cy1 = meta["case"]
    # recorte ×4 del encuentro entre vitrina y monitor
    if sx > cx1:
        mid = (cx1 + sx) // 2
    else:
        mid = (sx + sw + cx0) // 2
    crop = right.crop((mid - 120, 300, mid + 120, 435)).resize((960, 540), Image.NEAREST)
    sheet = Image.new("RGBA", (960, 3 * 570), (0, 0, 0, 255))
    for i, (im, t) in enumerate(((right, "%d. %s - vista derecha (x1)" % (n, name)),
                                  (left, "%d. vista izquierda (x1): puerta y panel centrados" % n),
                                  (crop, "%d. detalle x4 entre vitrina y monitor" % n))):
        sheet.paste(im, (0, i * 570 + 30))
        lab = Image.new("RGBA", (960, 30)); label(lab, t); sheet.paste(lab, (0, i * 570))
    sheet.convert("RGB").save(os.path.join(OUT, "boceto_%d.png" % n))
    rights[n] = right
    print(n, json.dumps({"case": meta["case"], "base": meta["base"], "stats": meta["stats"]}))
ref_left = compose_left(ref_dir)
comp = Image.new("RGBA", (960, 5 * 570), (0, 0, 0, 255))
for i, (im, t) in enumerate([(ref_right, "Ahora (referencia): derecha"), (ref_left, "Ahora (referencia): izquierda")] + [(rights[n], "%d. %s" % (n, VARIANTS[n][0])) for n in rights]):
    comp.paste(im, (0, i * 570 + 30))
    lab = Image.new("RGBA", (960, 30)); label(lab, t); comp.paste(lab, (0, i * 570))
comp.convert("RGB").save(os.path.join(OUT, "comparativa.png"))
