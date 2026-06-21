extends Node2D

@export var printer : Printer
@export var audio_player : AudioStreamPlayer2D
var called := false

func _ready() -> void:
	new_fish(Global.current_fish)
	Global.fish_changed.connect(new_fish)
	Global.fish_finished.connect(_on_fish_finished)

func add_infraction(message : String):
	Global.stats.infractions += 1
	printer.print_error(message)
	audio_player.play()

func new_fish(fish : Fish2D):
	called = false
	fish.died.connect(handle_fish_death.bind(fish))

func _on_fish_finished(fish : Fish2D, action : Global.FishAction):
	if fish.type == Fish2D.FishType.MUST_RELEASE:
		if fish.is_dead and !called:
			add_infraction("No call was made to report dead protected species.")
		if action == Global.FishAction.Keep:
			add_infraction("Protected species was kept.")
	elif fish.type == Fish2D.FishType.INVASIVE:
		if !called:
			add_infraction("No call was made to report invasive species.")
		if action == Global.FishAction.Release:
			add_infraction("Invasive species was released.")
	elif fish.type == Fish2D.FishType.KEEPABLE:
		if action == Global.FishAction.Release and fish.is_retain_size():
			add_infraction("Keepable fish was released.")
		elif action == Global.FishAction.Keep and !fish.is_dead:
			var size = fish.get_length()
			if size < fish.minimum_size:
				add_infraction("Kept fish too small to keep.")
			if size > fish.maximum_size:
				add_infraction("Kept fish too large to keep.")

func handle_fish_death(fish : Fish2D):
	if fish.type == Fish2D.FishType.MUST_RELEASE:
		add_infraction("Killed protected species.")
	elif fish.type == Fish2D.FishType.KEEPABLE:
		if fish.get_length() < fish.minimum_size:
			add_infraction("Killed fish too small to keep.")
		elif fish.get_length() > fish.maximum_size:
			add_infraction("Killed fish too large to keep.")

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		printer.print_error("Jittleyang said")

func _on_phone_call_finished() -> void:
	called = true
