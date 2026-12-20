#!/usr/bin/env python3
"""Convert selected SuperTux .stl S-expressions to deterministic JSON.

The generated JSON is checked into the HTYF project so the game never reads
outside res:// at runtime. The importer preserves tile IDs and all gameplay
object properties needed to rebuild the first two levels.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any


TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|[()]|[^\s()]+')


def tokenize(text: str) -> list[str]:
    text = re.sub(r";[^\n]*", "", text)
    return TOKEN.findall(text)


def atom(token: str) -> Any:
    if token.startswith('"'):
        return token[1:-1].replace(r'\"', '"').replace(r'\\', '\\')
    if token == "#t":
        return True
    if token == "#f":
        return False
    try:
        return float(token) if "." in token else int(token)
    except ValueError:
        return token


def parse(tokens: list[str]) -> list[Any]:
    stack: list[list[Any]] = [[]]
    for token in tokens:
        if token == "(":
            child: list[Any] = []
            stack[-1].append(child)
            stack.append(child)
        elif token == ")":
            if len(stack) == 1:
                raise ValueError("unexpected closing parenthesis")
            stack.pop()
        else:
            stack[-1].append(atom(token))
    if len(stack) != 1:
        raise ValueError("unclosed parenthesis")
    return stack[0][0]


def entries(node: list[Any], name: str) -> list[list[Any]]:
    return [item for item in node[1:] if isinstance(item, list) and item and item[0] == name]


def first(node: list[Any], name: str, default: Any = None) -> Any:
    found = entries(node, name)
    if not found or len(found[0]) < 2:
        return default
    value = found[0][1:]
    return value[0] if len(value) == 1 else value


def expand_rle(values: list[Any], expected: int) -> list[int]:
    result: list[int] = []
    index = 0
    while index < len(values):
        value = int(values[index])
        if value < 0:
            if index + 1 >= len(values):
                raise ValueError("RLE count without value")
            result.extend([int(values[index + 1])] * -value)
            index += 2
        else:
            result.append(value)
            index += 1
    if len(result) != expected:
        raise ValueError(f"expanded {len(result)} tiles; expected {expected}")
    return result


def plain_properties(node: list[Any]) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for item in node[1:]:
        if not isinstance(item, list) or not item:
            continue
        key = str(item[0]).replace("-", "_")
        values = item[1:]
        if not values:
            result[key] = True
        elif len(values) == 1 and not isinstance(values[0], list):
            result[key] = values[0]
        elif all(not isinstance(value, list) for value in values):
            result[key] = values
    return result


def convert(path: Path) -> dict[str, Any]:
    root = parse(tokenize(path.read_text(encoding="utf-8")))
    sector = entries(root, "sector")[0]
    tilemaps: list[dict[str, Any]] = []
    objects: list[dict[str, Any]] = []
    ignored = {"name", "ambient-light", "gravity", "music", "gradient", "background", "camera", "tilemap", "path"}
    for child in sector[1:]:
        if not isinstance(child, list) or not child:
            continue
        kind = str(child[0])
        if kind == "tilemap":
            width = int(first(child, "width"))
            height = int(first(child, "height"))
            raw_tiles = first(child, "tiles", [])
            tilemaps.append({
                "name": first(child, "name", ""),
                "solid": bool(first(child, "solid", False)),
                "z_pos": int(first(child, "z-pos", 0)),
                "width": width,
                "height": height,
                "tiles": expand_rle(raw_tiles, width * height),
            })
        elif kind not in ignored:
            item = {"kind": kind}
            item.update(plain_properties(child))
            objects.append(item)
    widths = [item["width"] for item in tilemaps]
    heights = [item["height"] for item in tilemaps]
    return {
        "format": 1,
        "source_file": path.name,
        "name": first(root, "name", path.stem),
        "tile_size": 32,
        "width": max(widths),
        "height": max(heights),
        "tilemaps": tilemaps,
        "objects": objects,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    levels = ["welcome_antarctica.stl", "journey_begins.stl"]
    for filename in levels:
        source = args.source_root / "data" / "levels" / "world1" / filename
        target = args.output / f"{source.stem}.json"
        converted = convert(source)
        target.write_text(json.dumps(converted, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        print(f"{filename}: {converted['width']}x{converted['height']}, {len(converted['objects'])} objects -> {target}")


if __name__ == "__main__":
    main()
