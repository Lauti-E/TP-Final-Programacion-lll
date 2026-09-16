extends Area2D

@onready var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")

# Variables generales del área de spawn.
@export var velocidad: float = 0.0
@export var cantCarriles: int = 0

# Variables para los enemigos.
@export var escenaEnemigo: PackedScene
@export var escenaEnemigoDisparador: PackedScene
@export var cantEnemigos: int = 0

# Referencia al FeedbackEnemigos.
var feedbackEnemigo

# Variables de spawn.
@export_range(0, 100) var probDisparador: int = 0

func _process(delta):
	position.y += velocidad * delta

func _on_body_entered(body):
	if body.is_in_group("Player"):
		
		call_deferred("GenerarEnemigos")
		
		call_deferred("queue_free")

func GenerarEnemigos():
	gameManager = get_tree().get_first_node_in_group("GameManager")
	feedbackEnemigo = get_tree().get_first_node_in_group("FeedbackEnemigo")

	print("Area Spawn - carriles: ", cantCarriles)

	feedbackEnemigo.RecibirCarriles(cantCarriles)
	
	if escenaEnemigo == null:
		return
	
	var tamVentana = get_viewport_rect().size
	
	# Obtener el ancho de pantalla y del carril.
	var anchoPantalla = tamVentana.x
	var anchoCarril = anchoPantalla / cantCarriles
	
	var carrilesDisponibles = []
	for i in cantCarriles:
		carrilesDisponibles.append(i)
	
	var generarDisparador = randi_range(1, 100) <= gameManager.nivelActivo.probDisparadorActual
	var indiceDisparador = randi() % cantEnemigos
	
	for i in cantEnemigos:
		# Obtener enemigo de su escena.
		var enemigo
		
		if generarDisparador and i == indiceDisparador:
			enemigo = escenaEnemigoDisparador.instantiate()
		else:
			enemigo = escenaEnemigo.instantiate()
		
		# Crear la cantidad de carriles definidos.
		var indice = randi() % carrilesDisponibles.size()
		var carril = carrilesDisponibles[indice]

		# Asignarle el carril al enemigo.
		enemigo.carril = carril
		
		# Definir la posición de los spawns (X, Y).
		var spawnX = (carril * anchoCarril) + (anchoCarril / 2)
		var spawnY = -20
		
		# Generar al enemigo en esa posición.
		enemigo.global_position = Vector2(spawnX, spawnY)
		
		carrilesDisponibles.remove_at(indice)
		
		get_tree().current_scene.add_child(enemigo)
