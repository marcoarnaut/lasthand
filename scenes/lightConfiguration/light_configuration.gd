extends Node2D

var defaultCursor: CompressedTexture2D = preload("res://assets/cursors/cursor_default.png")
var pointerCursor: CompressedTexture2D = preload("res://assets/cursors/cursor_pointer.png")

var lightValue: float = SettingsManager.lightsValue

var isThisFirstTimeAutoLightConfiguration: bool = not SettingsManager.lightsConfigured

@onready var testTextureRect: TextureRect = $inter/icon

@onready var slider: HSlider = $inter/VBoxContainer/HBoxContainer/HSlider

var baseTestTextureRectAlphaChannel: float

func _ready() -> void:
	slider.value = SettingsManager.lightsValue
	
	baseTestTextureRectAlphaChannel = testTextureRect.modulate.a
	renderTestTextureRect()

func _on_h_slider_mouse_entered() -> void:
	Input.set_custom_mouse_cursor(pointerCursor, Input.CURSOR_ARROW, Vector2(6.0, 0.0))

func _on_h_slider_mouse_exited() -> void:
	Input.set_custom_mouse_cursor(defaultCursor, Input.CURSOR_ARROW, Vector2(0.0, 0.0))

func renderTestTextureRect() -> void:
	var deltaTestTextureRectModulateAlphaChannel: float = 0.25
	
	testTextureRect.modulate.a = lerp(max(0.0, baseTestTextureRectAlphaChannel - deltaTestTextureRectModulateAlphaChannel), min(1.0, baseTestTextureRectAlphaChannel + deltaTestTextureRectModulateAlphaChannel), slider.value)
	
func _on_h_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsManager.lightsValue = slider.value
		
		renderTestTextureRect()

func _on_ready_pressed() -> void:
	SettingsManager.lightsConfigured = true
	
	SettingsManager.saveSettings()
	
	if isThisFirstTimeAutoLightConfiguration:
		get_tree().change_scene_to_file("res://scenes/game/game.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/settings/settings.tscn")
