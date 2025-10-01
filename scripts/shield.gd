extends Node2D

const ANIM_SHIELD_UP: String = "up_shield"
const ANIM_SHIELD_DOWN: String = "down_shield"
const ANIM_SHIELD_RIGHT: String = "right_shield"
const ANIM_SHIELD_LEFT: String = "left_shield"

var anim: AnimationPlayer

func _ready() -> void:
	anim = $anim_player

func _process(_delta: float) -> void:
	if Input.is_action_pressed("ui_up"):
		anim.play(ANIM_SHIELD_UP)
	elif Input.is_action_pressed("ui_down"):
		anim.play(ANIM_SHIELD_DOWN)
	elif Input.is_action_pressed("ui_left"):
		anim.play(ANIM_SHIELD_LEFT)
	elif Input.is_action_pressed("ui_right"):
		anim.play(ANIM_SHIELD_RIGHT)
