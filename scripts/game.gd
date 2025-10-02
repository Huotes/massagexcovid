extends Node2D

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
var life_count_label: Label

var audio_baixo: AudioStreamPlayer
var audio_cima: AudioStreamPlayer
var audio_direita: AudioStreamPlayer
var audio_esquerda: AudioStreamPlayer
var victory_audio: AudioStreamPlayer
var sneeze_audio: AudioStreamPlayer
var audio_corona_block: AudioStreamPlayer

var hud: Control
var button_right: Button
var button_left: Button
var button_down: Button
var button_up: Button

var audio_mode_button: CheckButton

var score: int = 0
var time_left: float = 45.0
var lives: int = 3

var is_audio_mode: bool = false

var game_over_flag: bool = false

# Lista de geradores para spawn aleatório
var generators: Array = []

# Velocidades configuráveis por modo
const NORMAL_SPAWN_TIME: float = 1.5
const AUDIO_MODE_SPAWN_TIME: float = 2.5  # Mais lento no modo áudio
const NORMAL_CORONA_SPEED: float = 320.0
const AUDIO_MODE_CORONA_SPEED: float = 120.0  # Coronas mais lentos no modo áudio

func _ready() -> void:
	massagist = $massagist
	shield = $shield
	corona_generator_left = $corona_generator_left
	corona_generator_up = $corona_generator_up
	corona_generator_right = $corona_generator_right
	corona_generator_down = $corona_generator_down
	score_label = $score
	time_label = $time_label
	life_count_label = $life_count_label
	audio_baixo = $audio_baixo
	audio_cima = $audio_cima
	audio_esquerda = $audio_esquerda
	audio_direita = $audio_direita
	
	victory_audio = $victory_audio
	sneeze_audio = $audio_sneeze
	audio_corona_block = $audio_corona_block
	
	hud = $HUD
	button_down = hud.get_node("down_button")
	button_up = hud.get_node("up_button")
	button_left = hud.get_node("left_button")
	button_right = hud.get_node("right_button")

	audio_mode_button = hud.get_node("audio_mode_button")
	
	# Conecta o botão de modo áudio
	audio_mode_button.toggled.connect(_on_audio_mode_toggled)
	
	# Adiciona geradores ao array
	generators = [
		corona_generator_left,
		corona_generator_up,
		corona_generator_right,
		corona_generator_down
	]
	
	# Timer do jogo
	timer = $timer
	timer.wait_time = 1.0
	timer.one_shot = false
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	# Timer de spawn - mais balanceado
	spawn_timer = $spawn_timer
	spawn_timer.wait_time = NORMAL_SPAWN_TIME
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()
	
	# Conecta sinal do shield
	var shield_area = shield.get_node("Area2D")
	shield_area.body_entered.connect(_on_shield_body_entered)
	
	# Conecta sinal do massagist
	var mass_area = massagist.get_node("Area2D")
	mass_area.body_entered.connect(_on_massagist_body_entered)
	
	# Atualiza interface inicial
	_update_ui()

func _on_audio_mode_toggled(is_pressed: bool) -> void:
	is_audio_mode = is_pressed
	
	# Ajusta velocidade do spawn baseado no modo
	if is_audio_mode:
		spawn_timer.wait_time = AUDIO_MODE_SPAWN_TIME
	else:
		spawn_timer.wait_time = NORMAL_SPAWN_TIME
	
	# Atualiza velocidade de todos os coronas existentes
	_update_all_coronas_speed()

func _update_all_coronas_speed() -> void:
	# Atualiza velocidade de todos os coronas ativos na cena
	var coronas = get_tree().get_nodes_in_group("Corona")
	var new_speed = AUDIO_MODE_CORONA_SPEED if is_audio_mode else NORMAL_CORONA_SPEED
	
	for corona in coronas:
		if corona.has_method("set_speed"):
			corona.set_speed(new_speed)

func _update_ui() -> void:
	score_label.text = "Score: " + str(score)
	time_label.text = "Tempo: " + str(int(time_left)) + "s"
	life_count_label.text = "Vidas: " + str(lives)

func _on_timer_timeout() -> void:
	if game_over_flag:
		return
		
	time_left -= 1.0
	_update_ui()
	
	if time_left <= 0:
		victory()

func victory() -> void:
	game_over_flag = true
	spawn_timer.stop()
	timer.stop()
	_play_victory_sound()
	# Aqui você pode adicionar uma tela de vitória

func _play_victory_sound() -> void:
	# Toca audio de vitoria
	victory_audio.play()
	
	
func _on_spawn_timer_timeout() -> void:
	if time_left > 0 and lives > 0 and not game_over_flag:
		_spawn_from_random_generators()
	else:
		spawn_timer.stop()

func _spawn_from_random_generators() -> void:
	# Sorteia quantos geradores vão spawnar (1 a 2)
	# var num_spawns = randi_range(1, 2)
	var num_spawns: int = 1
	
	# Embaralha a lista de geradores
	var shuffled_generators = generators.duplicate()
	shuffled_generators.shuffle()
	
	# Spawna de geradores aleatórios
	for i in range(num_spawns):
		if i < shuffled_generators.size():
			_spawn_corona(shuffled_generators[i])

func _spawn_corona(generator: Node2D) -> void:
	var corona_scene = load(CORONA_SCENE_PATH)
	var corona = corona_scene.instantiate()
	
	# Adiciona como filho da cena principal, não do gerador
	add_child(corona)
	
	# Define posição inicial
	corona.global_position = generator.global_position
	
	# Define o alvo
	corona.call("set_target", massagist)
	
	# Define velocidade baseada no modo
	var speed = AUDIO_MODE_CORONA_SPEED if is_audio_mode else NORMAL_CORONA_SPEED
	if corona.has_method("set_speed"):
		corona.call("set_speed", speed)
	
	# Toca áudio indicando a direção do spawn (se modo áudio ativo)
	if is_audio_mode:
		_play_direction_audio(generator)

func _play_direction_audio(generator: Node2D) -> void:
	# Identifica qual gerador spawnou e toca o áudio correspondente
	if generator == corona_generator_left:
		if not audio_esquerda.playing:
			audio_esquerda.play()
			
	elif generator == corona_generator_right:
		if not audio_direita.playing:
			audio_direita.play()
			
	elif generator == corona_generator_up:
		if not audio_cima.playing:
			audio_cima.play()
			
	elif generator == corona_generator_down:
		if not audio_baixo.playing:
			audio_baixo.play()


func _on_shield_body_entered(body: Node2D) -> void:
	# Verifica se é um corona
	if body.has_method("is_corona"):
		body.queue_free()
		score += 1
		_update_ui()
		_play_shield_feedback()


func _play_shield_feedback() -> void:
	audio_corona_block.play()


func _on_massagist_body_entered(body: Node2D) -> void:
	# Verifica se é um corona
	if body.has_method("is_corona"):
		body.queue_free()
		lives -= 1
		_update_ui()
		_play_damage_feedback()
		
		if lives <= 0:
			game_over()


func _play_damage_feedback() -> void:
	# Toca audio para indicar dano
	sneeze_audio.play()


func game_over() -> void:
	game_over_flag = true
	spawn_timer.stop()
	timer.stop()
	
	# Feedback de game over no modo áudio
	if is_audio_mode:
		_play_game_over_sound()
	# Aqui você pode adicionar uma tela de game over


func _play_game_over_sound() -> void:
	# Toca áudios em padrão de "game over"
	audio_baixo.play()
	await get_tree().create_timer(0.2).timeout
	audio_baixo.play()
