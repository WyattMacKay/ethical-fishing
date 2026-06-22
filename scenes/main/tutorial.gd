extends Node

@export var tween_time := 1.0
@export var child_modulate : Color
var index := -1
var finished := false
signal tutorial_finished

func _ready() -> void:
	for child : CanvasItem in get_children():
		child.visible = true
		child.modulate = child_modulate
		child.modulate.a = 0
	next_tutorial()
	Global.fish_changed.connect(next_tutorial.unbind(1))

func next_tutorial() -> void:
	if finished:
		return
	if index >= 0 and index < get_child_count():
		var tween := create_tween()
		var current : CanvasItem = get_child(index)
		tween.tween_property(current, "modulate:a", 0, tween_time)
	index += 1
	if index >= 0 and index < get_child_count():
		var tween := create_tween()
		var next : CanvasItem = get_child(index)
		tween.tween_property(next, "modulate:a", child_modulate.a, tween_time)
	else:
		finished = true
		tutorial_finished.emit()
