# Recolorea el fondo de los niveles (nebulosa y planeta gigante) a las paletas Turquesa y Granate.
import sys, colorsys
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
NEB_ORIG = ["#0b0e1d", "#0c0c20", "#0a1226", "#0e1c36", "#122644", "#14102e", "#1e163e", "#2a1e50"]
PLANET_ORIG = ["#100e20", "#16122a", "#1e1836", "#282044", "#362c56", "#5a508c"]
PALETTES = {
    "turquesa": {
        "neb": ["#061117", "#07131a", "#06141a", "#0a1e2a", "#0d2834", "#0b2026", "#0f2c2f", "#143a39"],
        "planet": ["#08141a", "#0b1c22", "#0f252b", "#143238", "#1b4048", "#3a6e74"],
        "hue": 188,
    },
    "granate": {
        "neb": ["#0f080c", "#12080e", "#140a10", "#1c0c1c", "#24102a", "#240d15", "#31111c", "#401624"],
        "planet": ["#150a0e", "#1d0d13", "#27111a", "#331723", "#431e2e", "#74384c"],
        "hue": 345,
    },
}
h = lambda s: tuple(int(s[i:i+2], 16) for i in (1, 3, 5))

def remap(img, orig, new, hue):
    table = {h(a): h(b) for a, b in zip(orig, new)}
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if (r, g, b) in table:
                px[x, y] = table[(r, g, b)] + (a,)
            else:
                # Rocas de la nebulosa: mismo brillo y saturación, otro tono
                hh, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                nr, ng, nb = colorsys.hsv_to_rgb(hue / 360, s, v)
                px[x, y] = (round(nr * 255), round(ng * 255), round(nb * 255), a)
    return img

for key, pal in PALETTES.items():
    neb = Image.open(src + "/fondo_nebulosa_tall.png").convert("RGBA")
    remap(neb, NEB_ORIG, pal["neb"], pal["hue"]).save(f"{out}/fondo_nebulosa_tall_{key}.png")
    pl = Image.open(src + "/planeta_gigante.png").convert("RGBA")
    remap(pl, PLANET_ORIG, pal["planet"], pal["hue"]).save(f"{out}/planeta_gigante_{key}.png")
    print(key, "ok")
