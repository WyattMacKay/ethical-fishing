class_name Printer
extends Node2D

@export var label_settings : LabelSettings
@export var prefix : String = "Infraction: "
@export var tween_time := 3.0

func print_error(text : String, include_prefix := true):
	var label := Label.new()
	label.label_settings = label_settings
	if include_prefix:
		label.text = prefix
	label.text += text
	add_child(label)
	get_tree().create_timer(0.5).timeout.connect(apply_tweens.bind(label))

func apply_tweens(target : Control):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_parallel(true)
	tween.tween_property(target, "position", target.position + Vector2(0, -100), tween_time)
	tween.tween_property(target, "modulate:a", 0.0, tween_time)
	tween.finished.connect(target.queue_free)
