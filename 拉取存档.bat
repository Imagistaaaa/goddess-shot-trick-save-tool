@echo off
chcp 936 >nul
setlocal EnableExtensions
title 拉取存档（游戏 -^> 备份）

set "GAME=%USERPROFILE%\AppData\LocalLow\AllianceArts\PUKEY_GODDESS_SHOT_TRICK"
set "BACKUP=%~dp0"

echo.
echo ============================================
echo   拉取存档：游戏当前进度  -^>  新时间戳文件夹
echo ============================================
echo   来源：%GAME%
echo   目标：%BACKUP%
echo.

tasklist /FI "IMAGENAME eq PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping.exe" 2>nul | find /I "PUKEY_GODDESS" >nul
if not errorlevel 1 (
    echo [错误] 游戏正在运行，请先完全退出游戏再执行（否则可能复制到写了一半的存档）。
    echo.
    pause
    exit /b 1
)

if not exist "%GAME%\GameData.sav" (
    echo [错误] 找不到游戏存档：%GAME%\GameData.sav
    echo.
    pause
    exit /b 1
)

for /f "delims=" %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%T"
if not defined TS set "TS=%RANDOM%"
set "DEST=%BACKUP%%TS%"
if exist "%DEST%" set "DEST=%BACKUP%%TS%_%RANDOM%"
mkdir "%DEST%"

for %%F in (GameData.sav SystemData.sav ChallengeData.sav) do (
    if exist "%GAME%\%%F" (
        copy /Y "%GAME%\%%F" "%DEST%\%%F" >nul
        if errorlevel 1 (
            echo   [失败] %%F
        ) else (
            echo   已拉取 %%F
        )
    ) else (
        echo   [跳过] 游戏目录中没有 %%F
    )
)

echo.
echo 已保存到：%DEST%
echo 下次运行“覆盖存档.bat”即可选择这个时间戳还原。
echo.
pause
