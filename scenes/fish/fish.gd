class_name Fish2D
extends Node2D

# Brook trout - Min: 10cm, Max: 30. Limit 5. 2 of 5 may exceed max size
enum FishType {
	INVASIVE, #(506) 453-3826
	MUST_RELEASE, 
	KEEPABLE
}
@export var species : String = "Unspecified"
@export var type : FishType = FishType.INVASIVE
@export_group("Sprites")
@export var fish_sprite : Sprite2D
@export var eye_sprite : Sprite2D
@export var dead_eye_sprite : Sprite2D
@export_group("Size Info")
@export var minimum_size : float = 50.0
@export var maximum_size : float = NAN
@export var average_species_size : float = 75
@export var size_modifier : float = 1.0 / 8.0
var is_dead := false
var is_measured := false
var is_hook_removed := false

signal died
signal hook_removed

func _ready() -> void:
	Global.set_fish(self)
	Global.measured.connect(measured)
	if is_dead:
		eye_sprite.hide()
		dead_eye_sprite.show()

func measured(_length : int) -> void:
	is_measured = true

func is_retain_size() -> bool:
	return get_length() >= minimum_size and get_length() <= maximum_size

func get_length() -> float:
	var size : float = fish_sprite.texture.get_width()
	size *= scale.x * fish_sprite.scale.x
	return size * Global.distance_modifier

func create_task(description : String, sig : Signal) -> Task:
	var task = Task.new()
	task.description = description
	task.related_signal = sig
	return task

func get_strings() -> Array[String]:	# Function is unused now, but is a good reference
	var strings : Array[String]
	strings.push_back("Remove hook, or cut line if swallowed.")
	if type == FishType.KEEPABLE:
		strings.push_back("Keep only if between %dcm and %dcm." % [minimum_size, maximum_size])
	elif type == FishType.INVASIVE:
		strings.push_back("Must be kept.")
	else:
		strings.push_back("Must be released.")
	return strings

func _on_hittable_area_area_entered(_area: Area2D) -> void:
	if !is_dead:
		is_dead = true
		eye_sprite.hide()
		dead_eye_sprite.show()
		died.emit()

func _on_hook_area_area_shape_exited(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	is_hook_removed = true
	var hook = area.get_parent()
	if hook is Hookline:
		hook.ready_to_exit = true
	# TODO hook should be reparented but it causes buggy behaviour
	hook_removed.emit()
