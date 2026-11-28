extends Button
class_name UIBtn

@onready var pointer = preload("res://assets/cursors/cursor_pointer.png")
@onready var default = preload("res://assets/cursors/cursor_default.png")

var baseColor = Color.BLACK

func _ready() -> void:
	baseColor = get_theme_color("font_color")

func _on_mouse_entered() -> void:
	self.add_theme_color_override("font_hover_color", Color.WHITE)
	self.add_theme_color_override("font_color", Color.WHITE)
	self.add_theme_color_override("font_pressed_color", Color.WHITE)
	self.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	Input.set_custom_mouse_cursor(pointer, Input.CURSOR_ARROW, Vector2(6.0, 0.0))

func _on_mouse_exited() -> void:
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(self, "theme_override_colors/font_color", baseColor, 0.5)
	
	Input.set_custom_mouse_cursor(default, Input.CURSOR_ARROW, Vector2(0.0, 0.0))
