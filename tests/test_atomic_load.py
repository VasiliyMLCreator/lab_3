"""Проверяет обработку повреждённого JSON и атомарность загрузки без частичных изменений."""

import json
import tempfile
import unittest
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import CorruptedFileError, DuplicateIDError, UnsupportedFormatVersionError
from src.models.transport_route import create_transport_route


class TestAtomicLoad(unittest.TestCase):
    """Тестирует сохранность исходного каталога при ошибках загрузки повреждённых файлов."""

    def setUp(self) -> None:
        """Создаёт каталог с двумя исходными московскими маршрутами."""
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=self.root / "db", vcs_dir=self.root / "vcs")
        self.initial_route_1 = create_transport_route(
            route_id="bus-m1",
            name="Автобус м1",
            category="Автобус",
            origin="Больница РЖД",
            destination="Улица Кравченко",
            distance_km=24.8,
            stops_count=38,
            duration_minutes=68,
        )
        self.initial_route_2 = create_transport_route(
            route_id="tram-a",
            name="Трамвай А (Аннушка)",
            category="Трамвай",
            origin="Метро Чистые пруды",
            destination="Метро Новоконная площадь",
            distance_km=11.2,
            stops_count=24,
            duration_minutes=42,
        )
        self.catalog.add(self.initial_route_1)
        self.catalog.add(self.initial_route_2)

    def tearDown(self) -> None:
        """Очищает временную директорию теста."""
        self.temp_dir.cleanup()

    def _assert_initial_state_intact(self) -> None:
        """Проверяет, что исходные объекты и все индексы остались неизменными."""
        self.assertEqual([item.id for item in self.catalog], ["bus-m1", "tram-a"])
        self.assertEqual(len(self.catalog.find_by_category("Автобус")), 1)
        self.assertEqual(len(self.catalog.find_by_category("Трамвай")), 1)
        self.assertEqual(len(self.catalog.find_by_name("автобус")), 1)

    def test_corrupted_json_syntax_preserves_state(self) -> None:
        """Проверяет сохранность каталога при загрузке синтаксически битого JSON."""
        broken_file = self.root / "broken.json"
        broken_file.write_text("{format_version: 2, broken", encoding="utf-8")
        with self.assertRaises(CorruptedFileError) as ctx:
            self.catalog.load(broken_file)
        self.assertIn("ошибка[E005]", str(ctx.exception))
        self._assert_initial_state_intact()

    def test_partially_corrupted_document_in_middle_preserves_state(self) -> None:
        """Проверяет атомарность при ошибке валидации во втором объекте JSON-файла."""
        valid_obj = create_transport_route(
            route_id="metro-bkl",
            name="Большая кольцевая линия (БКЛ)",
            category="Метро",
            origin="Савёловская",
            destination="Нижегородская",
            distance_km=70.0,
            stops_count=31,
            duration_minutes=87,
        ).to_json()
        invalid_obj = create_transport_route(
            route_id="metro-broken",
            name="Замоскворецкая линия",
            category="Метро",
            origin="Ховрино",
            destination="Алма-Атинская",
            distance_km=42.8,
            stops_count=24,
            duration_minutes=62,
        ).to_json()
        invalid_obj["additional_fields"]["distance_km"] = -50

        partial_file = self.root / "partial.json"
        partial_file.write_text(
            json.dumps({"format_version": 2, "objects": [valid_obj, invalid_obj]}),
            encoding="utf-8",
        )
        with self.assertRaises(CorruptedFileError):
            self.catalog.load(partial_file)
        self.assertNotIn("metro-bkl", self.catalog)
        self._assert_initial_state_intact()

    def test_duplicate_ids_inside_file_preserves_state(self) -> None:
        """Проверяет атомарность при наличии дублирующегося ID внутри загружаемого файла."""
        obj = create_transport_route(
            route_id="bus-m2",
            name="Автобус м2",
            category="Автобус",
            origin="Метро Парк Победы",
            destination="Метро Владыкино",
            distance_km=21.5,
            stops_count=34,
            duration_minutes=62,
        ).to_json()
        dup_file = self.root / "dup.json"
        dup_file.write_text(
            json.dumps({"format_version": 2, "objects": [obj, obj]}),
            encoding="utf-8",
        )
        with self.assertRaises(DuplicateIDError):
            self.catalog.load(dup_file)
        self._assert_initial_state_intact()

    def test_unsupported_version_preserves_state(self) -> None:
        """Проверяет сохранность каталога при загрузке документа с неизвестной версией."""
        v3_file = self.root / "v3.json"
        v3_file.write_text(
            json.dumps({"format_version": 3, "objects": []}),
            encoding="utf-8",
        )
        with self.assertRaises(UnsupportedFormatVersionError):
            self.catalog.load(v3_file)
        self._assert_initial_state_intact()
