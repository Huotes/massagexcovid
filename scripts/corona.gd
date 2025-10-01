extends Node2D

@onready var area: Area2D = $Area2D

var target: Node2D = null
var speed: float = 200.0

func set_target(t: Node2D) -> void:
	target = t

func _physics_process(delta: float) -> void:
	if target != null:
		var dir = (target.global_position - global_position).normalized()
		global_position += dir * speed * delta

func _ready() -> void:
	area.body_entered.connect(_on_area_body_entered)

func _on_area_body_entered(_body: Node2D) -> void:
	# Corona sempre é destruída quando colide
	queue_free()
