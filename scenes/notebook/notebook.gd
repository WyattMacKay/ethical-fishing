extends Node2D

@export var active_fish : Fish2D
@export var label_container : Container
@export var header_label : Label
@export var label_settings : LabelSettings
@export var keep_button : TextureButton
@export var release_button : TextureButton

var signals_labels : Dictionary[Signal, Label]

func _ready() -> void:
	active_fish = Global.current_fish
	keep_button.pressed.connect(_on_keep_pressed)
	release_button.pressed.connect(_on_release_pressed)
	Global.connect("fish_changed", _on_fish_changed)

func _on_fish_changed(fish : Fish2D) -> void:
	active_fish = fish
	header_label.text = fish.species
	for child : Node in label_container.get_children():
		child.queue_free()
	set_notes()
	initialize_buttons()

func initialize_buttons() -> void:
	keep_button.disabled = true
	release_button.disabled = true
	active_fish.hook_removed.connect(_on_hook_removed)
	active_fish.died.connect(set_keepable)

func _on_hook_removed():
	release_button.disabled = false
	if active_fish.is_dead : 
		keep_button.disabled = false

func set_keepable() -> void:
	if active_fish.is_hook_removed:
		keep_button.disabled = false

func set_notes() -> void:
	var tasks : Array[String] = active_fish.get_strings()
	for task : String in tasks:
		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.text = "• " + task
		label.label_settings = label_settings
		label_container.add_child(label)

func is_all_tasks_completed(action : Global.FishAction) -> bool:
	if active_fish.type == Fish2D.FishType.KEEPABLE and !active_fish.is_measured:
		return false
	if action == Global.FishAction.Keep:
		return active_fish.is_dead
	if action == Global.FishAction.Release:
		return !active_fish.is_dead
	return false

func correct_action() -> Global.FishAction:
	match active_fish.type:
		Fish2D.FishType.MUST_RELEASE:
			return Global.FishAction.Release
		Fish2D.FishType.INVASIVE:
			return Global.FishAction.Keep
		_:
			var size = active_fish.get_length()
			if size >= active_fish.minimum_size and size <= active_fish.maximum_size:
				return Global.FishAction.Keep
			return Global.FishAction.Release

func _on_keep_pressed() -> void:
	if !active_fish : return
	var action = Global.FishAction.Keep
	Global.fish_kept(is_all_tasks_completed(action) and correct_action() == action)

func _on_release_pressed() -> void:
	if !active_fish : return
	var action = Global.FishAction.Release
	Global.fish_released(is_all_tasks_completed(action) and correct_action() == action)
