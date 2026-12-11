-- Flipped variant of a theme: light for a dark theme (dark for a light one, later).
-- Which themes have one: `flip` in ~/.config/kazrc/themes.lua (defaults in
-- kazrc.lua); LEADER f switches it, synced with nvim (:T flip).
--
-- The colours are derived, not hand-picked (OKLab, the same rules as neovimRC's
-- lua/kazhakistan/flip.lua; keep the two in step):
--   grays     lightness mirrored (L' = 1.10 - L), same tint: the background turns
--             to paper, near-white text to near-black
--   accents   same hue, a touch more colour, darkened until they read on the
--             darker parts of the light picture (contrast TEXT)
--   picture   <glob>-light, made by assets/src/light_variant.py from the dark one
--             (its darkest parts sit at L = PAPER_FLOOR, which the contrast aims at)

local M = {}

M.TEXT = 4.0        -- accents: contrast against the light picture's darker parts
M.QUIET = 3.5       -- grays used for text (comments, dim text)
M.PAPER_FLOOR = 0.80

local function s2l(c) return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4 end
local function l2s(c)
    c = math.max(0, math.min(1, c))
    return c <= 0.0031308 and 12.92 * c or 1.055 * c ^ (1 / 2.4) - 0.055
end
local function cbrt(x) return x < 0 and -((-x) ^ (1 / 3)) or x ^ (1 / 3) end

local function rgb(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

local function to_lab(hex)
    local r, g, b = rgb(hex)
    r, g, b = s2l(r), s2l(g), s2l(b)
    local l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    local m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    local s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
end

local function from_lab(L, a, b)
    local l = (L + 0.3963377774 * a + 0.2158037573 * b) ^ 3
    local m = (L - 0.1055613458 * a - 0.0638541728 * b) ^ 3
    local s = (L - 0.0894841775 * a - 1.2914855480 * b) ^ 3
    local r = l2s(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s)
    local g = l2s(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s)
    local bl = l2s(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
    return string.format("#%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5),
        math.floor(bl * 255 + 0.5))
end

local function luminance(hex)
    local r, g, b = rgb(hex)
    return 0.2126 * s2l(r) + 0.7152 * s2l(g) + 0.0722 * s2l(b)
end

function M.contrast(x, y)
    local a, b = luminance(x), luminance(y)
    if a < b then a, b = b, a end
    return (a + 0.05) / (b + 0.05)
end

-- lightness mirrored, tint kept
function M.mirror(hex)
    local L, a, b = to_lab(hex)
    return from_lab(math.max(0.14, math.min(0.975, 1.10 - L)), a, b)
end

-- the darker parts of the light picture: the paper's tint at PAPER_FLOOR
function M.paper_floor(paper)
    local _, a, b = to_lab(paper)
    return from_lab(M.PAPER_FLOOR, a, b)
end

-- same hue, darker until it reaches `target` against `ref`
function M.readable(hex, ref, target, chroma)
    local L, a, b = to_lab(hex)
    a, b = a * (chroma or 1), b * (chroma or 1)
    local out = from_lab(L, a, b)
    while M.contrast(out, ref) < target and L > 0.12 do
        L = L - 0.01
        out = from_lab(L, a, b)
    end
    return out
end

-- an ashen_like spec (themes.lua) -> its light spec
function M.wezterm(spec)
    local g = spec.grays or {}
    local grays = {}
    for k, v in pairs(g) do grays[k] = M.mirror(v) end
    local ref = M.paper_floor(grays.bg)
    for _, k in ipairs({ "g_1", "g_2", "g_3", "g_4", "g_5", "g_6" }) do
        if grays[k] then grays[k] = M.readable(grays[k], ref, M.QUIET) end
    end
    local out = {}
    for k, v in pairs(spec) do out[k] = v end
    out.grays = grays
    for _, k in ipairs({ "accent", "accent_bright", "glow", "smolder", "blue", "cursor", "active_tab" }) do
        out[k] = M.readable(spec[k], ref, M.TEXT, 1.15)
    end
    out.selection = M.mirror(spec.selection)        -- a background: light, not dark
    out.split = M.readable(spec.split, ref, 3.0)
    out.shimmer = { M.readable(spec.shimmer[1], ref, M.TEXT, 1.15), M.readable(spec.shimmer[2], ref, M.TEXT, 1.15) }
    -- ashen_like's fixed dark-theme colours
    out.foreground, out.selection_fg = grays.g_1, grays.g_1
    out.cursor_fg, out.base = grays.bg, grays.bg
    out.bg_opacity = 1.0                              -- the light picture is pre-toned
    return out
end

return M
