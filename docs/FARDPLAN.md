# Färdplan för Kula OS

## Fas 1 – Grund (det här projektet, v0.1) ✅
- [x] bootc-avbildning ovanpå Bazzite med spel, drivrutiner, Secure Boot och automatiska uppdateringar
- [x] Färgschema, fönsterram med blå titelrad och röd stängknapp, blått aktivitetsfält
- [x] Standardlayout: startmeny med sök, snabbstart, fönsterlista med titlar, klocka
- [x] Egen bakgrund och startikon
- [x] Första-start-skript som sätter temat och installerar molnsynk + lokal AI
- [x] GitHub Actions som bygger varje natt

**Testa:** bygg, kör i VM, justera färger och storlekar tills det känns rätt.

## Fas 2 – Det riktiga XP-känslan
- [x] **Grön startknapp**: egen Plasma-widget (QML) som ritar den rundade gröna knappen och öppnar Kickoff/egen meny
- [x] **Startmeny i två kolumner**: vänster = fästa appar + senast använda, höger = Mina dokument, Mina bilder, Den här datorn, Kontrollpanelen, plus sökrutan längst ned. Byggs som egen QML-widget eller som ett tema för Kickoff.
- [ ] Knappar i fönsterlistan (`widgets/tasks.svg`) och ljusblå systemfält (`widgets/systemtray`)
- [x] Ikonpaket "Kula" (egenritade mappar, dator, papperskorg, nätverk; resten från Breeze)
- [ ] Applikationsstil (knappar, flikar, rullister) via Kvantum-tema
- [x] Egen logga "Trio" på startknappen
- [x] Uppstartsskärm (Plymouth) med Trio och förloppsrad
- [x] Inloggningsbakgrund i välkomststil (Plasma Login Manager tillåter bara egen bakgrund, inte eget tema)
- [x] Laddningsskärm efter inloggning (KSplash) med Trio
- [x] Ljudtema "Kula" med Trio-motivet (inloggning, utloggning, notiser, fel, USB m.m.)

- [x] **Dock i Mac-stil**: flytande, centrerad, ikoner som förstoras och studsar, prickar för öppna program
- [x] Förstoringen växer ut ovanför dockan (genomskinligt överlägg som inte tar emot klick)

## Fas 3 – Moderna funktioner med XP-skal
- [ ] "Kontrollpanelen": en ingång i startmenyn som öppnar Systeminställningar i kategorivy
- [ ] "Den här datorn": Dolphin-profil med diskar och molnmappar överst
- [ ] Molnsynk-guide: välj Nextcloud, OneDrive eller Google Drive, och rclone-mount sätts upp automatiskt
- [ ] AI-assistent i startmenyns sök (KRunner-plugin som frågar Alpaca/Ollama lokalt)
- [ ] Spelläge: snabbval för att starta Steam Big Picture / Gamescope
- [ ] Välkomstguide vid första start (språk, konton, appar, moln)

## Fas 4 – Egen distribution på riktigt
- [x] Signering med **cosign** (slås på med hemligheten SIGNING_SECRET, se README)
- [x] Egen installations-ISO (interaktiv Anaconda via bootc-image-builder, byggs i Actions)
- [ ] Live-ISO där man kan prova Kula OS innan installation
- [ ] Eget namn och egen logga i `/usr/lib/os-release` och på uppstartsskärmen
- [ ] Hemsida + nedladdningssida

## Kända begränsningar i v0.1
- Startmenyn fäster program med högerklick (i Alla program/sök) och tar bort fästa med högerklick. En riktig högerklicksmeny kommer senare.
- Fönsterramens grafik är en första version. Storlekarna i `KulaBlarc` kan behöva justeras efter att du sett den på riktigt.
- Projektet är inte byggt och testat på en riktig dator ännu. Första steget är `just build` + `just vm`.
