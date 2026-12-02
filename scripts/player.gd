
extends CharacterBody3D

@export var speed: float = 6.0
@export var jump_velocity: float = 5.2
@export var mouse_sensitivity: float = 0.0025
@export var horizontal_acceleration: float = 28.0
@export var fall_reset_y: float = -18.0

var gravity: float = 9.8
var camera_pitch: float = 0.0
var spawn_position: Vector3

@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
    spawn_position = global_position
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    if event is InputEventMouseMotion:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            return
        rotate_y(-event.relative.x * mouse_sensitivity)

        camera_pitch -= event.relative.y * mouse_sensitivity
        camera_pitch = clamp(camera_pitch, -1.0, 0.5)

        camera_pivot.rotation.x = camera_pitch

    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
    if global_position.y < fall_reset_y:
        global_position = spawn_position
        velocity = Vector3.ZERO
        rotation = Vector3.ZERO
        camera_pitch = 0.0
        camera_pivot.rotation = Vector3.ZERO
        get_tree().call_group("game_manager", "player_fell")
        return

    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    var input_dir := Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_backward"
    )

    var direction := (
        transform.basis * Vector3(input_dir.x, 0, input_dir.y)
    ).normalized()

    var target_velocity := direction * speed
    velocity.x = move_toward(velocity.x, target_velocity.x, horizontal_acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, horizontal_acceleration * delta)

    move_and_slide()
