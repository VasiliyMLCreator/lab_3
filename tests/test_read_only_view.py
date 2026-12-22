"""Проверяет работу представления каталога только для чтения (ReadOnlyCatalogView)."""

import tempfile
import unittest
from pathlib import Path

from src.catalog.read_only_view import ReadOnlyCatalogView
from src.catalog.universal_catalog import UniversalCatalog
from src.models.transport_route import create_transport_route


class TestReadOnlyView(unittest.TestCase):
    """Тестирует операции чтения и запрет любых модификаций через ReadOnlyCatalogView."""

    def setUp(self) -> None:
        """Создаёт каталог с московским маршрутом и открывает read-only view."""
        self.temp_dir = tempfile.TemporaryDirectory()
        root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=root / "db", vcs_dir=root / "vcs")
        self.catalog.add(
            create_transport_route(
                route_id="river-1",
                name="Речной маршрут 1 (Киевский - Парк Фили)",
                category="Речной транспорт",
                origin="Причал Киевский",
                destination="Причал Парк Фили",
                distance_km=6.5,
                stops_count=6,
                duration_minutes=45,
            )
        )
        self.view = self.catalog.read_only_mode()

    def tearDown(self) -> None:
        """Удаляет временную директорию теста."""
        self.temp_dir.cleanup()

    def test_read_operations_work_correctly(self) -> None:
        """Проверяет доступность чтения, поиска и протоколов в read-only представлении."""
        self.assertIsInstance(self.view, ReadOnlyCatalogView)
        self.assertEqual(len(self.view), 1)
        self.assertIn("river-1", self.view)
        self.assertEqual(self.view.get("river-1").name, "Речной маршрут 1 (Киевский - Парк Фили)")
        self.assertEqual(self.view["river-1"].id, "river-1")
        self.assertEqual(len(self.view.find_by_category("Речной транспорт")), 1)
        self.assertEqual(len(self.view.find_by_name("киевский")), 1)
        self.assertEqual([item.id for item in self.view], ["river-1"])

    def test_mutations_are_forbidden(self) -> None:
        """Проверяет отсутствие мутирующих методов и запрет записи в атрибуты и словарь."""
        self.assertFalse(hasattr(self.view, "add"))
        self.assertFalse(hasattr(self.view, "remove"))
        self.assertFalse(hasattr(self.view, "load"))

        with self.assertRaises(AttributeError):
            self.view.custom_attr = 123  # type: ignore[attr-defined]

        mapping = self.view.as_mapping()
        with self.assertRaises(TypeError):
            mapping["river-1"] = None  # type: ignore[index]

        with self.assertRaises(TypeError):
            self.view.get("river-1").additional_fields["origin"] = "Изменено"  # type: ignore[index]
