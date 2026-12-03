<p align="center">
  <img src="docs/bilder/trio.png" width="128" alt="Trio – Kula OS logga">
</p>

<h1 align="center">Kula OS</h1>

<p align="center">
  Ett Linux-baserat operativsystem för PC med glansig 2000-talskänsla och moderna funktioner:<br>
  spel, automatiska uppdateringar, säker uppstart och sök direkt i startmenyn.
</p>

![Skrivbordet i Kula OS](docs/bilder/skrivbord.png)

## Så ser det ut

| Uppstart | Inloggning |
|---|---|
| ![Uppstartsskärm med Trio-loggan](docs/bilder/uppstart.png) | ![Inloggningsbakgrund](docs/bilder/inloggning.png) |

**Dockan:** grön startknapp, program som förstoras när musen glider över, och klocka.

![Dockan](docs/bilder/docka.png)

- **Startknappen** öppnar en startmeny i två kolumner: fästa och mest använda program till vänster, Mina dokument, Den här datorn, Kontrollpanelen m.m. till höger. Börja skriva för att söka. Windows-tangenten öppnar menyn.
- **Dockan** visar fästa program och öppna fönster. Högerklicka för att fästa, ta bort eller stänga.
- **Fönstren** har blå titelrad med röd stängknapp och ljus, varm bakgrund.
- **Uppstart, inloggning, låsskärm och laddningsskärm** har alla Trio-loggan.

## Moderna funktioner

Kula OS bygger på [Bazzite](https://bazzite.gg) (Fedora Atomic med KDE Plasma) och får därifrån:

| Funktion | Hur |
|---|---|
| Spel | Steam, Proton och moderna drivrutiner för AMD, Intel och NVIDIA |
| Automatiska uppdateringar | Hela systemet byts atomärt, och förra versionen finns kvar att starta om något går fel |
| Säkerhet | Signerad kärna för Secure Boot, valfri diskkryptering vid installation |
| Appar | Appbutiken Bazaar (Flathub) |
| Molnsynk | Nextcloud-klienten, och `rclone` för OneDrive/Google Drive |
| AI-assistent | Alpaca, som kör språkmodeller lokalt på datorn |
| Ljud, Wi-Fi, Bluetooth, skrivare | Fungerar direkt, drivrutinerna finns i Linux-kärnan |

## Installera

1. Installera **Bazzite** (KDE-varianten) från [bazzite.gg](https://bazzite.gg). Kryssa i diskkryptering om du vill.
2. Öppna en terminal och byt till Kula OS med den variant som passar ditt grafikkort:

   | Grafikkort | Kommando |
   |---|---|
   | AMD Radeon, Intel | `sudo bootc switch ghcr.io/antonjjjjj/kula-os:latest` |
   | NVIDIA GTX 16 / RTX | `sudo bootc switch ghcr.io/antonjjjjj/kula-os-nvidia:latest` |
   | NVIDIA GTX 900 / 1000 | `sudo bootc switch ghcr.io/antonjjjjj/kula-os-nvidia-aldre:latest` |

3. Starta om med `systemctl reboot` och logga in. Första gången sätts utseendet och apparna installeras i bakgrunden.

Osäker på grafikkortet? Kör `kula-grafikkoll`, så säger den vilken variant som passar.

## Hur projektet fungerar

Hela operativsystemet beskrivs i en `Containerfile` och byggs som en *bootc-avbildning*. GitHub Actions bygger den varje natt, och datorer som kör Kula OS hämtar den nya versionen automatiskt.

```
Bazzite (Fedora Atomic + KDE Plasma)   ← kärna, drivrutiner, Steam, säkerhet
        +  system_files/               ← Kula OS: tema, dock, startmeny, uppstart
        =  ghcr.io/antonjjjjj/kula-os  ← färdigt operativsystem
```

```
Containerfile                     Bas + vad som läggs till
build_files/build.sh              Körs vid bygget: appbutik, uppstartsskärm, inloggning, låsskärm
system_files/
  usr/share/plasma/plasmoids/     Startmenyn (se.kulaos.startmeny) och dockan (se.kulaos.docka)
  usr/share/plasma/look-and-feel/ Utseendepaket: layout, laddningsskärm
  usr/share/aurorae/              Fönsterramar
  usr/share/plymouth/themes/kula/ Uppstartsskärm
  usr/share/wallpapers/           Bakgrunder: KulaHimmel (skrivbord), KulaInloggning (inloggning/låsskärm)
  usr/bin/kula-forsta-start       Sätter utseendet vid första inloggningen
  usr/bin/kula-grafikkoll         Kollar att rätt grafikvariant används
tools/generera_tema.py            Ritar tema, fält och Trio-loggan
tools/generera_uppstart.py        Ritar uppstarts- och inloggningsbilderna (kräver rsvg-convert)
docs/FARDPLAN.md                  Vad som är klart och vad som kommer
```

### Testa lokalt (Linux med podman och `just`)
```bash
just build          # bygg avbildningen
just vm             # gör en virtuell disk att testa i
just switch-local   # kör den lokala versionen på datorn du sitter vid
```

## Om utseendet

All grafik är egenritad, även loggan **Trio** (tre glänsande kulor). Inga filer, logotyper, ikoner eller bakgrunder från Microsoft används, och namnet innehåller inte "Windows" eller "XP". Kula OS är inte knutet till Microsoft på något sätt.
