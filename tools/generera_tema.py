#!/usr/bin/env python3
"""Genererar all grafik för Klassisk OS-temat som SVG.

Ändra färgerna i FARGER och kör:  python3 tools/generera_tema.py
Allt skrivs till system_files/ så att det följer med nästa bygge.

All grafik är egenritad – inga filer från Windows används.
"""
from pathlib import Path

ROT = Path(__file__).resolve().parent.parent / "system_files" / "usr" / "share"

FARGER = {
    # Titelrad (aktivt fönster): ljus överkant -> mättad blå -> mörkare nederkant
    "titel_ljus": "#3D95FF",
    "titel_mitt": "#0058EE",
    "titel_mork": "#0041C2",
    "titel_kant": "#0831D9",
    # Titelrad (inaktivt fönster)
    "inaktiv_ljus": "#A6C4F5",
    "inaktiv_mitt": "#7A96DF",
    "inaktiv_mork": "#6A85D1",
    # Fönsterbakgrund (den klassiska beigea tonen)
    "fonster": "#ECE9D8",
    # Stängknappen
    "stang_ljus": "#F2A58B",
    "stang_mitt": "#E0482A",
    "stang_mork": "#B8301A",
    # Aktivitetsfält
    "falt_ljus": "#3C8CF3",
    "falt_mitt": "#245EDB",
    "falt_mork": "#1941A5",
    # Startknapp
    "start_ljus": "#6FC86B",
    "start_mitt": "#3C9A3A",
    "start_mork": "#2B7A2A",
}
F = FARGER


def skriv(sokvag: Path, innehall: str) -> None:
    sokvag.parent.mkdir(parents=True, exist_ok=True)
    sokvag.write_text(innehall.strip() + "\n", encoding="utf-8")
    print("skrev", sokvag.relative_to(ROT.parent.parent))


def gradient(gid: str, stopp: list[tuple[float, str]], vertikal: bool = True) -> str:
    x2, y2 = ("0", "1") if vertikal else ("1", "0")
    s = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stopp)
    return f'<linearGradient id="{gid}" x1="0" y1="0" x2="{x2}" y2="{y2}">{s}</linearGradient>'


# ---------------------------------------------------------------------------
# Fönsterram (Aurorae). Titelradens höjd = TitleEdgeTop + TitleHeight +
# TitleEdgeBottom i KlassiskBlarc = 4 + 22 + 4 = 30 px.
# ---------------------------------------------------------------------------
T = 30   # titelradens höjd
K = 8    # hörnbredd
B = 4    # ramtjocklek
M = 20   # mittbit


def ram(prefix: str, ljus: str, mitt: str, mork: str, x0: int) -> str:
    g = f"g-{prefix}"
    sidogrd = f"s-{prefix}"
    defs = gradient(g, [(0, ljus), (0.12, mitt), (0.85, mitt), (1, mork)])
    defs += gradient(sidogrd, [(0, mork), (0.5, mitt), (1, mork)], vertikal=False)
    y_mitt = T
    y_bot = T + M
    W = K + M + K
    d = []
    # Överkant med rundade hörn
    d.append(f'<path id="{prefix}-topleft" d="M{x0},{T} V8 Q{x0},0 {x0+8},0 H{x0+K} V{T} Z" fill="url(#{g})"/>')
    d.append(f'<rect id="{prefix}-top" x="{x0+K}" y="0" width="{M}" height="{T}" fill="url(#{g})"/>')
    d.append(f'<path id="{prefix}-topright" d="M{x0+K+M},{T} V0 H{x0+K+M} Q{x0+W},0 {x0+W},8 V{T} Z" fill="url(#{g})"/>')
    # Sidor
    d.append(f'<rect id="{prefix}-left" x="{x0+K-B}" y="{y_mitt}" width="{B}" height="{M}" fill="url(#{sidogrd})"/>')
    d.append(f'<rect id="{prefix}-center" x="{x0+K}" y="{y_mitt}" width="{M}" height="{M}" fill="{F["fonster"]}"/>')
    d.append(f'<rect id="{prefix}-right" x="{x0+K+M}" y="{y_mitt}" width="{B}" height="{M}" fill="url(#{sidogrd})"/>')
    # Nederkant
    d.append(f'<rect id="{prefix}-bottomleft" x="{x0+K-B}" y="{y_bot}" width="{B}" height="{B}" fill="{mork}"/>')
    d.append(f'<rect id="{prefix}-bottom" x="{x0+K}" y="{y_bot}" width="{M}" height="{B}" fill="{mork}"/>')
    d.append(f'<rect id="{prefix}-bottomright" x="{x0+K+M}" y="{y_bot}" width="{B}" height="{B}" fill="{mork}"/>')
    return defs, "\n  ".join(d)


def dekoration() -> str:
    defs_a, aktiv = ram("decoration", F["titel_ljus"], F["titel_mitt"], F["titel_mork"], 0)
    defs_i, inaktiv = ram("decoration-inactive", F["inaktiv_ljus"], F["inaktiv_mitt"], F["inaktiv_mork"], 60)
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="60" viewBox="0 0 120 60">
  <defs>{defs_a}{defs_i}</defs>
  {aktiv}
  {inaktiv}
</svg>"""


def knapp(symbol: str, ljus: str, mitt: str, mork: str) -> str:
    """En knapp med fyra lägen: active, hover, pressed, inactive (+ deactivated)."""
    lagen = [
        ("active", ljus, mitt, 1.0),
        ("hover", "#FFFFFF", ljus, 1.0),
        ("pressed", mork, mork, 1.0),
        ("inactive", F["inaktiv_ljus"], F["inaktiv_mitt"], 0.9),
        ("deactivated", F["inaktiv_ljus"], F["inaktiv_mitt"], 0.5),
    ]
    defs, delar = [], []
    for i, (namn, a, b, op) in enumerate(lagen):
        x = i * 24
        gid = f"k-{namn}"
        defs.append(gradient(gid, [(0, a), (0.5, b), (1, b)]))
        delar.append(
            f'<g id="{namn}-center" opacity="{op}">'
            f'<rect x="{x}" y="0" width="21" height="21" rx="3" fill="url(#{gid})" stroke="#FFFFFF" stroke-width="1"/>'
            f'<g transform="translate({x},0)" stroke="#FFFFFF" fill="none" stroke-width="2.2" stroke-linecap="round">{symbol}</g>'
            f"</g>"
        )
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="{len(lagen)*24}" height="21" viewBox="0 0 {len(lagen)*24} 21">
  <defs>{''.join(defs)}</defs>
  {chr(10).join('  ' + d for d in delar)}
</svg>"""


SYMBOLER = {
    "close": '<path d="M6.5,6.5 L14.5,14.5 M14.5,6.5 L6.5,14.5"/>',
    "minimize": '<path d="M6,14.5 H11.5"/>',
    "maximize": '<rect x="5.5" y="5.5" width="10" height="10" stroke-width="1.6"/><path d="M5.5,6.5 H15.5" stroke-width="2.6"/>',
    "restore": '<rect x="8" y="4.5" width="8" height="7" stroke-width="1.4"/><rect x="5" y="8.5" width="8" height="7" stroke-width="1.4"/>',
}


# ---------------------------------------------------------------------------
# Plasma-tema: aktivitetsfältets bakgrund (9-delad ram)
# ---------------------------------------------------------------------------
def panel() -> str:
    """Fältets bakgrund som 9-delad ram med rundade hörn (passar den flytande dockan)."""
    C, W, H = 14, 20, 56          # hörnradie, mittbredd, total höjd
    g = (f'<linearGradient id="falt" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="0" y2="{H}">'
         f'<stop offset="0" stop-color="{F["falt_ljus"]}"/><stop offset="0.12" stop-color="{F["falt_mitt"]}"/>'
         f'<stop offset="0.88" stop-color="{F["falt_mitt"]}"/><stop offset="1" stop-color="{F["falt_mork"]}"/>'
         f'</linearGradient>')
    x2 = C + W
    bitar = [
        f'<path id="topleft" d="M0,{C} A{C},{C} 0 0 1 {C},0 L{C},{C} Z"/>',
        f'<rect id="top" x="{C}" y="0" width="{W}" height="{C}"/>',
        f'<path id="topright" d="M{x2},0 A{C},{C} 0 0 1 {x2+C},{C} L{x2},{C} Z"/>',
        f'<rect id="left" x="0" y="{C}" width="{C}" height="{H-2*C}"/>',
        f'<rect id="center" x="{C}" y="{C}" width="{W}" height="{H-2*C}"/>',
        f'<rect id="right" x="{x2}" y="{C}" width="{C}" height="{H-2*C}"/>',
        f'<path id="bottomleft" d="M0,{H-C} L{C},{H-C} L{C},{H} A{C},{C} 0 0 1 0,{H-C} Z"/>',
        f'<rect id="bottom" x="{C}" y="{H-C}" width="{W}" height="{C}"/>',
        f'<path id="bottomright" d="M{x2},{H-C} L{x2+C},{H-C} A{C},{C} 0 0 1 {x2},{H} Z"/>',
    ]
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="{x2+C}" height="{H}" viewBox="0 0 {x2+C} {H}">
  <defs>{g}</defs>
  <g fill="url(#falt)">
{chr(10).join('    ' + b for b in bitar)}
  </g>
  <rect id="hint-compose-over-border" x="0" y="0" width="1" height="1" fill="none"/>
  <!-- Innermarginaler: hörnen är 14 px men innehållet ska få nästan hela höjden -->
  <rect id="hint-top-margin" x="0" y="0" width="1" height="4" fill="none"/>
  <rect id="hint-bottom-margin" x="0" y="0" width="1" height="4" fill="none"/>
  <rect id="hint-left-margin" x="0" y="0" width="10" height="1" fill="none"/>
  <rect id="hint-right-margin" x="0" y="0" width="10" height="1" fill="none"/>
</svg>"""


def startikon() -> str:
    """Klassisk OS-loggan "Trio": tre glänsande kulor i blått, grönt och orange."""
    def kula(id, cx, cy, r, ljus, mitt, mork):
        return (f'<radialGradient id="{id}" cx="0.38" cy="0.32" r="0.75"><stop offset="0" stop-color="{ljus}"/>'
                f'<stop offset="0.55" stop-color="{mitt}"/><stop offset="1" stop-color="{mork}"/></radialGradient>',
                f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#{id})" stroke="#FFFFFF" stroke-width="2"/>'
                f'<ellipse cx="{cx - r*0.15}" cy="{cy - r*0.48}" rx="{r*0.55}" ry="{r*0.28}" fill="#FFFFFF" opacity="0.55"/>')
    d1, c1 = kula("t1", 32, 20, 15, "#BFE3FF", "#2F86F2", "#1747B8")
    d2, c2 = kula("t2", 19, 42, 15, "#D8F7B0", "#4CB43C", "#237A1E")
    d3, c3 = kula("t3", 45, 42, 15, "#FFE2A8", "#F59A1B", "#C2600A")
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
  <defs>{d1}{d2}{d3}</defs>
  {c2}{c3}{c1}
</svg>"""


def bakgrund(b: int, h: int) -> str:
    """Egen bakgrund: klar himmel med mjuka moln och ljusa vågor av ljus."""
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="{b}" height="{h}" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid slice">
  <defs>
    <linearGradient id="himmel" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#1D5FD6"/>
      <stop offset="0.55" stop-color="#5EA2F2"/>
      <stop offset="1" stop-color="#BFE0FF"/>
    </linearGradient>
    <radialGradient id="sol" cx="0.78" cy="0.22" r="0.45">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </radialGradient>
    <filter id="mjuk" x="-20%" y="-50%" width="140%" height="200%"><feGaussianBlur stdDeviation="28"/></filter>
    <linearGradient id="vag1" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/>
      <stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.35"/>
      <stop offset="1" stop-color="#FFFFFF" stop-opacity="0.05"/>
    </linearGradient>
  </defs>
  <rect width="1920" height="1080" fill="url(#himmel)"/>
  <rect width="1920" height="1080" fill="url(#sol)"/>
  <g fill="#FFFFFF" opacity="0.75" filter="url(#mjuk)">
    <ellipse cx="380" cy="230" rx="260" ry="60"/>
    <ellipse cx="520" cy="200" rx="180" ry="55"/>
    <ellipse cx="1250" cy="330" rx="300" ry="50"/>
    <ellipse cx="1600" cy="150" rx="200" ry="40"/>
  </g>
  <path d="M0,820 C420,700 860,960 1300,820 C1560,740 1760,760 1920,800 L1920,1080 L0,1080 Z" fill="url(#vag1)"/>
  <path d="M0,900 C380,820 900,1030 1400,900 C1640,840 1800,860 1920,880 L1920,1080 L0,1080 Z" fill="#FFFFFF" opacity="0.18"/>
  <path d="M0,980 C500,920 1000,1060 1920,960 L1920,1080 L0,1080 Z" fill="#FFFFFF" opacity="0.22"/>
</svg>"""


def main() -> None:
    aur = ROT / "aurorae" / "themes" / "KlassiskBla"
    skriv(aur / "decoration.svg", dekoration())
    stang = (F["stang_ljus"], F["stang_mitt"], F["stang_mork"])
    bla = (F["titel_ljus"], F["titel_mitt"], F["titel_mork"])
    for namn, symbol in SYMBOLER.items():
        skriv(aur / f"{namn}.svg", knapp(symbol, *(stang if namn == "close" else bla)))

    # Plasma använder olika bilder beroende på om fältet är genomskinligt eller inte,
    # så samma blå bild läggs i alla tre lägena (annars lånas Breezes ljusa).
    tema = ROT / "plasma" / "desktoptheme" / "KlassiskBla"
    for lage in ("", "translucent/", "opaque/"):
        skriv(tema / f"{lage}widgets" / "panel-background.svg", panel())
    skriv(ROT / "klassisk-os" / "start.svg", startikon())
    skriv(ROT / "wallpapers" / "KlassiskHimmel" / "contents" / "images" / "1920x1080.svg", bakgrund(1920, 1080))
    skriv(ROT / "wallpapers" / "KlassiskHimmel" / "contents" / "images" / "3840x2160.svg", bakgrund(3840, 2160))


if __name__ == "__main__":
    main()
