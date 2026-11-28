
extends Node2D

@onready var viewport: SubViewport = $SubViewport
@onready var perspectiveMesh: MeshInstance2D = $wrap/perspectiveMesh

@onready var main: Brain = get_parent()
@onready var cardManager: CardManager = main.get_node("cardManager")

@onready var field: VBoxContainer = $SubViewport/field
@onready var dRowComp: HBoxContainer = field.get_node("deathsRow")
@onready var pRowComp: HBoxContainer = field.get_node("playersRow")

@onready var cardDefault: Button = main.get_node("def/card").duplicate()
@onready var highlightBlockDefault: Button = main.get_node("def/highlightBlock").duplicate()

@onready var button: Button = $wrap

var width: float = 1050.0
var height: float = 410.0
var upperWidth: float = 910.0 # Высота верхней row в perspectiveMesh, при "наклоне"

var distanceToSideIfMeshIsSquare: float = (width - upperWidth) / 2.0

var meshRows: int = 64

func _ready() -> void:
	self.hide()
	self.modulate.a = 0.0
	
	setupPolygon()

	button.size = Vector2(width, height)
	
var tableCardsVisabilityTween: Tween

func setTableCardsVisability(state: bool) -> void:
	if tableCardsVisabilityTween and tableCardsVisabilityTween.is_running(): tableCardsVisabilityTween.kill()
	
	tableCardsVisabilityTween = main.createSmoothTween(true)
	
	if state:
		self.show()
		tableCardsVisabilityTween.tween_property(self, "modulate:a", 1.0, 0.8)
	else:
		tableCardsVisabilityTween.tween_property(self, "modulate:a", 0.0, 0.8)
		
		tableCardsVisabilityTween.chain().tween_callback(func(): self.hide())

var preloadTableRequestSended: bool = false

func _process(_delta: float) -> void:
	if main.getGameType() != "game":
		return
		
	if not preloadTableRequestSended:
		preloadTableRequestSended = true
		
		cardManager.requestUpd()

func setupPolygon() -> void:
	var vertexes = PackedVector2Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var indexes: PackedInt32Array = PackedInt32Array()
	
	for rowIdx in range(meshRows + 1): # строк больше чем промежутков на 1
		var progress: float = float(rowIdx) / meshRows
		
		var leftVertexX = lerp(distanceToSideIfMeshIsSquare, 0.0, progress)
		var rightVertexX = lerp(width - distanceToSideIfMeshIsSquare, width, progress)
		var vertexY: float = progress * height
		
		vertexes.append(Vector2(leftVertexX, vertexY))
		vertexes.append(Vector2(rightVertexX, vertexY))
		
		uvs.append(Vector2(0.0, progress))
		uvs.append(Vector2(1.0, progress))
		
	var trianglesInMeshGridsRow: int = 2
	
	for rowIdx in range(meshRows): # в промежутка по 2 треугольника
		var vertex1: int = rowIdx * trianglesInMeshGridsRow
		var vertex2: int = vertex1 + 1
		var vertex3: int = vertex2 + 1
		var vertex4: int = vertex3 + 1
		
		# v1 v2
		# v3 v4
		
		# v1 v2 v3
		# v2 v4 v3
		
		indexes.append_array([vertex1, vertex2, vertex3, vertex2, vertex4, vertex3])

	var meshSettings: Array = []
	meshSettings.resize(Mesh.ARRAY_MAX)

	meshSettings[Mesh.ARRAY_VERTEX] = vertexes
	meshSettings[Mesh.ARRAY_TEX_UV] = uvs
	meshSettings[Mesh.ARRAY_INDEX] = indexes

	var mesh: ArrayMesh = ArrayMesh.new()

	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, meshSettings)

	perspectiveMesh.mesh = mesh
	perspectiveMesh.texture = viewport.get_texture()

	perspectiveMesh.show()

## Сигнал от cardManager для ререндера текстуры, на perpectiveMesh, тк карточное поле обновилось
func stepCompleted(dRow: Array, pRow: Array) -> void:
	cardManager.renderRow(dRow, dRowComp, "table", cardDefault, highlightBlockDefault)
	cardManager.renderRow(pRow, pRowComp, "table", cardDefault, highlightBlockDefault)

func _on_wrap_pressed() -> void:
	cardManager.setCardsVisability(true)
	
	main.setCardsOpenState(true)
