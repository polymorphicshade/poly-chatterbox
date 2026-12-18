"""PyInstaller entry point for VoiceChanger.exe (see VoiceChanger.spec)."""

import multiprocessing
import sys

from poly_chatterbox.gui import main

if __name__ == "__main__":
    multiprocessing.freeze_support()
    sys.exit(main())
