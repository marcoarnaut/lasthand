extends Node

var displayModes: Array = ["Во весь экран", "В окне"]
var displayServerAvailableModes: Array = [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_WINDOWED]
var fpsValues: Array = [30, 60, 90, 120, 240, 360]
var auraEffectDisplayModes: Array = ["Включено", "Выключено"]
var auraEffectModes: Array = [true, false]
var zernistostDisplayModes: Array = ["Включено", "Выключено"]
var zernistostModes: Array = [true, false]
var vsyncDisplayModes: Array = ["Включено", "Выключено"]
var vsyncModes: Array = [DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_DISABLED]

var displayModesCurrentIdx: int = 0
var fpsValuesCurrentIdx: int = 1
var soundVolumeCurrentValue: float = 1.0
var vsyncCurrentIdx: int = 0
var auraEffectCurrentIdx: int = 0
var zernistostCurrentIdx: int = 0

var lightsConfigured: bool = false
var lightsValue: float = 0.5

func setupSettings() -> void:
	Engine.max_fps = fpsValues[fpsValuesCurrentIdx]
	DisplayServer.window_set_mode(displayServerAvailableModes[displayModesCurrentIdx])
	
	var masterIdx: int = AudioServer.get_bus_index("Master")
	
	AudioServer.set_bus_volume_linear(masterIdx, soundVolumeCurrentValue)
	
	DisplayServer.window_set_vsync_mode(vsyncModes[vsyncCurrentIdx])

var settingsPath: String = "user://settings.cfg"

func saveSettings() -> void:
	var config = ConfigFile.new()

	config.set_value("display", "mode", displayModesCurrentIdx)
	config.set_value("display", "vsync", vsyncCurrentIdx)
	config.set_value("performance", "fps", fpsValuesCurrentIdx)
	config.set_value("audio", "volume", soundVolumeCurrentValue)
	config.set_value("display", "lightsSetup", lightsConfigured)
	config.set_value("display", "lightsValue", lightsValue)
	config.set_value("display", "aura", auraEffectCurrentIdx)
	config.set_value("display", "zernistost", zernistostCurrentIdx)

	config.save(settingsPath)
	
func bounds(value: float, start: float, end: float) -> float:
	return max(start, min(value, end))

func loadSettings():
	var config: ConfigFile = ConfigFile.new()

	var res: Error = config.load(settingsPath)

	if res != OK:
		return

	displayModesCurrentIdx = int(bounds(config.get_value("display", "mode", displayModesCurrentIdx), 0.0, len(displayModes) - 1.0))
	vsyncCurrentIdx = int(bounds(config.get_value("display", "vsync", vsyncCurrentIdx), 0.0, len(vsyncModes) - 1.0))
	fpsValuesCurrentIdx = int(bounds(config.get_value("performance", "fps", fpsValuesCurrentIdx), 0.0, len(fpsValues) - 1.0))
	soundVolumeCurrentValue = bounds(config.get_value("audio", "volume", soundVolumeCurrentValue), 0.0, 1.0)
	lightsConfigured = config.get_value("display", "lightsSetup", lightsConfigured)
	lightsValue = config.get_value("display", "lightsValue", lightsValue)
	auraEffectCurrentIdx = int(bounds(config.get_value("display", "aura", auraEffectCurrentIdx), 0.0, len(auraEffectModes) - 1.0))
	zernistostCurrentIdx = int(bounds(config.get_value("display", "zernistost", zernistostCurrentIdx), 0.0, len(zernistostModes) - 1.0))
