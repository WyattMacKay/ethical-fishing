extends TextureButton

@export var intensity : float = 1.0

var tween : Tween

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered() -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel()
	var scale_mod = 1.1 * intensity
	tween.tween_property(self, "scale", Vector2(scale_mod, scale_mod), 0.25).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "rotation_degrees", 10.0, 0.25)
	tween.finished.connect(finished_init)
	
func finished_init():
	tween = create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.set_loops()
	tween.tween_property(self, "rotation_degrees", -10.0, 0.5).from(10.0)
	tween.tween_property(self, "rotation_degrees", 10.0, 0.5).from(-10.0)

func _on_mouse_exited() -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.set_parallel()
	tween.tween_property(self, "scale", Vector2(1, 1), 0.25)
	tween.tween_property(self, "rotation_degrees", 0, 0.25)
