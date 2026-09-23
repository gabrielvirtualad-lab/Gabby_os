"""Render the end caption plate (drawtext is not in the bundled ffmpeg build)."""
from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def spaced(draw, xy, text, font, fill, spacing, anchor="mm"):
    """Draw uppercase text with manual letter-spacing (Pillow has no tracking)."""
    widths = [draw.textlength(c, font=font) for c in text]
    total = sum(widths) + spacing * (len(text) - 1)
    x, y = xy[0] - total / 2, xy[1]
    for c, w in zip(text, widths):
        draw.text((x, y), c, font=font, fill=fill, anchor="ma")
        x += w + spacing
    return total


def main():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    y = int(H * 0.665)
    f_main = ImageFont.truetype(FONT, 66)
    f_sub = ImageFont.truetype(FONT, 40)

    # soft dark scrim so the caption reads over the bright sunrise
    scrim = Image.new("RGBA", (W, 420), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    for i in range(420):
        a = int(105 * (1 - abs(i - 210) / 210))
        sd.line([(0, i), (W, i)], fill=(0, 0, 0, a))
    img.paste(scrim, (0, y - 190), scrim)

    # drop shadow pass, then the crisp white pass
    for line, font, spacing, dy in (("BECOME IMPOSSIBLE", f_main, 7, -42),
                                    ("TO IGNORE", f_main, 7, 46)):
        spaced(d, (W // 2 + 5, y + dy + 6), line, font, (0, 0, 0, 190), spacing)
    for line, font, spacing, dy in (("BECOME IMPOSSIBLE", f_main, 7, -42),
                                    ("TO IGNORE", f_main, 7, 46)):
        spaced(d, (W // 2, y + dy), line, font, (255, 255, 255, 255), spacing)

    # gold rule + subline, echoing the Gabby OS accent colour
    d.rectangle([W // 2 - 60, y + 128, W // 2 + 60, y + 133], fill=(245, 197, 66, 255))
    spaced(d, (W // 2 + 4, y + 186), "GABBY OS", f_sub, (0, 0, 0, 160), 16)
    spaced(d, (W // 2, y + 182), "GABBY OS", f_sub, (245, 197, 66, 255), 16)

    img.save("/home/user/Gabby_os/shorts/assets/caption.png")
    print("caption.png written")


if __name__ == "__main__":
    main()
