class_name Phone
extends Draggable2D

@export var idle_text = "---"
@export var phone_number : int = 5062305892
@export var can_call := false
@export var type_speed := 0.2
@export var call_duration := 2.0

@export_group("Nodes")
@export var number_buttons : Array[TextureButton]
@export var call_button : TextureButton
@export var label : Label
@export_group("Nodes/Audio")
@export var success_player : AudioStreamPlayer2D
@export var failure_player : AudioStreamPlayer2D
@export var audio_player : AudioStreamPlayer2D
@export var button_sound : AudioStream
@export var talking_sound : AudioStream

signal call_finished

const PHONE_NUMBER_DIGITS := 10
var fail_tween : Tween

func _ready() -> void:
	super._ready()
	Global.phone = self
	label.text = idle_text

func use() -> void:
	if can_call:
		can_call = false
		call_number(phone_number)
	else:
		use_fail()

func call_number(number_in : int) -> void:
	call_finished.emit()
	success_player.play()
	audio_player.stream = button_sound
	var remaining_number := str(number_in).reverse().to_int()
	label.text = ""
	for i in range(PHONE_NUMBER_DIGITS):
		var digit = remaining_number % 10
		remaining_number /= 10
		number_buttons[digit].button_pressed = true
		label.text += str(digit)
		audio_player.play()
		await get_tree().create_timer(type_speed).timeout
	call_button.button_pressed = true
	audio_player.stream = talking_sound
	audio_player.play()
	await get_tree().create_timer(call_duration).timeout
	use_success()

func use_success() -> void:
	label.text = idle_text
	audio_player.stream = button_sound
	audio_player.play()
	call_button.button_pressed = false
	# TODO emit partacles? Play finished sound. Set to default appearance

func let_go() -> void:
	super.let_go()
	if fail_tween:
		fail_tween.kill()

func use_fail() -> void:
	failure_player.play()
	if fail_tween : 
		fail_tween.kill()
		rotation_degrees = 0
	fail_tween = create_tween()
	var duration := 0.1
	var rot_amount := 10
	fail_tween.tween_property(self, "rotation_degrees", rotation_degrees + rot_amount, duration)
	await fail_tween.finished
	fail_tween = create_tween()
	fail_tween.tween_property(self, "rotation_degrees", rotation_degrees - rot_amount * 2, duration * 2)
	await fail_tween.finished
	fail_tween = create_tween()
	fail_tween.tween_property(self, "rotation_degrees", rotation_degrees + rot_amount * 2, duration * 2)
	await fail_tween.finished
	fail_tween = create_tween()
	fail_tween.tween_property(self, "rotation_degrees", rotation_degrees - rot_amount, duration)
