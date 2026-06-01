extends Node2D

@export var timer : Timer
@export var timer_label : Label
@export var stats_menu : StatsMenu

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	stats_menu.visible = false

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	stats_menu.set_stats(2, 4, 1, 3)
	stats_menu.visible = true
