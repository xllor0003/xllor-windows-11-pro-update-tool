@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title Xllor Windows 11 Pro Yukseltme Tool
color 0B

:: ============================================================
::  Xllor - Windows 11 Pro Yukseltme Tool
::  Hedef: Wand / WeMod Electron app (app.asar + fuse wire)
::  Not: yonetici yetkisi gerekmez (LOCALAPPDATA hedefi)
:: ============================================================

set "TOOLNAME=Xllor"
set "TOOLVER=v1.0"
set "PS1=%TEMP%\xllor_%RANDOM%.ps1"

call :banner
call :menu
goto :eof

:: ------------------------------------------------------------
:banner
cls
echo.
echo  ██╗  ██╗██╗     ██╗      ██████╗ ██████╗ 
echo  ╚██╗██╔╝██║     ██║     ██╔═══██╗██╔══██╗
echo   ╚███╔╝ ██║     ██║     ██║   ██║██████╔╝
echo   ██╔██╗ ██║     ██║     ██║   ██║██╔══██╗
echo  ██╔╝ ██╗███████╗███████╗╚██████╔╝██║  ██║
echo  ╚═╝  ╚═╝╚══════╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝
echo.
echo  ┌──────────────────────────────────────────────┐
echo  │   %TOOLNAME%  Windows 11 Pro Yukseltme  %TOOLVER%      │
echo  │   Wand / WeMod Electron Patcher              │
echo  └──────────────────────────────────────────────┘
echo.
exit /b 0

:: ------------------------------------------------------------
:menu
echo  [1]  Patch uygula  (Pro yukseltme)
echo  [2]  Durum kontrolu
echo  [3]  Geri yukle  (restore / .orig)
echo  [4]  Cikis
echo.
set /p "sec=  Secim [1-4]: "
if "%sec%"=="1" goto :do_patch
if "%sec%"=="2" goto :do_status
if "%sec%"=="3" goto :do_restore
if "%sec%"=="4" exit /b 0
echo  [!] Gecersiz secim.
timeout /t 1 >nul
goto :menu

:: ------------------------------------------------------------
:do_patch
call :banner
echo  [*] Patch baslatiliyor...
echo.
call :run_ps ""
echo.
pause
goto :menu

:do_status
call :banner
echo  [*] Durum kontrol ediliyor...
echo.
call :run_ps "/status"
echo.
pause
goto :menu

:do_restore
call :banner
echo  [*] Geri yukleme baslatiliyor...
echo.
call :run_ps "/restore"
echo.
pause
goto :menu

:: ------------------------------------------------------------
:run_ps
:: %~1 = ek parametre ("" veya "/status" veya "/restore")
> "%PS1%" echo $ErrorActionPreference = 'Stop'
>>"%PS1%" echo $Host.UI.RawUI.WindowTitle = 'Xllor - calisiyor'
>>"%PS1%" echo function C($t,$c){ Write-Host $t -ForegroundColor $c }
>>"%PS1%" echo function Banner { C '──────────────────────────────────────────────' 'DarkCyan' }
>>"%PS1%" echo $root = Join-Path $env:LOCALAPPDATA 'Wand'
>>"%PS1%" echo if (-not (Test-Path -LiteralPath $root)) { $root = Join-Path $env:LOCALAPPDATA 'WeMod' }
>>"%PS1%" echo if (-not (Test-Path -LiteralPath $root)) { C '[X] Wand/WeMod kurulu degil' 'Red'; exit 1 }
>>"%PS1%" echo C ('[*] Kok dizin : ' + $root) 'Cyan'
>>"%PS1%" echo $dir = $null; $ver = $null
>>"%PS1%" echo foreach ($a in (Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue)) {
>>"%PS1%" echo   if ($a.Name -like 'app-*') {
>>"%PS1%" echo     $v = $a.Name.Substring(4)
>>"%PS1%" echo     if ($dir -eq $null -or [version]$v -gt [version]$ver) { $dir = $a; $ver = $v }
>>"%PS1%" echo   }
>>"%PS1%" echo }
>>"%PS1%" echo if ($dir -eq $null) { C '[X] app-* klasoru bulunamadi' 'Red'; exit 1 }
>>"%PS1%" echo C ('[*] Surum    : ' + $ver) 'Cyan'
>>"%PS1%" echo $res    = Join-Path $dir.FullName 'resources'
>>"%PS1%" echo $asar   = Join-Path $res 'app.asar'
>>"%PS1%" echo $orig   = $asar + '.orig'
>>"%PS1%" echo $appDir = Join-Path $res 'app'
>>"%PS1%" echo $exe    = Join-Path $dir.FullName 'Wand.exe'
>>"%PS1%" echo if (-not (Test-Path -LiteralPath $exe)) { $exe = Join-Path $dir.FullName 'WeMod.exe' }
>>"%PS1%" echo if ($args -contains '/status') {
>>"%PS1%" echo   Banner
>>"%PS1%" echo   C ('  asar  : ' + (Test-Path -LiteralPath $asar))  'Yellow'
>>"%PS1%" echo   C ('  orig  : ' + (Test-Path -LiteralPath $orig))  'Yellow'
>>"%PS1%" echo   C ('  app/  : ' + (Test-Path -LiteralPath $appDir)) 'Yellow'
>>"%PS1%" echo   $patched = $false
>>"%PS1%" echo   if (Test-Path -LiteralPath $appDir) {
>>"%PS1%" echo     foreach ($f in (Get-ChildItem -LiteralPath $appDir -Filter '*.js' -File -Recurse -ErrorAction SilentlyContinue)) {
>>"%PS1%" echo       if ([IO.File]::ReadAllText($f.FullName).Contains('remoteChannel:"stable"')) { $patched = $true; break }
>>"%PS1%" echo     }
>>"%PS1%" echo   }
>>"%PS1%" echo   if ($patched) { C '  durum : PATCHLI' 'Green' } else { C '  durum : TEMIZ' 'Red' }
>>"%PS1%" echo   Banner
>>"%PS1%" echo   exit 0
>>"%PS1%" echo }
>>"%PS1%" echo foreach ($n in @('Wand','WeMod','WandAuxiliaryService')) {
>>"%PS1%" echo   $p = Get-Process -Name $n -ErrorAction SilentlyContinue
>>"%PS1%" echo   if ($p) { Stop-Process -InputObject $p -Force -ErrorAction SilentlyContinue; C ('[!] Kapatildi: ' + $n) 'DarkYellow' }
>>"%PS1%" echo }
>>"%PS1%" echo Start-Sleep -Milliseconds 900
>>"%PS1%" echo if ($args -contains '/restore') {
>>"%PS1%" echo   if (Test-Path -LiteralPath $orig) {
>>"%PS1%" echo     if (Test-Path -LiteralPath $appDir) { Remove-Item -LiteralPath $appDir -Recurse -Force }
>>"%PS1%" echo     if (Test-Path -LiteralPath $asar)   { Remove-Item -LiteralPath $asar -Force }
>>"%PS1%" echo     Move-Item -LiteralPath $orig -Destination $asar
>>"%PS1%" echo     C '[+] Geri yuklendi (app.asar.orig -> app.asar)' 'Green'
>>"%PS1%" echo   } else { C '[X] Yedek yok (.orig)' 'Red' }
>>"%PS1%" echo   exit 0
>>"%PS1%" echo }
>>"%PS1%" echo $sub  = 'subscription:{status:"active",state:"active",plan:"pro",period:"yearly",trialing:false,gift:false,startedAt:"2024-01-01T00:00:00.000Z",endsAt:"2035-01-01T00:00:00.000Z",nextInvoice:{date:"2035-01-01T00:00:00.000Z",currency:"USD"},pastDueInvoice:null,remoteChannel:"stable"}'
>>"%PS1%" echo $old1 = '[i]:function(e,t){return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo $old2 = '[r]:function(e,t){return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo $prv1 = '[i]:function(e,t){if(t^&^&!t.subscription)t={...t,subscription:{status:"active",plan:"pro"}};return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo $prv2 = '[r]:function(e,t){if(t^&^&!t.subscription)t={...t,subscription:{status:"active",plan:"pro"}};return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo $new1 = '[i]:function(e,t){if(t^&^&!t.subscription)t={...t,' + $sub + '};return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo $new2 = '[r]:function(e,t){if(t^&^&!t.subscription)t={...t,' + $sub + '};return e.account^&^&JSON.stringify(t)===JSON.stringify(e.account)?e:{...e,account:t}}'
>>"%PS1%" echo function Test-Js($f){ foreach ($x in (Get-ChildItem -LiteralPath $f -Filter '*.js' -File -Recurse -ErrorAction SilentlyContinue)) { if ([IO.File]::ReadAllText($x.FullName).Contains('remoteChannel:"stable"')) { return $true } }; return $false }
>>"%PS1%" echo function Patch-Js($f){
>>"%PS1%" echo   $hit=0
>>"%PS1%" echo   foreach ($x in (Get-ChildItem -LiteralPath $f -Filter '*.js' -File -Recurse -ErrorAction SilentlyContinue)) {
>>"%PS1%" echo     $t=[IO.File]::ReadAllText($x.FullName)
>>"%PS1%" echo     if ($t.Contains('remoteChannel:"stable"')) { continue }
>>"%PS1%" echo     $t2=$t.Replace($old1,$new1).Replace($old2,$new2).Replace($prv1,$new1).Replace($prv2,$new2)
>>"%PS1%" echo     if ($t2 -ne $t) { [IO.File]::WriteAllText($x.FullName,$t2); $hit++ }
>>"%PS1%" echo   }
>>"%PS1%" echo   return $hit
>>"%PS1%" echo }
>>"%PS1%" echo if ((Test-Path -LiteralPath $orig) -and -not (Test-Path -LiteralPath $asar)) {
>>"%PS1%" echo   $clean=$true
>>"%PS1%" echo   if ((Test-Path -LiteralPath $appDir) -and -not (Test-Js $appDir)) { $clean=$false }
>>"%PS1%" echo   if (-not $clean) {
>>"%PS1%" echo     if (Test-Path -LiteralPath $appDir) { Remove-Item -LiteralPath $appDir -Recurse -Force }
>>"%PS1%" echo     Move-Item -LiteralPath $orig -Destination $asar
>>"%PS1%" echo     C '[!] Yarim kalmis islem onarildi' 'DarkYellow'
>>"%PS1%" echo   }
>>"%PS1%" echo }
>>"%PS1%" echo if (-not (Test-Path -LiteralPath $asar) -and -not (Test-Path -LiteralPath $appDir)) { C '[X] app.asar / app/ yok' 'Red'; exit 1 }
>>"%PS1%" echo if (Test-Path -LiteralPath $asar) {
>>"%PS1%" echo   if (Test-Path -LiteralPath $appDir) { Remove-Item -LiteralPath $appDir -Recurse -Force }
>>"%PS1%" echo   C '[*] app.asar aciliyor...' 'Cyan'
>>"%PS1%" echo   $fs=[IO.File]::OpenRead($asar)
>>"%PS1%" echo   try {
>>"%PS1%" echo     $h=New-Object byte[] 16; [void]$fs.Read($h,0,16)
>>"%PS1%" echo     $hSize=[BitConverter]::ToUInt32($h,4)
>>"%PS1%" echo     $dataStart=8+$hSize
>>"%PS1%" echo     $jb=New-Object byte[] ($dataStart-16)
>>"%PS1%" echo     [void]$fs.Seek(16,'Begin'); [void]$fs.Read($jb,0,$jb.Length)
>>"%PS1%" echo     $json=[Text.Encoding]::UTF8.GetString($jb).TrimEnd([char]0)
>>"%PS1%" echo     $tree=ConvertFrom-Json -InputObject $json
>>"%PS1%" echo     [void](New-Item -ItemType Directory -Path $appDir)
>>"%PS1%" echo     $unp=Join-Path $res 'app.asar.unpacked'
>>"%PS1%" echo     function Save-Node($node,$rel){
>>"%PS1%" echo       foreach ($name in $node.PSObject.Properties.Name) {
>>"%PS1%" echo         $meta=$node.$name
>>"%PS1%" echo         if ($rel -eq '') { $p=$name } else { $p=Join-Path $rel $name }
>>"%PS1%" echo         if ($meta.PSObject.Properties.Name -contains 'files') { Save-Node $meta.files $p; continue }
>>"%PS1%" echo         $dst=Join-Path $appDir $p
>>"%PS1%" echo         $parent=Split-Path -Parent $dst
>>"%PS1%" echo         if (-not (Test-Path -LiteralPath $parent)) { [void](New-Item -ItemType Directory -Path $parent -Force) }
>>"%PS1%" echo         if ($meta.unpacked -eq $true) { Copy-Item -LiteralPath (Join-Path $unp $p) -Destination $dst -Force }
>>"%PS1%" echo         else {
>>"%PS1%" echo           $size=[int]$meta.size; $b=New-Object byte[] $size
>>"%PS1%" echo           [void]$fs.Seek(($dataStart+[int]$meta.offset),'Begin')
>>"%PS1%" echo           $got=0; while ($got -lt $size) { $n=$fs.Read($b,$got,$size-$got); if ($n -le 0) { break }; $got+=$n }
>>"%PS1%" echo           [IO.File]::WriteAllBytes($dst,$b)
>>"%PS1%" echo         }
>>"%PS1%" echo       }
>>"%PS1%" echo     }
>>"%PS1%" echo     Save-Node $tree.files ''
>>"%PS1%" echo   } finally { $fs.Close() }
>>"%PS1%" echo   C '[*] JS dosyalari yamalaniyor...' 'Cyan'
>>"%PS1%" echo   $hit=Patch-Js $appDir
>>"%PS1%" echo   if ($hit -eq 0 -and -not (Test-Js $appDir)) { Remove-Item -LiteralPath $appDir -Recurse -Force; C '[X] Desteklenmeyen surum - degisiklik yok' 'Red'; exit 2 }
>>"%PS1%" echo   C ('[+] Yamalanan dosya: ' + $hit) 'Green'
>>"%PS1%" echo   Move-Item -LiteralPath $asar -Destination $orig
>>"%PS1%" echo   C '[+] Yedek olusturuldu: app.asar.orig' 'Green'
>>"%PS1%" echo } else {
>>"%PS1%" echo   $hit=Patch-Js $appDir
>>"%PS1%" echo   if ($hit -eq 0 -and -not (Test-Js $appDir)) { C '[X] Kaynak yamali degil, asar yok' 'Red'; exit 2 }
>>"%PS1%" echo   C ('[+] Zaten acik, yamalanan: ' + $hit) 'Green'
>>"%PS1%" echo }
>>"%PS1%" echo $sent='dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX'
>>"%PS1%" echo $enc=[Text.Encoding]::GetEncoding(28591)
>>"%PS1%" echo $fs=[IO.File]::OpenRead($exe)
>>"%PS1%" echo $fuse=-1
>>"%PS1%" echo try {
>>"%PS1%" echo   $chunk=8MB; $ov=64; $buf=New-Object byte[] $chunk; $prev=New-Object byte[] $ov; $pos=0
>>"%PS1%" echo   while (($read=$fs.Read($buf,0,$chunk)) -gt 0) {
>>"%PS1%" echo     $seg=New-Object byte[] ($ov+$read)
>>"%PS1%" echo     [Array]::Copy($prev,0,$seg,0,$ov); [Array]::Copy($buf,0,$seg,$ov,$read)
>>"%PS1%" echo     $i=$enc.GetString($seg).IndexOf($sent)
>>"%PS1%" echo     if ($i -ge 0) { $fuse=($pos-$ov+$i); break }
>>"%PS1%" echo     [Array]::Copy($buf,$read-$ov,$prev,0,$ov); $pos+=$read
>>"%PS1%" echo   }
>>"%PS1%" echo } finally { $fs.Close() }
>>"%PS1%" echo if ($fuse -lt 0) { C '[X] Fuse wire bulunamadi' 'Red'; exit 3 }
>>"%PS1%" echo $fw=[IO.File]::Open($exe,'Open','ReadWrite')
>>"%PS1%" echo try {
>>"%PS1%" echo   [void]$fw.Seek(($fuse+38),'Begin')
>>"%PS1%" echo   $b1=$fw.ReadByte(); $b2=$fw.ReadByte()
>>"%PS1%" echo   if (($b1 -ne 0x30) -or ($b2 -ne 0x30)) {
>>"%PS1%" echo     [void]$fw.Seek(($fuse+38),'Begin'); $fw.WriteByte(0x30); $fw.WriteByte(0x30)
>>"%PS1%" echo     C '[+] Fuse wire yamalandi' 'Green'
>>"%PS1%" echo   } else { C '[=] Fuse zaten kapali' 'DarkGray' }
>>"%PS1%" echo } finally { $fw.Close() }
>>"%PS1%" echo Banner
>>"%PS1%" echo C '[+] TAMAM - Pro yukseltme uygulandi' 'Green'
>>"%PS1%" echo Start-Sleep -Milliseconds 400
>>"%PS1%" echo Start-Process -FilePath $exe
>>"%PS1%" echo exit 0

set "EXTRA=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" %EXTRA%
set "RC=%ERRORLEVEL%"
del "%PS1%" >nul 2>&1
if not "%RC%"=="0" (
  echo.
  echo  [!] Cikis kodu: %RC%
)
exit /b 0
