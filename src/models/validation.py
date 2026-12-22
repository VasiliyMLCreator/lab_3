"""Проверяет корректность значений дополнительных полей и структуры записей."""

from collections.abc import Mapping
from typing import Any

FieldValue = dict[str, Any] | list[Any] | str | int | float | bool | None

SAFE_EVAL_BUILTINS: dict[str, Any] = {
    "abs": abs,
    "all": all,
    "any": any,
    "bool": bool,
    "dict": dict,
    "float": float,
    "int": int,
    "isinstance": isinstance,
    "len": len,
    "list": list,
    "max": max,
    "min": min,
    "set": set,
    "str": str,
    "tuple": tuple,
}


def correctness_of_added_data(
    data: Mapping[str, FieldValue],
    rules: Mapping[str, list[Any] | str | None],
) -> bool:
    """Проверяет значения дополнительных полей по заданным выражениям-правилам."""
    if not isinstance(data, Mapping) or not isinstance(rules, Mapping):
        return False
    safe_globals: dict[str, dict[str, Any]] = {"__builtins__": SAFE_EVAL_BUILTINS}
    for key, rule in rules.items():
        if key not in data:
            return False
        item: FieldValue = data[key]
        if rule is None:
            continue
        if isinstance(rule, list):
            if item not in rule:
                return False
            continue
        if not isinstance(rule, str) or not rule.strip():
            return False
        try:
            if not bool(eval(rule, safe_globals, {"item": item})):
                return False
        except (KeyError, TypeError, NameError, SyntaxError, ValueError, AttributeError):
            return False
    return True


def verify_records(records: list[dict[str, Any]], mode: str) -> bool:
    """Проверяет список словарей на соответствие схеме сущности или записи VCS."""
    if not isinstance(records, list):
        return False
    if mode == "correctness_uploaded_transaction_history":
        from src.models.vcs_object import VCSObject

        try:
            for record in records:
                if not isinstance(record, dict):
                    return False
                VCSObject.from_json(record)
            return True
        except (TypeError, KeyError, ValueError):
            return False
    if mode == "correctness_uploaded_db":
        from src.models.catalog_object import CatalogObject
        from src.errors import CatalogError

        try:
            for record in records:
                if not isinstance(record, dict):
                    return False
                CatalogObject.from_json(record)
            return True
        except (TypeError, KeyError, ValueError, CatalogError):
            return False
    return False
