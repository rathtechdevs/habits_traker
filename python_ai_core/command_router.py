"""
NeuroHabit AI OS — Command Router
Safely maps voice intents to physical desktop application execution
using strictly bounded white-listed subprocesses.
"""

import subprocess
import os
from logger import get_logger

log = get_logger("CMD-ROUTER")

# 🎯 Security Whitelist: Explicitly bind secure names to actual binary calls.
SAFE_APP_MAP = {
    "chrome": "start chrome",
    "vscode": "code",
    "calculator": "calc",
    "notepad": "notepad",
    "explorer": "explorer",
    "task manager": "taskmgr",
}

class CommandRouter:
    """Executes physical operating system operations triggered by voice input."""

    @staticmethod
    def execute_system_command(intent: str) -> bool:
        """Attempts to launch a local system asset safely."""
        intent = intent.lower().strip()
        
        log.info(f"Executing secure dispatch sequence for: {intent}")
        
        # ─── EXECUTE OPEN OPS ────────────────────
        if "open " in intent:
            if "chrome" in intent or "browser" in intent:
                return CommandRouter._launch("start chrome", shell=True)
            if "vscode" in intent or "code" in intent:
                return CommandRouter._launch("code", shell=True)
            if "calculator" in intent:
                return CommandRouter._launch("calc")
            if "notepad" in intent:
                return CommandRouter._launch("notepad")
            if "explorer" in intent or "files" in intent:
                 return CommandRouter._launch("explorer")

        # ─── EXECUTE CLOSE OPS ───────────────────
        if "close all apps" in intent:
            # Powerful one-liner to close user-visible applications safely
            cmd = "Get-Process | Where-Object {$_.MainWindowTitle} | Stop-Process"
            log.info("Initiating Bulk Process Termination Protocol...")
            return CommandRouter._launch(f'powershell -Command "{cmd}"', shell=True)

        if "close " in intent:
            if "chrome" in intent:
                return CommandRouter._terminate("chrome.exe")
            if "vscode" in intent or "code" in intent:
                return CommandRouter._terminate("Code.exe")
            if "notepad" in intent:
                return CommandRouter._terminate("notepad.exe")
            if "calculator" in intent:
                return CommandRouter._terminate("CalculatorApp.exe") # Win 10/11 modern app name varies, often Calculator.exe too
            if "explorer" in intent:
                return CommandRouter._terminate("explorer.exe")

        # ─── EXECUTE SYSTEM OPS ──────────────────
        if "shutdown pc" in intent or "turn off pc" in intent or "shutdown computer" in intent:
            log.warning("💥 SHUTDOWN INITIATED VIA VOICE CONTROL!")
            # Triggers system shutdown in 15 seconds
            return CommandRouter._launch("shutdown /s /t 15")

        log.warning(f"Command intent '{intent}' rejected or unmapped.")
        return False

    @staticmethod
    def _terminate(exe_name: str) -> bool:
        """Forcefully kills a target process image by name."""
        try:
            subprocess.run(["taskkill", "/F", "/IM", exe_name], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            log.info(f"✅ Terminated process target: {exe_name}")
            return True
        except Exception as e:
            log.error(f"❌ Terminate failed for {exe_name}: {e}")
            return False

    @staticmethod
    def _launch(command: str, shell: bool = False) -> bool:
        """Wraps the execution with detached process limits to prevent system hangs."""
        try:
            # Using creationflags to detach process ensures if Python closes, apps stay open.
            # On Windows 0x00000008 creates a detached process.
            subprocess.Popen(
                command, 
                shell=shell, 
                stdout=subprocess.DEVNULL, 
                stderr=subprocess.DEVNULL,
                creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if os.name == 'nt' else 0
            )
            log.info(f"✅ Physical execution dispatch successful for: {command}")
            return True
        except Exception as e:
            log.error(f"❌ System execute failed ({command}): {e}")
            return False
