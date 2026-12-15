@echo off
cd /d "%~dp0"
chcp 65001 >nul
setlocal enabledelayedexpansion

set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
    echo [錯誤] 找不到 .NET Framework 4.0 編譯器 csc.exe
    pause
    exit /b 1
)

set "APP_VER="
for /f "tokens=2 delims==" %%a in ('findstr /C:"public const string AppVersion" EasySeeker.cs') do (
    set "RAW_VER=%%a"
    set "RAW_VER=!RAW_VER: =!"
    set "RAW_VER=!RAW_VER:"=!"
    set "RAW_VER=!RAW_VER:;=!"
    set "RAW_VER=!RAW_VER:v=!"
    set "APP_VER=!RAW_VER!"
)

set "OUT_EXE=EasySeeker%APP_VER%.exe"

set "ICON_OPT="
if exist "EasySeeker.ico" (
    echo 偵測到圖示檔：EasySeeker.ico
    set "ICON_OPT=/win32icon:EasySeeker.ico"
)

echo 正在編譯 EasySeeker.cs -^> %OUT_EXE% ...
"%CSC%" /nologo /target:winexe /platform:anycpu /optimize+ /utf8output %ICON_OPT% /out:"%OUT_EXE%" ^
    /reference:System.dll ^
    /reference:System.Core.dll ^
    /reference:System.Data.dll ^
    /reference:System.Drawing.dll ^
    /reference:System.IO.Compression.dll ^
    /reference:System.IO.Compression.FileSystem.dll ^
    /reference:System.Windows.Forms.dll ^
    /reference:System.Xml.dll ^
    EasySeeker.cs

if %errorlevel% neq 0 (
    echo.
    echo [失敗] 編譯發生錯誤，請檢查上方訊息。
    pause
    exit /b 1
)

echo.
echo 正在執行電子簽章與狀態驗證...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$exe = '%OUT_EXE%';" ^
    "$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert -ErrorAction SilentlyContinue | Where-Object { $_.Subject -match 'Cain|EasySeeker' } | Sort-Object NotAfter -Descending | Select-Object -First 1;" ^
    "if (-not $cert) { $cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert -ErrorAction SilentlyContinue | Sort-Object NotAfter -Descending | Select-Object -First 1 };" ^
    "if (-not $cert) { $cert = Get-ChildItem Cert:\LocalMachine\My -CodeSigningCert -ErrorAction SilentlyContinue | Where-Object { $_.Subject -match 'Cain|EasySeeker' } | Sort-Object NotAfter -Descending | Select-Object -First 1 };" ^
    "if (-not $cert) { $pfx = Get-ChildItem -Filter '*.pfx' -ErrorAction SilentlyContinue | Select-Object -First 1; if ($pfx) { $cert = Get-PfxCertificate -FilePath $pfx.FullName } };" ^
    "if ($cert) { " ^
    "  Start-Sleep -Milliseconds 800; " ^
    "  $res = $null; " ^
    "  for ($try = 1; $try -le 6; $try++) { " ^
    "    try { $res = Set-AuthenticodeSignature -FilePath $exe -Certificate $cert -HashAlgorithm SHA256 -ErrorAction Stop; break } " ^
    "    catch { if ($try -eq 6) { throw }; Write-Host ('檔案正被防毒掃描或系統鎖定，1 秒後重試簽章 (' + $try + '/6)...'); Start-Sleep -Seconds 1 } " ^
    "  }; " ^
    "  Write-Host ('簽章狀態: ' + $res.Status + ' | 憑證: ' + $cert.Subject) " ^
    "} else { $sig = Get-AuthenticodeSignature -FilePath $exe; Write-Host ('未找到代碼簽章憑證，目前簽章狀態: ' + $sig.Status) }"

echo.
echo [成功] 已產生 %OUT_EXE%

pause
