#!/usr/bin/env bash
# Körs inne i avbildningen under bygget. Allt här hamnar i det färdiga OS:et.
set -euxo pipefail

# --- Extra paket ----------------------------------------------------------
# Håll listan kort: allt som kan installeras som Flatpak installeras hellre
# vid första inloggningen (se klassik-forsta-start), så hålls basen ren.
dnf5 install -y \
    rclone \
    fuse

# --- Vilken grafikvariant det här är (läses av klassik-grafikkoll) -------
echo "${VARIANT:-amd-intel}" > /usr/share/klassik-os/variant

# --- Rättigheter på våra skript --------------------------------------------
chmod 0755 /usr/bin/klassik-forsta-start /usr/bin/klassik-grafikkoll

# --- Kontroll: temat finns där det ska ------------------------------------
test -f /usr/share/plasma/look-and-feel/se.klassikos.desktop/metadata.json
test -f /usr/share/aurorae/themes/KlassikBla/decoration.svg
test -f /usr/share/color-schemes/KlassikBla.colors

# Städa
dnf5 clean all
