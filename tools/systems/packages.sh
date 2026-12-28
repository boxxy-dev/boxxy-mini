# What a desktop on each system already has, but its image for servers doesn't. Mesa draws without a graphics card.
SYSTEMS=(ubuntu:24.04 ubuntu:26.04 fedora:latest archlinux:latest)
packages_of() {
    case $1 in
        ubuntu:*) echo ca-certificates curl dbus desktop-file-utils fonts-dejavu-core fonts-noto-color-emoji libdbus-1-3 libfontconfig1 libfreetype6 libharfbuzz0b libwayland-client0 libxcb-randr0 libxkbcommon0 libvulkan1 mesa-vulkan-drivers xkb-data ;;
        fedora:*) echo dbus-daemon dbus-libs desktop-file-utils findutils fontconfig freetype google-noto-color-emoji-fonts google-noto-sans-mono-vf-fonts harfbuzz libwayland-client libxcb libxkbcommon mesa-vulkan-drivers util-linux vulkan-loader xkeyboard-config ;;
        archlinux:*) echo dbus desktop-file-utils fontconfig freetype2 harfbuzz libxcb libxkbcommon noto-fonts-emoji ttf-dejavu vulkan-icd-loader vulkan-swrast wayland xkeyboard-config ;;
    esac
}
