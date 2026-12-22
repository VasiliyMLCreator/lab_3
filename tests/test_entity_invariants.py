"""Проверяет создание допустимой и недопустимой сущности и инварианты московских маршрутов."""

import unittest
from datetime import datetime

from src.errors import CatalogObjectUploadedDataValidationError
from src.models.catalog_object import CatalogObject
from src.models.transport_route import TRANSPORT_ROUTE_RULES, create_transport_route


class TestEntityInvariants(unittest.TestCase):
    """Тестирует проверки инвариантов CatalogObject и фабрики транспортных маршрутов."""

    def test_valid_transport_route_creation(self) -> None:
        """Проверяет успешное создание корректного московского маршрута."""
        launch = datetime(2021, 11, 20, 6, 0)
        route = create_transport_route(
            route_id="bus-m1",
            name="Автобус м1",
            category="Автобус",
            origin="Больница РЖД",
            destination="Улица Кравченко",
            distance_km=24.8,
            stops_count=38,
            duration_minutes=68,
            launch_date=launch,
        )
        self.assertEqual(route.id, "bus-m1")
        self.assertEqual(route.searchable_name, "автобус м1")
        self.assertEqual(route.date_of_creation, launch)
        self.assertEqual(route.additional_fields["distance_km"], 24.8)

    def test_empty_id_raises_validation_error(self) -> None:
        """Проверяет отклонение сущности с пустым или пробельным идентификатором."""
        with self.assertRaises(CatalogObjectUploadedDataValidationError) as ctx:
            create_transport_route(
                route_id="   ",
                name="Автобус м2",
                category="Автобус",
                origin="Метро Парк Победы",
                destination="Метро Владыкино",
                distance_km=21.5,
                stops_count=34,
                duration_minutes=62,
            )
        self.assertIn("ошибка[E001]", str(ctx.exception))

    def test_empty_name_and_category_raise_validation_error(self) -> None:
        """Проверяет отклонение сущности с пустым названием или категорией."""
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            CatalogObject(
                id="tram-a",
                name="",
                category="Трамвай",
                additional_fields={"origin": "Метро Чистые пруды"},
                rules_for_additional_fields={"origin": "isinstance(item, str)"},
            )
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            CatalogObject(
                id="tram-39",
                name="Трамвай 39",
                category="   ",
                additional_fields={"origin": "Метро Университет"},
                rules_for_additional_fields={"origin": "isinstance(item, str)"},
            )

    def test_invalid_additional_fields_rejected(self) -> None:
        """Проверяет отклонение отрицательной дистанции, малого числа остановок и совпадения точек."""
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            create_transport_route(
                route_id="bus-bad-dist",
                name="Автобус е30",
                category="Автобус",
                origin="Метро Китай-город",
                destination="4-й микрорайон Митина",
                distance_km=-3.0,
                stops_count=21,
                duration_minutes=58,
            )
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            create_transport_route(
                route_id="tram-bad-stops",
                name="Трамвай 17",
                category="Трамвай",
                origin="Медведково",
                destination="Останкино",
                distance_km=12.6,
                stops_count=1,
                duration_minutes=44,
            )
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            create_transport_route(
                route_id="bus-same-points",
                name="Автобус Б",
                category="Автобус",
                origin="Курский вокзал",
                destination="курский вокзал",
                distance_km=15.6,
                stops_count=30,
                duration_minutes=45,
            )

    def test_invalid_creation_date_rejected(self) -> None:
        """Проверяет отклонение некорректного формата даты создания."""
        with self.assertRaises(CatalogObjectUploadedDataValidationError):
            CatalogObject(
                id="bus-bad-date",
                name="Автобус м3",
                category="Автобус",
                date_of_creation="not-a-date",
                additional_fields={
                    "origin": "Серебряный Бор",
                    "destination": "Проспект Будённого",
                    "distance_km": 23.1,
                    "stops_count": 35,
                    "duration_minutes": 65,
                },
                rules_for_additional_fields=dict(TRANSPORT_ROUTE_RULES),
            )
