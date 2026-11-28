extends Node2D

@onready var displayModeButton: Button = $inter/rows/columnLeft/displayMode
@onready var FPSLockButton: Button =  $inter/rows/columnLeft/FPSLock
@onready var vsyncButton: Button = $inter/rows/columnLeft/vsyncMode
@onready var soundVolume: HSlider = $inter/VBoxContainer/HBoxContainer/HSlider
@onready var auraButton: Button = $inter/rows/columnRight/auraEffect
@onready var zernistostButton: Button = $inter/rows/columnRight/zernistMode

var defaultCursor: CompressedTexture2D = preload("res://assets/cursors/cursor_default.png")
var pointerCursor: CompressedTexture2D = preload("res://assets/cursors/cursor_pointer.png")

var baseDisplayModeText: String
var baseFPSLockText: String
var baseVsyncButtonText: String
var baseAuraButtonText: String
var baseZernistostButtonText: String

func _ready() -> void:
	baseDisplayModeText = displayModeButton.text
	baseFPSLockText = FPSLockButton.text
	baseVsyncButtonText = vsyncButton.text
	baseAuraButtonText = auraButton.text
	baseZernistostButtonText = zernistostButton.text
	
	soundVolume.value = SettingsManager.soundVolumeCurrentValue
	
	updSettingsRender()

func updSettingsRender():
	displayModeButton.text = "%s: %s" % [baseDisplayModeText, SettingsManager.displayModes[SettingsManager.displayModesCurrentIdx]]
	FPSLockButton.text = "%s: %s" % [baseFPSLockText, SettingsManager.fpsValues[SettingsManager.fpsValuesCurrentIdx]]
	vsyncButton.text = "%s: %s" % [baseVsyncButtonText, SettingsManager.vsyncDisplayModes[SettingsManager.vsyncCurrentIdx]]
	auraButton.text = "%s: %s" % [baseAuraButtonText, SettingsManager.auraEffectDisplayModes[SettingsManager.auraEffectCurrentIdx]]
	zernistostButton.text = "%s: %s" % [baseZernistostButtonText, SettingsManager.zernistostDisplayModes[SettingsManager.zernistostCurrentIdx]]
	

func _on_fps_lock_pressed() -> void:
	SettingsManager.fpsValuesCurrentIdx = (SettingsManager.fpsValuesCurrentIdx + 1) % len(SettingsManager.fpsValues)
	
	SettingsManager.setupSettings()
	updSettingsRender()

func _on_display_mode_pressed() -> void:
	SettingsManager.displayModesCurrentIdx = (SettingsManager.displayModesCurrentIdx + 1) % len(SettingsManager.displayModes)
	
	SettingsManager.setupSettings()
	updSettingsRender()

func _on_h_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsManager.soundVolumeCurrentValue = soundVolume.value
		
		SettingsManager.setupSettings()

func _on_to_main_menu_pressed() -> void:
	SettingsManager.saveSettings()
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")

func _on_vsync_mode_pressed() -> void:
	SettingsManager.vsyncCurrentIdx = (SettingsManager.vsyncCurrentIdx + 1) % len(SettingsManager.vsyncModes)
	
	SettingsManager.setupSettings()
	updSettingsRender()

func _on_h_slider_mouse_entered() -> void:
	Input.set_custom_mouse_cursor(pointerCursor, Input.CURSOR_ARROW, Vector2(6.0, 0.0))

func _on_h_slider_mouse_exited() -> void:
	Input.set_custom_mouse_cursor(defaultCursor, Input.CURSOR_ARROW, Vector2(0.0, 0.0))

func _on_lights_config_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/lightConfiguration/lightConfiguration.tscn")

func _on_aura_effect_pressed() -> void:
	SettingsManager.auraEffectCurrentIdx = (SettingsManager.auraEffectCurrentIdx + 1) % len(SettingsManager.auraEffectModes)
	
	SettingsManager.setupSettings()
	updSettingsRender()

func _on_zernist_mode_pressed() -> void:
	SettingsManager.zernistostCurrentIdx = (SettingsManager.zernistostCurrentIdx + 1) % len(SettingsManager.zernistostModes)
	
	SettingsManager.setupSettings()
	updSettingsRender()
