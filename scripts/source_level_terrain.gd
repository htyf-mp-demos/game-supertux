class_name SourceLevelTerrain
extends Node2D

## Runtime terrain built from the original SuperTux level's solid tile layers.
## Contiguous occupied tiles are merged into rectangles to keep physics cheap.
var level_data: Dictionary = {}
var _terrain_rects: Array[Rect2] = []


func load_from_json(resource_path: String) -> Dictionary:
    var file := FileAccess.open(resource_path, FileAccess.READ)
    if file == null:
        push_error("Unable to load converted SuperTux level: " + resource_path)
        return {}
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Invalid converted SuperTux level: " + resource_path)
        return {}
    level_data = parsed
    _build_terrain()
    return level_data


func pixel_size() -> Vector2:
    var tile_size := float(level_data.get("tile_size", 32))
    return Vector2(float(level_data.get("width", 0)) * tile_size, float(level_data.get("height", 0)) * tile_size)


func gameplay_objects() -> Array:
    return level_data.get("objects", [])


func first_object(kind: String, property: String = "", value: Variant = null) -> Dictionary:
    for item in gameplay_objects():
        if String(item.get("kind", "")) != kind:
            continue
        if property == "" or item.get(property) == value:
            return item
    return {}


func _build_terrain() -> void:
    _terrain_rects.clear()
    var tile_size := float(level_data.get("tile_size", 32))
    for layer in level_data.get("tilemaps", []):
        if !bool(layer.get("solid", false)):
            continue
        var width := int(layer.get("width", 0))
        var height := int(layer.get("height", 0))
        var tiles: Array = layer.get("tiles", [])
        if tiles.size() != width * height:
            continue
        var collision_tiles := tiles.duplicate()
        _carve_secret_routes(collision_tiles, width, height, tile_size)
        _terrain_rects.append_array(_merged_rectangles(collision_tiles, width, height, tile_size))
    var body := StaticBody2D.new()
    body.name = "OriginalLevelCollision"
    for rect in _terrain_rects:
        var collision := CollisionShape2D.new()
        var shape := RectangleShape2D.new()
        shape.size = rect.size
        collision.shape = shape
        collision.position = rect.position + rect.size * 0.5
        body.add_child(collision)
    add_child(body)
    queue_redraw()


func _carve_secret_routes(tiles: Array, width: int, height: int, tile_size: float) -> void:
    # Source tiles carry per-tile collision attributes outside the .stl file.
    # Until the tileset atlas importer lands, clear the known secret volume and
    # a short top/side approach so decorative cover tiles cannot seal the route.
    for item in gameplay_objects():
        if String(item.get("kind", "")) != "secretarea":
            continue
        var left := maxi(int(floor(float(item.get("x", 0)) / tile_size)) - 1, 0)
        var right := mini(int(ceil((float(item.get("x", 0)) + float(item.get("width", 0))) / tile_size)) + 1, width)
        var top := maxi(int(floor(float(item.get("y", 0)) / tile_size)) - 3, 0)
        var bottom := mini(int(ceil((float(item.get("y", 0)) + float(item.get("height", 0))) / tile_size)), height)
        for y in range(top, bottom):
            for x in range(left, right):
                tiles[y * width + x] = 0


func _merged_rectangles(tiles: Array, width: int, height: int, tile_size: float) -> Array[Rect2]:
    var finished: Array[Rect2] = []
    var active: Dictionary = {}
    for y in range(height):
        var row_runs: Dictionary = {}
        var x := 0
        while x < width:
            while x < width and int(tiles[y * width + x]) == 0:
                x += 1
            var start := x
            while x < width and int(tiles[y * width + x]) != 0:
                x += 1
            if start < x:
                row_runs[Vector2i(start, x - start)] = true
        for key in active.keys():
            if !row_runs.has(key):
                finished.append(active[key])
                active.erase(key)
        for key in row_runs.keys():
            if active.has(key):
                var grown: Rect2 = active[key]
                grown.size.y += tile_size
                active[key] = grown
            else:
                active[key] = Rect2(Vector2(key.x, y) * tile_size, Vector2(key.y * tile_size, tile_size))
    for rect in active.values():
        finished.append(rect)
    return finished


func _draw() -> void:
    for rect in _terrain_rects:
        draw_rect(rect, Color("dff7ff"))
        draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("8bd4ed"), 2.0)
