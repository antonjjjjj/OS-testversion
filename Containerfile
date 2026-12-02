# Klassisk OS – XP-inspirerat skrivbord ovanpå en modern, atomär Linux-bas.
#
# Basen är Bazzite (KDE Plasma-varianten) från Universal Blue. Den ger oss
# direkt: Steam/Proton, moderna GPU-drivrutiner, HiDPI, Wayland, signerad
# kärna för Secure Boot och automatiska, atomära uppdateringar med rollback.
# Vi lägger bara till vårt eget utseende och våra egna standardval.
#
# Byt bas här om du vill:
#   ghcr.io/ublue-os/bazzite:stable          – AMD/Intel-grafik
#   ghcr.io/ublue-os/bazzite-nvidia-open:stable – NVIDIA GTX 16 / RTX
#   ghcr.io/ublue-os/bazzite-nvidia:stable      – NVIDIA GTX 900 / 1000
# (GitHub bygger alla tre automatiskt, se .github/workflows/build.yml)
#   ghcr.io/ublue-os/aurora:stable           – KDE utan spelfokus
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite:stable

FROM scratch AS ctx
COPY build_files /build_files

FROM ${BASE_IMAGE}
ARG VARIANT=amd-intel

# Våra filer (tema, bakgrund, standardinställningar, skript)
COPY system_files/ /

RUN --mount=type=bind,from=ctx,source=/build_files,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=tmpfs,dst=/tmp \
    VARIANT="${VARIANT}" bash /ctx/build_files/build.sh

# Kontrollerar att avbildningen följer bootc:s regler
RUN bootc container lint
