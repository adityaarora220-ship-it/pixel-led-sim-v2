@echo off
REM ----------------------------------------------------------------------------
REM  Pixel LED Module Simulator by Aditya Arora
REM  Builds dist\PixelLedModuleSimulator.exe  (64-bit Python 3.10-3.12 on PATH)
REM ----------------------------------------------------------------------------
setlocal
cd /d "%~dp0"

if not exist .venv (
    python -m venv .venv || goto :err
)
call .venv\Scripts\activate.bat || goto :err
python -m pip install --upgrade pip || goto :err
if exist requirements.txt (
    pip install -r requirements.txt pyinstaller || goto :err
) else (
    pip install pyinstaller || goto :err
)

REM 1) engine self-test (no display needed)
if exist "tests\selftest.py" (
    python tests\selftest.py || goto :err
) else if exist "selftest.py" (
    python selftest.py || goto :err
) else (
    echo Warning: selftest.py not found, skipping engine self-test.
)

REM 2) package
pyinstaller --noconfirm --clean --onefile --windowed --name PixelLedModuleSimulator ^
    --collect-all shapely --hidden-import ezdxf.acc ^
    --exclude-module matplotlib --exclude-module scipy ^
    --exclude-module PySide6 --exclude-module PyQt5 --exclude-module PyQt6 ^
    app.py || goto :err

if not exist "dist\PixelLedModuleSimulator.exe" (
    echo dist\PixelLedModuleSimulator.exe was not created.
    goto :err
)

REM 3) skip GUI smoke-test on headless CI runners to prevent hangs
if defined GITHUB_ACTIONS goto :done
if defined CI goto :done

if exist "%TEMP%\pixel_sim_smoke" rmdir /s /q "%TEMP%\pixel_sim_smoke"
if exist "samples\sample_letters.dxf" (
    start /wait "" "dist\PixelLedModuleSimulator.exe" --smoke-test "samples\sample_letters.dxf" --smoke-dir "%TEMP%\pixel_sim_smoke"
    if errorlevel 1 (
        echo.
        echo  The built exe failed its smoke test - see %TEMP%\pixel_sim_smoke\smoke_result.txt
        goto :err
    )
) else (
    echo Warning: samples\sample_letters.dxf not found, skipping local smoke test.
)

:done
echo.
echo  Built and verified: %cd%\dist\PixelLedModuleSimulator.exe
echo  Tip: if antivirus flags the single-file exe, rebuild with --onedir instead of --onefile.
exit /b 0

:err
echo.
echo  BUILD FAILED - see messages above.
exit /b 1
