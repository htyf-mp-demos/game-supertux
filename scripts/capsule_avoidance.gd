class_name CapsuleAvoidance
extends RefCounted

## Validates an HTYF capsule rectangle. Coordinates are logical Godot viewport
## units and must never be multiplied by pixel ratio.
static func parse_rect(result: Dictionary) -> Rect2:
    if !result.get("ready", false):
        return Rect2()
    var value: Variant = result.get("rect", {})
    if typeof(value) != TYPE_DICTIONARY:
        return Rect2()
    var rect: Dictionary = value
    var numbers := [rect.get("left"), rect.get("top"), rect.get("width"), rect.get("height")]
    for number in numbers:
        if (typeof(number) != TYPE_INT and typeof(number) != TYPE_FLOAT) or !is_finite(float(number)):
            return Rect2()
    if float(rect.width) <= 0.0 or float(rect.height) <= 0.0:
        return Rect2()
    return Rect2(float(rect.left), float(rect.top), float(rect.width), float(rect.height))


## Checks overlap on both axes against the locally expanded capsule.
static func intersects(element: Rect2, capsule: Rect2, safety_gap: float = 10.0) -> bool:
    if capsule.size.x <= 0.0 or capsule.size.y <= 0.0:
        return false
    return element.intersects(capsule.grow(maxf(safety_gap, 0.0)), false)


## Moves only an overlapping control immediately to the capsule's left.
static func avoid_to_left(element: Rect2, capsule: Rect2, safety_gap: float = 10.0) -> float:
    if !intersects(element, capsule, safety_gap):
        return element.position.x
    return capsule.position.x - maxf(safety_gap, 0.0) - element.size.x
