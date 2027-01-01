extends RefCounted
class_name ComponentDatabase

const CATALOG_PATH := "res://data/catalog.json"
const RULES_PATH := "res://data/compatibility_rules.json"

var catalog: Dictionary = {}
var rules: Dictionary = {}

func load_database() -> bool:
    catalog = _read_json(CATALOG_PATH)
    rules = _read_json(RULES_PATH)
    return not catalog.is_empty() and not rules.is_empty()

func _read_json(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        push_warning("Database file missing: " + path)
        return {}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        push_warning("Invalid JSON database: " + path)
        return {}
    return parsed

func get_verified_components(component_type: String = "") -> Array:
    var result: Array = []
    for item in catalog.get("components", []):
        if item.get("verification_status", "") != "verified":
            continue
        if component_type != "" and item.get("component_type", "") != component_type:
            continue
        result.append(item)
    return result

func get_component_by_id(component_id: String) -> Dictionary:
    for item in catalog.get("components", []):
        if item.get("id", "") == component_id:
            return item
    return {}

func get_compatibility_status(component_a: Dictionary, component_b: Dictionary) -> String:
    # Conservative by design: absence of an explicit rule is not proof of compatibility.
    if component_a.is_empty() or component_b.is_empty():
        return "待核实：缺少零件数据"
    var speed_a = component_a.get("speeds", component_a.get("speeds_rear", null))
    var speed_b = component_b.get("speeds", component_b.get("speeds_rear", null))
    if speed_a != null and speed_b != null and speed_a != speed_b:
        return "不兼容：速别不一致"
    return "待核实：需要对应厂商兼容性文件"

func get_brand_list() -> Array:
    return catalog.get("brands", [])
