"""Реализует универсальный каталог объектов с индексами, транзакциями, undo и историей ревизий."""

from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path
from typing import Any, Self

from src.catalog.protection import protection_against_changes
from src.catalog.read_only_view import ReadOnlyCatalogView
from src.errors import (
    CatalogError,
    CatalogObjectUploadedDataValidationError,
    CorruptedFileError,
    DuplicateIDError,
    ErrorInDataVersionsOfUploadedFiles,
    ErrorMismatchInputDataWithClassFields,
    ErrorUploadingDataFile,
    UnidentifiedBufferType,
    UnidentifiedObjectError,
    VersionSearchError,
)
from src.models.catalog_object import CatalogObject
from src.models.vcs_object import VCSObject
from src.storage.database import Database
from src.storage.migration import (
    CURRENT_FORMAT_VERSION,
    update_items_version,
    verification_of_compliance_with_versions_of_elements,
)
from src.storage.version_control_system import VCS


class UniversalCatalog:
    """Хранит объекты в словарных индексах, поддерживает JSON, undo, транзакции и дельта-версии."""

    def __init__(
        self,
        db_dir: str | Path = "db",
        vcs_dir: str | Path = "vcs_db",
    ) -> None:
        """Инициализирует хранилище, журнал версий и согласованные индексы в памяти."""
        self._db: Database = Database(db_dir=db_dir)
        self.vcs: VCS = VCS(path=vcs_dir)
        self._items_key_id: dict[str, CatalogObject] = {}
        self._items_key_name: dict[str, set[CatalogObject]] = {}
        self._items_key_category: dict[str, set[CatalogObject]] = {}
        self.is_transaction_active: bool = False
        self._set_indexes(self._db.get())

    def _add_to_indexes(self, item: CatalogObject) -> None:
        """Добавляет сущность в словарные индексы по ID, имени и категории."""
        self._items_key_id[item.id] = item
        if item.searchable_name is not None:
            self._items_key_name.setdefault(item.searchable_name, set()).add(item)
        self._items_key_category.setdefault(item.category, set()).add(item)

    def _remove_from_indexes(self, item_id: str) -> CatalogObject:
        """Удаляет сущность из всех индексов и очищает пустые корзины."""
        if item_id not in self._items_key_id:
            raise UnidentifiedObjectError(
                f"ошибка[E003]: объект с идентификатором '{item_id}' не найден в каталоге"
            )
        item: CatalogObject = self._items_key_id.pop(item_id)
        if item.searchable_name is not None and item.searchable_name in self._items_key_name:
            self._items_key_name[item.searchable_name].discard(item)
            if not self._items_key_name[item.searchable_name]:
                del self._items_key_name[item.searchable_name]
        if item.category in self._items_key_category:
            self._items_key_category[item.category].discard(item)
            if not self._items_key_category[item.category]:
                del self._items_key_category[item.category]
        return item

    def _set_indexes(self, items: list[CatalogObject]) -> None:
        """Полностью перестраивает словарные индексы по переданному списку сущностей."""
        new_by_id: dict[str, CatalogObject] = {}
        new_by_name: dict[str, set[CatalogObject]] = {}
        new_by_category: dict[str, set[CatalogObject]] = {}
        for item in items:
            if item.id in new_by_id:
                raise DuplicateIDError(
                    f"ошибка[E002]: обнаружен дубликат идентификатора '{item.id}'"
                )
            new_by_id[item.id] = item
            if item.searchable_name is not None:
                new_by_name.setdefault(item.searchable_name, set()).add(item)
            new_by_category.setdefault(item.category, set()).add(item)
        self._items_key_id = new_by_id
        self._items_key_name = new_by_name
        self._items_key_category = new_by_category

    def _coerce_item(self, item: CatalogObject | dict[str, Any]) -> CatalogObject:
        """Преобразует входной словарь или сущность в проверенный CatalogObject."""
        if isinstance(item, CatalogObject):
            return item
        if isinstance(item, dict):
            try:
                return CatalogObject.from_json(item)
            except CatalogObjectUploadedDataValidationError:
                raise
            except (TypeError, KeyError) as error:
                raise ErrorMismatchInputDataWithClassFields(
                    "ошибка[E001]: входные данные не соответствуют полям CatalogObject"
                ) from error
        raise ErrorMismatchInputDataWithClassFields(
            "ошибка[E001]: ожидается экземпляр CatalogObject или словарь с полями сущности"
        )

    def _persist_if_needed(self) -> None:
        """Сохраняет текущее состояние каталога в файл БД вне активной транзакции."""
        if not self.is_transaction_active:
            ordered_items = [
                self._items_key_id[item_id] for item_id in sorted(self._items_key_id)
            ]
            self._db.replace(ordered_items, self._db.version)

    def add(self, item: CatalogObject | dict[str, Any]) -> None:
        """Добавляет новую сущность в каталог, обновляет индексы и записывает дельту в VCS."""
        entity: CatalogObject = self._coerce_item(item)
        if entity.id in self._items_key_id:
            raise DuplicateIDError(
                f"ошибка[E002]: объект с идентификатором '{entity.id}' уже существует в каталоге"
            )
        self._add_to_indexes(entity)
        if not self.is_transaction_active:
            self._db.add(entity)
        self.vcs.add(
            VCSObject(
                event_type="add",
                item_id=entity.id,
                before=None,
                after=entity.to_json(),
            )
        )

    def get(self, item_id: str) -> CatalogObject:
        """Выполняет поиск сущности по ID за O(1) через словарь и возвращает защищённую копию."""
        item: CatalogObject | None = self._items_key_id.get(item_id)
        if item is None:
            raise UnidentifiedObjectError(
                f"ошибка[E003]: объект с идентификатором '{item_id}' не найден в каталоге"
            )
        return protection_against_changes(item)

    def remove(self, item_id: str) -> None:
        """Удаляет сущность по ID из всех индексов и записывает дельту удаления в VCS."""
        removed_item: CatalogObject = self._remove_from_indexes(item_id)
        if not self.is_transaction_active:
            self._db.remove(item_id)
        self.vcs.add(
            VCSObject(
                event_type="remove",
                item_id=removed_item.id,
                before=removed_item.to_json(),
                after=None,
            )
        )

    def find_by_category(self, category: str) -> tuple[CatalogObject, ...]:
        """Возвращает защищённый кортеж сущностей заданной категории из вторичного индекса."""
        if not isinstance(category, str):
            return ()
        matches = self._items_key_category.get(category.strip(), set())
        ordered = sorted(matches, key=lambda entity: entity.id)
        return tuple(protection_against_changes(entity) for entity in ordered)

    def find_by_name(self, query: str) -> tuple[CatalogObject, ...]:
        """Ищет сущности по подстроке названия без учёта регистра и возвращает защищённый кортеж."""
        if not isinstance(query, str) or not query.strip():
            return ()
        normalized_query: str = query.strip().lower()
        found: list[CatalogObject] = []
        for searchable_name, items in self._items_key_name.items():
            if normalized_query in searchable_name:
                found.extend(items)
        found.sort(key=lambda entity: entity.id)
        return tuple(protection_against_changes(entity) for entity in found)

    def save(
        self,
        file_path: str | Path,
        format_version: int = CURRENT_FORMAT_VERSION,
    ) -> None:
        """Сохраняет весь каталог в указанный JSON-файл в детерминированном порядке по ID."""
        ordered_items = [
            self._items_key_id[item_id] for item_id in sorted(self._items_key_id)
        ]
        Database.save_items_to_path(file_path, ordered_items, format_version=format_version)

    def load(self, file_path: str | Path) -> None:
        """Атомарно загружает каталог из JSON-файла, не меняя текущее состояние при ошибке."""
        version, items = Database.parse_items_from_path(file_path)
        new_by_id: dict[str, CatalogObject] = {}
        new_by_name: dict[str, set[CatalogObject]] = {}
        new_by_category: dict[str, set[CatalogObject]] = {}
        for item in items:
            if item.id in new_by_id:
                raise DuplicateIDError(
                    f"ошибка[E002]: в файле '{file_path}' найден дубликат ID '{item.id}'"
                )
            new_by_id[item.id] = item
            if item.searchable_name is not None:
                new_by_name.setdefault(item.searchable_name, set()).add(item)
            new_by_category.setdefault(item.category, set()).add(item)

        previous_snapshot = [
            self._items_key_id[item_id].to_json()
            for item_id in sorted(self._items_key_id)
        ]
        new_snapshot = [
            new_by_id[item_id].to_json() for item_id in sorted(new_by_id)
        ]

        self._items_key_id = new_by_id
        self._items_key_name = new_by_name
        self._items_key_category = new_by_category
        if not self.is_transaction_active:
            self._db.replace(list(new_by_id.values()), version)
        else:
            self._db._version = version
        schema_fields = list(items[0].additional_fields.keys()) if items else []
        self.vcs.add(
            VCSObject(
                event_type="replace",
                item_id=str(version),
                before=previous_snapshot,
                after=new_snapshot,
            )
        )
        self.vcs.add_version(version, schema_fields)

    def upload(self, file_path: str | Path, update_version: bool = True) -> None:
        """Атомарно дозагружает сущности из внешнего JSON-файла с согласованием схемы полей."""
        try:
            version, items = Database.parse_items_from_path(file_path)
        except CatalogError:
            raise
        except Exception as error:
            raise ErrorUploadingDataFile(
                f"ошибка[E005]: не удалось загрузить файл '{file_path}'"
            ) from error

        if not items:
            raise CorruptedFileError(
                f"ошибка[E005]: файл '{file_path}' не содержит объектов для добавления"
            )
        if not verification_of_compliance_with_versions_of_elements(items):
            raise ErrorInDataVersionsOfUploadedFiles(
                "ошибка[E006]: объекты в загружаемом файле имеют несовместимые наборы полей"
            )

        item_ids = [item.id for item in items]
        if len(item_ids) != len(set(item_ids)) or any(
            item_id in self._items_key_id for item_id in item_ids
        ):
            raise DuplicateIDError(
                "ошибка[E002]: загружаемые данные содержат дублирующиеся идентификаторы"
            )

        current_version: int = self._db.version
        existing_items: list[CatalogObject] = [
            self._items_key_id[item_id] for item_id in sorted(self._items_key_id)
        ]
        previous_snapshot = [item.to_json() for item in existing_items]
        uploaded_fields = list(items[0].additional_fields.keys())
        target_version = version if update_version else current_version

        if version != current_version:
            if update_version:
                existing_items = update_items_version(existing_items, uploaded_fields)
            else:
                current_fields = (
                    self.vcs.get_versions_history()
                    .get(str(current_version), {})
                    .get("fields", [])
                )
                if current_fields:
                    items = update_items_version(items, current_fields)

        merged_items = existing_items + items
        self._set_indexes(merged_items)
        if not self.is_transaction_active:
            self._db.replace(merged_items, target_version)
        else:
            self._db._version = target_version

        self.vcs.add(
            VCSObject(
                event_type="upload_json_db",
                item_id=str(target_version),
                before=previous_snapshot,
                after=[item.to_json() for item in items],
            )
        )
        self.vcs.add_version(target_version, uploaded_fields)

    def _apply_reverse_delta(
        self,
        state: dict[str, CatalogObject],
        record: VCSObject,
    ) -> dict[str, CatalogObject]:
        """Применяет обратную дельту записи VCS к словарю состояния каталога."""
        match record.event_type:
            case "add":
                state.pop(record.item_id, None)
                return state
            case "remove":
                if not isinstance(record.before, dict):
                    raise CorruptedFileError(
                        f"ошибка[E007]: в журнале отсутствуют данные удалённого объекта '{record.item_id}'"
                    )
                restored = CatalogObject.from_json(record.before)
                state[restored.id] = restored
                return state
            case "upload_json_db" | "replace":
                if not isinstance(record.before, list):
                    raise CorruptedFileError(
                        "ошибка[E007]: в журнале отсутствует снимок состояния до массовой операции"
                    )
                return {
                    item.id: item
                    for item in (CatalogObject.from_json(raw) for raw in record.before)
                }
            case _:
                raise UnidentifiedBufferType(
                    f"ошибка[E007]: неизвестный тип события журнала '{record.event_type}'"
                )

    def undo(self) -> None:
        """Отменяет последнюю операцию каталога, применяя обратную дельту из журнала VCS."""
        history = self.vcs.get()
        if not history:
            raise VersionSearchError(
                "ошибка[E006]: история операций пуста, отмена невозможна"
            )
        last_record = history[-1]
        updated_state = self._apply_reverse_delta(dict(self._items_key_id), last_record)
        self._set_indexes(list(updated_state.values()))
        self.vcs.pop_last()
        self._persist_if_needed()

    def get_history(self) -> tuple[VCSObject, ...]:
        """Возвращает неизменяемый кортеж всех дельта-записей истории ревизий."""
        return tuple(self.vcs.get())

    def current_revision(self) -> int:
        """Возвращает номер текущей ревизии каталога (0 для пустой истории)."""
        history = self.vcs.get()
        return history[-1].revision if history else 0

    def get_revision(self, revision: int) -> tuple[CatalogObject, ...]:
        """Восстанавливает состояние каталога на указанной ревизии отмоткой дельт без полных копий."""
        history = self.vcs.get()
        valid_revisions = {0} | {record.revision for record in history}
        if revision not in valid_revisions:
            raise VersionSearchError(
                f"ошибка[E006]: ревизия {revision} не найдена в истории каталога"
            )
        state: dict[str, CatalogObject] = dict(self._items_key_id)
        for record in reversed(history):
            if record.revision <= revision:
                break
            state = self._apply_reverse_delta(state, record)
        ordered = [state[item_id] for item_id in sorted(state)]
        return tuple(protection_against_changes(item) for item in ordered)

    def checkout_revision(self, revision: int) -> None:
        """Переводит каталог в состояние указанной ревизии и усекает последующие дельты."""
        history = self.vcs.get()
        valid_revisions = {0} | {record.revision for record in history}
        if revision not in valid_revisions:
            raise VersionSearchError(
                f"ошибка[E006]: ревизия {revision} не найдена в истории каталога"
            )
        state: dict[str, CatalogObject] = dict(self._items_key_id)
        for record in reversed(history):
            if record.revision <= revision:
                break
            state = self._apply_reverse_delta(state, record)
        self._set_indexes(list(state.values()))
        remaining_history = [record for record in history if record.revision <= revision]
        self.vcs.replace_history(remaining_history)
        self._persist_if_needed()

    def read_only_mode(self) -> ReadOnlyCatalogView:
        """Возвращает представление каталога только для чтения."""
        return ReadOnlyCatalogView(self)

    def get_versions(self) -> str:
        """Возвращает текстовую сводку зарегистрированных версий схемы и текущей версии."""
        versions = self.vcs.get_versions_history()
        version_list = ", ".join(sorted(versions.keys())) if versions else "нет"
        return (
            f"Версии схемы: {version_list}\n"
            f"Текущая версия формата: {self._db.version}\n"
            f"Текущая ревизия истории: {self.current_revision()}"
        )

    def change_version(self, new_version: int) -> None:
        """Переводит объекты каталога на схему полей зарегистрированной версии формата."""
        versions_history = self.vcs.get_versions_history()
        if str(new_version) not in versions_history:
            raise VersionSearchError(
                f"ошибка[E006]: версия {new_version} не найдена в истории версий"
            )
        target_fields: list[str] = versions_history[str(new_version)].get("fields", [])
        current_items = [
            self._items_key_id[item_id] for item_id in sorted(self._items_key_id)
        ]
        updated_items = update_items_version(current_items, target_fields)
        self._set_indexes(updated_items)
        if not self.is_transaction_active:
            self._db.replace(updated_items, new_version)
        else:
            self._db._version = new_version

    @contextmanager
    def transaction(self) -> Iterator[Self]:
        """Открывает транзакцию каталога с фиксацией при выходе и полным откатом при ошибке."""
        if self.is_transaction_active:
            raise CatalogError(
                "ошибка[E007]: вложенные транзакции не поддерживаются"
            )
        snapshot_items = list(self._items_key_id.values())
        snapshot_version = self._db.version
        snapshot_history = self.vcs.get()
        snapshot_versions_history = self.vcs.get_versions_history()
        self.is_transaction_active = True
        try:
            yield self
            ordered_items = [
                self._items_key_id[item_id] for item_id in sorted(self._items_key_id)
            ]
            self._db.replace(ordered_items, self._db.version)
        except Exception:
            self._set_indexes(snapshot_items)
            self._db._version = snapshot_version
            self.vcs.replace_history(snapshot_history)
            self.vcs.replace_versions_history(snapshot_versions_history)
            raise
        finally:
            self.is_transaction_active = False

    def __len__(self) -> int:
        """Возвращает количество сущностей в каталоге."""
        return len(self._items_key_id)

    def __iter__(self) -> Iterator[CatalogObject]:
        """Возвращает итератор по защищённым сущностям в детерминированном порядке возрастания ID."""
        return iter(
            protection_against_changes(self._items_key_id[item_id])
            for item_id in sorted(self._items_key_id)
        )

    def __contains__(self, item_id: object) -> bool:
        """Проверяет наличие идентификатора в каталоге за O(1) через словарь."""
        return isinstance(item_id, str) and item_id in self._items_key_id

    def __getitem__(self, item_id: str) -> CatalogObject:
        """Возвращает защищённую сущность по идентификатору через оператор индексации."""
        return self.get(item_id)
