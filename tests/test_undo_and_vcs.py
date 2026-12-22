"""Проверяет операцию undo и дельта-историю версий без полного копирования каталога."""

import tempfile
import unittest
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import VersionSearchError
from src.models.transport_route import create_transport_route


class TestUndoAndVCS(unittest.TestCase):
    """Тестирует отмену операций undo и восстановление ревизий по журналу дельт."""

    def setUp(self) -> None:
        """Создаёт пустой каталог во временной директории."""
        self.temp_dir = tempfile.TemporaryDirectory()
        root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=root / "db", vcs_dir=root / "vcs")

    def tearDown(self) -> None:
        """Удаляет временную директорию после завершения теста."""
        self.temp_dir.cleanup()

    def test_undo_add_and_remove_updates_all_indexes(self) -> None:
        """Проверяет отмену добавления и удаления с проверкой согласованности индексов."""
        route_1 = create_transport_route(
            route_id="bus-m1",
            name="Автобус м1",
            category="Автобус",
            origin="Больница РЖД",
            destination="Улица Кравченко",
            distance_km=24.8,
            stops_count=38,
            duration_minutes=68,
        )
        route_2 = create_transport_route(
            route_id="tram-17",
            name="Трамвай 17",
            category="Трамвай",
            origin="Медведково",
            destination="Останкино",
            distance_km=12.6,
            stops_count=26,
            duration_minutes=44,
        )
        self.catalog.add(route_1)
        self.catalog.add(route_2)
        self.catalog.remove("bus-m1")
        self.assertNotIn("bus-m1", self.catalog)
        self.assertEqual(self.catalog.find_by_category("Автобус"), ())

        self.catalog.undo()
        self.assertIn("bus-m1", self.catalog)
        self.assertEqual(len(self.catalog.find_by_category("Автобус")), 1)

        self.catalog.undo()
        self.assertNotIn("tram-17", self.catalog)
        self.assertEqual(self.catalog.find_by_category("Трамвай"), ())

        self.catalog.undo()
        self.assertEqual(len(self.catalog), 0)

        with self.assertRaises(VersionSearchError):
            self.catalog.undo()

    def test_delta_history_reconstructs_past_revisions_without_full_copies(self) -> None:
        """Проверяет хранение одиночных дельт и восстановление состояния любой ревизии."""
        routes = [
            create_transport_route(
                route_id="bus-m1",
                name="Автобус м1",
                category="Автобус",
                origin="Больница РЖД",
                destination="Улица Кравченко",
                distance_km=24.8,
                stops_count=38,
                duration_minutes=68,
            ),
            create_transport_route(
                route_id="bus-m2",
                name="Автобус м2",
                category="Автобус",
                origin="Метро Парк Победы",
                destination="Метро Владыкино",
                distance_km=21.5,
                stops_count=34,
                duration_minutes=62,
            ),
            create_transport_route(
                route_id="bus-m3",
                name="Автобус м3",
                category="Автобус",
                origin="Серебряный Бор",
                destination="Проспект Будённого",
                distance_km=23.1,
                stops_count=35,
                duration_minutes=65,
            ),
        ]
        for route in routes:
            self.catalog.add(route)
        self.catalog.remove("bus-m2")

        history = self.catalog.get_history()
        self.assertEqual(len(history), 4)
        for record in history:
            if record.event_type == "add":
                self.assertIsNone(record.before)
                self.assertIsInstance(record.after, dict)
            elif record.event_type == "remove":
                self.assertIsInstance(record.before, dict)
                self.assertIsNone(record.after)

        rev_0 = self.catalog.get_revision(0)
        rev_2 = self.catalog.get_revision(2)
        rev_3 = self.catalog.get_revision(3)
        rev_4 = self.catalog.get_revision(4)

        self.assertEqual([item.id for item in rev_0], [])
        self.assertEqual([item.id for item in rev_2], ["bus-m1", "bus-m2"])
        self.assertEqual([item.id for item in rev_3], ["bus-m1", "bus-m2", "bus-m3"])
        self.assertEqual([item.id for item in rev_4], ["bus-m1", "bus-m3"])

        self.catalog.checkout_revision(2)
        self.assertEqual([item.id for item in self.catalog], ["bus-m1", "bus-m2"])
        self.assertEqual(self.catalog.current_revision(), 2)
