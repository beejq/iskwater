extends CanvasLayer

@export var player: CharacterBody2D
@export var tileMap: TileMap

@onready var sub_viewport = $SubViewportContainer/SubViewport
@onready var miniMapCamera = $SubViewportContainer/SubViewport/Camera2D

var miniMapPlayer

func _ready():
	#miniMapPlayer = player.duplicate()
	
	sub_viewport.add_child(tileMap.duplicate())
	sub_viewport.add_child(miniMapPlayer)

	miniMapCamera.make_current()

func _process(delta):
	miniMapCamera.position = player.position
