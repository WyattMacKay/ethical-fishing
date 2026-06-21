class_name StatsMenu
extends Control

@export var stats_container : Container

func set_stats(... input : Array):
	for i : int in range(input.size()):
		var label : Label = stats_container.get_child(i)
		label.text += "%s" % input[i]

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/menu.tscn")

func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")
