extends Node2D

@export var timer : Timer
@export var timer_label : Label

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

func _physics_process(_delta: float) -> void:
	timer_label.text = String("%d" % timer.time_left)

func _on_timer_timeout() -> void:
	get_tree().quit()
