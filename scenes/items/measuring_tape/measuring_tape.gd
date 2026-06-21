extends Draggable2D

@export var distance_label : Label
@export_group("Tape Nodes")
@export var line : Line2D
@export var line_begin : Node2D
@export var line_end : Node2D
@export var tape_particles : GPUParticles2D

@export_group("Notch Nodes")
@export var notch : Sprite2D
@export var notch_particles : GPUParticles2D

@export_group("Audio Nodes")
@export var audio_player : AudioStreamPlayer2D
@export var success_player : AudioStreamPlayer2D
@export var notch_sound : AudioStream
@export var tape_retract_sound : AudioStream

@onready var notch_modulate := notch.modulate
@onready var notch_start_transform := notch.transform
var notch_tween : Tween

var using := false

# Bug where double clicking use with the measuring tape will fuck up transform

# Fun fact! Atlantic (and landlocked) salmon are the only fish measured tip to 
# tail-fork, instead of tail-end

func _ready() -> void:
	tape_particles.modulate = Color(0.0, 0.559, 0.0, 1.0)
	Global.measured.connect(measure_success.unbind(1))
	super._ready()

func _process(_delta) -> void:
	update_line()
	if using:
		update_text(get_length())

func get_length() -> float:
	var diff = line_begin.global_position - line_end.global_position
	var distance := diff.length() * Global.distance_modifier 
	return distance

func update_line() -> void:
	line.set_point_position(0, to_local(line_begin.global_position))
	line.set_point_position(0, to_local(line_end.global_position))

func update_text(length : float):
	var text : String = "%04.1f" % length
	var length_str = 4 if text.substr(0, 3).contains('.') else 3
	text = text.substr(0, length_str)
	distance_label.text = text

func use() -> void:
	if using: return
	if notch_tween: notch_tween.kill()
	var notch_glob = notch.global_position
	notch.top_level = true
	notch.global_position = notch_glob
	notch.scale = notch_start_transform.get_scale() * scale
	notch_particles.emitting = true
	notch.modulate = Color(0.91, 0.94, 0.999, 1.0)
	audio_player.stream = notch_sound
	audio_player.play()
	using = true

func return_to_rest():
	if !using: return
	var notch_pos = to_local(notch.global_position)
	notch.top_level = false
	notch.position = notch_pos
	notch.scale = notch_start_transform.get_scale()
	notch.modulate = notch_modulate
	audio_player.stream = tape_retract_sound
	audio_player.play()
	Global.measure_finished(get_length())
	notch_tween = create_tween()
	notch_tween.set_parallel()
	notch_tween.set_trans(Tween.TRANS_SINE)
	notch_tween.tween_property(notch, "transform", notch_start_transform, tween_speed)
	notch_tween.tween_method(update_text, get_length(), 0, tween_speed)
	notch_tween.finished.connect(audio_player.stop)
	using = false

func measure_success():
	tape_particles.emitting = false
	tape_particles.emitting = true
	success_player.play()

func _on_unused() -> void:
	return_to_rest()

func _on_released() -> void:
	return_to_rest()
