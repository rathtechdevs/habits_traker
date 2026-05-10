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
        
        # 1. Web Browser Vector
        if "open chrome" in intent or "open browser" in intent:
            return CommandRouter._launch("start chrome", shell=True)
            
        # 2. IDE Dev Vector
        if "open vscode" in intent or "open code" in intent:
            return CommandRouter._launch("code", shell=True)
            
        # 3. System Utilities
        if "open calculator" in intent:
            return CommandRouter._launch("calc")
            
        if "open notepad" in intent:
            return CommandRouter._launch("notepad")

        if "open explorer" in intent or "open files" in intent:
             return CommandRouter._launch("explorer")

        log.warning(f"Command intent '{intent}' rejected or unmapped.")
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
