extends Node2D

@export var printer : Printer

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		printer.print_error("Jittleyang said")
