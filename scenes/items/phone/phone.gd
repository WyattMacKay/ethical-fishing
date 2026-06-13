class_name Phone
extends Draggable2D

@export var idle_text = "---"
@export var phone_number : int = 5062305892
@export var can_call := false
@export var type_speed := 0.2
@export var call_duration := 1

@export_group("Nodes")
@export var number_buttons : Array[TextureButton]
@export var call_button : Button
@export var label : Label

const PHONE_NUMBER_DIGITS := 10

func _ready() -> void:
	super._ready()
	Global.phone = self
	label.text = idle_text

func use() -> void:
	if can_call:
		use_success()
		call_number(phone_number)
	else:
		use_fail()

func call_number(number_in : int) -> void:
	var remaining_number := str(number_in).reverse().to_int()
	label.text = ""
	for i in range(PHONE_NUMBER_DIGITS):
		var digit = remaining_number % 10
		remaining_number /= 10
		number_buttons[digit].button_pressed = true
		label.text += str(digit)
		await get_tree().create_timer(type_speed).timeout
	call_button.button_pressed = true
	await get_tree().create_timer(call_duration).timeout
	label.text = idle_text

func use_success() -> void:
	pass

func use_fail() -> void:
	pass
