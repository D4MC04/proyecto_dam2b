# Bocetos de "consola de opciones a la izquierda".
import os, sys, types
import numpy as np
from PIL import Image, ImageDraw, ImageFont
OFFICE = sys.argv[1]
OUTD = sys.argv[2]
sys.path.insert(0, OFFICE)
import pixkit
from pixkit import *


def load(name, subs=(), out_dir=None):
    pixkit.OUT_DIR = out_dir or OUTD
    src = open(os.path.join(OFFICE, name + ".py"), encoding="utf-8").read()
    for a, b in subs:
        assert a in src, a
        src = src.replace(a, b)
    mod = types.ModuleType(name)
    mod.__file__ = os.path.join(OFFICE, name + ".py")
    exec(compile(src, name, "exec"), mod.__dict__)
    return mod


def set_plane(gc, cx, y0, y1, alpha):
    """Plano inclinado propio (centrado en cx) para el módulo de opciones."""
    def kk(y):
        return 1 + (y - y0) / max(y1 - y0, 1) * alpha
    def to_screen(X, y):
        return cx + (X - cx) * kk(y)
    def plane_rect(ys, xs, X0, ya, X1, yb, tl=0, br=0):
        wx = cx + (xs + 0.5 - cx) / kk(ys)
        d, _ = chamfer_terms(wx, ys, X0, ya, X1, yb, tl=tl, br=br)
        return d <= 0
    gc.kk, gc.to_screen, gc.plane_rect = kk, to_screen, plane_rect


ys, xs = np.mgrid[0:H, 0:W]
# build_options con world() relativo al centro del plano.
OPT_SUBS = [("        return 480 + (x - 480) / kk(cy)", "        return PCX + (x - PCX) / kk(cy)")]


def options_on(cv, gc, rect, cx, y0, y1, alpha):
    gc.OPT = rect
    gc.PCX = cx
    set_plane(gc, cx, y0, y1, alpha)
    return gc.build_options(cv, ys, xs)


def left_room(door_x, out_dir):
    gl = load("gen_left", [("DOOR_X = 272 ", "DOOR_X = %d " % door_x)], out_dir)
    cv = build_side_room()
    plane = gl.build_frame(cv)
    gl.build_skirting_ends(cv)
    gl.build_bar(cv)
    gl.build_access(cv)
    gl.build_leaves(plane)
    return gl, cv


def compose_left(cv, d):
    im = Image.fromarray(cv.px, "RGBA")
    for n in ("door_leaf_l.png", "door_leaf_r.png", "door_seam.png"):
        im.alpha_composite(Image.open(os.path.join(d, n)).convert("RGBA"))
    return im


def v1(d):
    """Panel de pared: el módulo de frente colgado en la pared, como el panel de acceso."""
    gl, cv = left_room(140, d)
    gc = load("gen_center", OPT_SUBS, d)
    X0, Y0 = 640, 182
    rect = (X0, Y0, X0 + 190, Y0 + 170)
    face = rect_mask(X0, Y0, X0 + 190, Y0 + 170)
    drop_shadow(cv, face, 5, 5)
    gc.thickness = lambda cv, face, rows: face  # de frente: sin canto
    gc.shadow_on_surface = lambda cv, solid, dx=3, dy=7: None
    options_on(cv, gc, rect, X0 + 95, Y0, Y0 + 170, 0.0)
    return compose_left(cv, d)


def v2(d):
    """Atril: de pie en el suelo, tapa inclinada como la consola de ahora y mueble debajo."""
    gl, cv = left_room(130, d)
    gc = load("gen_center", OPT_SUBS, d)
    cx = 740
    X0, X1, y0, y1 = cx - 92, cx + 92, 262, 420
    # Mueble: frontal, más estrecho que la tapa, del canto al suelo.
    bx0, bx1, by0, by1 = cx - 78, cx + 78, y1 + 8, 506
    body = rect_mask(bx0, by0, bx1, by1)
    # Sombra en el suelo y la pared.
    sh = rect_mask(bx0 + 6, by1 - 4, bx1 + 10, by1 + 5)
    darken(cv, sh)
    bevel(cv, body, [OUT, (D6, D5, D2), (D5, D4, D2)], body=D4)
    # Tira de luz vertical en el mueble y pie.
    cv.rect(cx - 3, by0 + 12, 6, by1 - by0 - 30, OUT)
    cv.rect(cx - 2, by0 + 13, 4, by1 - by0 - 32, C2)
    cv.rect(bx0 - 4, by1 - 6, bx1 - bx0 + 8, 6, OUT)
    cv.rect(bx0 - 3, by1 - 5, bx1 - bx0 + 6, 1, D6)
    cv.rect(bx0 - 3, by1 - 4, bx1 - bx0 + 6, 3, D3)
    gc.shadow_on_surface = lambda cv, solid, dx=3, dy=7: None
    options_on(cv, gc, (X0, y0, X1, y1), cx, y0, y1, 0.22)
    return compose_left(cv, d)


def v3(d):
    """Empotrada: hornacina en la pared con marco y ranura de luz como la puerta, y la consola
    inclinada sobre su estante."""
    gl, cv = left_room(120, d)
    gc = load("gen_center", OPT_SUBS, d)
    cx = 752
    nx0, ny0, nx1, ny1, ch = cx - 128, 150, cx + 128, 432, 30
    d_out, k_out = chamfer_terms(xs, ys, nx0, ny0, nx1, ny1, tl=ch, tr=ch)
    d_in, k_in = chamfer_terms(xs, ys, nx0 + 14, ny0 + 14, nx1 - 14, ny1, tl=ch - 6, tr=ch - 6)
    frame = (d_out <= 0) & (d_in > 0)
    hole = d_in <= 0
    cv.px[frame] = D3
    shade_by_profile(cv, frame & (-d_out < 4), -d_out, k_out, [OUT, OUT, (D5, D4, D2), (D4, D3, D2)], [0, 1, 4], [5])
    for dd, col in ((5, OUT), (6, C1), (7, C0), (8, OUT)):
        cv.px[frame & (-d_out == dd)] = col
    cv.px[frame & (d_in == 1)] = OUT
    # Fondo del hueco, más oscuro abajo, con la luz de arriba.
    cv.px[hole] = D1
    cv.px[hole & (ys < ny0 + 40) & bayer_mask(np.clip((ny0 + 40 - ys) / 26 * 6, 0, 16))] = D2
    cv.rect(nx0 + 24, ny0 + 18, nx1 - nx0 - 48, 2, C1)
    # Estante: cara de arriba (por debajo de los ojos) y canto.
    sy = 400
    cv.rect(nx0 + 14, sy, nx1 - nx0 - 28, 1, OUT)
    cv.rect(nx0 + 15, sy + 1, nx1 - nx0 - 30, 18, D4)
    cv.rect(nx0 + 15, sy + 1, nx1 - nx0 - 30, 1, D6)
    cv.rect(nx0 + 14, sy + 19, nx1 - nx0 - 28, 1, OUT)
    cv.rect(nx0 + 15, sy + 20, nx1 - nx0 - 30, 11, D3)
    cv.rect(nx0 + 14, ny1 - 1, nx1 - nx0 - 28, 1, OUT)
    X0, X1, y0, y1 = cx - 94, cx + 94, 228, 394
    options_on(cv, gc, (X0, y0, X1, y1), cx, y0, y1, 0.18)
    return compose_left(cv, d)


def center(d):
    """Vista central sin consola: una junta, mesa del radar más ancha y bandeja algo mayor."""
    subs = [("SEAM_XS = (525, 679)", "SEAM_XS = (640,)"),
            ("TABLE = (115, 314, 503, 494)", "TABLE = (120, 314, 590, 494)"),
            ("TRAY_W = 120", "TRAY_W = 136"),
            ("TRAY_X0 = (SEAM_XS[0] + 2 + SEAM_XS[1] - TRAY_W) // 2", "TRAY_X0 = 680"),
            ("TRAY_Y0 = OPT[1]", "TRAY_Y0 = 306"),
            ("TRAY_H = OPT[3] + len(OPT_EDGE) - OPT[1]", "TRAY_H = 196"),
            ("TAB = (TRAY[0] + 7, TRAY[1] + 10, TRAY[0] + 111, TRAY[1] + TRAY_H - 14)",
             "TAB = (TRAY[0] + 8, TRAY[1] + 11, TRAY[0] + 126, TRAY[1] + TRAY_H - 15)"),
            ("    opt = build_options(cv, ys, xs)\n", "    opt = None\n")]
    gc = load("gen_center", subs, d)
    os.makedirs(d, exist_ok=True)
    cv, ys_, xs_, clamps = gc.build_center()
    for X in gc.SEAM_XS:
        gc.plane_seam(cv, X, gc.SEAM + 3, gc.LIP)
    gc.build_table(cv, ys_, xs_)
    gc.build_tray(cv, ys_, xs_)
    t = gc.build_tablet(ys_, xs_)
    im = Image.fromarray(cv.px, "RGBA")
    im.alpha_composite(Image.open(os.path.join(d, "tablet.png")).convert("RGBA"), (t["x"], t["y"]))
    return im


try:
    font = ImageFont.truetype("arial.ttf", 22)
except Exception:
    font = ImageFont.load_default()


def label(text):
    lab = Image.new("RGBA", (960, 30), (0, 0, 0, 255))
    ImageDraw.Draw(lab).text((8, 3), text, fill=(255, 255, 255, 255), font=font)
    return lab


def sheet(rows, path):
    s = Image.new("RGBA", (960, len(rows) * 570), (0, 0, 0, 255))
    for i, (im, t) in enumerate(rows):
        s.paste(label(t), (0, i * 570))
        s.paste(im, (0, i * 570 + 30))
    s.convert("RGB").save(path)


ref = os.path.join(OFFICE, "..", "..", "..", "assets", "sprites", "office")
ref_c = Image.open(os.path.join(ref, "center_static.png")).convert("RGBA")
ref_c.alpha_composite(Image.open(os.path.join(ref, "tablet.png")).convert("RGBA"), (557, 326))
cen = center(os.path.join(OUTD, "c"))
names = {1: "Panel en la pared", 2: "Atril de pie", 3: "Empotrada en la pared"}
lefts = {}
for n, fn in ((1, v1), (2, v2), (3, v3)):
    d = os.path.join(OUTD, "v%d" % n)
    os.makedirs(d, exist_ok=True)
    lefts[n] = fn(d)
    # Detalle x3 de la consola.
    crop = lefts[n].crop((560, 140, 880, 520)).resize((960, 1140), Image.NEAREST)
    s = Image.new("RGBA", (960, 570 * 2 + 30 + 1140), (0, 0, 0, 255))
    s.paste(label("%d. %s - vista izquierda (x1)" % (n, names[n])), (0, 0)); s.paste(lefts[n], (0, 30))
    s.paste(label("vista central (x1): radar y tablet reparten el hueco"), (0, 570)); s.paste(cen, (0, 600))
    s.paste(label("%d. detalle x3 de la consola" % n), (0, 1140)); s.paste(crop, (0, 1170))
    s.convert("RGB").save(os.path.join(OUTD, "boceto_%d.png" % n))
sheet([(ref_c, "Ahora: centro"), (cen, "Nueva vista central (igual en los 3)")] + [(lefts[n], "%d. %s" % (n, names[n])) for n in lefts],
      os.path.join(OUTD, "comparativa.png"))
print("ok")
