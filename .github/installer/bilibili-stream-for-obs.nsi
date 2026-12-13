Unicode true
RequestExecutionLevel admin

!include "MUI2.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"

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
InstallDir ""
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
!define MUI_DIRECTORYPAGE_TEXT_TOP "Select the plugin folder ending in plugins\${PLUGIN_NAME}. Close OBS before upgrading."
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

  ${If} $INSTDIR == ""
    ReadRegStr $INSTDIR HKLM "Software\${PLUGIN_NAME}" "InstallDir"
    ${If} $INSTDIR == ""
      StrCpy $INSTDIR "$APPDATA\obs-studio\plugins\${PLUGIN_NAME}"
    ${EndIf}
  ${EndIf}

  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "${PLUGIN_DISPLAY_NAME} requires 64-bit Windows."
    Abort
  ${EndIf}
FunctionEnd

!macro CheckPluginPath verify
  ${GetFileName} "$INSTDIR" $0
  ${GetParent} "$INSTDIR" $1
  ${GetFileName} "$1" $2
  ${If} $0 != "${PLUGIN_NAME}"
  ${OrIf} $2 != "plugins"
    !if ${verify} == 0
      MessageBox MB_ICONSTOP "Choose a folder ending in plugins\${PLUGIN_NAME}." /SD IDOK
      SetErrorLevel 2
    !endif
    Abort
  ${EndIf}
!macroend

Function .onVerifyInstDir
  !insertmacro CheckPluginPath 1
FunctionEnd

Function un.onInit
  SetShellVarContext all
  SetRegView 64
  !insertmacro CheckPluginPath 0
FunctionEnd

Section "Install"
  !insertmacro CheckPluginPath 0
  SetOutPath "$INSTDIR"
  File "${PLUGIN_SOURCE_DIR}\${PLUGIN_NAME}.dll"
  File /nonfatal "${PLUGIN_SOURCE_DIR}\${PLUGIN_NAME}.pdb"
  SetOutPath "$INSTDIR\bin\64bit"
  File "${PLUGIN_SOURCE_DIR}\bin\64bit\${PLUGIN_NAME}.dll"
  SetOutPath "$INSTDIR\data\locale"
  File "${PLUGIN_SOURCE_DIR}\data\locale\en-US.ini"
  File "${PLUGIN_SOURCE_DIR}\data\locale\zh-CN.ini"
  SetOutPath "$INSTDIR\data\proxy"
  File "${PLUGIN_SOURCE_DIR}\data\proxy\sing-box.exe"
  File "${PLUGIN_SOURCE_DIR}\data\proxy\LICENSE"
  SetOutPath "$INSTDIR"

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
  Delete "$INSTDIR\bin\64bit\${PLUGIN_NAME}.dll"
  Delete "$INSTDIR\data\locale\en-US.ini"
  Delete "$INSTDIR\data\locale\zh-CN.ini"
  Delete "$INSTDIR\data\proxy\sing-box.exe"
  Delete "$INSTDIR\data\proxy\LICENSE"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR\bin\64bit"
  RMDir "$INSTDIR\bin"
  RMDir "$INSTDIR\data\locale"
  RMDir "$INSTDIR\data\proxy"
  RMDir "$INSTDIR\data"
  RMDir "$INSTDIR"

  ReadRegStr $0 HKLM "Software\${PLUGIN_NAME}" "InstallDir"
  ${If} $0 == $INSTDIR
    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PLUGIN_NAME}"
    DeleteRegValue HKLM "Software\${PLUGIN_NAME}" "InstallDir"
    DeleteRegKey /ifempty HKLM "Software\${PLUGIN_NAME}"
  ${EndIf}
SectionEnd
