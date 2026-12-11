extends Node2D

# Escena del PowerUp.
@export var escenaPowerUp: PackedScene

# Referencia al GameManager.
@onready var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")

# Cargar el script que contiene los PowerUp.
const Power_Up = preload("res://Scripts/Power_Up.gd")

# Variables relacionadas a la generación de los PowerUp.
@export var tiempoEntreIntentos: float = 0.0

func _ready():
	# Obtener la referencia al GameManager.
	gameManager = get_tree().get_first_node_in_group("GameManager")
	
	# Mantener un ciclo de intentos para generar PowerUps.
	while true:
		# Esperar el tiempo asignado entre tiempos.s
		await get_tree().create_timer(tiempoEntreIntentos, false).timeout

		IntentarGenerarPowerUp()

func IntentarGenerarPowerUp():
	# Comprobar que haya una escena de PowerUp asignada.
	if escenaPowerUp == null:
		return
	
	# Evitar generar otro PowerUp si ya existe uno en pantalla.
	if get_tree().get_nodes_in_group("PowerUp").size() > 0:
		return
	
	# Comprobar aleatoriamente si se genera un PowerUp según el nivel actual.
	if randf() < gameManager.nivelActivo.probPowerUpActual:
			# Obtener el ancho de la ventana.
			var anchoVentana = get_viewport_rect().size.x
			var margen = 20
			
			# Calcular una posición aleatoria.
			var randomX = randf_range(margen, anchoVentana - margen)
			var posPowerUp = Vector2(randomX, -20)
			
			# Crear una instancia del PowerUp.
			var powerUp = escenaPowerUp.instantiate()
			
			# Asignar el tipo de PowerUp según el nivel actual.
			if gameManager.nivelActual == 1:
				powerUp.tipo = Power_Up.TipoPowerUp.VelocidadAtaque
			elif gameManager.nivelActual == 2 or 3:
				# Seleccionar aleatoriamente uno de los tipos disponibles.
				powerUp.tipo = randi_range(0, 1)
			
			# Establecer la posición y agregar el PowerUp a la escena.
			powerUp.global_position = posPowerUp
			get_tree().current_scene.add_child(powerUp)
