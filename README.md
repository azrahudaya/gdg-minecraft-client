# gdg-minecraft-client

[![release](https://img.shields.io/github/v/release/azrahudaya/gdg-minecraft-client)](https://github.com/azrahudaya/gdg-minecraft-client/releases/latest)
[![license](https://img.shields.io/github/license/azrahudaya/gdg-minecraft-client)](LICENSE)
![minecraft](https://img.shields.io/badge/minecraft-26.3-brightgreen)
![fabric](https://img.shields.io/badge/loader-fabric%200.20.1-blue)

One-click Fabric client for the GDG Minecraft server. Installs the loader, syncs client mods, and leaves the server vanilla.

Server: `mc-gdg.ajra.tech`

## Download

- Windows: [GDG-Minecraft-Setup.exe](https://github.com/azrahudaya/gdg-minecraft-client/releases/latest/download/GDG-Minecraft-Setup.exe)
- Linux: [gdg-minecraft-linux.zip](https://github.com/azrahudaya/gdg-minecraft-client/releases/latest/download/gdg-minecraft-linux.zip)

Step by step guide in Indonesian: https://join.ajra.tech/pack/TUTORIAL.txt

TLauncher: run the installer, then pick `fabric-loader-0.20.1-26.3` from the version dropdown. TLauncher ignores launcher profiles but reads the same `.minecraft/mods` folder.

Run the installer once, then open the Minecraft Launcher and pick the `GDG Minecraft 26.3` profile. The installer adds mods into `.minecraft`, so the pack updates on every re-run.

## What it installs

| Mod | Purpose |
| --- | --- |
| Sodium | rendering performance |
| LambDynamicLights | smooth dynamic light |
| FerriteCore | lower memory use |
| EntityCulling | skip hidden entities |
| ImmediatelyFast | faster HUD and text |
| Fabric API | loader API |
| Mod Menu | mod list screen |
| Shulker Box Tooltip | preview shulker contents |
| Mouse Tweaks | inventory drag helpers |

Every mod is client side and does not add items, blocks, or recipes.

## How it works

1. Finds Java 17+ on PATH or in the launcher runtime, otherwise downloads Temurin JRE 25.
2. Runs the Fabric installer for Minecraft 26.3, loader 0.20.1.
3. Runs the packwiz installer against `pack/pack.toml` to sync mods.
4. Renames the launcher profile to `GDG Minecraft 26.3`.

The server also pushes a required resource pack on join. That pack is served by the server, not by this installer.

## Manual install

```bash
java -jar packwiz-installer-bootstrap.jar -s client https://raw.githubusercontent.com/azrahudaya/gdg-minecraft-client/main/pack/pack.toml
```

Run it with the game directory as the working directory.

## Build

The Windows installer is built by GitHub Actions with NSIS on every tag.

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Uninstall

Windows: Settings > Apps > GDG Minecraft client. Linux: delete the mods from `~/.minecraft/mods`. The mod jar files are named after the pack entries.

## License

MIT
