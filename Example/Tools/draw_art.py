#!/usr/bin/env python3
"""Draws the example app's bundled artwork: illustrated landscapes for the fictional
destinations, two album covers, a profile banner and the app icon.

Nothing here is a photo or a real place. Every image is drawn from gradients and random ridge
lines with fixed seeds, so running the script again produces the same files.

Usage: python3 Example/Tools/draw_art.py Example/App/Assets.xcassets
Requires Pillow.
"""
import json
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

W, H = 1600, 1200


def lerp(a, b, t):
    return a + (b - a) * t


def mix(c1, c2, t):
    return tuple(int(round(lerp(a, b, t))) for a, b in zip(c1, c2))


def hex_rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def vertical_gradient(size, stops):
    """stops: list of (position 0...1, '#rrggbb')."""
    width, height = size
    image = Image.new("RGB", size)
    draw = ImageDraw.Draw(image)
    stops = [(p, hex_rgb(c)) for p, c in stops]
    for y in range(height):
        t = y / max(height - 1, 1)
        for (p1, c1), (p2, c2) in zip(stops, stops[1:]):
            if p1 <= t <= p2:
                color = mix(c1, c2, (t - p1) / max(p2 - p1, 1e-6))
                break
        else:
            color = stops[-1][1] if t > stops[-1][0] else stops[0][1]
        draw.line([(0, y), (width, y)], fill=color)
    return image


def ridge(rng, width, base, roughness, amplitude, points=257):
    """Midpoint displacement ridge line: returns [(x, y)] across the width."""
    heights = [0.0] * points
    heights[0] = rng.uniform(-1, 1)
    heights[-1] = rng.uniform(-1, 1)
    step = points - 1
    scale = 1.0
    while step > 1:
        half = step // 2
        for i in range(half, points - 1, step):
            heights[i] = (heights[i - half] + heights[i + half]) / 2 + rng.uniform(-scale, scale)
        scale *= roughness
        step = half
    return [(width * i / (points - 1), base + h * amplitude) for i, h in enumerate(heights)]


def fill_below(draw, line, height, color):
    draw.polygon(line + [(line[-1][0], height), (line[0][0], height)], fill=color)


def glow(image, center, radius, color, strength=0.6):
    layer = Image.new("RGB", image.size, (0, 0, 0))
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).ellipse(
        [center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius],
        fill=int(255 * strength))
    mask = mask.filter(ImageFilter.GaussianBlur(radius * 0.6))
    layer.paste(color, [0, 0, image.size[0], image.size[1]])
    return Image.composite(layer, image, mask)


def coast():
    rng = random.Random(11)
    image = vertical_gradient((W, H), [(0, "#F9E3D6"), (0.35, "#F5B9A4"), (0.56, "#F7C891"), (1, "#F7C891")])
    image = glow(image, (1040, 600), 260, hex_rgb("#FFF1D6"), 0.75)
    draw = ImageDraw.Draw(image)
    draw.ellipse([980, 540, 1100, 660], fill=hex_rgb("#FFF4E2"))
    # Distant headlands.
    for i, (base, color) in enumerate([(600, "#D9A3A0"), (640, "#B98490")]):
        line = ridge(rng, W, base, 0.55, 40 - i * 10)
        line = [(x, y if x < 900 - i * 200 else max(y, base + (x - 900 + i * 200) * 0.4)) for x, y in line]
        fill_below(draw, line, H, hex_rgb(color))
    # Sea.
    sea = vertical_gradient((W, H - 680), [(0, "#7FA8C9"), (1, "#2D5B87")])
    image.paste(sea, (0, 680))
    draw = ImageDraw.Draw(image)
    for i in range(70):
        y = rng.uniform(690, H)
        x = rng.uniform(-100, W)
        length = rng.uniform(40, 220) * (0.4 + (y - 680) / 520)
        near_sun = abs(x - 1040) < 200 and y < 900
        draw.line([(x, y), (x + length, y)], fill=hex_rgb("#FFE6C7" if near_sun else "#A9C7DE"), width=2 + int((y - 680) / 180))
    # Foreground cliff on the left.
    line = ridge(rng, 760, 760, 0.6, 70)
    cliff = [(x, y - (760 - x) * 0.35) for x, y in line]
    # The cliff face slopes down into the sea on its right.
    draw.polygon(cliff + [(940, H), (0, H)], fill=hex_rgb("#4E3B4F"))
    grass = ridge(rng, 760, 0, 0.6, 14)
    draw.line([(x, cliff[i][1] + g[1]) for i, (x, g) in enumerate(zip([p[0] for p in cliff], grass))], fill=hex_rgb("#7D6A6E"), width=6)
    return image


def mountains():
    rng = random.Random(23)
    image = vertical_gradient((W, H), [(0, "#E4EEF6"), (0.5, "#BCD3E7"), (1, "#9DB7D4")])
    image = glow(image, (420, 300), 220, hex_rgb("#FFFFFF"), 0.6)
    draw = ImageDraw.Draw(image)
    layers = [
        (520, 0.55, 230, "#A7B9D6"),
        (640, 0.55, 170, "#8297BE"),
        (760, 0.58, 130, "#5F76A3"),
        (880, 0.6, 100, "#435A86"),
        (1000, 0.62, 70, "#2C3F66"),
    ]
    for index, (base, rough, amplitude, color) in enumerate(layers):
        line = ridge(rng, W, base, rough, amplitude)
        fill_below(draw, line, H, hex_rgb(color))
        if index == 0:
            # Snow on the highest peaks.
            peak = min(y for _, y in line)
            snow = [(x, y) for x, y in line]
            for i in range(1, len(snow) - 1):
                x, y = snow[i]
                if y < peak + 60:
                    draw.polygon([(x - 7, y + 2), (x + 7, y + 2), (x, y + 40 - (y - peak) * 0.5)], fill=hex_rgb("#F4F7FB"))
        # Mist between layers.
        mist = Image.new("L", image.size, 0)
        ImageDraw.Draw(mist).rectangle([0, base + 40, W, base + 120], fill=60)
        mist = mist.filter(ImageFilter.GaussianBlur(40))
        image = Image.composite(Image.new("RGB", image.size, hex_rgb("#E8EEF6")), image, mist)
        draw = ImageDraw.Draw(image)
    return image


def lake():
    rng = random.Random(37)
    image = vertical_gradient((W, H), [(0, "#EEF3E2"), (0.45, "#C8E0D0"), (0.62, "#A9CDBF"), (1, "#A9CDBF")])
    image = glow(image, (1200, 260), 180, hex_rgb("#FFF9E6"), 0.55)
    horizon = 700
    hills = Image.new("RGB", (W, horizon), (0, 0, 0))
    mask = Image.new("L", (W, horizon), 0)
    hill_draw = ImageDraw.Draw(hills)
    mask_draw = ImageDraw.Draw(mask)
    for base, amplitude, color in [(470, 120, "#86B49B"), (560, 80, "#5E9478"), (640, 50, "#3F7660")]:
        line = ridge(rng, W, base, 0.5, amplitude)
        fill_below(hill_draw, line, horizon, hex_rgb(color))
        fill_below(mask_draw, line, horizon, 255)
    # Pines along the shore.
    for _ in range(90):
        x = rng.uniform(0, W)
        size = rng.uniform(26, 70)
        bottom = horizon - rng.uniform(0, 30)
        color = hex_rgb(rng.choice(["#2F5E4B", "#264F40", "#376B55"]))
        hill_draw.polygon([(x, bottom - size * 2.2), (x - size * 0.45, bottom), (x + size * 0.45, bottom)], fill=color)
        mask_draw.polygon([(x, bottom - size * 2.2), (x - size * 0.45, bottom), (x + size * 0.45, bottom)], fill=255)
    image.paste(hills, (0, 0), mask)
    # Water with the mirrored shore.
    water = vertical_gradient((W, H - horizon), [(0, "#8DB9B4"), (1, "#3E6F78")])
    reflection = image.crop((0, 0, W, horizon)).transpose(Image.FLIP_TOP_BOTTOM).crop((0, 0, W, H - horizon))
    reflection = reflection.filter(ImageFilter.GaussianBlur(3))
    water = Image.blend(water, reflection, 0.45)
    image.paste(water, (0, horizon))
    draw = ImageDraw.Draw(image)
    for _ in range(80):
        y = rng.uniform(horizon + 8, H)
        x = rng.uniform(-50, W)
        draw.line([(x, y), (x + rng.uniform(30, 160), y)], fill=hex_rgb("#D6EAE3"), width=2)
    return image


def dunes():
    rng = random.Random(53)
    image = vertical_gradient((W, H), [(0, "#FCEBCB"), (0.4, "#F8C99A"), (0.6, "#F3AE7A"), (1, "#F3AE7A")])
    image = glow(image, (500, 420), 240, hex_rgb("#FFF3D8"), 0.7)
    draw = ImageDraw.Draw(image)
    draw.ellipse([420, 340, 580, 500], fill=hex_rgb("#FFF6E4"))
    colors = [("#E9A070", "#D3875A"), ("#DD8A5B", "#C06F45"), ("#C9744A", "#A55A36"), ("#B05F3B", "#8C4529")]
    for index, (light, dark) in enumerate(colors):
        base = 600 + index * 140
        crest = []
        phase = rng.uniform(0, math.tau)
        for i in range(201):
            x = W * i / 200
            y = base + math.sin(x / (380 - index * 40) + phase) * (60 + index * 10) + math.sin(x / 140 + phase * 2) * 12
            crest.append((x, y))
        fill_below(draw, crest, H, hex_rgb(light))
        # Shadowed lee side: a band under each crest on its falling slopes.
        for i in range(len(crest) - 1):
            (x1, y1), (x2, y2) = crest[i], crest[i + 1]
            if y2 > y1:
                draw.polygon([(x1, y1), (x2, y2), (x2, y2 + 90), (x1, y1 + 90)], fill=hex_rgb(dark))
        # Wind ripples.
        for _ in range(14):
            x = rng.uniform(0, W)
            y = base + rng.uniform(60, 130)
            draw.arc([x, y, x + rng.uniform(80, 200), y + 26], 200, 340, fill=hex_rgb(dark), width=2)
    return image


def album_coastline():
    size = 1200
    rng = random.Random(71)
    image = vertical_gradient((size, size), [(0, "#0F4C5C"), (1, "#0A2F3D")])
    draw = ImageDraw.Draw(image)
    center = (size / 2, size * 0.58)
    for i, color in enumerate(["#F6BD60", "#F28482", "#F5CAC3", "#84A59D", "#F6BD60", "#F28482"]):
        radius = 420 - i * 62
        draw.ellipse([center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius], fill=hex_rgb(color))
    # Waves across the lower half.
    for row in range(9):
        y0 = size * 0.62 + row * 52
        color = hex_rgb("#0F4C5C" if row % 2 == 0 else "#167A8B")
        points = [(x, y0 + math.sin(x / 60 + row) * 14) for x in range(0, size + 20, 20)]
        draw.polygon(points + [(size, size), (0, size)], fill=color)
    for _ in range(40):
        x, y = rng.uniform(0, size), rng.uniform(0, size * 0.3)
        draw.ellipse([x, y, x + 4, y + 4], fill=hex_rgb("#F5CAC3"))
    return image


def album_night_train():
    size = 1200
    rng = random.Random(89)
    image = vertical_gradient((size, size), [(0, "#0B1026"), (0.6, "#2B2F6B"), (1, "#5B3F7A")])
    draw = ImageDraw.Draw(image)
    for _ in range(220):
        x, y = rng.uniform(0, size), rng.uniform(0, size * 0.6)
        r = rng.choice([1, 1, 2, 3])
        draw.ellipse([x, y, x + r, y + r], fill=hex_rgb("#F2F0FF"))
    image = glow(image, (880, 260), 120, hex_rgb("#FFF2C9"), 0.5)
    draw = ImageDraw.Draw(image)
    draw.ellipse([820, 200, 940, 320], fill=hex_rgb("#FFF2C9"))
    line = ridge(rng, size, 720, 0.55, 90)
    fill_below(draw, line, size, hex_rgb("#1A1840"))
    # Rails running to a vanishing point.
    vanish = (size * 0.5, 760)
    for x in (-200, size + 200):
        draw.line([vanish, (x, size)], fill=hex_rgb("#C9B8FF"), width=6)
    y = 780
    gap = 8
    while y < size:
        t = (y - vanish[1]) / (size - vanish[1])
        half = lerp(0, size / 2 + 200, t)
        draw.line([(vanish[0] - half, y), (vanish[0] + half, y)], fill=hex_rgb("#7E6BC4"), width=max(2, int(10 * t)))
        gap *= 1.35
        y += gap
    return image


def profile_banner():
    rng = random.Random(97)
    width, height = 1600, 1000
    image = vertical_gradient((width, height), [(0, "#C9D6FF"), (0.5, "#E2C6F0"), (1, "#F9D8C4")])
    draw = ImageDraw.Draw(image)
    # Topographic contour lines around a few summits.
    for cx, cy, rings in [(420, 380, 12), (1220, 560, 10), (900, 120, 7)]:
        for ring in range(rings):
            radius = 40 + ring * 34
            points = []
            for i in range(73):
                angle = math.tau * i / 72
                wobble = 1 + 0.12 * math.sin(angle * 3 + ring * 0.7 + cx) + 0.05 * math.sin(angle * 7 + cy)
                points.append((cx + math.cos(angle) * radius * wobble * 1.3, cy + math.sin(angle) * radius * wobble))
            draw.line(points, fill=hex_rgb("#FFFFFF"), width=3)
    for _ in range(18):
        x, y = rng.uniform(0, width), rng.uniform(0, height)
        draw.ellipse([x - 5, y - 5, x + 5, y + 5], outline=hex_rgb("#7C6FB0"), width=3)
    return image


def app_icon():
    size = 1024
    image = vertical_gradient((size, size), [(0, "#FFD6A5"), (0.55, "#FF9F80"), (1, "#7A5BA6")])
    image = glow(image, (size * 0.66, size * 0.36), 150, hex_rgb("#FFF4DC"), 0.8)
    draw = ImageDraw.Draw(image)
    draw.ellipse([size * 0.58, size * 0.28, size * 0.74, size * 0.44], fill=hex_rgb("#FFF7E8"))
    draw.polygon([(0, size * 0.82), (size * 0.34, size * 0.42), (size * 0.62, size * 0.86)], fill=hex_rgb("#4B3A78"))
    draw.polygon([(size * 0.34, size * 0.42), (size * 0.27, size * 0.51), (size * 0.33, size * 0.49), (size * 0.38, size * 0.53), (size * 0.42, size * 0.5)], fill=hex_rgb("#F4ECFF"))
    draw.polygon([(size * 0.3, size), (size * 0.72, size * 0.5), (size, size * 0.8), (size, size)], fill=hex_rgb("#33285A"))
    draw.rectangle([0, size * 0.86, size, size], fill=hex_rgb("#33285A"))
    return image


def save_imageset(catalog, name, image, quality=86):
    folder = os.path.join(catalog, f"{name}.imageset")
    os.makedirs(folder, exist_ok=True)
    filename = f"{name}.jpg"
    image.convert("RGB").save(os.path.join(folder, filename), quality=quality, optimize=True, progressive=True)
    contents = {"images": [{"filename": filename, "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}
    with open(os.path.join(folder, "Contents.json"), "w") as file:
        json.dump(contents, file, indent=2)
        file.write("\n")


def main():
    catalog = sys.argv[1] if len(sys.argv) > 1 else "Example/App/Assets.xcassets"
    save_imageset(catalog, "aurelia-coast", coast())
    save_imageset(catalog, "mount-velan", mountains())
    save_imageset(catalog, "lake-sorrel", lake())
    save_imageset(catalog, "kestrel-dunes", dunes())
    save_imageset(catalog, "album-coastline-tapes", album_coastline())
    save_imageset(catalog, "album-night-train", album_night_train())
    save_imageset(catalog, "profile-banner", profile_banner())
    icon_folder = os.path.join(catalog, "AppIcon.appiconset")
    os.makedirs(icon_folder, exist_ok=True)
    app_icon().save(os.path.join(icon_folder, "AppIcon.png"), optimize=True)


if __name__ == "__main__":
    main()
