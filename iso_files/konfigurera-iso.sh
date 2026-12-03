#!/usr/bin/env bash
# Körs av Titanoboa inne i Live-ISO:ns filsystem innan det packas.
# Lägger till installationsprogrammet och talar om vilken avbildning som ska installeras.
# AVBILDNING byts ut av .github/workflows/iso.yml.
set -eoux pipefail

# Installationsprogrammet (Anaconda för live-miljö) och stöd för btrfs
dnf install -y anaconda-live libblockdev-btrfs

# Installera Kula OS från GitHub, så att datorn sedan får uppdateringar därifrån.
# Installationen är interaktiv: man väljer själv språk, disk, kryptering och användare.
mkdir -p /usr/share/anaconda
cat > /usr/share/anaconda/interactive-defaults.ks <<'KS'
ostreecontainer --url=AVBILDNING --transport=registry --no-signature-verification
KS

# Saker som inte ska köras i live-miljön (de är till för installerade datorer)
systemctl disable kula-uppdateringskalla.service || true

# Genväg "Installera Kula OS" på live-skrivbordet och i dockans startmeny
if [[ -f /usr/share/applications/liveinst.desktop ]]; then
    sed -i 's/^Name=.*/Name=Installera Kula OS/' /usr/share/applications/liveinst.desktop
    sed -i 's|^Icon=.*|Icon=/usr/share/kula-os/start.svg|' /usr/share/applications/liveinst.desktop
    mkdir -p /etc/skel/Desktop
    cp /usr/share/applications/liveinst.desktop /etc/skel/Desktop/
    chmod +x /etc/skel/Desktop/liveinst.desktop
fi

dnf clean all
