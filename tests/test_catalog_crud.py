"""Проверяет базовые операции каталога: добавление, получение, удаление и обработку ошибок."""

import tempfile
import unittest
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import (
    CatalogObjectUploadedDataValidationError,
    DuplicateIDError,
    ErrorMismatchInputDataWithClassFields,
    UnidentifiedObjectError,
)
from src.models.transport_route import create_transport_route


class TestCatalogCRUD(unittest.TestCase):
    """Тестирует операции add, get, remove и предметные исключения каталога."""

    def setUp(self) -> None:
        """Создаёт изолированный каталог во временной директории."""
        self.temp_dir = tempfile.TemporaryDirectory()
        root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=root / "db", vcs_dir=root / "vcs")

    def tearDown(self) -> None:
        """Удаляет временную директорию после завершения теста."""
        self.temp_dir.cleanup()

    def test_add_get_remove_object_and_dict(self) -> None:
        """Проверяет добавление сущности и словаря, получение по ID и удаление."""
        route = create_transport_route(
            route_id="bus-m1",
            name="Автобус м1",
            category="Автобус",
            origin="Больница РЖД",
            destination="Улица Кравченко",
            distance_km=24.8,
            stops_count=38,
            duration_minutes=68,
        )
        self.catalog.add(route)
        fetched = self.catalog.get("bus-m1")
        self.assertEqual(fetched.id, "bus-m1")
        self.assertEqual(fetched.name, "Автобус м1")

        self.catalog.remove("bus-m1")
        self.assertNotIn("bus-m1", self.catalog)
        self.assertEqual(len(self.catalog), 0)

        self.catalog.add(route.to_json())
        self.assertIn("bus-m1", self.catalog)

    def test_duplicate_id_raises_error(self) -> None:
        """Проверяет запрет добавления второго объекта с существующим ID."""
        route_1 = create_transport_route(
            route_id="tram-39",
            name="Трамвай 39",
            category="Трамвай",
            origin="Метро Университет",
            destination="Метро Чистые пруды",
            distance_km=13.4,
            stops_count=29,
            duration_minutes=50,
        )
        route_2 = create_transport_route(
            route_id="tram-39",
            name="Трамвай 39 (дубликат)",
            category="Трамвай",
            origin="Метро Чистые пруды",
            destination="Метро Новоконная площадь",
            distance_km=11.2,
            stops_count=24,
            duration_minutes=42,
        )
        self.catalog.add(route_1)
        with self.assertRaises(DuplicateIDError) as ctx:
            self.catalog.add(route_2)
        self.assertIn("ошибка[E002]", str(ctx.exception))
        self.assertEqual(len(self.catalog), 1)

    def test_remove_and_get_missing_id_raise_error(self) -> None:
        """Проверяет выброс предметного исключения при обращении к отсутствующему ID."""
        with self.assertRaises(UnidentifiedObjectError) as get_ctx:
            self.catalog.get("missing-id")
        self.assertIn("ошибка[E003]", str(get_ctx.exception))

        with self.assertRaises(UnidentifiedObjectError) as rem_ctx:
            self.catalog.remove("missing-id")
        self.assertIn("ошибка[E003]", str(rem_ctx.exception))

    def test_invalid_payload_rejected_without_modifying_catalog(self) -> None:
        """Проверяет, что некорректный объект не попадает в каталог."""
        with self.assertRaises(ErrorMismatchInputDataWithClassFields):
            self.catalog.add("not-an-object")  # type: ignore[arg-type]
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            self.catalog.add({"id": "bad"})
        self.assertEqual(len(self.catalog), 0)
