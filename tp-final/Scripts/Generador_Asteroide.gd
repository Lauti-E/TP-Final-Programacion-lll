extends Node2D

# Referencia al GameManager.
@onready var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")

# Escena del asteroide.
@export var escenaAsteroide: PackedScene

# Tiempos mínimos y máximos entre generaciones.
@export var tiempoMin: float = 0.0
@export var tiempoMax: float = 0.0

func _ready():
	# Obtener la referencia al GameManager.
	gameManager = get_tree().get_first_node_in_group("GameManager")
	
	# Iniciar el ciclo de generación de asteroides.
	SpawnLoop()

func SpawnLoop():
	# Mantener la generación de asteroides siempre.
	while true:
		
		# Generar asteroides si el nivel lo permite y el jefe no está activo.
		if gameManager.nivelActivo.generarAsteroide and !gameManager.eventoBossActivo: 
			SpawnearAsteroide()
		
		# Esperar un tiempo aleatorio antes de volver a comprobar.
		await get_tree().create_timer(
			randf_range(
				gameManager.nivelActivo.tiempoAsteroideMin,
				gameManager.nivelActivo.tiempoAsteroideMax
			)
		).timeout
		
func SpawnearAsteroide():
	# Comprobar que haya una escena asignada.
	if escenaAsteroide == null:
		return
	
	# Crear una instancia del asteroide.
	var asteroide = escenaAsteroide.instantiate()
	var ancho = get_viewport_rect().size.x
	var margen = 20
	
	# Calcular posición horizontal aleatoria.
	var randomX = randf_range(margen, ancho - margen)
	
	# Ubicar asterodie encima de la ventana.
	asteroide.global_position = Vector2(randomX, -50)
	
	# Agregar el asteroide a la escena actual.
	get_tree().current_scene.add_child.call_deferred(asteroide)
