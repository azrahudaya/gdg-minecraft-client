#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
if [ ! -f packwiz-installer-bootstrap.jar ]; then
  curl -Lfo packwiz-installer-bootstrap.jar https://join.ajra.tech/pack/mods/packwiz-installer-bootstrap.jar
fi
java -jar packwiz-installer-bootstrap.jar -s client https://join.ajra.tech/pack/mods/pack.toml
echo "Mods siap. Set game directory profile Fabric 26.3 ke folder ini."
