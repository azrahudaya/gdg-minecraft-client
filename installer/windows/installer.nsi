!include "MUI2.nsh"
!include "LogicLib.nsh"

Unicode true
Name "GDG Minecraft"
OutFile "GDG-Minecraft-Setup.exe"
InstallDir "$LOCALAPPDATA\GDG-Minecraft"
InstallDirRegKey HKCU "Software\GDGMinecraft" "InstallDir"
RequestExecutionLevel user
VIProductVersion "1.0.0.0"
VIAddVersionKey "ProductName" "GDG Minecraft"
VIAddVersionKey "FileDescription" "Fabric client installer for the GDG Minecraft server"
VIAddVersionKey "FileVersion" "1.0.0"
VIAddVersionKey "ProductVersion" "1.0.0"
VIAddVersionKey "LegalCopyright" "MIT, Azra Hudaya"

!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetOutPath "$INSTDIR"
  File "install.ps1"
  File /r "payload\*"

  DetailPrint "Menyiapkan Fabric dan mods, jangan tutup jendela ini..."
  ExecWait '"powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\install.ps1"' $0
  ${If} $0 != 0
    MessageBox MB_ICONSTOP "Instalasi gagal. Jalankan installer lagi, atau cek koneksi internet dan Java."
    Abort
  ${EndIf}

  WriteRegStr HKCU "Software\GDGMinecraft" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GDGMinecraft" "DisplayName" "GDG Minecraft client"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GDGMinecraft" "UninstallString" '"$INSTDIR\Uninstall.exe"'

  MessageBox MB_ICONINFORMATION "Selesai.$\r$\n$\r$\nMinecraft Launcher: pilih profile GDG Minecraft 26.3.$\r$\nTLauncher: pilih versi fabric-loader-0.20.1-26.3 di dropdown.$\r$\n$\r$\nServer: mc-gdg.ajra.tech"
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\install.ps1"
  Delete "$INSTDIR\fabric-installer.jar"
  Delete "$INSTDIR\packwiz-installer-bootstrap.jar"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GDGMinecraft"
  DeleteRegKey HKCU "Software\GDGMinecraft"
  MessageBox MB_ICONINFORMATION "Client dihapus. Folder mods di .minecraft dibiarkan, hapus manual kalau perlu."
SectionEnd
