extends Node

func init() -> void:
	noiseCameraOffsetX.seed = randi() % 10000
	noiseCameraOffsetY.seed = randi() % 10000
	noise.seed = randi() % 10000

# Camera

var noiseCameraOffsetX: FastNoiseLite = FastNoiseLite.new()
var noiseCameraOffsetY: FastNoiseLite = FastNoiseLite.new()

var cameraCounter: float = 0.0

func _processCameraScale(scaleZoomValue: float, camera: Camera2D) -> void:
	# offset process
	var speedOffset: float = 1.5
	
	var offsetCounter: float = cameraCounter * speedOffset
	
	var viewportW: float = 1920.0
	var viewportH: float = 1080.0
	
	var maxAbsOffsetX: float = viewportW * (scaleZoomValue - 1) * 0.5
	var maxAbsOffsetY: float = viewportH * (scaleZoomValue - 1) * 0.5
	
	var offsetX: float = noiseCameraOffsetX.get_noise_1d(offsetCounter) * maxAbsOffsetX
	var offsetY: float = noiseCameraOffsetY.get_noise_1d(offsetCounter) * maxAbsOffsetY
	
	camera.offset = Vector2(offsetX, offsetY)

func processCamera(delta: float, cam: Camera2D) -> void:
	var speedZoom: float = 0.15
	var timeSeconds: float = 3.0 # Начальный зум в первые 2 сек
	var startZoom: float = 1.2
	var startZoomSpeedCurveValue: float = 2.0
	
	cameraCounter += delta
	
	var zoomCounter: float = cameraCounter * speedZoom
	
	var scaleZoom: float
	
	if zoomCounter >= timeSeconds * speedZoom:
		# zoom process
		var maxExtraScale: float = 0.04

		scaleZoom = startZoom + sin(zoomCounter - timeSeconds * speedZoom) * maxExtraScale
		
		cam.zoom = Vector2(scaleZoom, scaleZoom)
	else:
		scaleZoom = lerp(1.0, startZoom, (zoomCounter / (timeSeconds * speedZoom)) ** startZoomSpeedCurveValue)
		
		cam.zoom = Vector2(scaleZoom, scaleZoom)
		
	_processCameraScale(scaleZoom, cam)

# Exit Button

## Отвечает за корректное отображение состояний кнопки (для обработки подтверждения выхода)
func processExitButton(button: Button, counter: int, defaultText: String, confirmText: String) -> void:
	if counter != 0:
		button.text = confirmText
	else:
		button.text = defaultText
		
var energyCounter: float = 0.0

# Light

var noise: FastNoiseLite = FastNoiseLite.new()

## Мигание света
func processLightGroup(delta: float, lights: Array[PointLight2D], emissions: Array[TextureRect], lightRatio: float) -> void:
	var speedEn: float = 30.0
	var minEn: float = 2.0
	var maxExtraEn: float = 10.0
	
	energyCounter += delta * speedEn
	
	var noiseValue: float = abs(noise.get_noise_1d(energyCounter))
	
	for emission in emissions:
		if emission and emission.material is ShaderMaterial:
			emission.material.set_shader_parameter("emissionSila", 1.2 * noiseValue)
	
	var enVal: float = (minEn + noiseValue * maxExtraEn) * lightRatio
	
	for light in lights:
		if light:
			light.energy = enVal
			
# boss scaling

var bossCounter: float = 0.0

func processBoss(delta: float, boss: Node2D) -> void:
	var speedDe: float = 0.75
	var baseScale: float = 3.4
	var maxExtraScale: float = 0.025
	
	bossCounter += delta * speedDe
	
	var scaleVal: float = baseScale + sin(bossCounter) * maxExtraScale
	
	boss.scale = Vector2(scaleVal, scaleVal)
