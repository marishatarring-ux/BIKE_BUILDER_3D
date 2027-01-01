extends Node3D

const PARTS := [
    {"id":"fork", "name":"前叉", "slot":Vector3(0, 1.0, -0.88), "color":Color(0.13,0.15,0.18), "kind":"fork"},
    {"id":"handlebar", "name":"车把", "slot":Vector3(0, 1.45, -0.95), "color":Color(0.08,0.08,0.09), "kind":"bar"},
    {"id":"front_wheel", "name":"前轮组", "slot":Vector3(0, 0.72, -1.0), "color":Color(0.025,0.025,0.03), "kind":"wheel"},
    {"id":"rear_wheel", "name":"后轮组", "slot":Vector3(0, 0.72, 1.0), "color":Color(0.025,0.025,0.03), "kind":"wheel"},
    {"id":"crank", "name":"牙盘曲柄", "slot":Vector3(0.0, 0.62, 0.18), "color":Color(0.65,0.67,0.7), "kind":"crank"},
    {"id":"saddle", "name":"坐垫", "slot":Vector3(0, 1.32, 0.48), "color":Color(0.04,0.04,0.045), "kind":"saddle"},
    {"id":"pedals", "name":"脚踏", "slot":Vector3(0, 0.6, 0.18), "color":Color(0.2,0.22,0.24), "kind":"pedals"}
]

var installed: Dictionary = {}
var selected_index := 0
var first_person := false
var bike_root: Node3D
var camera: Camera3D
var status_label: Label
var part_label: Label
var mode_button: Button
var rotate_speed := 0.0
var dragging := false
var last_pointer := Vector2.ZERO

func _ready() -> void:
    _build_world()
    _build_bike()
    _build_ui()
    _refresh_ui()

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.055, 0.07, 0.09)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.58, 0.65)
    env.ambient_light_energy = 0.65
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.6
    add_child(sun)

    var floor := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(12, 12)
    floor.mesh = plane
    floor.position.y = -0.08
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color(0.12,0.14,0.17)
    floor_mat.roughness = 0.82
    floor.material_override = floor_mat
    add_child(floor)

    camera = Camera3D.new()
    camera.position = Vector3(3.3, 2.45, 4.2)
    camera.look_at(Vector3(0,0.85,0), Vector3.UP)
    camera.current = true
    add_child(camera)

func _build_bike() -> void:
    bike_root = Node3D.new()
    add_child(bike_root)
    _add_frame()
    _add_wheels()
    _add_fixed_components()

func _mat(color: Color, metallic := 0.0, roughness := 0.45) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = roughness
    return m

func _cylinder_between(parent: Node3D, a: Vector3, b: Vector3, radius: float, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = radius
    cylinder.bottom_radius = radius
    cylinder.height = a.distance_to(b)
    mesh_instance.mesh = cylinder
    mesh_instance.material_override = _mat(color, 0.55, 0.3)
    mesh_instance.position = (a+b)/2.0
    mesh_instance.look_at(b, Vector3.UP)
    mesh_instance.rotate_object_local(Vector3.RIGHT, PI/2)
    parent.add_child(mesh_instance)
    return mesh_instance

func _add_frame() -> void:
    var carbon := Color(0.035,0.045,0.055)
    var bb := Vector3(0,0.58,0.12)
    var seat := Vector3(0,1.35,0.48)
    var head_top := Vector3(0,1.28,-0.72)
    var head_bottom := Vector3(0,0.94,-0.76)
    var rear := Vector3(0,0.72,1.0)
    _cylinder_between(bike_root, bb, seat, 0.055, carbon)
    _cylinder_between(bike_root, seat, head_top, 0.052, carbon)
    _cylinder_between(bike_root, head_top, bb, 0.065, carbon)
    _cylinder_between(bike_root, bb, rear, 0.035, carbon)
    _cylinder_between(bike_root, seat, rear, 0.035, carbon)
    _cylinder_between(bike_root, head_top, head_bottom, 0.07, carbon)
    _cylinder_between(bike_root, head_bottom, Vector3(0,0.72,-1.0), 0.045, Color(0.12,0.14,0.17))

func _add_wheels() -> void:
    _make_wheel(Vector3(0,0.72,-1.0), "front_base")
    _make_wheel(Vector3(0,0.72,1.0), "rear_base")

func _make_wheel(center: Vector3, label: String) -> Node3D:
    var holder := Node3D.new()
    holder.name = label
    holder.position = center
    bike_root.add_child(holder)
    var torus := TorusMesh.new()
    torus.inner_radius = 0.31
    torus.outer_radius = 0.34
    var tire := MeshInstance3D.new()
    tire.mesh = torus
    tire.rotation_degrees = Vector3(90,0,0)
    tire.material_override = _mat(Color(0.015,0.018,0.022),0,0.85)
    holder.add_child(tire)
    var hub := MeshInstance3D.new()
    var hub_mesh := CylinderMesh.new()
    hub_mesh.top_radius = 0.045
    hub_mesh.bottom_radius = 0.045
    hub_mesh.height = 0.12
    hub.mesh = hub_mesh
    hub.rotation_degrees = Vector3(90,0,0)
    hub.material_override = _mat(Color(0.55,0.58,0.62),0.8,0.25)
    holder.add_child(hub)
    for i in range(16):
        var angle := TAU * float(i) / 16.0
        var end := Vector3(0, cos(angle)*0.31, sin(angle)*0.31)
        _cylinder_between(holder, Vector3.ZERO, end, 0.006, Color(0.5,0.53,0.57))
    return holder

func _add_fixed_components() -> void:
    _cylinder_between(bike_root, Vector3(0,1.35,0.48), Vector3(0,1.58,0.48), 0.025, Color(0.18,0.19,0.21))
    _cylinder_between(bike_root, Vector3(-0.22,1.58,0.48), Vector3(0.22,1.58,0.48), 0.055, Color(0.025,0.025,0.03))
    _cylinder_between(bike_root, Vector3(0,0.58,0.12), Vector3(0,0.58,0.12)+Vector3(0.18,0,0), 0.025, Color(0.65,0.67,0.7))

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,18)
    panel.custom_minimum_size = Vector2(290,0)
    layer.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 8)
    panel.add_child(box)

    var title := Label.new()
    title.text = "BIKE BUILDER 3D"
    title.add_theme_font_size_override("font_size", 22)
    box.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "自行车真实组装 · 原型 1.0"
    subtitle.modulate = Color(0.72,0.78,0.84)
    box.add_child(subtitle)
    part_label = Label.new()
    box.add_child(part_label)

    var prev := Button.new()
    prev.text = "上一个零件"
    prev.pressed.connect(func(): _select_part(-1))
    box.add_child(prev)
    var next := Button.new()
    next.text = "下一个零件"
    next.pressed.connect(func(): _select_part(1))
    box.add_child(next)
    var install := Button.new()
    install.text = "安装 / 拆卸选中零件"
    install.pressed.connect(_toggle_selected_part)
    box.add_child(install)
    mode_button = Button.new()
    mode_button.text = "切换第一 / 第三人称视角"
    mode_button.pressed.connect(_toggle_camera)
    box.add_child(mode_button)
    var reset := Button.new()
    reset.text = "重置组装"
    reset.pressed.connect(_reset_build)
    box.add_child(reset)
    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.custom_minimum_size = Vector2(260,65)
    box.add_child(status_label)

    var hint := Label.new()
    hint.text = "操作：拖动屏幕旋转车辆；双指缩放（后续完善）"
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.modulate = Color(0.72,0.78,0.84)
    box.add_child(hint)

func _select_part(step: int) -> void:
    selected_index = (selected_index + step + PARTS.size()) % PARTS.size()
    _refresh_ui()

func _toggle_selected_part() -> void:
    var part: Dictionary = PARTS[selected_index]
    var id: String = part["id"]
    if installed.has(id):
        var node: Node3D = installed[id]
        node.queue_free()
        installed.erase(id)
        status_label.text = "已拆下：" + str(part["name"])
    else:
        var node := _create_part(part)
        installed[id] = node
        status_label.text = "已安装：" + str(part["name"])
    _refresh_ui()

func _create_part(part: Dictionary) -> Node3D:
    var node := Node3D.new()
    node.name = str(part["id"])
    node.position = part["slot"]
    bike_root.add_child(node)
    var kind: String = part["kind"]
    var color: Color = part["color"]
    if kind == "wheel":
        var wheel := _make_wheel(Vector3.ZERO, "wheel")
        wheel.reparent(node)
        wheel.position = Vector3.ZERO
    elif kind == "fork":
        _cylinder_between(node, Vector3(0,0.28,0), Vector3(0,-0.3,0), 0.045, color)
    elif kind == "bar":
        _cylinder_between(node, Vector3(-0.34,0,0), Vector3(0.34,0,0), 0.045, color)
        _cylinder_between(node, Vector3(0,0,0), Vector3(0,-0.13,0.1), 0.035, color)
    elif kind == "crank":
        _cylinder_between(node, Vector3(-0.2,0,0), Vector3(0.2,0,0), 0.035, color)
        _cylinder_between(node, Vector3(0.2,0,0), Vector3(0.2,0.02,0.28), 0.018, color)
    elif kind == "saddle":
        var mesh := BoxMesh.new()
        mesh.size = Vector3(0.22,0.07,0.34)
        var part_mesh := MeshInstance3D.new()
        part_mesh.mesh = mesh
        part_mesh.material_override = _mat(color)
        node.add_child(part_mesh)
    elif kind == "pedals":
        _cylinder_between(node, Vector3(-0.25,0,0), Vector3(0.25,0,0), 0.035, color)
    return node

func _refresh_ui() -> void:
    var part: Dictionary = PARTS[selected_index]
    var is_installed := installed.has(part["id"])
    part_label.text = "当前零件：%s\n状态：%s\n已安装：%d / %d" % [part["name"], "已安装" if is_installed else "未安装", installed.size(), PARTS.size()]
    if status_label.text == "":
        status_label.text = "选择零件，然后点击安装。"

func _toggle_camera() -> void:
    first_person = not first_person
    if first_person:
        camera.position = Vector3(0.75,1.55,-1.65)
        camera.look_at(Vector3(0,1.15,0.2), Vector3.UP)
    else:
        camera.position = Vector3(3.3,2.45,4.2)
        camera.look_at(Vector3(0,0.85,0), Vector3.UP)

func _reset_build() -> void:
    for node in installed.values():
        (node as Node3D).queue_free()
    installed.clear()
    selected_index = 0
    status_label.text = "组装状态已重置。"
    _refresh_ui()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        dragging = event.pressed
        last_pointer = event.position
    elif event is InputEventScreenDrag and dragging and not first_person:
        var delta: Vector2 = event.position - last_pointer
        bike_root.rotate_y(-delta.x * 0.008)
        last_pointer = event.position
    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            dragging = event.pressed
            last_pointer = event.position
    elif event is InputEventMouseMotion and dragging and not first_person:
        var delta: Vector2 = event.position - last_pointer
        bike_root.rotate_y(-delta.x * 0.008)
        last_pointer = event.position
