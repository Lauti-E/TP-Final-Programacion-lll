extends Node

@onready var gameManager: GameManager = $"../../GameManager"
@onready var espacioLayer: ParallaxLayer = %EspacioLayer
@onready var estrellasLejanasLayer: ParallaxLayer = %EstrellasLejanasLayer
@onready var estrellasCercanasLayer: ParallaxLayer = %EstrellasCercanasLayer

# Variables para las probabilidades de aparición.
@export var probDisparadorActual: int = 0
@export var probDrenadorActual: int = 0
@export var probPowerUpActual: float = 0.0

# Variables para controlar la generación de los asteroides.
var generarAsteroide: bool = false
var tiempoAsteroideMin: float = 5.0
var tiempoAsteroideMax: float = 10.0

# Variables para controlar la generación de las areas de spawn.
var tiempoAreaMin: float = 4.0
var tiempoAreaMax: float = 10.0

func _process(delta):
	espacioLayer.motion_offset.y += 2 * delta
	estrellasLejanasLayer.motion_offset.y += 5 * delta
	estrellasCercanasLayer.motion_offset.y += 20 * delta

func ConfigurarNivel():
	# Según la distancia, ajustar la probabilidad de generar disparadores y asteroides.
	if gameManager.distancia >= 6000:
		tiempoAsteroideMin = 3.0
		tiempoAsteroideMax = 6.0

		tiempoAreaMin = 3.0
		tiempoAreaMax = 6.0

		probDisparadorActual = 40
		probDrenadorActual = 0
		probPowerUpActual = 0.5
	elif gameManager.distancia >= 4000:
		generarAsteroide = true

		tiempoAsteroideMin = 4.0
		tiempoAsteroideMax = 8.0

		tiempoAreaMin = 4.0
		tiempoAreaMax = 6.0

		probDisparadorActual = 30
		probDrenadorActual = 0
		probPowerUpActual = 0.3
	elif gameManager.distancia >= 2000:
		tiempoAreaMin = 4.0
		tiempoAreaMax = 8.0

		probDisparadorActual = 20
		probDrenadorActual = 0
		probPowerUpActual = 0.2
	elif gameManager.distancia <= 2000:
		probPowerUpActual = 0.0
