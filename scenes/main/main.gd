class_name HandlingScene
extends Node2D

@export var timer : Timer
@export var timer_label : Label
@export var stats_menu : StatsMenu

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	stats_menu.visible = false
	timer_label.visible = false
	Global.set_stats_menu(stats_menu)
	Global.fish_queue.clear()
	Global.initialize_fish_list()

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	Global.day_complete()
	stats_menu.visible = true

func _unhandled_key_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("escape"):
		get_tree().change_scene_to_file("res://scenes/main_menu/menu.tscn")

func _on_tutorial_tutorial_finished() -> void:
	timer_label.visible = true
	timer.start()
