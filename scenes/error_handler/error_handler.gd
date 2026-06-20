extends Node2D

@export var printer : Printer

func _ready() -> void:
	new_fish(Global.current_fish)
	Global.fish_changed.connect(new_fish)

func new_fish(fish : Fish2D):
	fish.died.connect(handle_fish_death.bind(fish))

func handle_fish_death(fish : Fish2D):
	if fish.type == Fish2D.FishType.MUST_RELEASE:
		Global.stats.infractions += 1
		printer.print_error("Killed protected species.")
	elif fish.type == Fish2D.FishType.KEEPABLE:
		if fish.get_length() < fish.minimum_size:
			Global.stats.infractions += 1
			printer.print_error("Killed fish too small to keep.")
		elif fish.get_length() > fish.maximum_size:
			Global.stats.infractions += 1
			printer.print_error("Killed fish too large to keep.")

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		printer.print_error("Jittleyang said")
