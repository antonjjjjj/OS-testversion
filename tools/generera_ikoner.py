#!/usr/bin/env python3
"""Ritar ikonpaketet "Kula" – glansiga ikoner i samma stil som Trio-loggan.

Bara de vanligaste ikonerna ritas om (mappar, dator, papperskorg, nätverk, start).
Allt annat ärvs från Breeze, så inga ikoner saknas.
Kör:  python3 tools/generera_ikoner.py
"""
import sys
from pathlib import Path

ROT = Path(__file__).resolve().parent.parent / "system_files" / "usr" / "share" / "icons" / "Kula"
sys.path.insert(0, str(Path(__file__).resolve().parent))
from generera_tema import startikon  # noqa: E402


def svg(innehall: str, defs: str = "") -> str:
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">'
            f'<defs>{defs}</defs>{innehall}</svg>\n')


def lin(id, *stopp, x2=0, y2=1):
    s = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stopp)
    return f'<linearGradient id="{id}" x1="0" y1="0" x2="{x2}" y2="{y2}">{s}</linearGradient>'


# ---------------------------------------------------------------------------
# Mappar: varm, glansig mapp med en symbol på framsidan
# ---------------------------------------------------------------------------
MAPP_DEFS = (lin("bak", (0, "#E9B949"), (1, "#C98A1C"))
             + lin("fram", (0, "#FFF0B0"), (0.45, "#FFD866"), (1, "#F0AE2E"))
             + lin("kant", (0, "#FFFFFF"), (1, "#FFF6D6")))


def mapp(symbol: str = "") -> str:
    kropp = (
        '<path d="M6,14 C6,12 7,11 9,11 L24,11 L28,15 L55,15 C57,15 58,16 58,18 L58,48 L6,48 Z" fill="url(#bak)" stroke="#A86F12" stroke-width="1"/>'
        '<path d="M4,22 C4,20.5 5,20 6.5,20 L57.5,20 C59,20 60,20.5 60,22 L58,52 C58,53.5 57,54 55.5,54 L8.5,54 C7,54 6,53.5 6,52 Z" fill="url(#fram)" stroke="#B57A16" stroke-width="1"/>'
        '<path d="M6.5,22 L57.5,22 L57.3,25 L6.7,25 Z" fill="#FFFFFF" opacity="0.55"/>'
    )
    return svg(kropp + symbol, MAPP_DEFS)


SYMBOL = {
    # Dokument: papper med rader
    "dokument": '<g transform="translate(22,26)"><path d="M0,0 L14,0 L20,6 L20,24 L0,24 Z" fill="#FFFFFF" stroke="#7A8AA8"/>'
                '<path d="M14,0 L14,6 L20,6" fill="#E3E9F5" stroke="#7A8AA8"/>'
                '<path d="M3,10 H17 M3,14 H17 M3,18 H13" stroke="#3C8CF3" stroke-width="1.6"/></g>',
    # Bilder: ett litet foto med sol och berg
    "bilder": '<g transform="translate(19,27)"><rect width="26" height="20" rx="2" fill="#FFFFFF" stroke="#7A8AA8"/>'
              '<rect x="2.5" y="2.5" width="21" height="15" fill="#8EC5FF"/>'
              '<circle cx="18" cy="7" r="2.6" fill="#FFD23F"/>'
              '<path d="M2.5,17.5 L9,9 L14,14 L17,11 L23.5,17.5 Z" fill="#4CB43C"/></g>',
    # Musik: två not-huvuden med balk
    "musik": '<g transform="translate(22,26)" fill="#2F6FD8" stroke="#1747B8" stroke-width="0.8">'
             '<path d="M7,3 L21,0 L21,17" fill="none" stroke-width="2.6" stroke-linecap="round"/>'
             '<path d="M7,3 L7,20" fill="none" stroke-width="2.6" stroke-linecap="round"/>'
             '<ellipse cx="4" cy="20.5" rx="4.5" ry="3.5"/><ellipse cx="18" cy="17.5" rx="4.5" ry="3.5"/></g>',
    # Hämtade filer: grön pil nedåt
    "hamtat": '<g transform="translate(22,24)"><path d="M6,0 H14 V11 H20 L10,22 L0,11 H6 Z" fill="#4CB43C" stroke="#237A1E" stroke-width="1.2" stroke-linejoin="round"/>'
              '<path d="M7.5,1.5 H12.5 V9" stroke="#FFFFFF" stroke-width="1.4" fill="none" opacity="0.6"/></g>',
    # Video: filmremsa
    "video": '<g transform="translate(19,28)"><rect width="26" height="18" rx="2" fill="#3A3F4B"/>'
             + "".join(f'<rect x="{2 + i * 6}" y="1.5" width="3" height="2.5" fill="#FFFFFF"/><rect x="{2 + i * 6}" y="14" width="3" height="2.5" fill="#FFFFFF"/>' for i in range(4))
             + '<rect x="3" y="5.5" width="20" height="7" fill="#8EC5FF"/><path d="M11,6.5 L16,9 L11,11.5 Z" fill="#FFFFFF"/></g>',
    # Skrivbord: liten skärm
    "skrivbord": '<g transform="translate(19,26)"><rect width="26" height="18" rx="2" fill="#2F6FD8" stroke="#163FA8"/>'
                 '<rect x="2.5" y="2.5" width="21" height="13" fill="#8EC5FF"/><path d="M10,18 H16 L17,23 H9 Z" fill="#9AA3B5"/></g>',
    # Hem: litet hus
    "hem": '<g transform="translate(20,24)"><path d="M12,0 L24,11 L21,11 L21,23 L3,23 L3,11 L0,11 Z" fill="#FFFFFF" stroke="#7A8AA8" stroke-linejoin="round"/>'
           '<path d="M12,0 L24,11 L21,11 L12,3 L3,11 L0,11 Z" fill="#E0482A" stroke="#A8301A" stroke-linejoin="round"/>'
           '<rect x="9.5" y="14" width="5" height="9" fill="#2F6FD8"/></g>',
}


# ---------------------------------------------------------------------------
# Dator, hårddisk, papperskorg, nätverk
# ---------------------------------------------------------------------------
def dator() -> str:
    d = lin("skal", (0, "#F4F6FA"), (1, "#C7CEDC")) + lin("skarm", (0, "#5BA4FF"), (1, "#1747B8"))
    trio = startikon()
    trio = trio[trio.index(">", trio.index("<svg")) + 1: trio.rindex("</svg>")]
    return svg(
        '<rect x="6" y="8" width="52" height="38" rx="4" fill="url(#skal)" stroke="#7D879A"/>'
        '<rect x="10" y="12" width="44" height="29" rx="1.5" fill="url(#skarm)"/>'
        f'<g transform="translate(22,15) scale(0.32)">{trio}</g>'
        '<path d="M10,12 L54,12 L54,20 C40,23 24,23 10,20 Z" fill="#FFFFFF" opacity="0.22"/>'
        '<path d="M26,46 H38 L40,53 H24 Z" fill="#AEB6C6" stroke="#7D879A"/>'
        '<rect x="16" y="53" width="32" height="4" rx="2" fill="url(#skal)" stroke="#7D879A"/>', d)


def harddisk() -> str:
    d = lin("hd", (0, "#F1F3F7"), (1, "#B9C1D0"))
    return svg(
        '<rect x="6" y="20" width="52" height="24" rx="4" fill="url(#hd)" stroke="#7D879A"/>'
        '<path d="M8,22 H56 V27 H8 Z" fill="#FFFFFF" opacity="0.6"/>'
        '<circle cx="50" cy="36" r="2.6" fill="#4CB43C" stroke="#237A1E"/>'
        '<path d="M12,36 H40" stroke="#8A93A6" stroke-width="2" stroke-linecap="round"/>', d)


def papperskorg(full: bool) -> str:
    d = lin("korg", (0, "#E9EEF6"), (0.5, "#C3CCDC"), (1, "#97A3B8")) + lin("lock", (0, "#FFFFFF"), (1, "#B3BDCE"))
    papper = ('<path d="M20,14 L30,9 L34,17 Z" fill="#FFFFFF" stroke="#8A93A6"/>'
              '<path d="M31,15 L42,10 L44,19 Z" fill="#FFF3C4" stroke="#B59B4A"/>'
              '<path d="M24,18 L40,16 L39,20 L25,21 Z" fill="#DCE9FF" stroke="#7A8AA8"/>') if full else ""
    return svg(
        papper +
        '<path d="M14,20 L50,20 L46,57 C46,58.5 45,59 43.5,59 L20.5,59 C19,59 18,58.5 18,57 Z" fill="url(#korg)" stroke="#6E7A90"/>'
        '<path d="M24,25 L25.5,54 M32,25 V54 M40,25 L38.5,54" stroke="#7E8AA0" stroke-width="2" stroke-linecap="round"/>'
        '<rect x="11" y="15" width="42" height="7" rx="3.5" fill="url(#lock)" stroke="#6E7A90"/>'
        '<path d="M16,23 L19,52" stroke="#FFFFFF" stroke-width="2.4" opacity="0.6" stroke-linecap="round"/>', d)


def natverk() -> str:
    d = lin("glob", (0, "#9CD0FF"), (0.55, "#2F86F2"), (1, "#163FA8"), x2=0.4, y2=1)
    return svg(
        '<circle cx="32" cy="30" r="22" fill="url(#glob)" stroke="#FFFFFF" stroke-width="2"/>'
        '<path d="M32,8 V52 M10,30 H54" stroke="#FFFFFF" stroke-width="1.4" opacity="0.7"/>'
        '<ellipse cx="32" cy="30" rx="10" ry="22" fill="none" stroke="#FFFFFF" stroke-width="1.4" opacity="0.7"/>'
        '<path d="M14,19 C24,23 40,23 50,19 M14,41 C24,37 40,37 50,41" fill="none" stroke="#FFFFFF" stroke-width="1.4" opacity="0.7"/>'
        '<ellipse cx="25" cy="17" rx="10" ry="5" fill="#FFFFFF" opacity="0.4"/>'
        '<rect x="22" y="52" width="20" height="6" rx="3" fill="#4CB43C" stroke="#237A1E"/>', d)


def skriv(namn: str, kategori: str, innehall: str) -> None:
    ut = ROT / kategori / "scalable" / f"{namn}.svg"
    ut.parent.mkdir(parents=True, exist_ok=True)
    ut.write_text(innehall, encoding="utf-8")


def main() -> None:
    skriv("folder", "places", mapp())
    skriv("folder-blue", "places", mapp())               # Dolphins standardmapp
    skriv("folder-documents", "places", mapp(SYMBOL["dokument"]))
    skriv("folder-pictures", "places", mapp(SYMBOL["bilder"]))
    skriv("folder-images", "places", mapp(SYMBOL["bilder"]))
    skriv("folder-music", "places", mapp(SYMBOL["musik"]))
    skriv("folder-download", "places", mapp(SYMBOL["hamtat"]))
    skriv("folder-downloads", "places", mapp(SYMBOL["hamtat"]))
    skriv("folder-videos", "places", mapp(SYMBOL["video"]))
    skriv("user-desktop", "places", mapp(SYMBOL["skrivbord"]))
    skriv("user-home", "places", mapp(SYMBOL["hem"]))
    skriv("user-trash", "places", papperskorg(False))
    skriv("user-trash-full", "places", papperskorg(True))
    skriv("network-workgroup", "places", natverk())
    skriv("folder-network", "places", natverk())
    skriv("computer", "devices", dator())
    skriv("drive-harddisk", "devices", harddisk())
    skriv("start-here-kde", "apps", startikon())
    skriv("start-here", "apps", startikon())

    (ROT / "index.theme").write_text("""[Icon Theme]
Name=Kula
Comment=Glansiga ikoner i Trio-stil för Kula OS (övriga ikoner från Breeze)
Inherits=breeze,hicolor
Example=folder
Directories=places/scalable,devices/scalable,apps/scalable

[places/scalable]
Size=64
MinSize=8
MaxSize=512
Context=Places
Type=Scalable

[devices/scalable]
Size=64
MinSize=8
MaxSize=512
Context=Devices
Type=Scalable

[apps/scalable]
Size=64
MinSize=8
MaxSize=512
Context=Applications
Type=Scalable
""", encoding="utf-8")
    print("ikoner klara i", ROT)


if __name__ == "__main__":
    main()
