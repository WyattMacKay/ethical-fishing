extends Node2D

@export var active_fish : Fish2D
@export var fish_notes_container : Container
@export var other_notes_container : Container
@export var conservation_label : RichTextLabel
@export var header_label : Label
@export var fish_sprite : Sprite2D
@export var label_settings : LabelSettings
@export_group("Keep & Release Buttons")
@export var keep_button : TextureButton
@export var release_button : TextureButton
@export_group("Pages")
@export var pages : Array[Page]

var signals_labels : Dictionary[Signal, Label]
var current_page_index = 0

func _ready() -> void:
	active_fish = Global.current_fish
	keep_button.pressed.connect(_on_keep_pressed)
	release_button.pressed.connect(_on_release_pressed)
	load_page(0)
	Global.connect("fish_changed", _on_fish_changed)

func _on_fish_changed(fish : Fish2D) -> void:
	active_fish = fish
	initialize_buttons()

func initialize_buttons() -> void:
	keep_button.disabled = true
	release_button.disabled = true
	active_fish.hook_removed.connect(_on_hook_removed)
	active_fish.died.connect(fish_killed)

func _on_hook_removed():
	release_button.disabled = false
	if active_fish.is_dead: 
		keep_button.disabled = false

func fish_killed() -> void:
	set_keepable()

func set_keepable() -> void:
	if active_fish.is_hook_removed:
		keep_button.disabled = false

func next_page() -> void:
	load_page(current_page_index + 1)
	
func previous_page() -> void:
	load_page(current_page_index - 1)

func load_page(index : int):
	#TODO play page flip audio!
	index = index % pages.size()
	var page := pages[index]
	header_label.text = page.title
	fish_sprite.texture = page.image
	set_notes(page)
	current_page_index = index

func clear_notes() -> void:
	for label : Control in fish_notes_container.get_children():
		label.queue_free()
	for label : Control in other_notes_container.get_children():
		label.queue_free()

func set_notes(page : Page) -> void:
	clear_notes()
	var chosen_container : Container
	if page.is_fish_info:
		set_conservation_label(page.endangered_status)
		chosen_container = fish_notes_container
	else:
		conservation_label.clear()
		chosen_container = other_notes_container
	var notes : Array[String] = page.notes
	for note : String in notes:
		var label = RichTextLabel.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.size = Vector2(200, 50)
		label.fit_content = true
		label.scroll_active = false
		label.push_font_size(24)
		label.bbcode_enabled = true
		label.push_color(Color.BLACK)
		label.add_theme_constant_override("line_separation", 10)
		label.append_text("• " + note)
		chosen_container.add_child(label)

func set_conservation_label(status : Fish2D.FishType) -> void:
	conservation_label.clear()
	conservation_label.push_color(Color.BLACK)
	conservation_label.add_text("Conservation Status: ")
	var conservation_color : Color
	var conservation_string : String
	match status:
		Fish2D.FishType.MUST_RELEASE:
			conservation_string = "PROTECTED"
			conservation_color = Color.BLUE
		Fish2D.FishType.INVASIVE:
			conservation_string = "INVASIVE"
			conservation_color = Color.DARK_RED
		Fish2D.FishType.KEEPABLE:
			conservation_string = "CONDITIONAL"
			conservation_color = Color.SEA_GREEN
	
	conservation_label.push_color(conservation_color)
	conservation_label.add_text(conservation_string)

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

func _on_right_button_pressed() -> void:
	next_page()

func _on_left_button_pressed() -> void:
	previous_page()

func _unhandled_key_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("page_right"):
		next_page()
	if Input.is_action_just_pressed("page_left"):
		previous_page()
	if Input.is_action_just_pressed("open_notebook"):
		print("Open the damn notebook")
