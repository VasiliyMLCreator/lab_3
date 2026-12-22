"""Запускает консольное приложение каталога при вызове пакета через python -m src."""

import sys

from src.cli.app import run_cli

if __name__ == "__main__":
    sys.exit(run_cli())
