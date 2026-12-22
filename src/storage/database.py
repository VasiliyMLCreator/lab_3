"""Управляет хранением каталога в JSON-файлах, атомарной записью и буфером."""

from json import JSONDecodeError, dump, dumps, load, loads
from os import replace
from pathlib import Path
from typing import Any

from src.errors import (
    CatalogError,
    CorruptedFileError,
    DatabaseReadingError,
    UnsupportedFormatVersionError,
)
from src.models.catalog_object import CatalogObject
from src.models.validation import verify_records
from src.storage.migration import (
    CURRENT_FORMAT_VERSION,
    SUPPORTED_FORMAT_VERSIONS,
    migrate_v1_to_v2,
)


class Database:
    """Читает и записывает JSON-базу каталога с проверкой версии формата и атомарной заменой."""

    supported_versions: set[int] = SUPPORTED_FORMAT_VERSIONS

    def __init__(self, db_dir: str | Path = "db") -> None:
        """Инициализирует директорию хранения, проверяет файл базы и загружает версию формата."""
        self.db_dir: Path = Path(db_dir)
        self.db_dir.mkdir(parents=True, exist_ok=True)
        self.db_path: Path = self.db_dir / "data.json"
        self.buffer_path: Path = self.db_dir / "buffer.jsonl"
        self._version: int = CURRENT_FORMAT_VERSION
        if not self.db_path.is_file():
            self._creating_empty_file()
        data = self.read_document_from_path(self.db_path)
        self._version = data["format_version"]

    def _creating_empty_file(self) -> None:
        """Создаёт пустой JSON-файл базы данных текущей поддерживаемой версии."""
        self._atomic_write_json(
            self.db_path,
            {
                "format_version": CURRENT_FORMAT_VERSION,
                "metadata": {"schema_fields": []},
                "objects": [],
            },
        )

    @staticmethod
    def _atomic_write_json(target_path: Path, payload: dict[str, Any]) -> None:
        """Записывает JSON во временный файл и атомарно заменяет целевой путь."""
        target_path.parent.mkdir(parents=True, exist_ok=True)
        temporary_path: Path = target_path.with_suffix(target_path.suffix + ".tmp")
        try:
            with open(temporary_path, "w", encoding="utf-8", newline="\n") as fw:
                dump(payload, fw, ensure_ascii=False, indent=2)
            replace(temporary_path, target_path)
        except OSError as error:
            if temporary_path.exists():
                temporary_path.unlink(missing_ok=True)
            raise DatabaseReadingError(
                f"ошибка[E005]: не удалось записать файл '{target_path}'"
            ) from error

    @classmethod
    def read_document_from_path(cls, file_path: str | Path) -> dict[str, Any]:
        """Читает, проверяет и при необходимости мигрирует JSON-документ с диска."""
        path = Path(file_path)
        try:
            with open(path, "r", encoding="utf-8") as fr:
                data: Any = load(fr)
        except (UnicodeDecodeError, JSONDecodeError) as error:
            raise CorruptedFileError(
                f"ошибка[E005]: повреждённый JSON-файл '{path}'"
            ) from error
        except OSError as error:
            raise DatabaseReadingError(
                f"ошибка[E005]: не удалось прочитать файл '{path}'"
            ) from error

        if not isinstance(data, dict):
            raise CorruptedFileError(
                "ошибка[E005]: корневой элемент документа должен быть JSON-объектом"
            )

        version = data.get("format_version")
        if not isinstance(version, int) or isinstance(version, bool):
            raise CorruptedFileError(
                "ошибка[E005]: отсутствует или некорректно задано поле format_version"
            )
        if version not in cls.supported_versions:
            raise UnsupportedFormatVersionError(
                f"ошибка[E004]: версия формата {version} не поддерживается"
            )

        if version == 1:
            data = migrate_v1_to_v2(data)

        objects = data.get("objects")
        if not isinstance(objects, list) or not all(isinstance(item, dict) for item in objects):
            raise CorruptedFileError(
                "ошибка[E005]: поле objects должно содержать список JSON-объектов"
            )
        return data

    @classmethod
    def parse_items_from_path(cls, file_path: str | Path) -> tuple[int, list[CatalogObject]]:
        """Загружает и валидирует все сущности из JSON-файла без изменения текущего состояния."""
        document = cls.read_document_from_path(file_path)
        raw_objects: list[dict[str, Any]] = document["objects"]
        items: list[CatalogObject] = []
        for index, raw_item in enumerate(raw_objects):
            try:
                items.append(CatalogObject.from_json(raw_item))
            except CatalogError as error:
                raise CorruptedFileError(
                    f"ошибка[E005]: некорректный объект #{index} в файле '{file_path}': {error}"
                ) from error
        return document["format_version"], items

    @classmethod
    def save_items_to_path(
        cls,
        file_path: str | Path,
        items: list[CatalogObject],
        format_version: int = CURRENT_FORMAT_VERSION,
    ) -> None:
        """Сохраняет список сущностей в указанный JSON-файл с заданной версией формата."""
        if format_version not in cls.supported_versions:
            raise UnsupportedFormatVersionError(
                f"ошибка[E004]: версия формата {format_version} не поддерживается"
            )
        schema_fields = list(items[0].additional_fields.keys()) if items else []
        if format_version == 1:
            payload: dict[str, Any] = {
                "format_version": 1,
                "items": [item.to_json() for item in items],
            }
        else:
            payload = {
                "format_version": 2,
                "metadata": {"schema_fields": schema_fields},
                "objects": [item.to_json() for item in items],
            }
        cls._atomic_write_json(Path(file_path), payload)

    def _get_unverified_data(self) -> list[dict[str, Any]]:
        """Возвращает сырой список словарей объектов из файла базы данных."""
        return self.read_document_from_path(self.db_path)["objects"]

    def get(self) -> list[CatalogObject]:
        """Считывает и валидирует все объекты из файла базы данных."""
        if not self.db_path.is_file():
            self._creating_empty_file()
            return []
        datas: list[dict[str, Any]] = self._get_unverified_data()
        if not datas:
            return []
        if verify_records(datas, "correctness_uploaded_db"):
            return [CatalogObject.from_json(item) for item in datas]
        raise CorruptedFileError(
            "ошибка[E005]: файл базы данных содержит некорректные записи сущностей"
        )

    def add(self, item: CatalogObject) -> None:
        """Добавляет сериализованную сущность в файл базы данных."""
        datas: list[dict[str, Any]] = self._get_unverified_data()
        datas.append(item.to_json())
        schema_fields = list(item.additional_fields.keys())
        self._atomic_write_json(
            self.db_path,
            {
                "format_version": self._version,
                "metadata": {"schema_fields": schema_fields},
                "objects": datas,
            },
        )

    def replace(self, items: list[CatalogObject], version: int | None = None) -> None:
        """Атомарно заменяет содержимое файла базы данных новым списком сущностей."""
        target_version = self._version if version is None else version
        if target_version not in self.supported_versions:
            raise UnsupportedFormatVersionError(
                f"ошибка[E004]: версия формата {target_version} не поддерживается"
            )
        self.save_items_to_path(self.db_path, items, format_version=target_version)
        self._version = target_version

    def remove(self, item_id: str) -> None:
        """Удаляет запись с указанным идентификатором из файла базы данных."""
        datas: list[dict[str, Any]] = self._get_unverified_data()
        updated_datas: list[dict[str, Any]] = [
            data for data in datas if data.get("id") != item_id
        ]
        schema_fields = (
            list(updated_datas[0].get("additional_fields", {}).keys())
            if updated_datas
            else []
        )
        self._atomic_write_json(
            self.db_path,
            {
                "format_version": self._version,
                "metadata": {"schema_fields": schema_fields},
                "objects": updated_datas,
            },
        )

    def clear_db(self) -> None:
        """Очищает список объектов в файле базы данных."""
        self._atomic_write_json(
            self.db_path,
            {
                "format_version": self._version,
                "metadata": {"schema_fields": []},
                "objects": [],
            },
        )

    def write_to_buffer(self, items: list[CatalogObject]) -> None:
        """Сохраняет сущности во временный буферный файл."""
        try:
            datas: dict[str, dict[str, Any]] = {x.id: x.to_json() for x in items}
            with open(self.buffer_path, "w", encoding="utf-8", newline="\n") as fw:
                fw.write(dumps(datas, ensure_ascii=False) + "\n")
        except (UnicodeDecodeError, OSError) as error:
            raise DatabaseReadingError(
                "ошибка[E005]: не удалось записать данные в буферный файл"
            ) from error

    def read_from_buffer(self) -> dict[str, CatalogObject] | None:
        """Читает сущности из буферного файла и проверяет их корректность."""
        if not self.buffer_path.is_file():
            return None
        try:
            raw_text = self.buffer_path.read_text(encoding="utf-8").strip()
            if not raw_text:
                return None
            data: dict[str, dict[str, Any]] = loads(raw_text)
            if not data:
                return None
            if verify_records(list(data.values()), "correctness_uploaded_db"):
                return {
                    item_id: CatalogObject.from_json(item)
                    for item_id, item in data.items()
                }
            raise CorruptedFileError(
                "ошибка[E005]: буферный файл содержит некорректные записи"
            )
        except (UnicodeDecodeError, JSONDecodeError, OSError) as error:
            raise DatabaseReadingError(
                "ошибка[E005]: не удалось прочитать буферный файл"
            ) from error

    def clear_buffer(self) -> None:
        """Очищает содержимое буферного файла."""
        try:
            with open(self.buffer_path, "w", encoding="utf-8", newline="\n") as fw:
                fw.write("")
        except OSError as error:
            raise DatabaseReadingError(
                "ошибка[E005]: не удалось очистить буферный файл"
            ) from error

    @property
    def version(self) -> int:
        """Возвращает текущую версию формата базы данных."""
        return self._version

    @version.setter
    def version(self, new_version: int) -> None:
        """Устанавливает версию формата в файле базы данных."""
        if new_version not in self.supported_versions:
            raise UnsupportedFormatVersionError(
                f"ошибка[E004]: версия формата {new_version} не поддерживается"
            )
        data = self.read_document_from_path(self.db_path)
        data["format_version"] = new_version
        self._atomic_write_json(self.db_path, data)
        self._version = new_version
