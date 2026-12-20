extends SceneTree


func _init() -> void:
    print("class_exists=", ClassDB.class_exists("VirtualJoystick"))
    if !ClassDB.class_exists("VirtualJoystick"):
        quit(1)
        return
    var properties := ClassDB.class_get_property_list("VirtualJoystick", true)
    for property in properties:
        var property_name := String(property.get("name", ""))
        if property_name.contains("action") or property_name.contains("zone") or property_name.contains("joystick") or property_name.contains("tip") or property_name.contains("mode") or property_name.contains("visibility"):
            print("property=", property_name, " type=", property.get("type"), " hint=", property.get("hint_string", ""))
    for signal_info in ClassDB.class_get_signal_list("VirtualJoystick", true):
        print("signal=", signal_info.get("name", ""))
    for method_info in ClassDB.class_get_method_list("VirtualJoystick", true):
        print("method=", method_info.get("name", ""))
    for constant_name in ClassDB.class_get_integer_constant_list("VirtualJoystick", true):
        print("constant=", constant_name, " value=", ClassDB.class_get_integer_constant("VirtualJoystick", constant_name))
    var joystick: Object = ClassDB.instantiate("VirtualJoystick")
    print("base_class=", joystick.get_class())
    joystick.free()
    quit(0)
