extends Node2D

@export var duration := 1

var prev_prev : Sprite2D
var prev : Sprite2D

func _ready() -> void:
	for child : Sprite2D in get_children():
		child.modulate.a = 0
	start_tween(0)

func start_tween(index : int) -> void:
	var tween := create_tween()
	tween.set_parallel()
	var current : Sprite2D = get_child(index)
	if prev_prev : 
		tween.tween_property(prev_prev, "modulate:a", 0, duration)
	tween.tween_property(current, "modulate:a", 1, duration)
	prev_prev = prev
	prev = current
	tween.finished.connect(start_tween.bind((index + 1) % get_child_count()))
