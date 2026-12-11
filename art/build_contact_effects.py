"""Draw the three transparent contact atlases at 30 fps."""

from math import cos, pi, sin, tau
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


OUTPUT = Path(__file__).resolve().parents[1] / "assets/effects/contact"
WIDTH, HEIGHT = 480, 336
SUPERSAMPLE = 2
COLUMNS = 5
CONTACT_FRAME = 3
ICE = (132, 218, 255)
BLUE = (49, 143, 245)
WHITE = (241, 253, 255)
RED = (239, 48, 80)
BLUSH = (255, 167, 187)


def ease(value):
    value = max(0.0, min(value, 1.0))
    return value * value * (3.0 - 2.0 * value)


def mix(a, b, amount):
    return a + (b - a) * amount


def bezier(points, amount):
    a, b, c, d = points
    base = 1.0 - amount
    return tuple(base**3 * a[i] + 3 * base**2 * amount * b[i]
                 + 3 * base * amount**2 * c[i] + amount**3 * d[i] for i in range(2))


class Frame:
    def __init__(self):
        size = WIDTH * SUPERSAMPLE, HEIGHT * SUPERSAMPLE
        self.glow = Image.new("RGBA", size)
        self.paint = Image.new("RGBA", size)

    def polygon(self, vertices, color, opacity, halo=False):
        layer = self.glow if halo else self.paint
        ImageDraw.Draw(layer).polygon(
            [((WIDTH / 2 + x) * SUPERSAMPLE, (HEIGHT / 2 + y) * SUPERSAMPLE)
             for x, y in vertices], (*color, round(255 * max(0, min(opacity, 1)))))

    def ribbon(self, curve, start, end, radius, color, opacity, halo=False):
        if end <= start or opacity <= 0.01:
            return
        left, right = [], []
        for index in range(33):
            phase = index / 32
            t = mix(start, end, phase)
            x, y = bezier(curve, t)
            nx, ny = bezier(curve, t + 0.001)
            dx, dy = nx - x, ny - y
            length = max((dx * dx + dy * dy) ** 0.5, 0.001)
            width = max(0, sin(pi * phase)) ** 0.80 * radius * mix(0.65, 1.25, phase)
            ox, oy = -dy * width / length, dx * width / length
            left.append((x + ox, y + oy))
            right.append((x - ox, y - oy))
        self.polygon(left + right[::-1], color, opacity, halo)

    def shard(self, tip, angle, length, width, color, opacity):
        x, y = tip
        dx, dy = cos(angle), sin(angle)
        self.polygon([(x - dx * length, y - dy * length),
                      (x - dx * length * 0.3 - dy * width, y - dy * length * 0.3 + dx * width),
                      (x, y),
                      (x - dx * length * 0.32 + dy * width, y - dy * length * 0.32 - dx * width)],
                     color, opacity)

    def flash(self, size, opacity, at=(0, 0)):
        if opacity <= 0.02:
            return
        points = [(cos(i * pi / 4) * size * (1.5 if i % 2 == 0 else 0.24),
                   sin(i * pi / 4) * size * (0.85 if i % 2 == 0 else 0.24))
                  for i in range(8)]
        self.polygon([(x + at[0], y + at[1]) for x, y in points], ICE, opacity * 0.9, True)
        self.polygon([(x * 0.65 + at[0], y * 0.65 + at[1]) for x, y in points], WHITE, opacity)

    def wave(self, angle, sweep, radii, width, color, opacity, center=(0, 0)):
        outside, inside = [], []
        for i in range(45):
            phase = i / 44
            current = angle + sweep * phase
            x, y = cos(current), sin(current)
            taper = sin(pi * phase) ** 0.65 * width
            outside.append((center[0] + x * (radii[0] + taper), center[1] + y * (radii[1] + taper)))
            inside.append((center[0] + x * (radii[0] - taper), center[1] + y * (radii[1] - taper)))
        self.polygon(outside + inside[::-1], color, opacity)

    def image(self):
        merged = Image.alpha_composite(self.glow.filter(ImageFilter.GaussianBlur(4 * SUPERSAMPLE)), self.paint)
        return merged.resize((WIDTH, HEIGHT), Image.Resampling.LANCZOS)


def scratch(frame, t):
    if t < 0:
        charge = ease((t + 0.13) / 0.13)
        for offset in (0, 16, 34):
            curve = ((-192, -112 + offset), (-151, -117 + offset), (-96, -72 + offset), (-52, -43 + offset))
            frame.ribbon(curve, 0.02, 0.45 + 0.55 * charge, 5.4, RED, 0.38 * charge)
            frame.ribbon(curve, 0.12, 0.45 + 0.55 * charge, 1.8, BLUSH, 0.48 * charge)
        return
    life = 1.0 - ease((t - 0.12) / 0.35)
    punch = 1.0 - ease(t / 0.14)
    expand = 0.89 + 0.20 * ease(t / 0.13)
    lanes = [
        ((-211, -117), (-123, -137), (52, 67), (143, 79)),
        ((-205, -79), (-119, -95), (64, 90), (164, 98)),
        ((-188, -45), (-97, -45), (67, 105), (179, 107)),
        ((-151, 78), (-54, 103), (57, -88), (153, -109)),
        ((-123, 102), (-37, 111), (80, -56), (170, -78)),
    ]
    veil = ((-171, 20), (-129, 158), (47, 105), (190, -85))
    frame.ribbon(veil, 0.06 + 0.34 * ease(t / 0.44), 0.76 + 0.24 * ease(t / 0.16),
                 27, BLUE, life * 0.77, True)
    frame.ribbon(veil, 0.09, 0.76 + 0.22 * ease(t / 0.16), 12, BLUE, life * 0.55)
    frame.ribbon(veil, 0.15, 0.76 + 0.23 * ease(t / 0.16), 5.2, ICE, life * 0.79)
    for index, curve in enumerate(lanes):
        curve = tuple((x * expand, y * expand) for x, y in curve)
        travel = max(0, t - index * 0.011)
        start = 0.03 + 0.63 * ease((travel - 0.08) / 0.32)
        end = 0.74 + 0.26 * ease(travel / 0.09)
        strength = life * (1.0 if index < 3 else 0.76 + punch * 0.24)
        frame.ribbon(curve, start, end, 24, RED, strength * 0.84, True)
        frame.ribbon(curve, start, end, 15, RED, strength * 0.88)
        frame.ribbon(curve, mix(start, end, 0.13), end, 8.4, BLUSH, strength)
        frame.ribbon(curve, mix(start, end, 0.31), end, 4.8, WHITE, strength * (0.76 + punch * 0.24))
    debris = 1.0 - ease((t - 0.18) / 0.46)
    for index in range(19):
        angle = index * 2.39996 - 0.55
        distance = 32 + index % 5 * 10 + t * (120 + index % 7 * 37)
        frame.shard((cos(angle) * distance, sin(angle) * distance * 0.72), angle,
                    15 + index % 5 * 5, 1.3 + index % 3 * 0.8,
                    (WHITE, ICE, BLUSH)[index % 3], debris * (0.50 + 0.17 * (index % 3)))
    frame.flash(65 - 22 * ease(t / 0.15), punch)
    frame.flash(27, punch * 0.70, (47, -26))


def peck(frame, t):
    if t < 0:
        charge = ease((t + 0.13) / 0.13)
        for offset in (-16, 12):
            line = ((-193, 28 + offset), (-146, 25 + offset), (-96, 16 + offset), (-31, 6 + offset))
            frame.ribbon(line, 0, 0.42 + 0.55 * charge, 3.2, ICE, charge * 0.69)
        return
    life = 1.0 - ease((t - 0.025) / 0.21)
    shock = (0.48 + 0.52 * ease(t / 0.095)) * (1.0 - ease((t - 0.15) / 0.29))
    extent = 119 + 74 * ease(t / 0.10)
    back = -204 + 131 * ease(t / 0.24)
    lance = ((back, 36), (back + 72, 24), (-8, -5), (extent, -24))
    frame.ribbon(lance, 0, 1, 37 * life, BLUE, life, True)
    frame.ribbon(lance, 0, 1, 22 * life, BLUE, life * 0.78)
    frame.ribbon(lance, 0.09, 1, 12 * life, ICE, life * 0.98)
    frame.ribbon(lance, 0.23, 1, 6.5 * life, WHITE, life)
    for offset in (-29, 23):
        fork = ((-153, 31 + offset), (-68, 28 + offset), (51, -12 + offset * 1.3), (163, -32 + offset * 1.5))
        frame.ribbon(fork, ease(t / 0.30) * 0.5, 1, 6, ICE, life * 0.82)
    reach = 35 + 176 * ease(t / 0.36)
    frame.wave(-1.25, 2.54, (reach, reach * 0.63), 5.2, ICE, shock * 0.80)
    frame.wave(-1.07, 2.36, (reach * 0.75, reach * 0.52), 3.0, WHITE, shock * 0.56)
    for index, angle in enumerate((-1.61, -1.17, -0.83, -0.48, -0.26, 0.04, 0.30, 0.65, 0.98, 1.26, 1.73)):
        distance = 33 + t * (245 + index % 4 * 84)
        frame.shard((cos(angle) * distance, sin(angle) * distance * 0.78), angle,
                    16 + index % 4 * 8, 1.9 + index % 2, WHITE if index % 2 else ICE, shock * 0.81)
    frame.flash(68, 1.0 - ease(t / 0.11))
    frame.flash(33, 0.84 * max(0.0, 1.0 - abs(t - 0.113) / 0.07), (66, -8))


def tail(frame, t):
    main = ((-217, -91), (-169, 157), (104, 146), (189, -105))
    if t < 0:
        charge = ease((t + 0.13) / 0.13)
        frame.ribbon(main, 0, 0.26 + 0.38 * charge, 10, BLUE, charge * 0.74, True)
        frame.ribbon(main, 0.03, 0.26 + 0.38 * charge, 3.6, ICE, charge * 0.81)
        return
    life = 1.0 - ease((t - 0.13) / 0.40)
    front = 0.86 + 0.14 * ease(t / 0.13)
    start = 0.02 + 0.57 * ease((t - 0.11) / 0.42)
    crest = ((-203, -58), (-133, 155), (108, 119), (179, -117))
    foam = ((-212, -26), (-117, 146), (76, 130), (157, -86))
    rebound = ((-157, 2), (-105, -138), (116, -140), (204, -24))
    halo = (0.66 + 0.34 * ease(t / 0.10)) * (1.0 - ease((t - 0.18) / 0.35))
    frame.ribbon(rebound, start, front, 19, BLUE, 0.49 * halo, True)
    frame.ribbon(rebound, start + 0.08, front, 7.0, ICE, 0.55 * halo)
    frame.ribbon(main, start, front, 42, BLUE, life * 0.91, True)
    frame.ribbon(main, start, front, 30, BLUE, life * 0.83)
    frame.ribbon(main, start + 0.028, front, 18, ICE, life * 0.93)
    frame.ribbon(crest, start, front, 8.0, WHITE, life * 0.95)
    frame.ribbon(foam, start * 0.79, front * 0.97, 4.2, ICE, life * 0.86)
    spray = 1.0 - ease((t - 0.22) / 0.42)
    for index in range(28):
        along = index / 30
        x, y = bezier(main, along * 0.78 + 0.12)
        angle = (along - 0.51) * -4.5 + ((index % 4) - 1.5) * 0.34
        drift = 9 + (72 + 27 * (index % 6)) * t
        position = x * 0.82 + cos(angle) * drift, y * 0.72 + sin(angle) * drift * 0.62
        frame.shard(position, angle, 11 + index % 6 * 7, 1.4 + index % 4 * 0.75,
                    (ICE, WHITE, BLUE)[index % 3], spray * (0.49 + index % 3 * 0.17))
    for index in range(7):
        angle = index * tau / 7
        extent = 35 + 126 * ease(t / 0.58)
        frame.wave(angle + (index % 3) * 0.15 + t * 0.9, 0.19, (extent + index * 8, extent * 0.57),
                   3.6, ICE, spray * 0.6, (19, 21))
    frame.flash(49 + 18 * ease(t / 0.14), 0.95 * (1.0 - ease(t / 0.16)), (32, -3))


def atlas(name, count, draw):
    rows = (count + COLUMNS - 1) // COLUMNS
    sheet = Image.new("RGBA", (COLUMNS * WIDTH, rows * HEIGHT))
    for index in range(count):
        frame = Frame()
        draw(frame, (index - CONTACT_FRAME) / 30)
        sheet.paste(frame.image(), (index % COLUMNS * WIDTH, index // COLUMNS * HEIGHT))
    sheet.save(OUTPUT / f"{name}.png", optimize=True)


if __name__ == "__main__":
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas("canine_scratch", 23, scratch)
    atlas("beak_peck", 19, peck)
    atlas("rudder_sweep", 25, tail)
