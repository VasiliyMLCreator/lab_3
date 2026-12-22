"""Определяет запись дельты операции для журнала истории версий каталога."""

from collections.abc import Mapping
from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class VCSObject:
    """Хранит компактную запись об изменении каталога без полного копирования данных."""

    event_type: str
    item_id: str
    revision: int = 0
    before: dict[str, Any] | list[dict[str, Any]] | None = None
    after: dict[str, Any] | list[dict[str, Any]] | None = None

    def to_json(self) -> dict[str, Any]:
        """Сериализует запись дельты в словарь для сохранения в JSONL."""
        return {
            "revision": self.revision,
            "event_type": self.event_type,
            "item_id": self.item_id,
            "before": self.before,
            "after": self.after,
        }

    @classmethod
    def from_json(cls, data: Mapping[str, Any]) -> "VCSObject":
        """Восстанавливает запись дельты из словаря и проверяет типы полей."""
        if not isinstance(data, Mapping):
            raise TypeError("ошибка[E007]: запись журнала истории должна быть словарём")
        event_type = data["event_type"]
        item_id = data["item_id"]
        revision = data.get("revision", 0)
        if not isinstance(event_type, str) or not isinstance(item_id, str):
            raise TypeError("ошибка[E007]: поля event_type и item_id должны быть строками")
        if not isinstance(revision, int) or isinstance(revision, bool):
            raise TypeError("ошибка[E007]: номер ревизии revision должен быть целым числом")
        return cls(
            event_type=event_type,
            item_id=item_id,
            revision=revision,
            before=data.get("before"),
            after=data.get("after"),
        )
