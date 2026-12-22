"""Описывает предметную область транспортных маршрутов поверх универсальной сущности."""

from datetime import datetime
from typing import Any

from src.errors import CatalogObjectUploadedDataValidationError
from src.models.catalog_object import CatalogObject

TRANSPORT_ROUTE_CATEGORIES: tuple[str, ...] = (
    "Автобус",
    "Электробус",
    "Трамвай",
    "Метро",
    "МЦД",
    "Речной транспорт",
)

TRANSPORT_ROUTE_RULES: dict[str, str] = {
    "origin": "isinstance(item, str) and len(item.strip()) > 0",
    "destination": "isinstance(item, str) and len(item.strip()) > 0",
    "distance_km": "isinstance(item, (int, float)) and not isinstance(item, bool) and item > 0",
    "stops_count": "isinstance(item, int) and not isinstance(item, bool) and item >= 2",
    "duration_minutes": "isinstance(item, int) and not isinstance(item, bool) and item > 0",
}


def create_transport_route(
    route_id: str,
    name: str,
    category: str,
    origin: str,
    destination: str,
    distance_km: float,
    stops_count: int,
    duration_minutes: int,
    launch_date: datetime | str | None = None,
) -> CatalogObject:
    """Создаёт сущность транспортного маршрута с проверкой всех предметных инвариантов."""
    if isinstance(origin, str) and isinstance(destination, str):
        if origin.strip() and origin.strip().lower() == destination.strip().lower():
            raise CatalogObjectUploadedDataValidationError(
                "ошибка[E001]: начальная и конечная точки маршрута не должны совпадать"
            )
    additional_fields: dict[str, Any] = {
        "origin": origin.strip() if isinstance(origin, str) else origin,
        "destination": destination.strip() if isinstance(destination, str) else destination,
        "distance_km": distance_km,
        "stops_count": stops_count,
        "duration_minutes": duration_minutes,
    }
    return CatalogObject(
        id=route_id,
        name=name,
        category=category,
        date_of_creation=launch_date,
        additional_fields=additional_fields,
        rules_for_additional_fields=dict(TRANSPORT_ROUTE_RULES),
    )
