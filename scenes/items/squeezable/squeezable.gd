@abstract
class_name Squeezable2D
extends Draggable2D

@export var use_speed := 0.2
@export var audio_player : AudioStreamPlayer2D
@export_group("Handles")
@export var left : Sprite2D
@export var right : Sprite2D
@export var rest_rot := 15.0

var tween : Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

func use() -> void: 
	if tween : tween.kill()
	tween = create_tween()
	tween.set_parallel()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(left, "rotation_degrees", 0, use_speed).set_trans(Tween.TRANS_SINE)
	tween.tween_property(right, "rotation_degrees", 0, use_speed).set_trans(Tween.TRANS_SINE)
	tween.finished.connect(fully_squeezed)
	audio_player.play()
	tween.finished.connect(audio_player.stop)

func _on_unused() -> void:
	unsqueeze()

func _on_released() -> void:
	unsqueeze()

func unsqueeze() -> void:
	if tween : 
		tween.kill()
	tween = create_tween()
	tween.set_parallel()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(left, "rotation_degrees", rest_rot, use_speed).set_trans(Tween.TRANS_SINE)
	tween.tween_property(right, "rotation_degrees", -rest_rot, use_speed).set_trans(Tween.TRANS_SINE)
	tween.finished.connect(unsqueezed)

@abstract
func fully_squeezed() -> void
@abstract
func unsqueezed() -> void
