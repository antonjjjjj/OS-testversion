#!/usr/bin/env python3
"""Komponerar ljudtemat "Kula" – mjuka, glasiga klockljud byggda på Trio-motivet
(tre stigande toner, en för varje kula). Allt syntetiseras från grunden.

Kräver numpy och ffmpeg (med libvorbis). Kör:  python3 tools/generera_ljud.py
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

ROT = Path(__file__).resolve().parent.parent / "system_files" / "usr" / "share" / "sounds" / "kula"
SR = 48000


def ton(frekvens: float, langd: float, styrka: float = 0.5, avklang: float = 3.0, glas: float = 1.0) -> np.ndarray:
    """En glasig klockton: grundton + övertoner som klingar av olika fort."""
    t = np.arange(int(SR * langd)) / SR
    attack = np.minimum(1, t / 0.006)
    s = np.zeros_like(t)
    for faktor, del_, fart in [(1, 1.0, 1.0), (2.0, 0.35 * glas, 1.8), (3.01, 0.16 * glas, 2.6), (4.2, 0.08 * glas, 3.5)]:
        s += del_ * np.sin(2 * np.pi * frekvens * faktor * t) * np.exp(-t * avklang * fart)
    return styrka * attack * s


def placera(spar: np.ndarray, ljud: np.ndarray, start: float) -> None:
    i = int(SR * start)
    slut = min(len(spar), i + len(ljud))
    spar[i:slut] += ljud[: slut - i]


def rymd(signal: np.ndarray, mangd: float = 0.3) -> np.ndarray:
    """Enkel efterklang med några återkopplade fördröjningar."""
    ut = signal.copy()
    for ms, styrka in [(37, 0.5), (53, 0.42), (71, 0.35), (97, 0.28), (131, 0.22)]:
        d = int(SR * ms / 1000)
        buf = np.zeros(len(signal) + d * 8)
        buf[: len(signal)] += signal
        for k in range(1, 8):
            buf[d * k: d * k + len(signal)] += signal * (styrka ** k)
        ut += mangd * buf[: len(signal)] / 5
    return ut


def stereo(mono: np.ndarray, bredd: float = 0.15) -> np.ndarray:
    d = int(SR * 0.004)
    v = mono
    h = np.concatenate([np.zeros(d), mono[:-d]]) if d else mono
    return np.stack([v * (1 - bredd) + h * bredd, h * (1 - bredd) + v * bredd], axis=1)


def not_(namn: str) -> float:
    toner = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    bas, oktav = namn[:-1], int(namn[-1])
    halvton = toner[bas[0]] + (1 if "#" in bas else 0) + (oktav - 4) * 12
    return 440.0 * 2 ** (halvton / 12)


def skapa(langd: float, delar: list[tuple[str, float, float, float]], efterklang: float = 0.3) -> np.ndarray:
    spar = np.zeros(int(SR * langd))
    for notnamn, start, styrka, avklang in delar:
        placera(spar, ton(not_(notnamn), langd - start, styrka, avklang), start)
    return rymd(spar, efterklang)


def brus_svep(langd: float, upp: bool) -> np.ndarray:
    """Mjukt "svisch" (för papperskorgen)."""
    rng = np.random.default_rng(7)
    n = int(SR * langd)
    t = np.arange(n) / SR
    brus = np.convolve(rng.standard_normal(n), np.ones(30) / 30, mode="same")
    kurva = np.sin(np.pi * t / langd) ** 2
    return 0.5 * brus * kurva * (0.4 + 0.6 * (t / langd if upp else 1 - t / langd))


LJUD = {
    # Inloggning: Trio-motivet C-E-G och ett glittrande C uppe, med lång klang
    "desktop-login": lambda: skapa(4.2, [("C5", 0.00, 0.40, 1.6), ("E5", 0.28, 0.38, 1.6), ("G5", 0.56, 0.36, 1.5),
                                         ("C6", 0.92, 0.42, 1.2), ("G4", 0.92, 0.18, 1.0), ("C4", 0.92, 0.20, 0.9),
                                         ("E6", 1.10, 0.10, 2.0)], 0.45),
    # Utloggning: motivet baklänges, lugnt nedåt
    "desktop-logout": lambda: skapa(3.0, [("G5", 0.00, 0.36, 1.8), ("E5", 0.26, 0.36, 1.8), ("C5", 0.52, 0.38, 1.4),
                                          ("C4", 0.52, 0.18, 1.2)], 0.4),
    # Nytt meddelande: två snabba ljusa klockor
    "message-new-instant": lambda: skapa(1.2, [("E6", 0.00, 0.30, 4.5), ("A6", 0.11, 0.30, 4.0)], 0.25),
    "message": lambda: skapa(1.2, [("G5", 0.00, 0.30, 4.0), ("C6", 0.12, 0.30, 3.5)], 0.25),
    # Information: en mjuk klocka
    "dialog-information": lambda: skapa(1.2, [("G5", 0.00, 0.34, 3.5), ("G4", 0.00, 0.10, 3.0)], 0.3),
    # Varning: två lika toner, lite lägre
    "dialog-warning": lambda: skapa(1.3, [("D5", 0.00, 0.36, 4.0), ("D5", 0.18, 0.32, 3.5), ("D4", 0.18, 0.12, 3.0)], 0.3),
    # Fel: liten nedåtgående ters, mörkare
    "dialog-error": lambda: skapa(1.4, [("E5", 0.00, 0.38, 4.0), ("C5", 0.16, 0.38, 3.2), ("C4", 0.16, 0.16, 2.8)], 0.3),
    # Klart: två stigande toner
    "complete": lambda: skapa(1.3, [("C6", 0.00, 0.30, 4.0), ("G6", 0.12, 0.28, 3.2)], 0.3),
    "bell": lambda: skapa(0.9, [("A5", 0.00, 0.34, 5.0)], 0.2),
    # USB in/ut
    "device-added": lambda: skapa(1.0, [("G5", 0.00, 0.30, 5.5), ("D6", 0.09, 0.30, 4.5)], 0.25),
    "device-removed": lambda: skapa(1.0, [("D6", 0.00, 0.30, 5.5), ("G5", 0.09, 0.30, 4.5)], 0.25),
    # Volym: kort, tyst klick-klocka
    "audio-volume-change": lambda: skapa(0.35, [("C6", 0.00, 0.22, 12.0)], 0.1),
}


def spara(namn: str, ljud: np.ndarray) -> None:
    ROT.joinpath("stereo").mkdir(parents=True, exist_ok=True)
    s = stereo(ljud)
    s = s / max(1e-9, np.abs(s).max()) * 0.85
    # mjuk avtoning sista 50 ms så att inget klickar
    n = int(SR * 0.05)
    s[-n:] *= np.linspace(1, 0, n)[:, None]
    data = (s * 32767).astype("<i2")
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
        with wave.open(f.name, "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(data.tobytes())
        ut = ROT / "stereo" / f"{namn}.oga"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f.name, "-c:a", "libvorbis", "-q:a", "5", "-f", "ogg", str(ut)], check=True)
    Path(f.name).unlink()
    print("skrev", ut.name)


def main() -> None:
    for namn, gor in LJUD.items():
        spara(namn, gor())
    spara("trash-empty", rymd(brus_svep(0.7, upp=False), 0.2))
    (ROT / "index.theme").write_text("""[Sound Theme]
Name=Kula
Comment=Mjuka, glasiga ljud byggda på Trio-motivet
Inherits=ocean,freedesktop
Directories=stereo

[stereo]
OutputProfile=stereo
""", encoding="utf-8")


if __name__ == "__main__":
    main()
