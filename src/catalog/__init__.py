"""Объединяет универсальный каталог, защиту от мутаций и представление только для чтения."""

from src.catalog.protection import protection_against_changes
from src.catalog.read_only_view import ReadOnlyCatalogView
from src.catalog.universal_catalog import UniversalCatalog

__all__ = [
    "UniversalCatalog",
    "ReadOnlyCatalogView",
    "protection_against_changes",
]
