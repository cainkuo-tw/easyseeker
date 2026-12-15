; ============================================================================
; EasySeeker Document Indexing System - NSIS Installer Script (NSIS 3.x)
; License: GNU General Public License v3.0 (GPLv3)
;
; Required files in the same directory:
;   1. EasySeeker2.9.119.exe
;   2. EasySeeker.html
;   3. *.pdf (User Manual PDF)
;   4. EasySeeker.ico
;   5. LICENSE
; ============================================================================

Unicode True
!include "MUI2.nsh"
!include "x64.nsh"

; --- Basic Info ---
!define APP_NAME        "EasySeeker"
!define APP_SHORT_NAME  "EasySeeker"
!define APP_VERSION     "2.9.119"
!define APP_VER_NUM     "2.9.119.0"
!define APP_SOURCE_EXE  "EasySeeker${APP_VERSION}.exe"
!define APP_EXE         "EasySeeker.exe"
!define APP_PUBLISHER   "Cain Kuo"
!define APP_CONTACT     "cain.kuo@gmail.com"
!define UNINST_KEY      "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_SHORT_NAME}"

Name "${APP_NAME} v${APP_VERSION}"
OutFile "EasySeeker-Setup-v${APP_VERSION}.exe"
InstallDir "$PROGRAMFILES64\${APP_SHORT_NAME}"
InstallDirRegKey HKLM "${UNINST_KEY}" "InstallLocation"
RequestExecutionLevel admin
SetCompressor /SOLID lzma

; --- Modern UI 2 Settings ---
!define MUI_ABORTWARNING
!define MUI_ICON "EasySeeker.ico"
!define MUI_UNICON "EasySeeker.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"

; --- Installer & Uninstaller Pages ---
!if /FileExists "LICENSE"
  !define LICENSE_FILE "LICENSE"
!else
  !if /FileExists "LICENSE.txt"
    !define LICENSE_FILE "LICENSE.txt"
  !else
    !error "Missing LICENSE or LICENSE.txt in the script directory."
  !endif
!endif

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${LICENSE_FILE}"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

; --- Languages (Built-in Traditional Chinese UI + English) ---
!insertmacro MUI_LANGUAGE "TradChinese"
!insertmacro MUI_LANGUAGE "English"

; --- Version Info ---
VIProductVersion "${APP_VER_NUM}"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "ProductName"     "${APP_NAME}"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "CompanyName"     "${APP_PUBLISHER}"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "LegalCopyright"  "Copyright (C) 2026 ${APP_PUBLISHER} (GNU GPLv3)"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "FileDescription" "${APP_NAME} Setup"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "FileVersion"     "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_TRADCHINESE} "ProductVersion"  "${APP_VERSION}"

; --- x64 Registry View ---
Function .onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${Else}
    StrCpy $INSTDIR "$PROGRAMFILES\${APP_SHORT_NAME}"
  ${EndIf}
FunctionEnd

Function un.onInit
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
FunctionEnd

; --- Install Sections ---
Section "${APP_SHORT_NAME} (Required)" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"

!if /FileExists "${APP_SOURCE_EXE}"
  File "/oname=${APP_EXE}" "${APP_SOURCE_EXE}"
!else
  !if /FileExists "..\${APP_SOURCE_EXE}"
    File "/oname=${APP_EXE}" "..\${APP_SOURCE_EXE}"
  !else
    !error "Missing ${APP_SOURCE_EXE} in current or parent directory."
  !endif
!endif
!if /FileExists "EasySeeker.html"
  File "EasySeeker.html"
!else
  File "/oname=EasySeeker.html" "docs\EasySeeker.html"
!endif
!if /FileExists "*.pdf"
  File "/oname=EasySeeker_Manual.pdf" "*.pdf"
!else
  File "/oname=EasySeeker_Manual.pdf" "docs\*.pdf"
!endif
  File "EasySeeker.ico"
  File "/oname=LICENSE" "${LICENSE_FILE}"

  ; Start Menu Shortcuts
  CreateDirectory "$SMPROGRAMS\${APP_SHORT_NAME}"
  CreateShortcut "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\EasySeeker.ico" 0
  CreateShortcut "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_SHORT_NAME} Web.lnk" "$INSTDIR\EasySeeker.html"
  CreateShortcut "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_SHORT_NAME} Manual.lnk" "$INSTDIR\EasySeeker_Manual.pdf"
  CreateShortcut "$SMPROGRAMS\${APP_SHORT_NAME}\Uninstall ${APP_SHORT_NAME}.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\EasySeeker.ico" 0

  ; Uninstaller & Add/Remove Programs
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "${UNINST_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKLM "${UNINST_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKLM "${UNINST_KEY}" "Publisher" "${APP_PUBLISHER}"
  WriteRegStr HKLM "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\EasySeeker.ico"
  WriteRegStr HKLM "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKLM "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "Desktop Shortcut" SecDesktop
  CreateShortcut "$DESKTOP\${APP_SHORT_NAME}.lnk" "$INSTDIR\${APP_EXE}" "" "$INSTDIR\EasySeeker.ico" 0
SectionEnd

; --- Descriptions ---
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecMain} "Install EasySeeker, Web viewer, User Manual, and GPLv3 license."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "Create a Desktop shortcut for EasySeeker."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; --- Uninstall Section (preserves %LOCALAPPDATA%\EasySeeker) ---
Section "Uninstall"
  Delete "$DESKTOP\${APP_SHORT_NAME}.lnk"

  Delete "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_NAME}.lnk"
  Delete "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_SHORT_NAME} Web.lnk"
  Delete "$SMPROGRAMS\${APP_SHORT_NAME}\${APP_SHORT_NAME} Manual.lnk"
  Delete "$SMPROGRAMS\${APP_SHORT_NAME}\Uninstall ${APP_SHORT_NAME}.lnk"
  RMDir "$SMPROGRAMS\${APP_SHORT_NAME}"

  Delete "$INSTDIR\${APP_EXE}"
  Delete "$INSTDIR\EasySeeker.html"
  Delete "$INSTDIR\EasySeeker_Manual.pdf"
  Delete "$INSTDIR\EasySeeker.ico"
  Delete "$INSTDIR\LICENSE"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"

  DeleteRegKey HKLM "${UNINST_KEY}"
SectionEnd
