$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Host.UI.RawUI.WindowTitle = "GDG Minecraft installer"
trap { Write-Host ""; Write-Host "GAGAL: $_" -ForegroundColor Red; exit 1 }

$packUrl = "https://raw.githubusercontent.com/azrahudaya/gdg-minecraft-client/main/pack/pack.toml"
$mcVersion = "26.3"
$loaderVersion = "0.20.1"
$mcDir = Join-Path $env:APPDATA ".minecraft"

Write-Host "=== GDG Minecraft installer ===" -ForegroundColor Cyan
if (-not (Test-Path $mcDir)) {
  throw "Folder .minecraft belum ada. Install Minecraft Launcher atau TLauncher dan buka sekali dulu."
}
$profilesFile = Join-Path $mcDir "launcher_profiles.json"
if (-not (Test-Path $profilesFile)) {
  [IO.File]::WriteAllText($profilesFile, '{"profiles":{},"settings":{},"version":3}', (New-Object System.Text.UTF8Encoding($false)))
}

function Get-JavaMajor($exe) {
  try {
    $out = (& $exe -version 2>&1 | Out-String)
    if ($out -match 'version "(\d+)') { return [int]$Matches[1] }
  } catch { }
  return 0
}

$java = $null
$cmd = Get-Command java -ErrorAction SilentlyContinue
if ($cmd) {
  if ((Get-JavaMajor $cmd.Source) -ge 17) { $java = $cmd.Source }
}
if (-not $java) {
  $runtimeRoot = Join-Path $mcDir "runtime"
  if (Test-Path $runtimeRoot) {
    foreach ($dir in (Get-ChildItem $runtimeRoot -Directory | Sort-Object Name -Descending)) {
      $exe = Join-Path $dir.FullName "bin\java.exe"
      if ((Test-Path $exe) -and ((Get-JavaMajor $exe) -ge 17)) { $java = $exe; break }
    }
  }
}
if (-not $java) {
  Write-Host "Java belum ada. Download Temurin JRE 25, sekitar 50 MB..." -ForegroundColor Yellow
  $zip = Join-Path $env:TEMP "temurin-jre25.zip"
  $jreDir = Join-Path $env:LOCALAPPDATA "GDG-Minecraft\jre"
  Invoke-WebRequest -Uri "https://api.adoptium.net/v3/binary/latest/25/ga/windows/x64/jre/hotspot/normal/eclipse" -OutFile $zip
  if (Test-Path $jreDir) { Remove-Item $jreDir -Recurse -Force }
  Expand-Archive -Path $zip -DestinationPath $jreDir -Force
  Remove-Item $zip -Force
  $exe = Get-ChildItem $jreDir -Recurse -Filter java.exe | Select-Object -First 1
  if (-not $exe) { throw "Gagal menyiapkan Java." }
  $java = $exe.FullName
}
Write-Host "Java: $java"

Write-Host "1/2 Memasang Fabric loader $loaderVersion untuk Minecraft $mcVersion..." -ForegroundColor Cyan
& $java -jar (Join-Path $PSScriptRoot "fabric-installer.jar") client -dir $mcDir -mcversion $mcVersion -loader $loaderVersion
if ($LASTEXITCODE -ne 0) { throw "Fabric installer gagal, kode $LASTEXITCODE." }

Write-Host "2/2 Sinkronisasi mods..." -ForegroundColor Cyan
Push-Location $mcDir
try {
  & $java -jar (Join-Path $PSScriptRoot "packwiz-installer-bootstrap.jar") -s client $packUrl
  if ($LASTEXITCODE -ne 0) { throw "Sinkronisasi mods gagal, kode $LASTEXITCODE." }
} finally {
  Pop-Location
}

# rename the Fabric profile so it is easy to find in the launcher
try {
  $lp = Join-Path $mcDir "launcher_profiles.json"
  Copy-Item $lp "$lp.gdg-backup" -Force
  $obj = [IO.File]::ReadAllText($lp) | ConvertFrom-Json
  $prof = $obj.profiles.PSObject.Properties | Where-Object {
    $_.Value.lastVersionId -like "fabric-loader-$loaderVersion-$mcVersion*" -or $_.Name -like "fabric-loader-$mcVersion*"
  } | Select-Object -First 1
  if ($prof) {
    $prof.Value | Add-Member -NotePropertyName name -NotePropertyValue "GDG Minecraft $mcVersion" -Force
    $json = $obj | ConvertTo-Json -Depth 30
    [IO.File]::WriteAllText($lp, $json, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Profile launcher diganti nama jadi GDG Minecraft $mcVersion."
  }
} catch {
  Write-Host "Catatan: gagal ganti nama profile, nggak masalah. Pilih profile Fabric yang ada."
}

Write-Host ""
Write-Host "Selesai. Buka Minecraft Launcher, pilih profile GDG Minecraft $mcVersion." -ForegroundColor Green
Write-Host "Di TLauncher: pilih versi fabric-loader-$loaderVersion-$mcVersion di dropdown." -ForegroundColor Green
Write-Host "Server: mc-gdg.ajra.tech"
Start-Sleep -Seconds 2
exit 0
