"""Объединяет модели предметной области, валидацию и записи истории версий."""

from src.models.catalog_object import CatalogObject, FieldValue
from src.models.transport_route import (
    TRANSPORT_ROUTE_CATEGORIES,
    TRANSPORT_ROUTE_RULES,
    create_transport_route,
)
from src.models.validation import correctness_of_added_data, verify_records
from src.models.vcs_object import VCSObject

__all__ = [
    "CatalogObject",
    "FieldValue",
    "VCSObject",
    "TRANSPORT_ROUTE_CATEGORIES",
    "TRANSPORT_ROUTE_RULES",
    "create_transport_route",
    "correctness_of_added_data",
    "verify_records",
]
