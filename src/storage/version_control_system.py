"""Хранит журнал дельт операций и историю схем версий без полного копирования каталога."""

from json import JSONDecodeError, dumps, loads
from pathlib import Path
from typing import Any

from src.errors import VCSReadingError
from src.models.validation import verify_records
from src.models.vcs_object import VCSObject


class VCS:
    """Управляет журналом ревизий в формате JSONL и историей полей версий."""

    def __init__(self, path: str | Path = "vcs_db") -> None:
        """Инициализирует директорию журнала и проверяет целостность файла истории."""
        self.path: Path = Path(path)
        self.path.mkdir(parents=True, exist_ok=True)
        self.file_path: Path = self.path / "history.jsonl"
        self.versions_history_path: Path = self.path / "versions_history.json"
        if not self.file_path.is_file():
            self.file_path.touch()
        if not self.versions_history_path.is_file():
            self.versions_history_path.write_text("{}", encoding="utf-8")
        self._verify()

    def _verify(self) -> None:
        """Проверяет корректность записей журнала и сбрасывает повреждённый файл."""
        try:
            data: str = self.file_path.read_text(encoding="utf-8")
            history: list[dict[str, Any]] = (
                [loads(line) for line in data.splitlines() if line.strip()]
                if data.strip()
                else []
            )
            if not verify_records(history, "correctness_uploaded_transaction_history"):
                self.file_path.write_text("", encoding="utf-8")
        except (UnicodeDecodeError, JSONDecodeError, TypeError, KeyError, OSError):
            self.file_path.write_text("", encoding="utf-8")

    def clear(self) -> None:
        """Удаляет все файлы журнала и саму директорию VCS."""
        if not self.path.exists():
            return
        for file in self.path.iterdir():
            if file.is_file():
                file.unlink()
        self.path.rmdir()

    def add(self, item: VCSObject) -> VCSObject:
        """Добавляет новую дельта-запись в журнал и присваивает ей следующий номер ревизии."""
        history = self.get()
        next_revision = (history[-1].revision + 1) if history else 1
        record = VCSObject(
            event_type=item.event_type,
            item_id=item.item_id,
            revision=item.revision if item.revision > 0 else next_revision,
            before=item.before,
            after=item.after,
        )
        with open(self.file_path, "a", encoding="utf-8", newline="\n") as fa:
            fa.write(dumps(record.to_json(), ensure_ascii=False) + "\n")
        return record

    def pop_last(self) -> VCSObject | None:
        """Удаляет и возвращает последнюю дельта-запись из журнала истории."""
        history = self.get()
        if not history:
            return None
        last_record = history.pop()
        self.replace_history(history)
        return last_record

    def replace_history(self, records: list[VCSObject]) -> None:
        """Перезаписывает журнал истории переданным списком дельта-записей."""
        lines = [dumps(record.to_json(), ensure_ascii=False) for record in records]
        content = ("\n".join(lines) + "\n") if lines else ""
        self.file_path.write_text(content, encoding="utf-8")

    def add_version(self, version: int, fields: list[str]) -> None:
        """Сохраняет список полей схемы для указанной версии формата."""
        history: dict[str, dict[str, list[str]]] = self.get_versions_history()
        history[str(version)] = {"fields": list(fields)}
        self.versions_history_path.write_text(
            dumps(history, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def replace_versions_history(self, versions_history: dict[str, dict[str, list[str]]]) -> None:
        """Перезаписывает файл истории версий схем."""
        self.versions_history_path.write_text(
            dumps(versions_history, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def get(self) -> list[VCSObject]:
        """Считывает и возвращает все дельта-записи журнала в хронологическом порядке."""
        try:
            data: str = self.file_path.read_text(encoding="utf-8")
            raw_records: list[dict[str, Any]] = (
                [loads(line) for line in data.splitlines() if line.strip()]
                if data.strip()
                else []
            )
            return [VCSObject.from_json(record) for record in raw_records]
        except (UnicodeDecodeError, JSONDecodeError, OSError, TypeError, KeyError) as error:
            raise VCSReadingError(
                "ошибка[E007]: не удалось прочитать журнал истории операций"
            ) from error

    def get_versions_history(self) -> dict[str, dict[str, list[str]]]:
        """Считывает и возвращает словарь версий схем и их наборов полей."""
        try:
            data: str = self.versions_history_path.read_text(encoding="utf-8")
            history: dict[str, dict[str, list[str]]] = loads(data) if data.strip() else {}
            return history
        except (UnicodeDecodeError, JSONDecodeError, OSError, TypeError, KeyError) as error:
            raise VCSReadingError(
                "ошибка[E007]: не удалось прочитать историю версий схем"
            ) from error
