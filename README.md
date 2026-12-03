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
- **Dockan** visar fästa program och öppna fönster. Ikonerna förstoras och växer ut ovanför dockan när musen glider över, som i macOS. Högerklicka för att fästa, ta bort eller stänga.
- **Fönstren** har blå titelrad med röd stängknapp och ljus, varm bakgrund.
- **Uppstart, inloggning, låsskärm och laddningsskärm** har alla Trio-loggan.
- **Ikonpaketet Kula**: glansiga mappar, dator, papperskorg och nätverk i samma stil (övriga ikoner från Breeze).
- **Ljudtemat Kula**: mjuka, glasiga ljud byggda på Trio-motivet – tre stigande toner vid inloggning.

![Ikonpaketet Kula](docs/bilder/ikoner.png)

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

### Från Live-ISO (enklast)
1. Gå till **Actions → Bygg installations-ISO → Run workflow** och välj variant efter grafikkort:
   `kula-os` (AMD/Intel), `kula-os-nvidia` (GTX 16/RTX) eller `kula-os-nvidia-aldre` (GTX 900/1000).
2. När körningen är klar laddar du ned ISO:n under **Artifacts** längst ned på sidan och packar upp zippen.
3. Skriv ISO:n till ett USB-minne med t.ex. [Fedora Media Writer](https://fedoraproject.org/workstation/download) eller balenaEtcher, och starta datorn från det.
4. Kula OS startar direkt från USB-minnet så att du kan prova det. Klicka **Installera Kula OS** när du vill installera – du väljer själv språk, disk, kryptering och användare. Installationen hämtar Kula OS från GitHub, så datorn behöver internet.

ISO:n byggs med Universal Blues [Titanoboa](https://github.com/ublue-os/titanoboa), samma verktyg som används för Bazzite och Bluefin.

### Från en befintlig Bazzite-installation
```bash
sudo bootc switch ghcr.io/antonjjjjj/kula-os:latest            # AMD Radeon, Intel
sudo bootc switch ghcr.io/antonjjjjj/kula-os-nvidia:latest     # NVIDIA GTX 16 / RTX
sudo bootc switch ghcr.io/antonjjjjj/kula-os-nvidia-aldre:latest  # NVIDIA GTX 900 / 1000
systemctl reboot
```
Osäker på grafikkortet? Kör `kula-grafikkoll`, så säger den vilken variant som passar.

## Signerade uppdateringar

Avbildningarna kan signeras med [cosign](https://docs.sigstore.dev/), så att datorerna kontrollerar att varje uppdatering verkligen kommer härifrån. Så slår du på det (en gång):

1. Installera cosign på Windows: `winget install sigstore.cosign`
2. Skapa ett nyckelpar i repo-mappen: `cosign generate-key-pair` (lösenord kan lämnas tomt).
   Du får `cosign.key` (**hemlig** – läggs aldrig upp, den stoppas av `.gitignore`) och `cosign.pub` (publik).
3. På GitHub: **Settings → Secrets and variables → Actions → New repository secret**
   - Namn `SIGNING_SECRET`, värde: hela innehållet i `cosign.key`.
   - Satte du ett lösenord: lägg det också som `COSIGN_PASSWORD`.
4. Kopiera `cosign.pub` till `system_files/etc/pki/containers/kula-os.pub` (och gärna till repots rot), committa och pusha.
5. När nästa bygge är klart: byt en gång till signerat läge på varje dator:
   ```bash
   sudo bootc switch --enforce-container-sigpolicy ghcr.io/antonjjjjj/kula-os:latest
   ```

Spara `cosign.key` säkert (t.ex. i en lösenordshanterare). Tappar du den måste du skapa ett nytt par och byta nyckel i avbildningen.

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
  usr/share/icons/Kula/           Ikonpaket
  usr/share/sounds/kula/          Ljudtema
  usr/libexec/kula-uppdateringskalla  Kopplar nyinstallerade datorer till uppdateringarna
tools/generera_tema.py            Ritar tema, fält och Trio-loggan
tools/generera_uppstart.py        Ritar uppstarts- och inloggningsbilderna (kräver rsvg-convert)
tools/generera_ikoner.py          Ritar ikonpaketet Kula
tools/generera_ljud.py            Komponerar ljudtemat Kula (kräver numpy och ffmpeg)
iso_files/                        Live-versionen av Kula OS som blir ISO (installationsprogram, välkomstruta)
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
