extends Polygon2D

@onready var main = get_parent().get_parent()

var bP2 = preload("res://assets/icons/balanceP2.png")
var bP1 = preload("res://assets/icons/balanceP1.png")
var b0 = preload("res://assets/icons/balance0.png")
var bD1 = preload("res://assets/icons/balanceD1.png")
var bD2 = preload("res://assets/icons/balanceD2.png")

var textures = [b0, bP1, bP2, bD2, bD1]

var scale1: float = 12.0
var angle: float =  100 # 152.0
var h: float = 48.0 * scale1
var w: float = 48.0 * scale1

var balanceState: int = 0

func _ready() -> void:
	update_polygon()

func update_polygon() -> void:
	var rad = deg_to_rad(angle)

	var width = w * sin(rad)
	var offsetH = w * cos(rad)
	
	texture = textures[balanceState]

	polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(width, offsetH),
		Vector2(width, offsetH + h),
		Vector2(0, h)
	])
	
	uv = PackedVector2Array([
		Vector2(0, 0),
		Vector2(48, 0),
		Vector2(48, 48),
		Vector2(0, 48)
	])

func _process(_delta: float) -> void:
	#angle = fmod(angle + delta * 12, 360)
	update_polygon()
	#main.toDebugLabel.append("Angle: %s" % [angle])
