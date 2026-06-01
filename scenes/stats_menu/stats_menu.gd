class_name StatsMenu
extends Control

@export var stats_container : Container

func set_stats(... input : Array):
	for i : int in range(input.size()):
		var label : Label = stats_container.get_child(i)
		label.text += "%d" % input[i]

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/menu.tscn")
