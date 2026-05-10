"""
NeuroHabit AI OS — Structured Logger
Provides colour-coded, timestamped console output for every subsystem.
"""

import logging
import sys
from datetime import datetime


class NeuroFormatter(logging.Formatter):
    """Custom formatter with subsystem tags and timestamps."""

    COLORS = {
        logging.DEBUG:    "\033[36m",   # cyan
        logging.INFO:     "\033[32m",   # green
        logging.WARNING:  "\033[33m",   # yellow
        logging.ERROR:    "\033[31m",   # red
        logging.CRITICAL: "\033[35m",   # magenta
    }
    RESET = "\033[0m"

    def format(self, record):
        color = self.COLORS.get(record.levelno, self.RESET)
        ts = datetime.now().strftime("%H:%M:%S.%f")[:-3]
        return f"{color}[{ts}] [{record.name}] {record.getMessage()}{self.RESET}"


def get_logger(name: str) -> logging.Logger:
    """Return a named logger with the NeuroHabit formatter attached."""
    logger = logging.getLogger(name)
    if not logger.handlers:
        handler = logging.StreamHandler(sys.stdout)
        handler.setFormatter(NeuroFormatter())
        logger.addHandler(handler)
        logger.setLevel(logging.DEBUG)
    return logger
