extends Node2D

@export var timer : Timer

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	get_tree().quit()
