extends Node

@onready var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")
@onready var espacioLayer: ParallaxLayer = %EspacioLayer
@onready var planetaLejanoLayer: ParallaxLayer = %PlanetaLejano
@onready var planetaCercanoLayer: ParallaxLayer = %PlanetaCercano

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
	planetaLejanoLayer.motion_offset.y += 0.2 * delta
	planetaCercanoLayer.motion_offset.y += 0.5 * delta

func ConfigurarNivel():
	# Según la distancia, ajustar la probabilidad de generar disparadores y asteroides.
	if gameManager.distancia >= 6000:
		tiempoAsteroideMin = 3.0
		tiempoAsteroideMax = 5.0

		tiempoAreaMin = 4.0
		tiempoAreaMax = 7.0

		probDisparadorActual = 15
		probDrenadorActual = 10
		probPowerUpActual = 0.8
	elif gameManager.distancia >= 4000:
		generarAsteroide = true

		tiempoAsteroideMin = 5.0
		tiempoAsteroideMax = 7.0

		tiempoAreaMin = 4.0
		tiempoAreaMax = 8.0

		probDisparadorActual = 15
		probDrenadorActual = 10
		probPowerUpActual = 0.6
	elif gameManager.distancia >= 2000:
		tiempoAreaMin = 5.0
		tiempoAreaMax = 8.0

		probDisparadorActual = 10
		probDrenadorActual = 5
		probPowerUpActual = 0.4
	elif gameManager.distancia <= 2000:
		probDisparadorActual = 5
		probDrenadorActual = 0
		probPowerUpActual = 0.2
