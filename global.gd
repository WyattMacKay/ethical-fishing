extends Node

enum Direction {
	UP,
	DOWN,
	LEFT,
	RIGHT
}
enum FishAction{
	Keep,
	Release
}

@export var hookline : Hookline
@export var phone : Phone
var fish_res := [preload("res://scenes/fish/salmon/salmon.tscn"), 
				preload("res://scenes/fish/chain_pickerel/chain_pickerel.tscn"),
				preload("res://scenes/fish/striped_bass/striped_bass.tscn")]

var distance_modifier := 1.0/8.0
var current_fish : Fish2D
var fish_position : Vector2
var default_zoom : float
var background : CanvasLayer
var stats_menu : StatsMenu
var stats : FishStats
var fish_queue : Array[Fish2D]


signal fish_finished(Fish2D, FishAction)
signal fish_changed(Fish2D)
signal measured(float)

func _ready() -> void:
	var salmon = fish_res[0]
	var _pickerel = fish_res[1]
	var bass = fish_res[2]
	fish_queue.push_back(make_fish(bass, 55))
	fish_queue.push_back(make_fish(bass, 70))
	var dead_salmon := make_fish(salmon, 70)
	dead_salmon.is_dead = true
	fish_queue.push_back(dead_salmon)

func make_fish(res : Resource, size_mod : float) -> Fish2D:
	var fish : Fish2D = res.instantiate()
	fish.size_modifier *= size_mod / fish.average_species_size
	return fish

func set_fish(fish : Fish2D) -> void:
	current_fish = fish
	if !fish_position:
		fish_position = fish.position
		default_zoom = current_fish.average_species_size
	distance_modifier = fish.size_modifier
	set_up_phone(fish)
	fish.died.connect(fish_died)
	fish_changed.emit(fish)

func get_random_fish() -> Fish2D:
	var fish_res_index := randi() % fish_res.size() - 1
	var fish_type = fish_res[fish_res_index].instantiate()
	var size_mod := randfn(fish_type.average_species_size, 7.65)
	var fish := make_fish(fish_res[fish_res_index], size_mod)
	const dead_probability := 0.2
	if(randf() < dead_probability):
		fish.is_dead = true
	return fish

func spawn_fish() -> void:
	var slider_res := load("res://scenes/utilities/slider/slider.tscn")
	var fish_slider = slider_res.instantiate()
	fish_slider.speed = 1.0
	fish_slider.enter_direction = Direction.DOWN
	fish_slider.exit_ease = Tween.EASE_OUT
	var fish : Fish2D = fish_queue.pop_front()
	if !is_instance_valid(fish):
		fish = get_random_fish()
	fish_slider.add_child(fish)
	fish.position = fish_position
	fish.z_index = -1
	var sibling = get_parent().get_child(1)	# This is volatile as fuck Im an idiot bro
	if sibling == self:
		sibling = get_parent().get_child(0)
	sibling.add_child(fish_slider)
	call_deferred("set_zoom", fish)

func set_up_phone(fish : Fish2D):
	const DEPT_NAT_RESOURCES_PHONE = 5064533826
	phone.phone_number = DEPT_NAT_RESOURCES_PHONE
	phone.can_call = ((fish.type == Fish2D.FishType.INVASIVE) or 
						fish.type == Fish2D.FishType.MUST_RELEASE and fish.is_dead)

func set_background(canvas : CanvasLayer) -> void:
	background = canvas

func set_stats_menu(menu : StatsMenu) -> void:
	stats_menu = menu
	stats = FishStats.new()

func measure_finished(length : float) -> void:
	var diff = abs(length - current_fish.get_length())
	if(diff < (current_fish.get_length() * 0.05)):
		measured.emit(length)
		if current_fish.name == "Salmon":
			stats.longest_salmon = max(current_fish.get_length(), stats.longest_salmon)

func fish_died() -> void:
	set_up_phone(current_fish)

func set_zoom(fish : Fish2D) -> void:
	var scale_mod := default_zoom / fish.average_species_size
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(background, "scale", Vector2(scale_mod, scale_mod), 1.0)

func fish_kept() -> void:
	fish_done(Direction.LEFT)
	fish_finished.emit(current_fish, FishAction.Keep)

func fish_released() -> void:
	fish_finished.emit(current_fish, FishAction.Release)
	fish_done(Direction.RIGHT)

func fish_done(direction : Direction) -> void:
	stats.fish_processed += 1
	exit_fish_slider(direction)
	call_deferred("spawn_fish")

func exit_fish_slider(direction : Direction) -> void:
	var par = current_fish.get_parent()
	if par:
		var parent : ObjectSlider = par
		parent.exit_direction = direction
		parent.exit()

func day_complete() -> void:
	update_stats()

func update_stats():
	stats_menu.set_stats(stats)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("open_notebook"):
		update_stats()
		stats_menu.visible = true
