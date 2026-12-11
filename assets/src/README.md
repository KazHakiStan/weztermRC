# Background generators

Scripts that produced the theme backgrounds in `assets/`. They need Python with
`numpy` and `pillow` (a throwaway venv is fine), plus Menlo for the code previews (macOS).

| Script | Output | Notes |
|---|---|---|
| `recolor_gold.py SRC OUT` | `aegis-gold.png` | lavender Aegis -> Metaphor-like gold |
| `light_from_art.py SRC OUT_DIR` | `metaphor-light-*.png` | dark artwork -> high-key parchment print; the `strong` variant is the base |
| `light_ornate.py BASE OUT_DIR` | `*-ornate.png` + `frame-*.png` | astrolabe (left) + celestial map (right) over the base = `metaphor-light1.png`; the frame is a separate transparent overlay = `frame-metaphor-light.png`, stretched to the window so it is never cropped and clears the tab bar |
| `demifiend.py SRC OUT_DIR [--upscale]` | `demifiend.png`, `demifiend-glass.png` | clean: big bright patches toned down, markings and eyes left glowing; glass: lightly blurred like macOS window vibrancy (`--blur=`, default 0.002). `--upscale` deblocks and doubles a small compressed source. Previews at `OPACITY` (default 0.65, as the theme) |
| `atomic_heart.py SRC OUT_DIR [--blur=0.002]` | `atomic-heart.png`, `atomic-heart-glass.png` | 5K key art -> 2560x1440, brightest highlights eased; glass: lightly blurred like demifiend-glass; preview at `OPACITY` (default 0.45, as the theme) |
| `illusive_man.py SRC OUT_DIR [--blur=0.002]` | `illusive-man.png`, `illusive-man-glass.png` | the bright star toned down (local brightness) so text reads over it, silhouette kept; glass as demifiend-glass; preview at `OPACITY` (default 0.5, as the theme) |
| `picture.py SRC OUT_DIR NAME [--width= --damp= --knee= --blur= --opacity= --kw= --str= --deblock=]` | `NAME.png`, `NAME-glass.png` | any picture, the general form of the scripts above: bright areas toned down, glass lightly blurred. `smtvv-taito`: `--damp=0.3 --knee=0.6 --opacity=0.5`; `persona4-tv`: `--width=2000 --damp=0.5 --knee=0.5 --opacity=0.35`; `cyberpunk-songbird`: `--width=2560 --damp=0 --knee=0.75 --opacity=0.8`; `expedition-simon`: `--width=2560 --damp=0.45 --knee=0.55 --opacity=0.5`; `bg3-bhaal` (webp converted to png first): `--width=0 --damp=0.35 --knee=0.6 --opacity=0.8`; `bg3-shar` (a 739px JPEG): `--width=1920 --deblock=0.9 --damp=0.45 --knee=0.5 --opacity=0.4`. `nier-automata`: `--width=0 --damp=0.45 --knee=0.55 --opacity=0.45`. `--deblock=` smooths the compression blocks of a small source before enlarging it |
| `light_variant.py DARK_PICTURE OUT_DIR NAME --bg=#hex` | `NAME-light.png` | the picture of a theme's light variant (flip.lua, LEADER f / :T flip): a high-key print of the dark picture in the theme's own tint; `--bg` is the theme's dark background (grays.bg), mirrored into the paper as flip.lua does. `bg3-shar`: `../bg3-shar.png ... bg3-shar --bg=#14101a` |
| `parchment.py [OUT_DIR]` | `parchment-*.png` | procedural parchment + linework; also the module `light_ornate.py` imports |

Every script also writes `*-preview.png` with mock gruvbox code on top, to check
readability before using a background.
