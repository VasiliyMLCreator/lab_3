"""Обеспечивает глубокую защиту сущностей и коллекций каталога от внешних изменений."""

from collections.abc import Mapping
from copy import copy
from types import MappingProxyType
from typing import Any

from src.models.catalog_object import CatalogObject


def protection_against_changes(item: Any) -> Any:
    """Возвращает неизменяемую копию сущности, словаря или списка для безопасного чтения."""
    if isinstance(item, CatalogObject):
        protected_item: CatalogObject = copy(item)
        object.__setattr__(
            protected_item,
            "additional_fields",
            protection_against_changes(item.additional_fields),
        )
        object.__setattr__(
            protected_item,
            "rules_for_additional_fields",
            protection_against_changes(item.rules_for_additional_fields),
        )
        return protected_item
    if isinstance(item, Mapping):
        return MappingProxyType(
            {
                key: protection_against_changes(value)
                for key, value in item.items()
            }
        )
    if isinstance(item, (list, tuple, set)):
        return tuple(protection_against_changes(value) for value in item)
    return item
