# Klassisk OS

Ett operativsystem för PC med ett XP-inspirerat skrivbord och allt man förväntar sig av en modern dator: spel, säkerhet, sök och molntjänster.

![Förhandsvisning](docs/forhandsvisning.png)

> Skrivbordet har en flytande dock längst ned i mitten: grön startknapp med XP-startmeny, program som förstoras när musen glider över, och klocka. Båda är egna Plasma-widgets under `system_files/usr/share/plasma/plasmoids/`.

## Hur det fungerar

Klassisk OS är en **egen Linux-distribution** byggd som en *bootc-avbildning*, alltså hela operativsystemet beskrivet i en `Containerfile`. GitHub bygger den varje natt. Datorer som kör Klassisk OS laddar ned den nya versionen automatiskt och byter till den vid nästa omstart. Om något går sönder väljer du förra versionen i startmenyn.

```
Bazzite (Fedora Atomic + KDE Plasma)   ← kärna, drivrutiner, Steam, säkerhet
        +  system_files/               ← vårt tema, layout, skript
        =  ghcr.io/<du>/klassisk-os     ← ditt operativsystem
```

| Modern funktion | Var den kommer ifrån |
|---|---|
| Sök i startmenyn, Meta-tangenten öppnar den | Kickoff (Plasma), plus KRunner med Alt+Mellanslag |
| Notiscenter, fäst fönster mot kanterna, flera skrivbord | KWin / Plasma (fönsterväxlaren finns i fältet) |
| Secure Boot, signerad kärna | Bazzite |
| Diskkryptering (LUKS) | Kryssruta i installationsprogrammet |
| Automatiska, atomära uppdateringar med rollback | bootc / rpm-ostree |
| Steam, Proton, GPU-drivrutiner, HDR, VRR, HiDPI | Bazzite + Plasma 6 på Wayland |
| Molnsynk | Nextcloud-klienten (Flatpak) och `rclone` för OneDrive/Google Drive |
| AI-assistent | Alpaca, som kör språkmodeller lokalt på din dator (Flatpak) |
| Appbutik | Discover (Flathub) |

## Projektets filer

```
Containerfile                 Vilken bas som används + vad som läggs till
build_files/build.sh          Körs under bygget (paket, kontroller)
system_files/                 Kopieras rakt in i operativsystemet
  usr/share/aurorae/…         Fönsterram: blå titelrad, röd stängknapp
  usr/share/color-schemes/…   Färgschema (beige fönster, blå markering)
  usr/share/plasma/…          Aktivitetsfält, standardlayout, utseendepaket
  usr/share/wallpapers/…      Egen bakgrund "klassisk Himmel"
  usr/share/klassisk-os/       Startikon och listan med appar
  usr/bin/klassisk-forsta-start  Sätter temat + installerar appar vid första inloggning
tools/generera_tema.py        Ritar tema, fält och Trio-loggan – ändra färgerna här
tools/generera_uppstart.py    Ritar uppstarts- och inloggningsbilderna (kräver rsvg-convert)
.github/workflows/build.yml   Bygger och publicerar automatiskt
Justfile                      Kommandon för att bygga och testa lokalt
```

## Kom igång

### Installera på en PC
1. Installera **Bazzite** (KDE-varianten) från bazzite.gg på datorn. Kryssa i diskkryptering om du vill.
2. Öppna en terminal och byt till ditt OS:
   ```bash
   sudo bootc switch ghcr.io/<ditt-github-namn>/klassisk-os:latest
   systemctl reboot
   ```
3. Logga in. Första gången sätts XP-utseendet och apparna installeras i bakgrunden.

Den här vägen har två fördelar. Bazzites installationsprogram sköter disk, kryptering och Secure Boot-nyckeln åt dig, och du slipper bygga en egen ISO innan grunden är klar.

### Testa lokalt (på en Linux-dator med podman och `just`)
```bash
just build          # bygg avbildningen
just vm             # gör output/qcow2/disk.qcow2 att starta i GNOME Boxes / virt-manager
just switch-local   # kör den lokala versionen på datorn du sitter vid
```

### Vilken variant ska jag välja?
GitHub bygger tre varianter varje natt. Välj efter grafikkort i `bootc switch`:

| Grafikkort | Avbildning |
|---|---|
| AMD Radeon, Intel (inbyggd eller Arc) | `ghcr.io/antonjjjjj/klassisk-os:latest` |
| NVIDIA GTX 16-serien och alla RTX | `ghcr.io/antonjjjjj/klassisk-os-nvidia:latest` |
| NVIDIA GTX 900 / GTX 1000 | `ghcr.io/antonjjjjj/klassisk-os-nvidia-aldre:latest` |

Osäker? Kör `klassisk-grafikkoll` i en terminal. Den känner av grafikkortet och säger vilken variant som passar. Den körs också automatiskt vid första inloggningen och visar en notis om fel variant används.

Ljud, Wi-Fi, Bluetooth och skrivare fungerar likadant i alla varianter. Drivrutinerna finns i Linux-kärnan, och ljudet sköts av PipeWire.

## Ändra utseendet
- **Färger på fönster och fält:** redigera `FARGER` i `tools/generera_tema.py`, kör `python3 tools/generera_tema.py`.
- **Färger i program:** `system_files/usr/share/color-schemes/KlassiskBla.colors`.
- **Aktivitetsfältets innehåll:** `…/look-and-feel/se.klassiskos.desktop/contents/layouts/org.kde.plasma.desktop-layout.js`.
- **Förinstallerade appar:** `system_files/usr/share/klassisk-os/flatpaks.txt`.

## Om utseendet
All grafik är egenritad i XP-*stil*. Inga Microsoft-filer, logotyper, ikoner eller den klassiska bakgrundsbilden används, och så bör det förbli om du vill dela OS:et med andra.
