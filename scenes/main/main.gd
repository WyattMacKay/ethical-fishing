extends Node2D

@export var timer : Timer
@export var timer_label : Label
@export var stats_menu : StatsMenu
@export var tutorial : Node2D
@export var tutorial_canceller : Draggable2D

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	stats_menu.visible = false
	Global.set_stats_menu(stats_menu)
	tutorial_canceller.released.connect(end_tutorial)

func end_tutorial():
	if tutorial:
		tutorial.queue_free()

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	Global.day_complete()
	stats_menu.visible = true

func _unhandled_key_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("escape"):
		get_tree().change_scene_to_file("res://scenes/main_menu/menu.tscn")
	elif Input.is_action_just_pressed("open_stats"):
		stats_menu.visible = !stats_menu.visible
		Global.update_stats()
