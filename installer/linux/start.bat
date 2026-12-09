@echo off
cd /d "%~dp0"
echo === GDG Minecraft mod sync ===
if not exist packwiz-installer-bootstrap.jar (
  echo Downloading installer...
  powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://join.ajra.tech/pack/mods/packwiz-installer-bootstrap.jar' -OutFile 'packwiz-installer-bootstrap.jar'"
)
java -jar packwiz-installer-bootstrap.jar -s client https://join.ajra.tech/pack/mods/pack.toml
if errorlevel 1 (
  echo.
  echo Sync gagal. Cek Java terpasang dan koneksi internet.
  pause
  exit /b 1
)
echo.
echo Mods siap. Buka launcher, pilih profile Fabric 26.3, game directory = folder ini.
pause
