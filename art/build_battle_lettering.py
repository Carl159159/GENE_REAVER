"""Bake the battle HUD's stencilled bitmap lettering from Noto Sans SC."""
import argparse
import math
import string
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


def bake_damage_digits(atlas, glyphs, target):
    cell_width, line_height, advance = 53, 80, 46
    digits = Image.new("RGBA", (cell_width * 10, line_height))
    alpha = atlas.getchannel("A")
    entries = []
    for index in range(10):
        code = ord(str(index))
        entry = next(line for line in glyphs if line.startswith(f"char id={code} "))
        metrics = dict(field.split("=") for field in entry.split()[1:])
        x, y, width, height = (int(metrics[key]) for key in ("x", "y", "width", "height"))
        source = alpha.crop((x, y, x + width, y + height))
        source = source.resize((round(width * 1.57), round(height * 1.44)), Image.Resampling.LANCZOS)
        fill = Image.new("L", (cell_width, line_height))
        fill.paste(source, ((cell_width - source.width) // 2, 7))
        fill = fill.filter(ImageFilter.MaxFilter(3))
        outline = fill.filter(ImageFilter.MaxFilter(9))

        face = Image.new("RGBA", fill.size)
        face.paste((12, 18, 25, 255), (0, 3), outline)
        face.paste((24, 31, 37, 255), (0, 0), outline)
        face.paste((255, 255, 255, 255), (0, 0), fill)
        digits.paste(face, (index * cell_width, 0))
        entries.append(
            f"char id={code} x={index * cell_width} y=0 width={cell_width} height={line_height} "
            f"xoffset=-3 yoffset=0 xadvance={advance} page=0 chnl=15"
        )
    digits.save(target.with_suffix(".png"))
    target.with_suffix(".fnt").write_text(
        'info face="Reed Damage Digits" size=72 bold=1 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1\n'
        f"common lineHeight={line_height} base=64 scaleW={digits.width} scaleH={digits.height} pages=1 packed=0\n"
        f'page id=0 file="{target.name}.png"\nchars count=10\n' + "\n".join(entries) + "\n",
        encoding="ascii",
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("font", type=Path, help="Noto Sans SC variable font")
    font_path = parser.parse_args().font

    project = Path(__file__).resolve().parents[1]
    sources = ("app/wetland_trial_view.gd", "battle/wetland_trial.gd", "content/wetland_codex_catalog.gd")
    letters = set(string.printable[:95] + " ·，。！？：；（）《》「」—、＋−…")
    for source in sources:
        letters.update(letter for letter in (project / source).read_text(encoding="utf-8") if letter.isalnum())
    letters = sorted(letters)

    font = ImageFont.truetype(font_path, 51)
    font.set_variation_by_name("Bold")
    cell_width, line_height, baseline = 60, 64, 51
    columns = 17
    width, height = cell_width * columns, line_height * math.ceil(len(letters) / columns)
    atlas = Image.new("RGBA", (width, height))
    glyphs = []
    for index, letter in enumerate(letters):
        x = (index % columns) * cell_width
        y = (index // columns) * line_height
        mask = Image.new("L", (cell_width, line_height))
        draw = ImageDraw.Draw(mask)
        draw.text((3, baseline), letter, font=font, anchor="ls", fill=255)
        box = mask.getbbox()
        advance = round(font.getlength(letter) * 0.91) + 1
        if box is None:
            glyphs.append(f"char id={ord(letter)} x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance={advance} page=0 chnl=15")
            continue
        left, top, right, bottom = box
        if right - left > 12 and bottom - top > 17:
            # Small cuts and dry edges read like worn paint at headline size.
            mid = (top + bottom) // 2 + ord(letter) % 7 - 3
            draw.rectangle((left, mid, left + 3, mid + 1), fill=65)
            draw.rectangle((right - 5, mid + 8, right - 1, mid + 9), fill=95)
        glyph_width = max(1, round((right - left) * 0.91))
        alpha = mask.crop(box).resize((glyph_width, bottom - top), Image.Resampling.LANCZOS)
        stamp = Image.new("RGBA", alpha.size, (255, 255, 255, 0))
        stamp.putalpha(alpha)
        atlas.paste(stamp, (x, y))
        glyphs.append(
            f"char id={ord(letter)} x={x} y={y} width={glyph_width} height={bottom-top} "
            f"xoffset={round((left-3)*0.91)} yoffset={top} xadvance={advance} page=0 chnl=15"
        )

    target = project / "assets/ui/battle/reed_battle_lettering"
    atlas.save(target.with_suffix(".png"))
    target.with_suffix(".fnt").write_text(
        'info face="Reed Battle Lettering" size=51 bold=1 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1\n'
        f"common lineHeight={line_height} base={baseline} scaleW={width} scaleH={height} pages=1 packed=0\n"
        f'page id=0 file="{target.name}.png"\nchars count={len(glyphs)}\n' + "\n".join(glyphs) + "\n",
        encoding="ascii",
    )
    bake_damage_digits(atlas, glyphs, target.with_name("reed_damage_digits"))


if __name__ == "__main__":
    main()
