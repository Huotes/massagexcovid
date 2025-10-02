extends Node2D

const ANIM_SHIELD_UP: String = "moving_shield/up_shield"
const ANIM_SHIELD_DOWN: String = "moving_shield/down_shield"
const ANIM_SHIELD_RIGHT: String = "moving_shield/right_shield"
const ANIM_SHIELD_LEFT: String = "moving_shield/left_shield"

var anim: AnimationPlayer

var area_2d: Area2D

func _ready() -> void:
	anim = $anim_player
	area_2d = $Area2D

func _process(_delta: float) -> void:
	if Input.is_action_pressed("ui_up"):
		anim.play(ANIM_SHIELD_UP)
	elif Input.is_action_pressed("ui_down"):
		anim.play(ANIM_SHIELD_DOWN)
	elif Input.is_action_pressed("ui_left"):
		anim.play(ANIM_SHIELD_LEFT)
	elif Input.is_action_pressed("ui_right"):
		anim.play(ANIM_SHIELD_RIGHT)
