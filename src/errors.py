"""Определяет иерархию предметных исключений каталога с кодами ошибок."""


class CatalogError(Exception):
    """Представляет базовое исключение каталога объектов."""


class CatalogObjectError(CatalogError):
    """Представляет базовую ошибку сущности каталога."""


class CatalogObjectUploadedDataValidationError(CatalogObjectError):
    """Сообщает о нарушении инвариантов или правил валидации сущности."""


class ErrorMismatchInputDataWithClassFields(CatalogObjectError):
    """Сообщает о несоответствии входных данных полям сущности."""


class DuplicateIDError(CatalogError):
    """Сообщает о попытке добавить объект с уже существующим идентификатором."""


class UnidentifiedObjectError(CatalogError):
    """Сообщает об отсутствии объекта с указанным идентификатором в каталоге."""


class DatabaseError(CatalogError):
    """Представляет базовую ошибку слоя хранения данных."""


class DatabaseReadingError(DatabaseError):
    """Сообщает об ошибке чтения или записи файла базы данных."""


class UnsupportedFormatVersionError(DatabaseError):
    """Сообщает о неподдерживаемой версии формата JSON-документа."""


class CorruptedFileError(DatabaseError):
    """Сообщает о повреждённой структуре или некорректном содержимом файла."""


class ErrorUploadingDataFile(DatabaseError):
    """Сообщает об ошибке загрузки внешнего JSON-файла в каталог."""


class ErrorInDataVersionsOfUploadedFiles(CatalogError):
    """Сообщает о несовместимости наборов полей у загружаемых объектов."""


class VCSError(CatalogError):
    """Представляет базовую ошибку подсистемы истории версий."""


class VCSReadingError(VCSError):
    """Сообщает об ошибке чтения или разбора журнала истории версий."""


class VersionSearchError(VCSError):
    """Сообщает об отсутствии запрошенной версии или ревизии в истории."""


class CatalogBufferError(CatalogError):
    """Представляет базовую ошибку буфера операций каталога."""


class UnidentifiedBufferType(CatalogBufferError):
    """Сообщает о неизвестном типе события в журнале операций."""
