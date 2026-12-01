@echo off
setlocal enabledelayedexpansion

REM ============== 配置 ==============
REM 7-Zip 命令行路径（如装在别处请修改）
set "SEVENZIP=D:\APPS\TotalCMD\PLUGINS\WCX\Total7Zip\7z.exe"
REM 转换成功后是否删除原始 rar/zip（1=删除，0=保留）
set "DELETE_ORIG=0"
REM =================================

cd /d "%~dp0"

REM --- 查找 7z.exe ---
if not exist "%SEVENZIP%" set "SEVENZIP=C:\Program Files (x86)\7-Zip\7z.exe"
if not exist "%SEVENZIP%" (
    where 7z.exe >nul 2>nul
    if not errorlevel 1 (
        set "SEVENZIP=7z.exe"
    ) else (
        echo [错误] 找不到 7z.exe，请先安装 7-Zip 或修改脚本开头的 SEVENZIP 路径。
        pause
        exit /b 1
    )
)

set /a OK=0
set /a FAIL=0
set /a SKIP=0

for %%E in (rar zip) do (
    for %%F in (*.%%E) do (
        echo.
        echo ===^> 处理: %%F
        set "BASE=%%~nF"

        if exist "!BASE!.7z" (
            echo    已存在 !BASE!.7z，跳过
            set /a SKIP+=1
        ) else (
            set "TMPDIR=%TEMP%\_7zconv_%RANDOM%_%RANDOM%"
            if exist "!TMPDIR!" rd /s /q "!TMPDIR!"
            mkdir "!TMPDIR!" 2>nul

            if not exist "!TMPDIR!" (
                echo    无法创建临时目录，跳过
                set /a FAIL+=1
            ) else (
                "%SEVENZIP%" x "%%F" -o"!TMPDIR!" -y >nul
                if errorlevel 1 (
                    echo    解压失败（可能加密或文件损坏），跳过
                    set /a FAIL+=1
                ) else (
                    "%SEVENZIP%" a -t7z "!BASE!.7z" "!TMPDIR!\*" -y >nul
                    if errorlevel 1 (
                        echo    打包失败
                        set /a FAIL+=1
                        if exist "!BASE!.7z" del /q "!BASE!.7z"
                    ) else (
                        echo    成功: !BASE!.7z
                        set /a OK+=1
                        if "!DELETE_ORIG!"=="1" del /q "%%F"
                    )
                )
                rd /s /q "!TMPDIR!" 2>nul
            )
        )
    )
)

echo.
echo ========== 完成 ==========
echo 成功: %OK%    跳过: %SKIP%    失败: %FAIL%
pause