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

# --- Rättigheter på våra skript --------------------------------------------
chmod 0755 /usr/bin/klassisk-forsta-start /usr/bin/klassisk-grafikkoll

# --- Kontroll: temat finns där det ska ------------------------------------
test -f /usr/share/plasma/look-and-feel/se.klassiskos.desktop/metadata.json
test -f /usr/share/aurorae/themes/KlassiskBla/decoration.svg
test -f /usr/share/color-schemes/KlassiskBla.colors
test -f /usr/share/plasma/plasmoids/se.klassiskos.startmeny/contents/ui/main.qml
test -f /usr/share/plasma/plasmoids/se.klassiskos.docka/contents/ui/main.qml

# Städa
dnf5 clean all
