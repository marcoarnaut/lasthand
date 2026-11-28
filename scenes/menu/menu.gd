extends Control

func _ready() -> void:
	SettingsManager.loadSettings()
	SettingsManager.setupSettings()

func _on_play_pressed():
	if SettingsManager.lightsConfigured:
		get_tree().change_scene_to_file("res://scenes/game/game.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/lightConfiguration/lightConfiguration.tscn")

func _on_settings_pressed():
	get_tree().change_scene_to_file("res://scenes/settings/settings.tscn")

func _on_exit_pressed():
	get_tree().quit()
