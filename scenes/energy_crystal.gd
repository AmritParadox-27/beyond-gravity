extends Area3D

@export var rotation_speed: float = 1.1
@export var bob_height: float = 0.12
@export var bob_speed: float = 1.8

var start_y: float


func _ready() -> void:
    start_y = position.y
    body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
    rotate_y(rotation_speed * delta)
    position.y = start_y + sin(Time.get_ticks_msec() / 1000.0 * bob_speed) * bob_height


func _on_body_entered(body: Node3D) -> void:
    if body is CharacterBody3D:
        get_tree().call_group("game_manager", "collect_crystal")
        queue_free()
