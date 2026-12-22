"""Проверяет транзакционный context manager с фиксацией изменений и откатом rollback."""

import tempfile
import unittest
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import DuplicateIDError
from src.models.transport_route import create_transport_route


class TestTransactions(unittest.TestCase):
    """Тестирует commit и rollback в UniversalCatalog.transaction()."""

    def setUp(self) -> None:
        """Создаёт каталог с одним исходным московским маршрутом."""
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=self.root / "db", vcs_dir=self.root / "vcs")
        self.catalog.add(
            create_transport_route(
                route_id="bus-m1",
                name="Автобус м1",
                category="Автобус",
                origin="Больница РЖД",
                destination="Улица Кравченко",
                distance_km=24.8,
                stops_count=38,
                duration_minutes=68,
            )
        )

    def tearDown(self) -> None:
        """Очищает временную директорию теста."""
        self.temp_dir.cleanup()

    def test_transaction_commit_persists_all_changes(self) -> None:
        """Проверяет фиксацию добавлений и удалений при успешном выходе из транзакции."""
        route_temp = create_transport_route(
            route_id="tram-17",
            name="Трамвай 17",
            category="Трамвай",
            origin="Медведково",
            destination="Останкино",
            distance_km=12.6,
            stops_count=26,
            duration_minutes=44,
        )
        route_keep = create_transport_route(
            route_id="mcd-d1",
            name="МЦД-1 Белорусско-Савёловский",
            category="МЦД",
            origin="Одинцово",
            destination="Лобня",
            distance_km=52.0,
            stops_count=25,
            duration_minutes=88,
        )
        with self.catalog.transaction() as tx:
            tx.add(route_temp)
            tx.add(route_keep)
            tx.remove("tram-17")
            self.assertIn("mcd-d1", tx)
            self.assertNotIn("tram-17", tx)

        reloaded = UniversalCatalog(db_dir=self.root / "db", vcs_dir=self.root / "vcs")
        self.assertEqual([item.id for item in reloaded], ["bus-m1", "mcd-d1"])
        self.assertEqual(len(reloaded.find_by_category("МЦД")), 1)
        self.assertEqual(len(reloaded.find_by_category("Трамвай")), 0)

    def test_transaction_rollback_restores_memory_db_and_vcs(self) -> None:
        """Проверяет полный откат индексов, файла БД и журнала при исключении внутри транзакции."""
        initial_revision = self.catalog.current_revision()
        route_new = create_transport_route(
            route_id="bus-m2",
            name="Автобус м2",
            category="Автобус",
            origin="Метро Парк Победы",
            destination="Метро Владыкино",
            distance_km=21.5,
            stops_count=34,
            duration_minutes=62,
        )
        with self.assertRaises(DuplicateIDError):
            with self.catalog.transaction() as tx:
                tx.add(route_new)
                tx.remove("bus-m1")
                tx.add(route_new)

        self.assertEqual([item.id for item in self.catalog], ["bus-m1"])
        self.assertEqual(len(self.catalog.find_by_category("Автобус")), 1)
        self.assertEqual(self.catalog.current_revision(), initial_revision)

        reloaded = UniversalCatalog(db_dir=self.root / "db", vcs_dir=self.root / "vcs")
        self.assertEqual([item.id for item in reloaded], ["bus-m1"])
