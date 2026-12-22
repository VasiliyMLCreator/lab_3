"""Реализует представление каталога только для чтения без возможности модификации."""

from collections.abc import Iterator
from types import MappingProxyType
from typing import TYPE_CHECKING, Any

from src.catalog.protection import protection_against_changes
from src.models.catalog_object import CatalogObject

if TYPE_CHECKING:
    from src.catalog.universal_catalog import UniversalCatalog


class ReadOnlyCatalogView:
    """Предоставляет доступ к операциям чтения и поиска каталога без мутирующих методов."""

    __slots__ = ("_catalog",)

    def __init__(self, catalog: "UniversalCatalog") -> None:
        """Связывает представление только для чтения с экземпляром каталога."""
        object.__setattr__(self, "_catalog", catalog)

    def __setattr__(self, name: str, value: Any) -> None:
        """Запрещает изменение атрибутов представления только для чтения."""
        raise AttributeError(
            "ошибка[E007]: представление каталога открыто только для чтения"
        )

    def __delattr__(self, name: str) -> None:
        """Запрещает удаление атрибутов представления только для чтения."""
        raise AttributeError(
            "ошибка[E007]: представление каталога открыто только для чтения"
        )

    def get(self, item_id: str) -> CatalogObject:
        """Возвращает защищённую от изменений сущность по идентификатору."""
        return self._catalog.get(item_id)

    def find_by_category(self, category: str) -> tuple[CatalogObject, ...]:
        """Возвращает кортеж защищённых сущностей указанной категории."""
        return self._catalog.find_by_category(category)

    def find_by_name(self, query: str) -> tuple[CatalogObject, ...]:
        """Возвращает кортеж защищённых сущностей, чьё название содержит запрос."""
        return self._catalog.find_by_name(query)

    def as_mapping(self) -> MappingProxyType[str, CatalogObject]:
        """Возвращает неизменяемый словарь всех сущностей каталога по их ID."""
        return protection_against_changes(self._catalog._items_key_id)

    def __len__(self) -> int:
        """Возвращает количество объектов в каталоге."""
        return len(self._catalog)

    def __iter__(self) -> Iterator[CatalogObject]:
        """Итерирует защищённые сущности каталога в детерминированном порядке по ID."""
        return iter(self._catalog)

    def __contains__(self, item_id: object) -> bool:
        """Проверяет наличие объекта с указанным идентификатором в каталоге."""
        return item_id in self._catalog

    def __getitem__(self, item_id: str) -> CatalogObject:
        """Возвращает защищённую сущность по идентификатору через индексацию."""
        return self._catalog.get(item_id)
