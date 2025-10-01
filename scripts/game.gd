extends Node2D

const ANIM_SHIELD_UP: String = "up_shield"
const ANIM_SHIELD_DOWN: String = "down_shield"
const ANIM_SHIELD_LEFT: String = "left_shield"
const ANIM_SHIELD_RIGHT: String = "right_shield"

const CORONA_SCENE_PATH: String = "res://scenes/corona.tscn"

var massagist: Node2D
var shield: Node2D

var corona_generator_left: Node2D
var corona_generator_up: Node2D
var corona_generator_right: Node2D
var corona_generator_down: Node2D

var score_label: Label
var time_label: Label

var timer: Timer
var spawn_timer: Timer

var score: int = 0
var time_left: float = 45.0
var lives: int = 3   # vidas do massagist

func _ready() -> void:
	massagist = $massagist
	shield = $shield
	
	corona_generator_left = $corona_generator_left
	corona_generator_up = $corona_generator_up
	corona_generator_right = $corona_generator_right
	corona_generator_down = $corona_generator_down
	
	score_label = $score
	time_label = $time_label
	
	timer = $Timer
	timer.wait_time = 1.0
	timer.one_shot = false
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	# Timer exclusivo para spawan
	spawn_timer = $spawn_timer
	spawn_timer.wait_time = 0.5
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()
	
	# Conecta sinal do shield
	var shield_area = shield.get_node("Area2D")
	shield_area.body_entered.connect(_on_shield_body_entered)
	
	# Conecta sinal do massagist
	var mass_area = massagist.get_node("Area2D")
	mass_area.body_entered.connect(_on_massagist_body_entered)

func _on_timer_timeout() -> void:
	time_left -= 1.0
	time_label.text = str(time_left)
	if time_left <= 0:
		end_round()

func end_round() -> void:
	spawn_timer.stop()
	timer.stop()
	print("Rodada terminou! Score:", score)

func _on_spawn_timer_timeout() -> void:
	if time_left > 0 and lives > 0:
		_spawn_from_generators()
	else:
		spawn_timer.stop()

func _spawn_from_generators() -> void:
	_spawn_corona(corona_generator_left)
	_spawn_corona(corona_generator_right)
	_spawn_corona(corona_generator_up)
	_spawn_corona(corona_generator_down)

func _spawn_corona(generator: Node2D) -> void:
	var corona_scene = load(CORONA_SCENE_PATH)
	var corona = corona_scene.instantiate()
	generator.add_child(corona)  # Corona nasce dentro do gerador
	corona.global_position = generator.global_position
	corona.call("set_target", massagist)

func _on_shield_body_entered(body: Node2D) -> void:
	if body is Node2D and body.name.begins_with("Corona"):
		body.queue_free()
		score += 1
		score_label.text = str(score)

func _on_massagist_body_entered(body: Node2D) -> void:
	if body is Node2D and body.name.begins_with("Corona"):
		body.queue_free()
		lives -= 1
		print("Massagist atingido! Vidas restantes: %d" % lives)
		if lives <= 0:
			game_over()

func game_over() -> void:
	spawn_timer.stop()
	timer.stop()
	print("Game Over! Score final:", score)
