"""A dark theme's picture -> the picture of its light variant (flip.lua).

    python light_variant.py DARK_PICTURE OUT_DIR NAME --bg=#hex

DARK_PICTURE is the theme's processed picture (assets/NAME.png); --bg its dark
background (the theme's grays.bg). Writes NAME-light.png and a preview with mock
code in the derived colours' spirit (dark ink on paper).

A high-key print in the theme's own tint: lightness squeezed into
PAPER_FLOOR .. paper (paper = --bg with its lightness mirrored, as flip.lua's
mirror(): L' = 1.10 - L), local contrast kept so silhouettes survive, the
original colour softened to 45%. flip.lua aims its text contrast at
PAPER_FLOOR, so keep the two in step.
"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

args = [a for a in sys.argv[1:] if not a.startswith("--")]
opts = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
src, out, name = args
DARK_BG = opts["bg"]
PAPER_FLOOR = 0.80
os.makedirs(out, exist_ok=True)

M1 = np.array([[0.4122214708, 0.5363325363, 0.0514459929], [0.2119034982, 0.6806995451, 0.1073969566],
               [0.0883024619, 0.2817188376, 0.6299787005]])
M2 = np.array([[0.2104542553, 0.7936177850, -0.0040720468], [1.9779984951, -2.4285922050, 0.4505937099],
               [0.0259040371, 0.7827717662, -0.8086757660]])
M1i, M2i = np.linalg.inv(M1), np.linalg.inv(M2)


def s2l(c): return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def l2s(c): return np.where(c <= 0.0031308, 12.92 * c, 1.055 * np.power(np.clip(c, 0, None), 1 / 2.4) - 0.055)
def rgb_lab(rgb): return np.cbrt(s2l(rgb) @ M1.T) @ M2.T
def lab_rgb(lab): return np.clip(l2s(((lab @ M2i.T) ** 3) @ M1i.T), 0, 1)
def hx(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float) / 255


L0, a0, b0 = rgb_lab(hx(DARK_BG))
paper = np.array([np.clip(1.10 - L0, 0.14, 0.975), a0, b0])   # flip.lua's mirror()

dark = np.asarray(Image.open(src).convert("RGB")).astype(np.float64) / 255
H, W = dark.shape[:2]
lab = rgb_lab(dark)
L = lab[..., 0]
lo, hi = np.percentile(L, 2), np.percentile(L, 98)
Ln = np.clip((L - lo) / max(hi - lo, 1e-6), 0, 1)
blur = np.asarray(Image.fromarray((Ln * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(W / 50)),
                  np.float64) / 255
Ln = np.clip(0.6 * Ln + 0.4 * np.clip(0.5 + (Ln - blur) * 1.5, 0, 1), 0, 1)   # keep the silhouettes
light = np.stack([PAPER_FLOOR + (paper[0] - PAPER_FLOOR + 0.02) * Ln ** 0.9,
                  paper[1] + lab[..., 1] * 0.45, paper[2] + lab[..., 2] * 0.45], -1)
pic = Image.fromarray((lab_rgb(light) * 255 + 0.5).astype(np.uint8))
pic.save(os.path.join(out, name + "-light.png"), optimize=True)

# preview: dark ink over the print
CODE = """-- pick the palette and repaint every pane
local function load_theme(name)
    local t = themes[name] or themes.default
    for _, pane in ipairs(window:panes()) do
        pane:set_colors(t.colors, { animate = true })
    end
    return string.format("theme: %s (%d panes)", name, #panes)
end""".split("\n")
prev = pic.copy()
d = ImageDraw.Draw(prev)
size = W // 95
font = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", size)
ink = "#" + "".join(f"{int(round(x * 255)):02x}" for x in lab_rgb(np.array([0.2, paper[1], paper[2]])))
for fx, fy in [(0.02, 0.06), (0.02, 0.54), (0.54, 0.18), (0.46, 0.7), (0.32, 0.3)]:
    for i, line in enumerate(CODE):
        d.text((W * fx, H * fy + i * size * 1.5), line, font=font, fill=ink)
prev.save(os.path.join(out, name + "-light-preview.png"))
print("saved", name + "-light")
