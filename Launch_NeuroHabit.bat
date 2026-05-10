@echo off
chcp 65001 > nul
set PYTHONUTF8=1
title NeuroHabit AI Launcher
echo ====================================================
echo   🚀 INITIATING NEUROHABIT AI OS CORE SYSTEM 🚀
echo ====================================================
echo.
echo 📡 Starting Python AI Neural Subsystem in background...

:: Launch python backend in a visible window so we can see any launch errors
start "NeuroHabit AI Neural Core" cmd /k "chcp 65001 > nul && cd /d %~dp0python_ai_core && python main.py"

echo ⏳ Waiting for Neural Core to calibrate (6 seconds)...
timeout /t 6 /nobreak > nul

echo ⚡ Launching Holographic Desktop Interface...
cd /d "%~dp0build\windows\x64\runner\Release"
start rath_tech_habbit_tracker.exe

echo ✅ SUCCESS: Systems fully Operational!
exit
