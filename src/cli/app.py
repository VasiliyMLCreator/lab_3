"""Реализует консольный интерфейс демонстрации универсального каталога на транспортных маршрутах."""

import argparse
from pathlib import Path
from typing import Sequence

from src.catalog.universal_catalog import UniversalCatalog
from src.errors import CatalogError
from src.models.catalog_object import CatalogObject
from src.models.transport_route import create_transport_route

DEFAULT_ROUTES_PATH = Path(__file__).resolve().parent.parent / "default_data" / "transport_routes.json"


def _format_route(item: CatalogObject) -> str:
    """Форматирует транспортный маршрут для компактного вывода в терминал."""
    fields = item.additional_fields
    origin = fields.get("origin", "-")
    destination = fields.get("destination", "-")
    distance = fields.get("distance_km", "-")
    stops = fields.get("stops_count", "-")
    duration = fields.get("duration_minutes", "-")
    return (
        f"[{item.id}] {item.name} ({item.category}) | "
        f"{origin} -> {destination} | {distance} км, {stops} ост., {duration} мин"
    )


def _build_parser() -> argparse.ArgumentParser:
    """Создаёт парсер аргументов командной строки для работы с каталогом маршрутов."""
    parser = argparse.ArgumentParser(
        prog="routes-catalog",
        description="Универсальный каталог объектов на примере транспортных маршрутов.",
    )
    parser.add_argument(
        "--db-dir",
        default="db",
        help="Каталог хранения JSON-базы данных (по умолчанию: db).",
    )
    parser.add_argument(
        "--vcs-dir",
        default="vcs_db",
        help="Каталог хранения журнала версий (по умолчанию: vcs_db).",
    )

    subparsers = parser.add_subparsers(dest="command", required=True)

    load_parser = subparsers.add_parser("load", help="Загрузить каталог из JSON-файла.")
    load_parser.add_argument(
        "file",
        nargs="?",
        default=str(DEFAULT_ROUTES_PATH),
        help="Путь к JSON-файлу маршрутов.",
    )

    save_parser = subparsers.add_parser("save", help="Сохранить каталог в JSON-файл.")
    save_parser.add_argument("file", help="Путь к целевому JSON-файлу.")
    save_parser.add_argument(
        "--format-version",
        type=int,
        default=2,
        choices=(1, 2),
        help="Версия формата JSON (1 или 2).",
    )

    subparsers.add_parser("list", help="Показать все маршруты в каталоге.")

    get_parser = subparsers.add_parser("get", help="Получить маршрут по ID.")
    get_parser.add_argument("id", help="Идентификатор маршрута.")

    add_parser = subparsers.add_parser("add", help="Добавить новый транспортный маршрут.")
    add_parser.add_argument("--id", required=True, help="Уникальный ID маршрута.")
    add_parser.add_argument("--name", required=True, help="Название маршрута.")
    add_parser.add_argument("--category", required=True, help="Вид транспорта (категория).")
    add_parser.add_argument("--origin", required=True, help="Начальная остановка.")
    add_parser.add_argument("--destination", required=True, help="Конечная остановка.")
    add_parser.add_argument("--distance", type=float, required=True, help="Протяжённость в км.")
    add_parser.add_argument("--stops", type=int, required=True, help="Количество остановок.")
    add_parser.add_argument("--duration", type=int, required=True, help="Время в пути в минутах.")

    remove_parser = subparsers.add_parser("remove", help="Удалить маршрут по ID.")
    remove_parser.add_argument("id", help="Идентификатор маршрута.")

    cat_parser = subparsers.add_parser("find-category", help="Найти маршруты по категории.")
    cat_parser.add_argument("category", help="Название категории.")

    name_parser = subparsers.add_parser("find-name", help="Найти маршруты по подстроке названия.")
    name_parser.add_argument("query", help="Поисковый запрос без учёта регистра.")

    subparsers.add_parser("undo", help="Отменить последнюю операцию каталога.")
    subparsers.add_parser("history", help="Показать дельта-историю ревизий каталога.")

    rev_parser = subparsers.add_parser("revision", help="Показать состояние на указанной ревизии.")
    rev_parser.add_argument("number", type=int, help="Номер ревизии.")

    return parser


def run_cli(argv: Sequence[str] | None = None) -> int:
    """Выполняет команду CLI и возвращает код завершения процесса."""
    parser = _build_parser()
    args = parser.parse_args(argv)
    try:
        catalog = UniversalCatalog(db_dir=args.db_dir, vcs_dir=args.vcs_dir)
        match args.command:
            case "load":
                catalog.load(args.file)
                print(f"Загружено объектов: {len(catalog)} (ревизия {catalog.current_revision()})")
            case "save":
                catalog.save(args.file, format_version=args.format_version)
                print(f"Каталог сохранён в '{args.file}' (формат v{args.format_version})")
            case "list":
                if len(catalog) == 0:
                    print("Каталог пуст.")
                else:
                    for item in catalog:
                        print(_format_route(item))
            case "get":
                print(_format_route(catalog.get(args.id)))
            case "add":
                route = create_transport_route(
                    route_id=args.id,
                    name=args.name,
                    category=args.category,
                    origin=args.origin,
                    destination=args.destination,
                    distance_km=args.distance,
                    stops_count=args.stops,
                    duration_minutes=args.duration,
                )
                catalog.add(route)
                print(f"Добавлен маршрут: {_format_route(route)}")
            case "remove":
                catalog.remove(args.id)
                print(f"Удалён маршрут с ID '{args.id}'")
            case "find-category":
                found = catalog.find_by_category(args.category)
                if not found:
                    print(f"Маршруты в категории '{args.category}' не найдены.")
                else:
                    for item in found:
                        print(_format_route(item))
            case "find-name":
                found = catalog.find_by_name(args.query)
                if not found:
                    print(f"Маршруты по запросу '{args.query}' не найдены.")
                else:
                    for item in found:
                        print(_format_route(item))
            case "undo":
                catalog.undo()
                print(f"Последняя операция отменена. Текущее число объектов: {len(catalog)}")
            case "history":
                records = catalog.get_history()
                if not records:
                    print("История ревизий пуста (ревизия 0).")
                else:
                    for record in records:
                        print(
                            f"rev {record.revision}: {record.event_type} -> {record.item_id}"
                        )
            case "revision":
                items = catalog.get_revision(args.number)
                print(f"Состояние каталога на ревизии {args.number} (объектов: {len(items)}):")
                for item in items:
                    print(_format_route(item))
        return 0
    except CatalogError as error:
        print(error)
        return 1


def main() -> None:
    """Точка входа для консольной команды routes-catalog."""
    raise SystemExit(run_cli())
