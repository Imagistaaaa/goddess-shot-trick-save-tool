@echo off
chcp 936 >nul
setlocal EnableExtensions EnableDelayedExpansion
title 覆盖存档（备份 -^> 游戏）

set "GAME=%USERPROFILE%\AppData\LocalLow\AllianceArts\PUKEY_GODDESS_SHOT_TRICK"
set "BACKUP=%~dp0"

echo.
echo ============================================
echo   覆盖存档：选择备份  -^>  写入游戏
echo ============================================
echo   游戏目录：%GAME%
echo.

tasklist /FI "IMAGENAME eq PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping.exe" 2>nul | find /I "PUKEY_GODDESS" >nul
if not errorlevel 1 (
    echo [错误] 游戏正在运行，请先完全退出游戏再执行。
    echo.
    pause
    exit /b 1
)

set /a COUNT=0
echo 可用存档（最新的在最上面）：
for /f "delims=" %%D in ('dir /b /ad /o-d "%BACKUP%" 2^>nul') do (
    if exist "%BACKUP%%%D\GameData.sav" (
        set /a COUNT+=1
        set "SNAP[!COUNT!]=%%D"
        if !COUNT!==1 (
            echo   !COUNT!. %%D   [最新]
        ) else (
            echo   !COUNT!. %%D
        )
    )
)

if !COUNT!==0 (
    echo.
    echo [错误] 没有找到任何带 GameData.sav 的备份文件夹。
    echo         请先运行“拉取存档.bat”。
    echo.
    pause
    exit /b 1
)

echo.
set "SEL="
set /p "SEL=请输入要覆盖的存档编号（直接回车取消）: "
if not defined SEL (
    echo 已取消。
    pause
    exit /b 0
)

echo %SEL%| findstr /r /c:"^[0-9][0-9]*$" >nul
if errorlevel 1 (
    echo [错误] 编号必须是数字。
    pause
    exit /b 1
)

set "CHOSEN=!SNAP[%SEL%]!"
if not defined CHOSEN (
    echo [错误] 没有编号为 %SEL% 的存档。
    pause
    exit /b 1
)

echo.
echo 用 [!CHOSEN!] 覆盖当前游戏存档...

for %%F in (GameData.sav SystemData.sav ChallengeData.sav) do (
    if exist "%BACKUP%!CHOSEN!\%%F" (
        copy /Y "%BACKUP%!CHOSEN!\%%F" "%GAME%\%%F" >nul
        if errorlevel 1 (
            echo   [失败] %%F
        ) else (
            echo   已写入 %%F
        )
    ) else (
        echo   [跳过] 该备份中没有 %%F
    )
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$d='%GAME%'; foreach($n in 'GameData.sav','SystemData.sav','ChallengeData.sav'){ $p=Join-Path $d $n; if(Test-Path $p){ (Get-Item $p).LastWriteTime=Get-Date } }" >nul 2>&1

echo.
echo 完成。文件时间已更新为当前时间，避免 Steam 云同步用旧档反覆盖。
echo 若进游戏后进度仍不对，请关闭该游戏的 Steam 云同步，
echo 或在弹出云冲突时选择“使用本地文件”。
echo.
pause
