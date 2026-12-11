"""Build the same-camera contact board and audit build assets against the local SWF."""

import csv
import hashlib
import io
import json
from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile
import zlib

from PIL import Image, ImageDraw, ImageFont, ImageChops


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build/creature-review"
FRAMES = OUTPUT / "battle-force-frames"
STAMPS = (-12, -4, 0, 4, 12, 24, 40, 54)
ROW_NAMES = (("bite", "撕咬 · 原版"), ("kick", "普通蹬腿 · 原版"), ("scratch", "抓挠 · 重绘"),
             ("beak", "A07 啄击 · 重绘"), ("sweep", "A05 摆尾 · 重绘"), ("block", "抓挠 · 完全格挡"))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_payloads(swf):
    body = zlib.decompress(swf[8:]) if swf[:3] == b"CWS" else swf[8:]
    offset = (5 + 4 * (body[0] >> 3) + 7) // 8 + 4
    while offset < len(body):
        header = int.from_bytes(body[offset:offset + 2], "little")
        offset += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = int.from_bytes(body[offset:offset + 4], "little")
            offset += 4
        entry = body[offset:offset + length]
        offset += length
        if tag in (36, 87):
            yield int.from_bytes(entry[:2], "little"), (tag, entry[6:] if tag == 87 else entry[2:])


def write_upstream():
    source = ROOT.parent / "Mutant Fighting Cup 2"
    swf = (source / "index.swf").read_bytes()
    payloads = dict(read_payloads(swf))
    inventory = {asset["id"]: asset for asset in json.loads(
        (source / "MFC2-art-and-script-inventory.json").read_text(encoding="utf-8-sig"))["assets"]}
    library = zipfile.ZipFile(io.BytesIO(payloads[156][1]))
    flump = json.loads(library.read("library.json"))
    timelines = [movie for movie in flump["movies"] if movie["id"] in ("efx_teeth_03", "efx_leg_02")]
    live_symbols = {key["ref"] for movie in timelines for layer in movie["layers"]
                    for key in layer["keyframes"] if "ref" in key}
    atlas_entries = {atlas["file"]: [texture for texture in atlas["textures"]
                                       if texture["symbol"] in live_symbols]
                     for atlas in flump["textureGroups"][0]["atlases"]}
    info = {}
    for resource in (156, 100, 101, 102, 103, 120, 121, 122, 168, 151, 149, 177, 161, 47, 48, 203):
        tag, data = payloads[resource]
        metadata = {"tag": tag, "symbols": inventory[resource]["names"], "payload_sha256": digest(data)}
        if data.startswith(b"<"):
            root = ET.fromstring(data)
            metadata["emitter"] = {child.tag: child.attrib for child in root
                                   if child.tag.lower() in {"texture", "particlelifespan", "particlelifespanvariance",
                                                            "maxparticles", "startparticlesize", "finishparticlesize"}}
        info[resource] = metadata
    audit = {"source": "../Mutant Fighting Cup 2/index.swf", "swf_sha256": digest(swf),
             "flump_fps": flump["frameRate"], "embedded_files": library.namelist(),
             "runtime_assets": info, "atlas_rectangles": atlas_entries, "flump_timelines": timelines}
    (OUTPUT / "battle-force-upstream.json").write_text(json.dumps(audit, indent=2), encoding="utf-8")


def measure():
    sheets = (
        ("bite", "bite/teeth_03.png", 4, 4, 16, 5),
        ("kick", "kick/leg_02_impact.png", 5, 5, 25, 7),
        ("scratch", "contact/canine_scratch.png", 5, 5, 23, 3),
        ("beak", "contact/beak_peck.png", 5, 4, 19, 3),
        ("sweep", "contact/rudder_sweep.png", 5, 5, 25, 3),
    )
    with (OUTPUT / "battle-force-frame-metrics.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("sequence", "frame_0_based", "milliseconds_from_contact", "cell_width", "cell_height",
                         "pixels_alpha_ge_16", "white_core_pixels", "coverage_width", "coverage_height"))
        for name, path, columns, rows, count, contact in sheets:
            image = Image.open(ROOT / "assets/effects" / path).convert("RGBA")
            w, h = image.width // columns, image.height // rows
            for number in range(count):
                x, y = number % columns * w, number // columns * h
                red, green, blue, alpha = image.crop((x, y, x + w, y + h)).split()
                visible = alpha.point(lambda value: 255 if value >= 16 else 0)
                core = ImageChops.darker(ImageChops.darker(red, green), blue).point(
                    lambda value: 255 if value >= 230 else 0)
                core = ImageChops.darker(core, alpha.point(lambda value: 255 if value >= 170 else 0))
                left, top, right, bottom = visible.getbbox() or (0, 0, 0, 0)
                writer.writerow((name, number, round((number - contact) * 1000 / 30), w, h,
                                 visible.histogram()[255], core.histogram()[255], right - left, bottom - top))


def build_board():
    fonts = ROOT / "assets/ui/fonts"
    heading = lambda size: ImageFont.truetype(str(fonts / "NotoSansSC-UIHeading.ttf"), size)
    title, label, note = heading(38), heading(25), heading(20)
    width, height, margin, gap = 512, 288, 30, 10
    canvas = Image.new("RGB", (2 * margin + len(STAMPS) * (width + gap) - gap,
                               165 + len(ROW_NAMES) * (height + 49)), "#142632")
    draw = ImageDraw.Draw(canvas)
    draw.text((margin, 20), "枯河床 · 五招命中时间轴", font=title, fill="#eaf7fb")
    draw.text((margin, 76), "Godot 实录  /  同一对手、镜头与画幅  /  以防守方首次出现受击反馈为 0 ms",
              font=note, fill="#c3ddd9")
    phases = ("起势", "接触前", "命中", "主冲击", "次级余波", "拖影与碎粒", "消散", "收招")
    for index, (sample, phase) in enumerate(zip(STAMPS, phases)):
        stamp = round(sample * 1000 / 60)
        draw.text((margin + index * (width + gap), 120), f"{phase}  {stamp:+d} ms",
                  font=label, fill="#a8e2df" if sample != 0 else "#ffffff")
    for row, (key, name) in enumerate(ROW_NAMES):
        y = 151 + row * (height + 49)
        draw.text((margin, y), name, font=label, fill="#e6f3ef")
        for index, sample in enumerate(STAMPS):
            x = margin + index * (width + gap)
            cell_y = y + 37
            frame = Image.open(FRAMES / f"{key}_{sample:+03d}.png").convert("RGB")
            canvas.paste(frame, (x, cell_y))
            if sample == 0:
                draw.rectangle((x, cell_y, x + width - 1, cell_y + height - 1), outline="#a8e2df", width=3)
    canvas.save(OUTPUT / "battle-force-five-moves.png", optimize=True)


if __name__ == "__main__":
    write_upstream()
    measure()
    build_board()
