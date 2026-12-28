# Boxxy Mini

**[Boxxy](https://github.com/boxxy-dev/boxxy) without the AI: a fast, GPU-drawn Linux terminal, written in [Blood](https://github.com/anomalyco/blood).**

Boxxy Mini has Boxxy's terminal, themes and look, and nothing of its AI. It is also the testing ground for moving Boxxy from Rust to Blood: what works here will become the base of the full Boxxy.

It is early, and so is Blood. Expect rough edges.

## Install

For Linux on x86_64, with glibc 2.38 or newer (Ubuntu 24.04, Fedora, Arch and others):

```bash
curl -fsSL https://raw.githubusercontent.com/boxxy-dev/boxxy-mini/main/tools/release/install.sh | sh
```

It goes to `~/.local/boxxy-mini` and tells you when there is a new version. To remove it again, or to go back to the version before the last update:

```bash
curl -fsSL https://raw.githubusercontent.com/boxxy-dev/boxxy-mini/main/tools/release/install.sh | sh -s -- --uninstall
curl -fsSL https://raw.githubusercontent.com/boxxy-dev/boxxy-mini/main/tools/release/install.sh | sh -s -- --back
```

**Nix**

```bash
nix run github:boxxy-dev/boxxy-mini
```

Outside of NixOS, programs from Nix don't find the graphics driver by themselves. Use the script above there, or [nixGL](https://github.com/nix-community/nixGL).

## Build it yourself

You need `clang` 19 or newer, `curl`, `git`, `tar`, `unzip`, and the development files of D-Bus, Fontconfig, FreeType, HarfBuzz, Wayland, libxcb and libxkbcommon. Blood itself is downloaded the first time.

```bash
./dev run
```

**For packagers:** `./dev package "$pkgdir/usr"` builds a release without self-update and puts all files in place. `./dev setup` does all the downloading beforehand.

## License

[MIT](LICENSE)
