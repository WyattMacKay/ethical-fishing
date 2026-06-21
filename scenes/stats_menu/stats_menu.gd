class_name StatsMenu
extends Control

@export var stats_container : Container
@export var all_time_container : Container
var all_time_stats : FishStats

func _ready() -> void:
	load_best_stats()

func set_stats(stats : FishStats) -> void:
	set_container_labels(stats_container, stats)

func load_best_stats() -> void:
	# TODO implement save/load
	all_time_stats = FishStats.new()
	all_time_stats.fish_processed = 10
	all_time_stats.longest_salmon = 80
	all_time_stats.infractions = 5 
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
	#stats.fish_processed, "%0.1fcm" % stats.longest_salmon, stats.infractions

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
