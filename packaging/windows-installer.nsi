; Built from Linux by tools/build_windows_installer.sh (NSIS 3.09+).
Unicode true
Target amd64-unicode
RequestExecutionLevel user
ManifestDPIAware true
SetCompressor /SOLID lzma

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "WinVer.nsh"
!include "WordFunc.nsh"
!include "FileFunc.nsh"

!ifndef TKOK_PACKAGE_DIR
  !error "Pass TKOK_PACKAGE_DIR pointing to the exported Windows package."
!endif
!ifndef TKOK_OUT_FILE
  !error "Pass TKOK_OUT_FILE for the generated installer."
!endif
!ifndef TKOK_VERSION
  !error "Pass TKOK_VERSION from game/project.godot."
!endif
!define TKOK_UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\TKoK"

Name "TKoK"
OutFile "${TKOK_OUT_FILE}"
InstallDir "$LOCALAPPDATA\Programs\TKoK"
InstallDirRegKey HKCU "${TKOK_UNINSTALL_KEY}" "InstallLocation"
BrandingText "TKoK - standalone combat prototype"
VIProductVersion "${TKOK_VERSION}.0"
VIAddVersionKey /LANG=1033 "ProductName" "TKoK"
VIAddVersionKey /LANG=1033 "FileDescription" "TKoK per-user setup"
VIAddVersionKey /LANG=1033 "FileVersion" "${TKOK_VERSION}"
VIAddVersionKey /LANG=1033 "LegalCopyright" "Engine and third-party notices included with the game."

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Install the TKoK Warrior combat prototype for your Windows account.$\r$\n$\r$\nClose TKoK before installing or updating.$\r$\n$\r$\nSaved games are kept separately in your account's TKoK data folder. Updates and uninstalling preserve them."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\TKoK.exe"
!define MUI_FINISHPAGE_RUN_UNCHECKED
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Remove TKoK from your computer? Saved games in your account's TKoK data folder will be kept."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  SetShellVarContext current
  SetRegView 64
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_OK|MB_ICONSTOP "TKoK requires Windows 10 or later (x64)." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  ReadRegStr $0 HKCU "${TKOK_UNINSTALL_KEY}" "DisplayVersion"
  ${If} $0 != ""
    ${VersionCompare} "$0" "${TKOK_VERSION}" $1
    ${If} $1 == 1
      MessageBox MB_OK|MB_ICONSTOP "A newer version of TKoK is already installed. This setup cannot replace it." /SD IDOK
      SetErrorLevel 1
      Abort
    ${EndIf}
  ${EndIf}
FunctionEnd

Section "TKoK game (required)" GameSection
  SectionIn RO
  SetShellVarContext current
  SetRegView 64
  SetOutPath "$INSTDIR"
  ; Fail before replacing files when a running game holds its executable open.
  IfFileExists "$INSTDIR\TKoK.exe" 0 copy_files
  ClearErrors
  FileOpen $0 "$INSTDIR\TKoK.exe" a
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "Close TKoK and run setup again. The installed game cannot be updated while its files are in use or read-only." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  FileClose $0
copy_files:
  SetOverwrite on
  File "${TKOK_PACKAGE_DIR}/TKoK.exe"
  File "${TKOK_PACKAGE_DIR}/TKoK.pck"
  File "${TKOK_PACKAGE_DIR}/README.txt"
  File "${TKOK_PACKAGE_DIR}/GODOT-LICENSE.txt"
  File "${TKOK_PACKAGE_DIR}/GODOT-COPYRIGHT.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\TKoK"
  CreateShortcut "$SMPROGRAMS\TKoK\TKoK.lnk" "$INSTDIR\TKoK.exe"
  CreateShortcut "$SMPROGRAMS\TKoK\Uninstall TKoK.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "DisplayName" "TKoK"
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "DisplayVersion" "${TKOK_VERSION}"
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\TKoK.exe"
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "${TKOK_UNINSTALL_KEY}" "QuietUninstallString" '$\"$INSTDIR\Uninstall.exe$\" /S'
  WriteRegDWORD HKCU "${TKOK_UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${TKOK_UNINSTALL_KEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegDWORD HKCU "${TKOK_UNINSTALL_KEY}" "EstimatedSize" $0
SectionEnd

Section /o "Desktop shortcut" DesktopSection
  CreateShortcut "$DESKTOP\TKoK.lnk" "$INSTDIR\TKoK.exe"
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${GameSection} "The standalone game, engine, notices, Start menu shortcuts and uninstaller."
  !insertmacro MUI_DESCRIPTION_TEXT ${DesktopSection} "Also place a TKoK shortcut on your desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Function un.onInit
  SetShellVarContext current
  SetRegView 64
FunctionEnd

Section "Uninstall"
  IfFileExists "$INSTDIR\TKoK.exe" 0 remove_files
  ClearErrors
  FileOpen $0 "$INSTDIR\TKoK.exe" a
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "Close TKoK and run uninstall again. The installed game is in use or read-only." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  FileClose $0
remove_files:
  ; Explicit owned files only. Never recursively remove an installation folder
  ; or touch $APPDATA\TKoK, even if a user selected an existing directory.
  Delete "$INSTDIR\TKoK.exe"
  Delete "$INSTDIR\TKoK.pck"
  Delete "$INSTDIR\README.txt"
  Delete "$INSTDIR\GODOT-LICENSE.txt"
  Delete "$INSTDIR\GODOT-COPYRIGHT.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\TKoK\TKoK.lnk"
  Delete "$SMPROGRAMS\TKoK\Uninstall TKoK.lnk"
  RMDir "$SMPROGRAMS\TKoK"
  Delete "$DESKTOP\TKoK.lnk"
  DeleteRegKey HKCU "${TKOK_UNINSTALL_KEY}"
SectionEnd
