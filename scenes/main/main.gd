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
	tutorial.queue_free()

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	Global.day_complete()
	stats_menu.visible = true
