class_name StatsMenu
extends Control

const json_path = "res://save_data/all-time-stats.json"

@export var stats_container : Container
@export var all_time_container : Container
var all_time_stats : FishStats
var default_infractions = 99

func _ready() -> void:
	load_best_stats()

func set_stats(stats : FishStats) -> void:
	set_container_labels(stats_container, stats)
	update_best_stats(stats)

func update_best_stats(stats : FishStats) -> void:
	var stats_dictionary : Dictionary = { 
		"fish_processed" : all_time_stats.fish_processed,
		"longest_salmon" : all_time_stats.longest_salmon,
		"infractions" : all_time_stats.infractions
	}
	if stats.fish_processed > all_time_stats.fish_processed:
		stats_dictionary["fish_processed"] = stats.fish_processed
	if stats.longest_salmon > all_time_stats.longest_salmon:
		stats_dictionary["longest_salmon"] = stats.longest_salmon
	if stats.infractions < all_time_stats.infractions:
		stats_dictionary["infractions"] = stats.infractions
	var file = FileAccess.open(json_path, FileAccess.WRITE)
	var json_text = JSON.stringify(stats_dictionary, "\t")
	file.store_string(json_text)
	file.close()
	load_best_stats()

func reset_best_stats() -> Dictionary:
	var json_stats := { 
		"fish_processed" : 0,
		"longest_salmon" : 0,
		"infractions" : default_infractions
	}
	return json_stats

func clear_all_time() -> void:
	var file := FileAccess.open(json_path, FileAccess.WRITE)
	if file:
		var json_text = JSON.stringify(reset_best_stats(), "\t")
		file.store_string(json_text)
		file.close()
	load_best_stats()

func load_best_stats() -> void:
	all_time_stats = FishStats.new()
	var file = FileAccess.open(json_path, FileAccess.READ)
	var success = false
	if file:
		var json = JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var stats_data : Dictionary = json.data
			all_time_stats.fish_processed = stats_data.get("fish_processed", 0)
			all_time_stats.longest_salmon = stats_data.get("longest_salmon", 0)
			all_time_stats.infractions = stats_data.get("infractions", default_infractions)
			success = true
		file.close()
	if !success:
		all_time_stats.infractions = default_infractions
	set_container_labels(all_time_container, all_time_stats)

func set_container_labels(container : Container, stats : FishStats):
	for child : Node in container.get_children():
		child.queue_free()
	var processed_label = initialize_label("Fish handled: %d" % stats.fish_processed)
	if stats.fish_processed > all_time_stats.fish_processed:
		add_new_best_effect(processed_label)
	container.add_child(processed_label)
	var longest_label = initialize_label("Longest salmon: %dcm" % stats.longest_salmon)
	if stats.longest_salmon > all_time_stats.longest_salmon:
		add_new_best_effect(longest_label)
	container.add_child(longest_label)
	var infraction_label = initialize_label("Infractions: %d" % stats.infractions)
	if stats.infractions < all_time_stats.infractions:
		add_new_best_effect(infraction_label)
	container.add_child(infraction_label)

func initialize_label(text : String) -> RichTextLabel:
	var label = RichTextLabel.new()
	label.add_theme_font_size_override("normal_font_size", 100)
	label.fit_content = true
	label.bbcode_enabled = true
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text = text
	return label

func add_new_best_effect(label : RichTextLabel) -> void:
	label.text = ("[wave amp=50 freq=5][rainbow freq=0.5][font_size=120]" + 
				label.text + "[/font_size][/rainbow][/wave]")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/menu.tscn")

func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _on_clear_stats_pressed() -> void:
	clear_all_time()
	load_best_stats()
