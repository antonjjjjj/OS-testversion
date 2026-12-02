# Kör med `just <kommando>` på en Linux-dator med podman (t.ex. Bazzite/Fedora).
image_name := "klassisk-os"
tag := "latest"
bib := "quay.io/centos-bootc/bootc-image-builder:latest"

# Bygg OS-avbildningen lokalt
build:
    sudo podman build --pull=newer -t localhost/{{image_name}}:{{tag}} .

# Gör en virtuell disk (qcow2) att testa i en VM, t.ex. GNOME Boxes eller virt-manager
vm: build
    mkdir -p output
    sudo podman run --rm -it --privileged \
        --security-opt label=type:unconfined_t \
        -v ./output:/output \
        -v ./disk_config/disk.toml:/config.toml:ro \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        {{bib}} --type qcow2 --rootfs btrfs --local \
        localhost/{{image_name}}:{{tag}}

# Byt din nuvarande Bazzite/Fedora Atomic-installation till den lokala avbildningen
switch-local: build
    sudo bootc switch --transport containers-storage localhost/{{image_name}}:{{tag}}
    @echo "Starta om datorn för att köra Klassisk OS."

# Kontrollera skript och SVG-filer
check:
    bash -n build_files/build.sh
    bash -n system_files/usr/bin/klassisk-forsta-start
    for f in $(find system_files -name '*.svg'); do xmllint --noout "$f"; done
