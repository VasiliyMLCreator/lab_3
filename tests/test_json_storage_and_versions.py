"""Проверяет JSON round trip, версии формата, миграцию v1 -> v2 и все тестовые JSON-файлы."""

import json
import tempfile
import unittest
from datetime import datetime
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import CorruptedFileError, UnsupportedFormatVersionError
from src.models.transport_route import create_transport_route
from src.storage.migration import migrate_v1_to_v2

DEFAULT_DATA_DIR = Path(__file__).resolve().parent.parent / "src" / "default_data"


class TestJsonStorageAndVersions(unittest.TestCase):
    """Тестирует сохранение, загрузку, сохранение всех полей и миграцию v1 -> v2."""

    def setUp(self) -> None:
        """Создаёт временную директорию для изоляции файлов БД и экспорта."""
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)

    def tearDown(self) -> None:
        """Очищает временную директорию после завершения теста."""
        self.temp_dir.cleanup()

    def test_json_round_trip_preserves_all_fields(self) -> None:
        """Проверяет, что save и load сохраняют все поля сущности, включая дату создания."""
        catalog_a = UniversalCatalog(db_dir=self.root / "db_a", vcs_dir=self.root / "vcs_a")
        created_at = datetime(2023, 3, 1, 5, 30, 0)
        route = create_transport_route(
            route_id="metro-bkl",
            name="Большая кольцевая линия (БКЛ)",
            category="Метро",
            origin="Савёловская",
            destination="Нижегородская",
            distance_km=70.0,
            stops_count=31,
            duration_minutes=87,
            launch_date=created_at,
        )
        catalog_a.add(route)
        export_file = self.root / "export.json"
        catalog_a.save(export_file, format_version=2)

        raw = json.loads(export_file.read_text(encoding="utf-8"))
        self.assertEqual(raw["format_version"], 2)

        catalog_b = UniversalCatalog(db_dir=self.root / "db_b", vcs_dir=self.root / "vcs_b")
        catalog_b.load(export_file)
        loaded = catalog_b.get("metro-bkl")
        self.assertEqual(loaded.id, route.id)
        self.assertEqual(loaded.name, route.name)
        self.assertEqual(loaded.category, route.category)
        self.assertEqual(loaded.date_of_creation, created_at)
        self.assertEqual(dict(loaded.additional_fields), route.additional_fields)
        self.assertEqual(
            dict(loaded.rules_for_additional_fields),
            route.rules_for_additional_fields,
        )

    def test_migration_v1_to_v2_direct_and_on_load(self) -> None:
        """Проверяет миграцию документа версии 1 в версию 2 напрямую и при загрузке каталога."""
        v1_file = DEFAULT_DATA_DIR / "transport_routes_v1.json"
        v1_document = json.loads(v1_file.read_text(encoding="utf-8"))

        migrated = migrate_v1_to_v2(v1_document)
        self.assertEqual(migrated["format_version"], 2)
        self.assertEqual(migrated["metadata"]["migrated_from"], 1)
        self.assertEqual(migrated["objects"][0]["date_of_creation"], "2021-01-01T00:00:00")

        catalog = UniversalCatalog(db_dir=self.root / "db_m", vcs_dir=self.root / "vcs_m")
        catalog.load(v1_file)
        self.assertEqual(len(catalog), 3)
        loaded = catalog.get("bus-e30")
        self.assertEqual(loaded.name, "Экспресс е30")
        self.assertEqual(loaded.date_of_creation, datetime(2021, 1, 1, 0, 0))
        self.assertEqual(loaded.searchable_name, "экспресс е30")

    def test_all_sample_json_files_in_default_data(self) -> None:
        """Проверяет загрузку всех тестовых JSON-файлов разных версий из default_data."""
        catalog = UniversalCatalog(db_dir=self.root / "db_samples", vcs_dir=self.root / "vcs_samples")

        catalog.load(DEFAULT_DATA_DIR / "transport_routes.json")
        self.assertEqual(len(catalog), 6)
        self.assertIn("metro-bkl", catalog)

        catalog.upload(DEFAULT_DATA_DIR / "transport_routes_v2_river_and_mcd.json")
        self.assertEqual(len(catalog), 9)
        self.assertIn("river-1", catalog)
        self.assertIn("mcd-d2", catalog)

        catalog.load(DEFAULT_DATA_DIR / "transport_routes_v1_night.json")
        self.assertEqual(len(catalog), 2)
        self.assertIn("bus-n1", catalog)
        self.assertIn("bus-n11", catalog)

        with self.assertRaises(UnsupportedFormatVersionError) as ver_ctx:
            catalog.load(DEFAULT_DATA_DIR / "transport_routes_v99_unsupported.json")
        self.assertIn("ошибка[E004]", str(ver_ctx.exception))
        self.assertEqual(len(catalog), 2)

        with self.assertRaises(CorruptedFileError) as corr_ctx:
            catalog.load(DEFAULT_DATA_DIR / "transport_routes_corrupted.json")
        self.assertIn("ошибка[E005]", str(corr_ctx.exception))
        self.assertEqual(len(catalog), 2)
