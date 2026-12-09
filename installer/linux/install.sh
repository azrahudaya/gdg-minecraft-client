#!/usr/bin/env bash
set -euo pipefail

PACK_URL="https://raw.githubusercontent.com/azrahudaya/gdg-minecraft-client/main/pack/pack.toml"
MC_VERSION="26.3"
LOADER_VERSION="0.20.1"
MC_DIR="$HOME/.minecraft"
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== GDG Minecraft installer ==="

if [ ! -d "$MC_DIR" ]; then
  echo "Folder .minecraft belum siap. Buka Minecraft Launcher atau TLauncher sekali, lalu jalankan lagi."
  exit 1
fi
if [ ! -f "$MC_DIR/launcher_profiles.json" ]; then
  printf '{"profiles":{},"settings":{},"version":3}' > "$MC_DIR/launcher_profiles.json"
fi

java_major() {
  "$1" -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -1
}

JAVA=""
if command -v java >/dev/null 2>&1; then
  if [ "$(java_major "$(command -v java)")" -ge 17 ] 2>/dev/null; then
    JAVA="$(command -v java)"
  fi
fi

if [ -z "$JAVA" ] && [ -d "$MC_DIR/runtime" ]; then
  for d in "$MC_DIR"/runtime/*/bin/java; do
    [ -x "$d" ] || continue
    if [ "$(java_major "$d")" -ge 17 ] 2>/dev/null; then JAVA="$d"; break; fi
  done
fi

if [ -z "$JAVA" ]; then
  echo "Java belum ada. Download Temurin JRE 25..."
  JRE_DIR="$HOME/.local/opt/gdg-jre"
  mkdir -p "$JRE_DIR"
  curl -Lfo /tmp/gdg-jre.tar.gz "https://api.adoptium.net/v3/binary/latest/25/ga/linux/x64/jre/hotspot/normal/eclipse"
  rm -rf "$JRE_DIR"
  mkdir -p "$JRE_DIR"
  tar xzf /tmp/gdg-jre.tar.gz -C "$JRE_DIR" --strip-components=1
  rm -f /tmp/gdg-jre.tar.gz
  JAVA="$JRE_DIR/bin/java"
fi
echo "Java: $JAVA"

FABRIC_JAR="$BASE_DIR/fabric-installer.jar"
if [ ! -f "$FABRIC_JAR" ]; then
  curl -Lfo "$FABRIC_JAR" "https://maven.fabricmc.net/net/fabricmc/fabric-installer/1.1.2/fabric-installer-1.1.2.jar"
fi

echo "1/2 Memasang Fabric loader $LOADER_VERSION untuk Minecraft $MC_VERSION..."
"$JAVA" -jar "$FABRIC_JAR" client -dir "$MC_DIR" -mcversion "$MC_VERSION" -loader "$LOADER_VERSION"

echo "2/2 Sinkronisasi mods..."
BOOTSTRAP="$BASE_DIR/packwiz-installer-bootstrap.jar"
if [ ! -f "$BOOTSTRAP" ]; then
  curl -Lfo "$BOOTSTRAP" "https://github.com/packwiz/packwiz-installer-bootstrap/releases/download/v0.0.3/packwiz-installer-bootstrap.jar"
fi
( cd "$MC_DIR" && "$JAVA" -jar "$BOOTSTRAP" -s client "$PACK_URL" )

python3 - "$MC_DIR/launcher_profiles.json" "$LOADER_VERSION" "$MC_VERSION" <<'PY'
import json, sys
path, loader, mc = sys.argv[1:4]
try:
    with open(path) as f:
        data = json.load(f)
    for key, prof in data.get("profiles", {}).items():
        last = prof.get("lastVersionId", "")
        if last.startswith(f"fabric-loader-{loader}-{mc}") or key.startswith(f"fabric-loader-{mc}"):
            prof["name"] = f"GDG Minecraft {mc}"
    with open(path, "w") as f:
        json.dump(data, f)
    print("Profile launcher diganti nama jadi GDG Minecraft", mc)
except Exception as exc:
    print("Catatan: gagal ganti nama profile:", exc)
PY

echo ""
echo "Selesai. Buka Minecraft Launcher, pilih profile GDG Minecraft $MC_VERSION."
echo "Di TLauncher: pilih versi fabric-loader-$LOADER_VERSION-$MC_VERSION di dropdown."
echo "Server: mc-gdg.ajra.tech"
