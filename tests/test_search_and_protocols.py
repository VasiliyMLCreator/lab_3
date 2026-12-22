"""Проверяет поиск по категории и имени, протоколы контейнера, индексы и защиту от мутаций."""

import tempfile
import unittest
from pathlib import Path

from src.catalog.universal_catalog import UniversalCatalog
from src.models.transport_route import create_transport_route


class TestSearchAndProtocols(unittest.TestCase):
    """Тестирует find_by_category, find_by_name, len, iter, contains и неизменяемость выдачи."""

    def setUp(self) -> None:
        """Создаёт каталог и наполняет его тремя московскими маршрутами разных категорий."""
        self.temp_dir = tempfile.TemporaryDirectory()
        root = Path(self.temp_dir.name)
        self.catalog = UniversalCatalog(db_dir=root / "db", vcs_dir=root / "vcs")
        self.routes = [
            create_transport_route(
                route_id="tram-a",
                name="Трамвай А (Аннушка)",
                category="Трамвай",
                origin="Метро Чистые пруды",
                destination="Метро Новоконная площадь",
                distance_km=11.2,
                stops_count=24,
                duration_minutes=42,
            ),
            create_transport_route(
                route_id="bus-e30",
                name="Экспресс е30",
                category="Автобус",
                origin="Метро Китай-город",
                destination="4-й микрорайон Митина",
                distance_km=26.4,
                stops_count=21,
                duration_minutes=58,
            ),
            create_transport_route(
                route_id="bus-e85",
                name="ЭКСПРЕСС е85",
                category="Автобус",
                origin="Метро Октябрьская",
                destination="Каширское шоссе (МКАД)",
                distance_km=18.7,
                stops_count=17,
                duration_minutes=39,
            ),
        ]
        for route in self.routes:
            self.catalog.add(route)

    def tearDown(self) -> None:
        """Очищает временную директорию теста."""
        self.temp_dir.cleanup()

    def test_find_by_category_and_index_consistency_after_remove(self) -> None:
        """Проверяет поиск по вторичному индексу категории и его обновление при удалении."""
        buses = self.catalog.find_by_category("Автобус")
        self.assertEqual([item.id for item in buses], ["bus-e30", "bus-e85"])

        self.catalog.remove("bus-e30")
        buses_after = self.catalog.find_by_category("Автобус")
        self.assertEqual([item.id for item in buses_after], ["bus-e85"])

        self.catalog.remove("bus-e85")
        self.assertEqual(self.catalog.find_by_category("Автобус"), ())
        self.assertNotIn("Автобус", self.catalog._items_key_category)

    def test_find_by_name_case_insensitive_substring(self) -> None:
        """Проверяет регистронезависимый поиск по подстроке названия и обновление при удалении."""
        found_lower = self.catalog.find_by_name("экспресс")
        found_upper = self.catalog.find_by_name("ЭКСПРЕСС")
        self.assertEqual([item.id for item in found_lower], ["bus-e30", "bus-e85"])
        self.assertEqual([item.id for item in found_upper], ["bus-e30", "bus-e85"])

        self.catalog.remove("bus-e85")
        found_after = self.catalog.find_by_name("экспресс")
        self.assertEqual([item.id for item in found_after], ["bus-e30"])
        self.assertEqual(self.catalog.find_by_name("   "), ())

    def test_protocols_len_contains_and_deterministic_iter(self) -> None:
        """Проверяет __len__, __contains__ и детерминированный порядок двойной итерации."""
        self.assertEqual(len(self.catalog), 3)
        self.assertIn("bus-e30", self.catalog)
        self.assertNotIn("metro-99", self.catalog)

        first_pass = [item.id for item in self.catalog]
        second_pass = [item.id for item in self.catalog]
        self.assertEqual(first_pass, ["bus-e30", "bus-e85", "tram-a"])
        self.assertEqual(first_pass, second_pass)

    def test_search_and_get_results_cannot_mutate_internal_state(self) -> None:
        """Проверяет, что возвращённые результаты защищены от изменения внутреннего состояния."""
        buses = self.catalog.find_by_category("Автобус")
        self.assertIsInstance(buses, tuple)
        with self.assertRaises(TypeError):
            buses[0].additional_fields["distance_km"] = 999.0  # type: ignore[index]

        fetched = self.catalog.get("bus-e30")
        with self.assertRaises(TypeError):
            fetched.additional_fields["origin"] = "Подмена"  # type: ignore[index]

        self.assertEqual(
            self.catalog.get("bus-e30").additional_fields["origin"],
            "Метро Китай-город",
        )
