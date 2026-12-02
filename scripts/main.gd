extends Node3D

const MAX_CRYSTALS := 3

var crystal_count := 0
var status_time_left := 0.0
var game_won := false
var hud_counter: Label
var hud_status: Label
var victory_overlay: ColorRect
var victory_label: Label
var portal: Area3D


func _ready() -> void:
    add_to_group("game_manager")
    _build_world()
    _build_hud()
    _setup_crystals()
    _build_portal()
    _update_counter()


func _process(delta: float) -> void:
    if status_time_left > 0.0:
        status_time_left -= delta
        if status_time_left <= 0.0 and not game_won:
            hud_status.visible = false
    if is_instance_valid(portal):
        portal.rotation.y += delta * 0.22


func _unhandled_input(event: InputEvent) -> void:
    if game_won and event is InputEventKey and event.pressed and event.keycode == KEY_R:
        get_tree().reload_current_scene()


func _build_world() -> void:
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.015, 0.025, 0.12)
    sky_material.sky_horizon_color = Color(0.12, 0.13, 0.32)
    sky_material.ground_bottom_color = Color(0.025, 0.025, 0.08)
    sky_material.ground_horizon_color = Color(0.12, 0.13, 0.32)

    var sky := Sky.new()
    sky.sky_material = sky_material

    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.55
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    environment.glow_intensity = 0.65

    var world := WorldEnvironment.new()
    world.name = "CosmicEnvironment"
    world.environment = environment
    add_child(world)

    var sunlight := DirectionalLight3D.new()
    sunlight.name = "Starlight"
    sunlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
    sunlight.light_color = Color(0.72, 0.86, 1.0)
    sunlight.light_energy = 1.35
    sunlight.shadow_enabled = true
    sunlight.directional_shadow_max_distance = 45.0
    add_child(sunlight)


func _build_hud() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 5
    add_child(canvas)

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(root)

    hud_counter = Label.new()
    hud_counter.position = Vector2(26, 20)
    hud_counter.size = Vector2(650, 48)
    hud_counter.add_theme_font_size_override("font_size", 25)
    hud_counter.add_theme_color_override("font_color", Color(0.72, 0.96, 1.0))
    hud_counter.add_theme_color_override("font_outline_color", Color(0.015, 0.025, 0.09, 0.9))
    hud_counter.add_theme_constant_override("outline_size", 5)
    root.add_child(hud_counter)

    var guide := Label.new()
    guide.anchor_top = 1.0
    guide.anchor_right = 1.0
    guide.anchor_bottom = 1.0
    guide.offset_left = 26
    guide.offset_top = -54
    guide.offset_right = -26
    guide.offset_bottom = -18
    guide.text = "WASD move   •   SPACE jump   •   Mouse look   •   ESC release mouse"
    guide.add_theme_font_size_override("font_size", 16)
    guide.add_theme_color_override("font_color", Color(0.83, 0.87, 1.0))
    guide.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.06, 0.95))
    guide.add_theme_constant_override("outline_size", 4)
    root.add_child(guide)

    hud_status = Label.new()
    hud_status.anchor_left = 0.5
    hud_status.anchor_top = 0.13
    hud_status.anchor_right = 0.5
    hud_status.anchor_bottom = 0.13
    hud_status.offset_left = -300
    hud_status.offset_top = 0
    hud_status.offset_right = 300
    hud_status.offset_bottom = 52
    hud_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    hud_status.add_theme_font_size_override("font_size", 22)
    hud_status.add_theme_color_override("font_color", Color(1.0, 0.91, 0.52))
    hud_status.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.06, 0.95))
    hud_status.add_theme_constant_override("outline_size", 5)
    hud_status.visible = false
    root.add_child(hud_status)

    victory_overlay = ColorRect.new()
    victory_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    victory_overlay.color = Color(0.015, 0.025, 0.09, 0.88)
    victory_overlay.visible = false
    victory_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(victory_overlay)

    victory_label = Label.new()
    victory_label.anchor_left = 0.5
    victory_label.anchor_top = 0.5
    victory_label.anchor_right = 0.5
    victory_label.anchor_bottom = 0.5
    victory_label.offset_left = -360
    victory_label.offset_top = -180
    victory_label.offset_right = 360
    victory_label.offset_bottom = 180
    victory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    victory_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    victory_label.add_theme_font_size_override("font_size", 30)
    victory_label.add_theme_color_override("font_color", Color(0.8, 0.98, 1.0))
    victory_label.add_theme_color_override("font_outline_color", Color(0.0, 0.03, 0.1, 1.0))
    victory_label.add_theme_constant_override("outline_size", 5)
    victory_overlay.add_child(victory_label)


func _setup_crystals() -> void:
    var first := $EnergyCrystal as Area3D
    first.position = Vector3(0.0, 1.5, -7.5)

    var second := first.duplicate() as Area3D
    second.name = "EnergyCrystal2"
    second.position = Vector3(2.1, 2.0, -14.1)
    add_child(second)

    var third := first.duplicate() as Area3D
    third.name = "EnergyCrystal3"
    third.position = Vector3(-3.0, 2.5, -20.0)
    add_child(third)


func _build_portal() -> void:
    portal = Area3D.new()
    portal.name = "ExitPortal"
    portal.position = Vector3(-0.8, 3.1, -20.7)
    portal.collision_layer = 0
    portal.collision_mask = 1
    portal.body_entered.connect(_on_portal_body_entered)
    add_child(portal)

    var ring_material := StandardMaterial3D.new()
    ring_material.albedo_color = Color(0.22, 0.91, 1.0)
    ring_material.emission_enabled = true
    ring_material.emission = Color(0.16, 0.82, 1.0)
    ring_material.emission_energy_multiplier = 2.2
    ring_material.metallic = 0.3
    ring_material.roughness = 0.25

    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 0.78
    ring_mesh.outer_radius = 1.0
    ring_mesh.rings = 32
    ring_mesh.ring_segments = 12
    ring_mesh.material = ring_material

    var ring := MeshInstance3D.new()
    ring.name = "PortalRing"
    ring.mesh = ring_mesh
    portal.add_child(ring)

    var trigger_shape := CollisionShape3D.new()
    var trigger_sphere := SphereShape3D.new()
    trigger_sphere.radius = 1.2
    trigger_shape.shape = trigger_sphere
    portal.add_child(trigger_shape)


func _on_portal_body_entered(body: Node3D) -> void:
    if body != $Player:
        return
    if crystal_count < MAX_CRYSTALS:
        _show_status("PORTAL LOCKED  •  FIND ALL 3 ENERGY CRYSTALS")
        return

    game_won = true
    hud_status.visible = false
    victory_label.text = "PORTAL OPEN\n\nYOU ESCAPED BEYOND GRAVITY\n\nAll 3 energy crystals collected\nPress R to play again"
    victory_overlay.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func collect_crystal() -> void:
    if game_won or crystal_count >= MAX_CRYSTALS:
        return
    crystal_count += 1
    _update_counter()
    if crystal_count == MAX_CRYSTALS:
        _show_status("ALL CRYSTALS SECURED  •  REACH THE PORTAL")
    else:
        _show_status("CRYSTAL SECURED  •  %d LEFT" % (MAX_CRYSTALS - crystal_count))


func player_fell() -> void:
    _show_status("STARFALL  •  BACK TO THE START")


func _update_counter() -> void:
    hud_counter.text = "BEYOND GRAVITY     ENERGY CRYSTALS  %d / %d" % [crystal_count, MAX_CRYSTALS]


func _show_status(message: String) -> void:
    if game_won:
        return
    hud_status.text = message
    hud_status.visible = true
    status_time_left = 2.8
