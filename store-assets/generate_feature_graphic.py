#!/usr/bin/env python3
"""Generate Google Play feature graphic for Providrr (1024x500)."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

WIDTH, HEIGHT = 1024, 500
OUT = Path(__file__).resolve().parent / "providrr-feature-graphic.png"

# Panun Kaergar brand palette
BG_TOP = (32, 32, 72)       # #202048
BG_BOTTOM = (27, 27, 61)    # #1b1b3d
ACCENT = (232, 184, 24)     # #e8b818
WHITE = (255, 255, 255)
MUTED = (184, 184, 196)     # #b8b8c4
SUBTLE = (219, 219, 226)    # #dbdbe2
CIRCLE_1 = (77, 77, 109)    # #4d4d6d
CIRCLE_2 = (112, 112, 138)  # #70708a
ICON_BG = (37, 39, 77)      # #25274D


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = [
        "/System/Library/Fonts/SFNSDisplay-Bold.otf" if bold else "/System/Library/Fonts/SFNSDisplay-Regular.otf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/Library/Fonts/Arial Bold.ttf" if bold else "/Library/Fonts/Arial.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ]
    for path in candidates:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def vertical_gradient(size: tuple[int, int], top: tuple, bottom: tuple) -> Image.Image:
    w, h = size
    base = Image.new("RGB", size, top)
    draw = ImageDraw.Draw(base)
    for y in range(h):
        t = y / max(h - 1, 1)
        color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        draw.line([(0, y), (w, y)], fill=color)
    return base


def draw_circle_alpha(canvas: Image.Image, center: tuple, radius: int, color: tuple, alpha: float) -> None:
    overlay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    rgba = (*color, int(255 * alpha))
    draw.ellipse(
        (center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius),
        fill=rgba,
    )
    canvas.paste(Image.alpha_composite(canvas.convert("RGBA"), overlay).convert("RGB"))


def main() -> None:
    img = vertical_gradient((WIDTH, HEIGHT), BG_TOP, BG_BOTTOM).convert("RGBA")
    draw_circle_alpha(img, (920, 90), 180, CIRCLE_1, 0.45)
    draw_circle_alpha(img, (160, 420), 130, CIRCLE_2, 0.30)
    draw_circle_alpha(img, (780, 380), 90, CIRCLE_1, 0.22)

    draw = ImageDraw.Draw(img)

    # App icon block
    icon_size = 96
    icon_x, icon_y = 72, 152
    radius = 22
    draw.rounded_rectangle(
        (icon_x, icon_y, icon_x + icon_size, icon_y + icon_size),
        radius=radius,
        fill=ICON_BG,
    )
    draw.rounded_rectangle(
        (icon_x, icon_y, icon_x + icon_size, icon_y + icon_size),
        radius=radius,
        outline=ACCENT,
        width=3,
    )
    icon_font = load_font(42, bold=True)
    bbox = draw.textbbox((0, 0), "P", font=icon_font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    draw.text(
        (icon_x + (icon_size - tw) // 2 - bbox[0], icon_y + (icon_size - th) // 2 - bbox[1]),
        "P",
        fill=WHITE,
        font=icon_font,
    )

    # Accent line
    draw.rounded_rectangle((72, 268, 132, 274), radius=3, fill=ACCENT)

    # Title
    title_font = load_font(72, bold=True)
    draw.text((72, 88), "Providrr", fill=WHITE, font=title_font)

    # Tagline
    tag_font = load_font(30, bold=True)
    draw.text((72, 292), "Partner app for home services", fill=ACCENT, font=tag_font)

    # Features
    body_font = load_font(22)
    draw.text(
        (72, 348),
        "Manage bookings  ·  Track earnings  ·  Grow your business",
        fill=SUBTLE,
        font=body_font,
    )

    # Brand footer
    footer_font = load_font(20)
    draw.text((72, 430), "Panun Kaergar", fill=MUTED, font=footer_font)

    # Right-side decorative phone mockup
    phone_x, phone_y = 700, 72
    phone_w, phone_h = 250, 360
    draw.rounded_rectangle(
        (phone_x, phone_y, phone_x + phone_w, phone_y + phone_h),
        radius=28,
        fill=(26, 28, 58),
        outline=(90, 92, 130),
        width=2,
    )
    draw.rounded_rectangle(
        (phone_x + 18, phone_y + 42, phone_x + phone_w - 18, phone_y + phone_h - 28),
        radius=12,
        fill=(18, 20, 44),
    )
    # Status cards inside mockup
    card_y = phone_y + 58
    for i, (label, color) in enumerate([
        ("New booking", ACCENT),
        ("Today's schedule", (245, 143, 42)),
        ("Earnings", (62, 181, 130)),
    ]):
        cy = card_y + i * 78
        draw.rounded_rectangle(
            (phone_x + 30, cy, phone_x + phone_w - 30, cy + 58),
            radius=10,
            fill=(32, 34, 70),
        )
        draw.rounded_rectangle(
            (phone_x + 30, cy, phone_x + 38, cy + 58),
            radius=4,
            fill=color,
        )
        small = load_font(16, bold=True)
        draw.text((phone_x + 48, cy + 18), label, fill=WHITE, font=small)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(OUT, "PNG", optimize=True)
    size_kb = OUT.stat().st_size / 1024
    print(f"Saved {OUT} ({WIDTH}x{HEIGHT}, {size_kb:.1f} KB)")


if __name__ == "__main__":
    main()
