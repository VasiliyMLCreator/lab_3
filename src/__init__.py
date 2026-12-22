"""Экспортирует публичный программный интерфейс пакета универсального каталога."""

from src.catalog.read_only_view import ReadOnlyCatalogView
from src.catalog.universal_catalog import UniversalCatalog
from src.errors import (
    CatalogBufferError,
    CatalogError,
    CatalogObjectError,
    CatalogObjectUploadedDataValidationError,
    CorruptedFileError,
    DatabaseError,
    DatabaseReadingError,
    DuplicateIDError,
    ErrorInDataVersionsOfUploadedFiles,
    ErrorMismatchInputDataWithClassFields,
    ErrorUploadingDataFile,
    UnidentifiedBufferType,
    UnidentifiedObjectError,
    UnsupportedFormatVersionError,
    VCSError,
    VCSReadingError,
    VersionSearchError,
)
from src.models.catalog_object import CatalogObject
from src.models.transport_route import (
    TRANSPORT_ROUTE_CATEGORIES,
    TRANSPORT_ROUTE_RULES,
    create_transport_route,
)
from src.models.vcs_object import VCSObject
from src.storage.database import Database
from src.storage.migration import migrate_v1_to_v2
from src.storage.version_control_system import VCS

__all__ = [
    "CatalogObject",
    "VCSObject",
    "UniversalCatalog",
    "ReadOnlyCatalogView",
    "Database",
    "VCS",
    "migrate_v1_to_v2",
    "create_transport_route",
    "TRANSPORT_ROUTE_CATEGORIES",
    "TRANSPORT_ROUTE_RULES",
    "CatalogError",
    "CatalogObjectError",
    "CatalogObjectUploadedDataValidationError",
    "ErrorMismatchInputDataWithClassFields",
    "DuplicateIDError",
    "UnidentifiedObjectError",
    "DatabaseError",
    "DatabaseReadingError",
    "UnsupportedFormatVersionError",
    "CorruptedFileError",
    "ErrorUploadingDataFile",
    "ErrorInDataVersionsOfUploadedFiles",
    "VCSError",
    "VCSReadingError",
    "VersionSearchError",
    "CatalogBufferError",
    "UnidentifiedBufferType",
]
