"""Выполняет миграцию JSON-документов формата версии 1 в версию 2 и согласование полей."""

from collections.abc import Mapping
from datetime import datetime
from typing import Any

from matchr import best_match

from src.errors import CorruptedFileError, UnsupportedFormatVersionError
from src.models.catalog_object import CatalogObject

SUPPORTED_FORMAT_VERSIONS: set[int] = {1, 2}
CURRENT_FORMAT_VERSION: int = 2


def verification_of_compliance_with_versions_of_elements(items: list[CatalogObject]) -> bool:
    """Проверяет совпадение набора дополнительных полей и правил у всех объектов списка."""
    for index in range(len(items) - 1):
        item_1: CatalogObject = items[index]
        item_2: CatalogObject = items[index + 1]
        if (
            item_1.additional_fields.keys() != item_2.additional_fields.keys()
            or item_1.rules_for_additional_fields.keys() != item_2.rules_for_additional_fields.keys()
        ):
            return False
    return True


def renaming_keys_to_db(current: list[str], new: list[str]) -> dict[str, str]:
    """Сопоставляет текущие имена дополнительных полей с новыми по сходству строк."""
    updates: dict[str, str] = {}
    for key in new:
        result: tuple[str, float] | None = (
            best_match(key, current, threshold=0.7) if current else None
        )
        if result:
            updates[result[0]] = key
        else:
            updates[key] = key
    return updates


def update_items_version(items: list[CatalogObject], fields: list[str]) -> list[CatalogObject]:
    """Обновляет набор дополнительных полей у сущностей под целевую схему и возвращает новый список."""
    updated_items: list[CatalogObject] = []
    for item in items:
        current_fields = dict(item.additional_fields)
        current_rules = dict(item.rules_for_additional_fields)
        updates: dict[str, str] = renaming_keys_to_db(list(current_fields.keys()), fields)

        new_fields: dict[str, Any] = {}
        new_rules: dict[str, Any] = {}

        for old_key, value in current_fields.items():
            if old_key in updates:
                target_key = updates[old_key]
                new_fields[target_key] = value
                new_rules[target_key] = current_rules.get(old_key)

        for target_key in fields:
            if target_key not in new_fields:
                new_fields[target_key] = None
                new_rules[target_key] = None

        updated_items.append(
            CatalogObject(
                id=item.id,
                name=item.name,
                category=item.category,
                searchable_name=item.searchable_name,
                date_of_creation=item.date_of_creation,
                additional_fields=new_fields,
                rules_for_additional_fields=new_rules,
            )
        )
    return updated_items


def _normalize_v1_record(raw_item: Mapping[str, Any]) -> dict[str, Any]:
    """Приводит запись документа версии 1 к структуре объекта версии 2."""
    if not isinstance(raw_item, Mapping):
        raise CorruptedFileError("ошибка[E005]: элемент списка объектов должен быть словарём")

    record = dict(raw_item)
    if "date_of_creation" not in record and "year" in record:
        year = record.pop("year")
        if not isinstance(year, int) or isinstance(year, bool) or not (1 <= year <= 9999):
            raise CorruptedFileError(
                f"ошибка[E005]: некорректное значение года '{year}' в документе версии 1"
            )
        record["date_of_creation"] = datetime(year, 1, 1).isoformat()

    if "searchable_name" not in record and isinstance(record.get("name"), str):
        record["searchable_name"] = record["name"].strip().lower()

    if "additional_fields" not in record:
        record["additional_fields"] = {}
    if "rules_for_additional_fields" not in record:
        if isinstance(record["additional_fields"], Mapping):
            record["rules_for_additional_fields"] = {
                key: None for key in record["additional_fields"]
            }
        else:
            record["rules_for_additional_fields"] = {}

    return record


def migrate_v1_to_v2(document: Mapping[str, Any]) -> dict[str, Any]:
    """Мигрирует словарь JSON-документа с версии формата 1 на версию 2."""
    if not isinstance(document, Mapping):
        raise CorruptedFileError("ошибка[E005]: корневой элемент документа должен быть объектом JSON")

    version = document.get("format_version")
    if not isinstance(version, int) or isinstance(version, bool):
        raise CorruptedFileError("ошибка[E005]: поле format_version должно быть целым числом")
    if version != 1:
        raise UnsupportedFormatVersionError(
            f"ошибка[E004]: миграция v1 -> v2 неприменима к версии формата {version}"
        )

    raw_items = document.get("items")
    if raw_items is None:
        raw_items = document.get("objects")
    if not isinstance(raw_items, list):
        raise CorruptedFileError(
            "ошибка[E005]: документ версии 1 должен содержать список в поле items или objects"
        )

    migrated_objects = [_normalize_v1_record(item) for item in raw_items]
    schema_fields: list[str] = []
    if migrated_objects and isinstance(migrated_objects[0].get("additional_fields"), Mapping):
        schema_fields = list(migrated_objects[0]["additional_fields"].keys())

    return {
        "format_version": CURRENT_FORMAT_VERSION,
        "metadata": {
            "migrated_from": 1,
            "schema_fields": schema_fields,
        },
        "objects": migrated_objects,
    }
