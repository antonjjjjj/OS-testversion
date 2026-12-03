#!/usr/bin/env python3
"""Ritar bilderna till uppstartsskärmen (Plymouth) och inloggningsbakgrunden.

Kräver rsvg-convert (paketet librsvg2-tools / librsvg2-bin) för att göra PNG.
Kör:  python3 tools/generera_uppstart.py
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROT = Path(__file__).resolve().parent.parent / "system_files" / "usr" / "share"
PLYMOUTH = ROT / "plymouth" / "themes" / "kula"
INLOGG = ROT / "wallpapers" / "KulaInloggning" / "contents" / "images"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generera_tema import startikon  # noqa: E402  (Trio-loggan)


def trio_inre() -> str:
    """Trio-loggans innehåll utan yttre <svg>-tagg, för att kunna placeras i andra bilder."""
    s = startikon()
    return s[s.index(">", s.index("<svg")) + 1 : s.rindex("</svg>")]


def png(svg: str, ut: Path, bredd: int | None = None) -> None:
    ut.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False, encoding="utf-8") as f:
        f.write(svg)
    kommando = ["rsvg-convert", f.name, "-o", str(ut)]
    if bredd:
        kommando[1:1] = ["-w", str(bredd)]
    subprocess.run(kommando, check=True)
    Path(f.name).unlink()
    print("skrev", ut.relative_to(ROT.parent.parent))


def logga_med_namn(bredd: int = 420) -> str:
    """Trio + "Kula OS" i vitt, för svart eller blå bakgrund."""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{bredd}" height="250" viewBox="0 0 420 250">
  <g transform="translate(130,0) scale(2.5)">{trio_inre()}</g>
  <text x="210" y="222" text-anchor="middle" font-family="DejaVu Sans" font-size="52" font-weight="bold" fill="#FFFFFF">Kula<tspan font-weight="normal" fill="#8CC4FF" dx="12">OS</tspan></text>
</svg>"""


def forlopp(steg: int, antal: int) -> str:
    """En bildruta av förloppsraden: tre blå block som glider genom en rundad ram."""
    B, H = 180, 22
    inre = B - 8
    blockbredd, mellan = 12, 3
    grupp = 3 * blockbredd + 2 * mellan
    x0 = -grupp + (inre + grupp) * steg / antal
    block = "".join(
        f'<rect x="{4 + x0 + i * (blockbredd + mellan):.1f}" y="5" width="{blockbredd}" height="{H - 10}" rx="2" fill="url(#b)"/>'
        for i in range(3)
    )
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{B}" height="{H}" viewBox="0 0 {B} {H}">
  <defs>
    <linearGradient id="b" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#B9DCFF"/><stop offset="0.45" stop-color="#3C8CF3"/><stop offset="1" stop-color="#1747B8"/>
    </linearGradient>
    <clipPath id="k"><rect x="3" y="3" width="{B - 6}" height="{H - 6}" rx="4"/></clipPath>
  </defs>
  <rect x="1" y="1" width="{B - 2}" height="{H - 2}" rx="6" fill="#000000" stroke="#B4B4B4" stroke-width="2"/>
  <g clip-path="url(#k)">{block}</g>
</svg>"""


def plymouth() -> None:
    png(logga_med_namn(), PLYMOUTH / "watermark.png")
    antal = 36
    for i in range(antal):
        png(forlopp(i, antal), PLYMOUTH / f"throbber-{i + 1:04d}.png")


def inloggning(b: int, h: int) -> str:
    """Inloggnings-/låsskärmsbakgrund i välkomststil.

    Ritas i skärmens eget format så att banden aldrig beskärs, och med stora,
    enkla former eftersom Plasma gör bakgrunden suddig när inloggningsrutan visas.
    """
    H = 1080
    W = round(H * b / h)
    band = 0.10 * H
    lx = W * 0.22            # loggans mitt i x-led
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{b}" height="{h}" viewBox="0 0 {W} {H}">
  <defs>
    <linearGradient id="mitt" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#5A86E0"/><stop offset="1" stop-color="#3F68CC"/>
    </linearGradient>
    <radialGradient id="sken" cx="{lx / W:.3f}" cy="0.42" r="0.5">
      <stop offset="0" stop-color="#A9CCFF" stop-opacity="0.8"/><stop offset="1" stop-color="#A9CCFF" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="linjeV" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.3" stop-color="#FFFFFF"/>
      <stop offset="0.7" stop-color="#FFFFFF"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="linjeO" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#F59A1B" stop-opacity="0"/><stop offset="0.3" stop-color="#F59A1B"/>
      <stop offset="0.7" stop-color="#F59A1B"/><stop offset="1" stop-color="#F59A1B" stop-opacity="0"/>
    </linearGradient>
  </defs>
  <rect width="{W}" height="{H}" fill="url(#mitt)"/>
  <rect width="{W}" height="{H}" fill="url(#sken)"/>
  <rect width="{W}" height="{band}" fill="#0B2F96"/>
  <rect y="{band}" width="{W}" height="5" fill="url(#linjeV)"/>
  <rect y="{H - band}" width="{W}" height="{band}" fill="#0B2F96"/>
  <rect y="{H - band - 5}" width="{W}" height="5" fill="url(#linjeO)"/>
  <g transform="translate({lx - 136},{250}) scale(4.25)">{trio_inre()}</g>
  <text x="{lx}" y="{640}" text-anchor="middle" font-family="DejaVu Sans" font-size="84" font-weight="bold" fill="#FFFFFF">Kula<tspan font-weight="normal" fill="#E2EEFF" dx="16">OS</tspan></text>
</svg>"""


def inloggningsbakgrund() -> None:
    # Flera format så att Plasma väljer det som passar skärmen bäst
    for b, h in [(1920, 1080), (1920, 1200), (2560, 1080), (3440, 1440), (2560, 1600), (3840, 2160)]:
        png(inloggning(b, h), INLOGG / f"{b}x{h}.png")


if __name__ == "__main__":
    if not shutil.which("rsvg-convert"):
        sys.exit("rsvg-convert saknas – installera librsvg2-tools först.")
    plymouth()
    inloggningsbakgrund()
