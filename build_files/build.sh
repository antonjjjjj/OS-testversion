#!/usr/bin/env bash
# Körs inne i avbildningen under bygget. Allt här hamnar i det färdiga OS:et.
set -euxo pipefail

# --- Extra paket ----------------------------------------------------------
# Håll listan kort: allt som kan installeras som Flatpak installeras hellre
# vid första inloggningen (se kula-forsta-start), så hålls basen ren.
dnf5 install -y \
    rclone \
    fuse

# --- Vilken grafikvariant det här är (läses av kula-grafikkoll) -------
echo "${VARIANT:-amd-intel}" > /usr/share/kula-os/variant

# --- Appbutik: Bazzite använder Bazaar i stället för KDE Discover ---------
# Leta upp rätt programfil och skriv in den i dockan och startmenyn.
APPBUTIK=$(ls /usr/share/applications | grep -i -m1 'bazaar.*\.desktop$' || true)
if [[ -z "$APPBUTIK" ]]; then
    APPBUTIK=$(ls /usr/share/applications | grep -i -m1 'discover.*\.desktop$' || echo io.github.kolunmi.Bazaar.desktop)
fi
echo "Appbutik: $APPBUTIK"
grep -rl APPBUTIK /usr/share/plasma/plasmoids/se.kulaos.* | xargs -r sed -i "s|APPBUTIK|${APPBUTIK}|g"

# --- Uppstartsskärm (Plymouth) med Trio-loggan -----------------------------
# Lösenordsrutan (t.ex. för diskkryptering) använder samma småbilder som
# Fedoras standardtema, så de kopieras in om de finns.
for f in entry bullet lock capslock keyboard keymap-render; do
    for kalla in spinner bgrt; do
        if [[ -f "/usr/share/plymouth/themes/$kalla/$f.png" ]]; then
            cp -n "/usr/share/plymouth/themes/$kalla/$f.png" /usr/share/plymouth/themes/kula/ || true
            break
        fi
    done
done
mkdir -p /etc/plymouth
if [[ -f /etc/plymouth/plymouthd.conf ]] && grep -q '^Theme=' /etc/plymouth/plymouthd.conf; then
    sed -i 's/^Theme=.*/Theme=kula/' /etc/plymouth/plymouthd.conf
else
    printf '[Daemon]\nTheme=kula\nShowDelay=0\n' > /etc/plymouth/plymouthd.conf
fi
# Uppstartsskärmen ligger i initramfs, så den byggs om med det nya temat.
# Misslyckas det behålls den gamla (OS:et startar ändå, bara med Bazzites skärm).
KVER=$(ls /usr/lib/modules | sort -V | tail -n1)
if command -v dracut >/dev/null && [[ -n "$KVER" ]]; then
    if dracut --no-hostonly --kver "$KVER" --reproducible --zstd --add ostree \
              -f "/tmp/initramfs-$KVER.img"; then
        mv "/tmp/initramfs-$KVER.img" "/usr/lib/modules/$KVER/initramfs.img"
        chmod 0600 "/usr/lib/modules/$KVER/initramfs.img"
    else
        echo "VARNING: kunde inte bygga om initramfs – behåller Bazzites uppstartsskärm"
    fi
fi

# --- Inloggningsskärmens bakgrund ------------------------------------------
# Nya Fedora/Bazzite använder Plasma Login Manager (fast Breeze-tema, men egen
# bakgrund går att sätta). Äldre använder SDDM. Vi sätter bakgrunden för båda.
INLOGG_PAKET=/usr/share/wallpapers/KulaInloggning/              # Plasma väljer rätt storlek själv
INLOGG=/usr/share/wallpapers/KulaInloggning/contents/images/1920x1080.png   # SDDM vill ha en fil
if [[ -e /usr/lib/systemd/system/plasmalogin.service ]]; then
    # Måste ligga i själva plasmalogin.conf – inställningar i .conf.d ignoreras för bakgrunden
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --key WallpaperPluginId org.kde.image
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image \
        --group General --key Image "file://$INLOGG_PAKET"
    echo "Inloggning: Plasma Login Manager"
fi
if [[ -d /usr/share/sddm/themes/breeze ]]; then
    printf '[General]\ntype=image\nbackground=%s\n' "$INLOGG" > /usr/share/sddm/themes/breeze/theme.conf.user
    echo "Inloggning: SDDM (Breeze)"
fi

# --- Låsskärmen (efter viloläge) får samma bakgrund som inloggningen ---------
# Systemstandard för alla användare; första-start-skriptet sätter den också per användare.
kwriteconfig6 --file /etc/xdg/kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
kwriteconfig6 --file /etc/xdg/kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image \
    --group General --key Image "file://$INLOGG_PAKET"

# --- Signerade uppdateringar ------------------------------------------------
# Om den publika nyckeln finns i avbildningen talar vi om för systemet att
# Kula OS-avbildningar måste vara signerade med den. Kontrollen gäller datorer
# som bytt med --enforce-container-sigpolicy (se README).
if [[ -f /etc/pki/containers/kula-os.pub ]] && command -v jq >/dev/null; then
    POLICY=/etc/containers/policy.json
    jq --arg r "ghcr.io/antonjjjjj" \
       '.transports.docker[$r] = [{"type":"sigstoreSigned","keyPath":"/etc/pki/containers/kula-os.pub","signedIdentity":{"type":"matchRepository"}}]' \
       "$POLICY" > /tmp/policy.json && mv /tmp/policy.json "$POLICY"
    mkdir -p /etc/containers/registries.d
    printf 'docker:\n  ghcr.io/antonjjjjj:\n    use-sigstore-attachments: true\n' > /etc/containers/registries.d/kula-os.yaml
    echo "Signeringspolicy: på"
else
    echo "Signeringspolicy: av (ingen publik nyckel i system_files/etc/pki/containers/kula-os.pub)"
fi

# --- Rättigheter på våra skript --------------------------------------------
chmod 0755 /usr/bin/kula-forsta-start /usr/bin/kula-grafikkoll /usr/libexec/kula-uppdateringskalla
systemctl enable kula-uppdateringskalla.service

# --- Kontroll: temat finns där det ska ------------------------------------
test -f /usr/share/plasma/look-and-feel/se.kulaos.desktop/metadata.json
test -f /usr/share/aurorae/themes/KulaBla/decoration.svg
test -f /usr/share/color-schemes/KulaBla.colors
test -f /usr/share/plasma/plasmoids/se.kulaos.startmeny/contents/ui/main.qml
test -f /usr/share/plasma/plasmoids/se.kulaos.docka/contents/ui/main.qml
test -f /usr/share/plymouth/themes/kula/kula.plymouth
test -f /usr/share/icons/Kula/index.theme
test -f /usr/share/sounds/kula/stereo/desktop-login.oga
# Uppdatera ikoncachen för det nya ikonpaketet
gtk-update-icon-cache -f /usr/share/icons/Kula 2>/dev/null || true
test -f /usr/share/plasma/look-and-feel/se.kulaos.desktop/contents/splash/Splash.qml

# Städa
dnf5 clean all
