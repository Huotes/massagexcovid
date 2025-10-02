extends CharacterBody2D

var target: Node2D = null
var speed: float = 200.0

var texture: Sprite2D
var collision: CollisionShape2D

func _ready() -> void:
	texture = $texture
	collision = $collision
	add_to_group("Corona")
	
	# Adiciona variação aleatória na velocidade para mais dinamismo
	speed = randf_range(150.0, 250.0)

# Método para identificar que este é um corona (usado pelo game.gd)
func is_corona() -> bool:
	return true

func set_target(t: Node2D) -> void:
	target = t

func set_speed(s: float) -> void:
	speed = s

func _physics_process(_delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	
	if not is_inside_tree():
		return
	
	# Calcula direção para o alvo
	var dir = (target.global_position - global_position)
	
	if dir.length() > 1.0:
		# Normaliza a direção
		var direction = dir.normalized()
		
		# Define a velocidade do CharacterBody2D
		velocity = direction * speed
		
		# Move usando move_and_slide (método correto para CharacterBody2D)
		move_and_slide()
		
		# Opcional: Rotaciona o sprite na direção do movimento
		rotation = direction.angle()
