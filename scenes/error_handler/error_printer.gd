class_name Printer
extends Node2D

@export var label_settings : LabelSettings
@export var timer : Timer
@export var prefix : String = "Infraction: "
@export var tween_time := 3.0
@export var queue_delay := 0.5

var label_queue : Array[Label]

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = queue_delay

func print_error(text : String, include_prefix := true) -> void:
	var label := Label.new()
	label.label_settings = label_settings
	if include_prefix:
		label.text = prefix
	label.text += text
	label_queue.push_back(label)
	if timer.is_stopped():
		print_next()

func _on_timer_timeout() -> void:
	print_next()

func print_next() -> void:
	if label_queue.is_empty(): return
	var label : Label = label_queue.pop_front()
	add_child(label)
	timer.start()
	apply_tweens(label)

func apply_tweens(target : Control) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_parallel(true)
	tween.tween_property(target, "position", target.position + Vector2(0, -100), tween_time)
	tween.tween_property(target, "modulate:a", 0.0, tween_time)
	tween.finished.connect(target.queue_free)
