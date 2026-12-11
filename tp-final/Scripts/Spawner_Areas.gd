extends Node2D

# Referencia al GameManager.
@onready var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")

# Escena del área.
@export var escenaArea: PackedScene

func _ready():
	# Obtener la referencia al GameManager.
	gameManager = get_tree().get_first_node_in_group("GameManager")
	
	# Iniciar el ciclo de generación.
	SpawnLoop()

func SpawnLoop():
	# Mantener la generación de áreas siempre.
	while true:
	
		# Generar un área si el GameManager existe y el jefe no está activo.
		if gameManager != null and !gameManager.eventoBossActivo:
			SpawnearArea()
		
		# Esperar un tiempo aleatorio según la configuración del nivel.
		await get_tree().create_timer(randf_range(gameManager.nivelActivo.tiempoAreaMin, gameManager.nivelActivo.tiempoAreaMax), false).timeout

func SpawnearArea():
	if escenaArea == null:
		return
	
	var area = escenaArea.instantiate()
	
	# Posición arriba de la pantalla.
	var tamVentana = get_viewport_rect().size
	
	# Posición centrada en X.
	var spawnX = tamVentana.x / 2
	var spawnY = -50
	
	area.global_position = Vector2(spawnX, spawnY)
	
	# Ajustar el tamaño del área.
	var shape = area.get_node("CollisionShape2D").shape
	
	shape.size.x = tamVentana.x
	shape.size.y = 20
	
	get_tree().current_scene.add_child.call_deferred(area)
