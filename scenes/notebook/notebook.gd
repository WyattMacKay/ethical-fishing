extends Node2D

@export var active_fish : Fish2D
@export var label_container : Container
@export var header_label : Label
@export var label_settings : LabelSettings

var signals_labels : Dictionary[Signal, Label]

func _ready() -> void:
	active_fish = Global.current_fish
	Global.connect("fish_changed", _on_fish_changed)

func _on_fish_changed(fish : Fish2D) -> void:
	active_fish = fish
	header_label.text = fish.species
	for child : Node in label_container.get_children():
		child.queue_free()
	connect_signals()

func connect_signals() -> void:
	var tasks : Array[Task] = active_fish.get_tasks()
	for task : Task in tasks:
		var label = Label.new()
		label.text = "• " + task.description
		label.label_settings = label_settings
		label_container.add_child(label)
		signals_labels[task.related_signal] = label
		task.related_signal.connect(func(..._args : Array): task_complete(task.related_signal))

func task_complete(sig : Signal) -> void:
	if signals_labels[sig]:
		signals_labels[sig].text = "Completed!"

func is_all_tasks_completed() -> bool:
	for sig : Signal in signals_labels:
		if signals_labels[sig] and signals_labels[sig].text != "Completed!":
			return false
	return true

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
	print(is_all_tasks_completed())
	print("Correct action: %s" % "Keep" if correct_action() == Global.FishAction.Keep else "Release")
	Global.fish_kept(is_all_tasks_completed() and correct_action() == Global.FishAction.Keep)

func _on_release_pressed() -> void:
	if !active_fish : return
	Global.fish_released(is_all_tasks_completed() and correct_action() == Global.FishAction.Release)
