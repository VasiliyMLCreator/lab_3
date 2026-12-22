"""Определяет универсальную неизменяемую сущность каталога с проверкой инвариантов."""

from collections.abc import Mapping
from dataclasses import dataclass, field
from datetime import datetime
from typing import Any

from src.errors import CatalogObjectUploadedDataValidationError
from src.models.validation import FieldValue, correctness_of_added_data


def _parse_creation_date(value: datetime | str | None) -> datetime:
    """Преобразует переданную дату создания в объект datetime и проверяет формат."""
    if value is None:
        return datetime.now()
    if isinstance(value, datetime):
        return value
    if isinstance(value, str):
        try:
            return datetime.fromisoformat(value)
        except ValueError as error:
            raise CatalogObjectUploadedDataValidationError(
                f"ошибка[E001]: некорректный формат даты создания '{value}'"
            ) from error
    raise CatalogObjectUploadedDataValidationError(
        "ошибка[E001]: поле date_of_creation должно иметь тип datetime, str или None"
    )


@dataclass(frozen=True)
class CatalogObject:
    """Хранит универсальную запись каталога и проверяет её инварианты при создании."""

    id: str
    name: str
    category: str
    additional_fields: dict[str, FieldValue]
    rules_for_additional_fields: dict[str, list[Any] | str | None]
    searchable_name: str | None = None
    date_of_creation: datetime | str | None = field(default=None)

    def __hash__(self) -> int:
        """Возвращает хеш сущности на основе уникального идентификатора."""
        return hash(self.id)

    def __post_init__(self) -> None:
        """Проверяет инварианты полей и нормализует служебные атрибуты."""
        if not isinstance(self.id, str) or not self.id.strip():
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: идентификатор id должен быть непустой строкой"
            )
        if not isinstance(self.name, str) or not self.name.strip():
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: название name должно быть непустой строкой"
            )
        if not isinstance(self.category, str) or not self.category.strip():
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: категория category должна быть непустой строкой"
            )
        if not isinstance(self.additional_fields, Mapping):
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: поле additional_fields должно быть словарём"
            )
        if not isinstance(self.rules_for_additional_fields, Mapping):
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: поле rules_for_additional_fields должно быть словарём"
            )

        normalized_id: str = self.id.strip()
        normalized_name: str = self.name.strip()
        normalized_category: str = self.category.strip()
        parsed_date: datetime = _parse_creation_date(self.date_of_creation)

        object.__setattr__(self, "id", normalized_id)
        object.__setattr__(self, "name", normalized_name)
        object.__setattr__(self, "category", normalized_category)
        object.__setattr__(self, "searchable_name", normalized_name.lower())
        object.__setattr__(self, "date_of_creation", parsed_date)
        object.__setattr__(self, "additional_fields", dict(self.additional_fields))
        object.__setattr__(
            self,
            "rules_for_additional_fields",
            dict(self.rules_for_additional_fields),
        )

        if not correctness_of_added_data(
            self.additional_fields,
            self.rules_for_additional_fields,
        ):
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: дополнительные поля не удовлетворяют заданным правилам валидации"
            )

    def to_json(self) -> dict[str, Any]:
        """Сериализует сущность в JSON-совместимый словарь со всеми полями."""
        date_value = (
            self.date_of_creation.isoformat()
            if isinstance(self.date_of_creation, datetime)
            else self.date_of_creation
        )
        return {
            "id": self.id,
            "name": self.name,
            "searchable_name": self.searchable_name,
            "category": self.category,
            "date_of_creation": date_value,
            "additional_fields": dict(self.additional_fields),
            "rules_for_additional_fields": dict(self.rules_for_additional_fields),
        }

    @classmethod
    def from_json(cls, data: Mapping[str, Any]) -> "CatalogObject":
        """Создаёт экземпляр сущности из словаря JSON и проверяет наличие обязательных полей."""
        if not isinstance(data, Mapping):
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: описание сущности должно быть словарём"
            )
        required_keys = {
            "id",
            "name",
            "category",
            "additional_fields",
            "rules_for_additional_fields",
        }
        missing_keys = sorted(required_keys - set(data.keys()))
        if missing_keys:
            raise CatalogObjectUploadedDataValidationError(
                f"ошибка[E001]: отсутствуют обязательные поля сущности: {', '.join(missing_keys)}"
            )
        return cls(
            id=data["id"],
            name=data["name"],
            category=data["category"],
            searchable_name=data.get("searchable_name"),
            date_of_creation=data.get("date_of_creation"),
            additional_fields=data["additional_fields"],
            rules_for_additional_fields=data["rules_for_additional_fields"],
        )
