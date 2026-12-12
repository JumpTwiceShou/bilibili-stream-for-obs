Unicode true
RequestExecutionLevel admin

!include "MUI2.nsh"
!include "x64.nsh"

!ifndef PLUGIN_SOURCE_DIR
  !error "PLUGIN_SOURCE_DIR is required."
!endif
!ifndef PLUGIN_NAME
  !error "PLUGIN_NAME is required."
!endif
!ifndef PLUGIN_DISPLAY_NAME
  !define PLUGIN_DISPLAY_NAME "${PLUGIN_NAME}"
!endif
!ifndef PLUGIN_VERSION
  !define PLUGIN_VERSION "0.0.0"
!endif
!ifndef PLUGIN_VERSION_NUMERIC
  !define PLUGIN_VERSION_NUMERIC "0.0.0.0"
!endif
!ifndef PLUGIN_PUBLISHER
  !define PLUGIN_PUBLISHER "${PLUGIN_NAME}"
!endif
!ifndef PLUGIN_WEBSITE
  !define PLUGIN_WEBSITE ""
!endif
!ifndef OUTPUT_FILE
  !error "OUTPUT_FILE is required."
!endif

Name "${PLUGIN_DISPLAY_NAME}"
Caption "${PLUGIN_DISPLAY_NAME} ${PLUGIN_VERSION} Setup"
OutFile "${OUTPUT_FILE}"
InstallDir "$%ALLUSERSPROFILE%\obs-studio\plugins\${PLUGIN_NAME}"
InstallDirRegKey HKLM "Software\${PLUGIN_NAME}" "InstallDir"
BrandingText "${PLUGIN_DISPLAY_NAME} ${PLUGIN_VERSION}"
CRCCheck on
SetCompressor /SOLID lzma
SetDatablockOptimize on
XPStyle on
ShowInstDetails show
ShowUninstDetails show

VIProductVersion "${PLUGIN_VERSION_NUMERIC}"
VIAddVersionKey "ProductName" "${PLUGIN_DISPLAY_NAME}"
VIAddVersionKey "ProductVersion" "${PLUGIN_VERSION}"
VIAddVersionKey "CompanyName" "${PLUGIN_PUBLISHER}"
VIAddVersionKey "FileDescription" "${PLUGIN_DISPLAY_NAME} Setup"
VIAddVersionKey "FileVersion" "${PLUGIN_VERSION}"
VIAddVersionKey "LegalCopyright" "${PLUGIN_PUBLISHER}"

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Install ${PLUGIN_DISPLAY_NAME}"
!define MUI_WELCOMEPAGE_TEXT "This wizard installs ${PLUGIN_DISPLAY_NAME} ${PLUGIN_VERSION} for OBS Studio.$\r$\n$\r$\nClose OBS Studio before continuing."
!define MUI_DIRECTORYPAGE_TEXT_TOP "Select the plugin folder. The default location matches the current OBS Studio plugin layout."
!define MUI_FINISHPAGE_TITLE "${PLUGIN_DISPLAY_NAME} is installed"
!define MUI_FINISHPAGE_TEXT "Start OBS Studio to load the plugin.$\r$\n$\r$\nThe installer can be run again to upgrade or use Windows Apps & Features to uninstall."

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Function .onInit
  SetShellVarContext all
  SetRegView 64

  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "${PLUGIN_DISPLAY_NAME} requires 64-bit Windows."
    Abort
  ${EndIf}
FunctionEnd

Function un.onInit
  SetShellVarContext all
  SetRegView 64
  ReadRegStr $INSTDIR HKLM "Software\${PLUGIN_NAME}" "InstallDir"
FunctionEnd

Section "Install"
  SetOutPath "$INSTDIR"
  File /r "${PLUGIN_SOURCE_DIR}\*"

  WriteUninstaller "$INSTDIR\uninstall.exe"
  WriteRegStr HKLM "Software\${PLUGIN_NAME}" "InstallDir" "$INSTDIR"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "DisplayName" "${PLUGIN_DISPLAY_NAME}"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "DisplayVersion" "${PLUGIN_VERSION}"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "Publisher" "${PLUGIN_PUBLISHER}"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "DisplayIcon" "$INSTDIR\uninstall.exe"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "URLInfoAbout" "${PLUGIN_WEBSITE}"
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "UninstallString" "$\"$INSTDIR\uninstall.exe$\""
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "QuietUninstallString" "$\"$INSTDIR\uninstall.exe$\" /S"
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "NoModify" 1
  WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\${PLUGIN_NAME}.dll"
  Delete "$INSTDIR\${PLUGIN_NAME}.pdb"
  Delete "$INSTDIR\uninstall.exe"
  RMDir /r "$INSTDIR\data"
  RMDir "$INSTDIR"

  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}"
  DeleteRegKey HKLM "Software\${PLUGIN_NAME}"
SectionEnd
