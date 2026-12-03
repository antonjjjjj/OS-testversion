#!/usr/bin/env bash
# Körs inne i avbildningen under bygget. Allt här hamnar i det färdiga OS:et.
set -euxo pipefail

# --- Extra paket ----------------------------------------------------------
# Håll listan kort: allt som kan installeras som Flatpak installeras hellre
# vid första inloggningen (se klassisk-forsta-start), så hålls basen ren.
dnf5 install -y \
    rclone \
    fuse

# --- Vilken grafikvariant det här är (läses av klassisk-grafikkoll) -------
echo "${VARIANT:-amd-intel}" > /usr/share/klassisk-os/variant

# --- Appbutik: Bazzite använder Bazaar i stället för KDE Discover ---------
# Leta upp rätt programfil och skriv in den i dockan och startmenyn.
APPBUTIK=$(ls /usr/share/applications | grep -i -m1 'bazaar.*\.desktop$' || true)
if [[ -z "$APPBUTIK" ]]; then
    APPBUTIK=$(ls /usr/share/applications | grep -i -m1 'discover.*\.desktop$' || echo io.github.kolunmi.Bazaar.desktop)
fi
echo "Appbutik: $APPBUTIK"
grep -rl APPBUTIK /usr/share/plasma/plasmoids/se.klassiskos.* | xargs -r sed -i "s|APPBUTIK|${APPBUTIK}|g"

# --- Uppstartsskärm (Plymouth) med Trio-loggan -----------------------------
# Lösenordsrutan (t.ex. för diskkryptering) använder samma småbilder som
# Fedoras standardtema, så de kopieras in om de finns.
for f in entry bullet lock capslock keyboard keymap-render; do
    for kalla in spinner bgrt; do
        if [[ -f "/usr/share/plymouth/themes/$kalla/$f.png" ]]; then
            cp -n "/usr/share/plymouth/themes/$kalla/$f.png" /usr/share/plymouth/themes/klassisk/ || true
            break
        fi
    done
done
mkdir -p /etc/plymouth
if [[ -f /etc/plymouth/plymouthd.conf ]] && grep -q '^Theme=' /etc/plymouth/plymouthd.conf; then
    sed -i 's/^Theme=.*/Theme=klassisk/' /etc/plymouth/plymouthd.conf
else
    printf '[Daemon]\nTheme=klassisk\nShowDelay=0\n' > /etc/plymouth/plymouthd.conf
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
INLOGG=/usr/share/wallpapers/KlassiskInloggning/contents/images/1920x1080.png
if [[ -e /usr/lib/systemd/system/plasmalogin.service ]]; then
    # Måste ligga i själva plasmalogin.conf – inställningar i .conf.d ignoreras för bakgrunden
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --key WallpaperPluginId org.kde.image
    kwriteconfig6 --file /etc/plasmalogin.conf --group Greeter --group Wallpaper --group org.kde.image \
        --group General --key Image "file://$INLOGG"
    echo "Inloggning: Plasma Login Manager"
fi
if [[ -d /usr/share/sddm/themes/breeze ]]; then
    printf '[General]\ntype=image\nbackground=%s\n' "$INLOGG" > /usr/share/sddm/themes/breeze/theme.conf.user
    echo "Inloggning: SDDM (Breeze)"
fi

# --- Rättigheter på våra skript --------------------------------------------
chmod 0755 /usr/bin/klassisk-forsta-start /usr/bin/klassisk-grafikkoll

# --- Kontroll: temat finns där det ska ------------------------------------
test -f /usr/share/plasma/look-and-feel/se.klassiskos.desktop/metadata.json
test -f /usr/share/aurorae/themes/KlassiskBla/decoration.svg
test -f /usr/share/color-schemes/KlassiskBla.colors
test -f /usr/share/plasma/plasmoids/se.klassiskos.startmeny/contents/ui/main.qml
test -f /usr/share/plasma/plasmoids/se.klassiskos.docka/contents/ui/main.qml
test -f /usr/share/plymouth/themes/klassisk/klassisk.plymouth
test -f /usr/share/plasma/look-and-feel/se.klassiskos.desktop/contents/splash/Splash.qml

# Städa
dnf5 clean all
