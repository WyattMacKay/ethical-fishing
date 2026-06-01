extends Node2D

@export var timer : Timer
@export var timer_label : Label
@export var stats_menu : StatsMenu

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	stats_menu.visible = false
	Global.set_stats_menu(stats_menu)

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	Global.day_complete()
	stats_menu.visible = true
