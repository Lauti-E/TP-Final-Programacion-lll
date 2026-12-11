extends Node2D

# Escena del corazón.
@export var escenaCorazon: PackedScene

# Referencia al GameManager.
var gameManager

# Variables generales relacionadas a la generación de los corazones.
@export var tiempoEntreIntentos: float = 0.0
@export var probGenerarCorazon: float = 0.0
@export var distanciaMinEnemigo: float = 0.0

func _ready():
	# Obtener la referencia al GameManager.
	gameManager = get_tree().get_first_node_in_group("GameManager")
	
	# Mantener un ciclo de intentos para generar corazones.
	while true:
		# Esperar el tiempo configurado antes de cada intento.
		await get_tree().create_timer(tiempoEntreIntentos, false).timeout

		IntentarGenerarCorazon()

func IntentarGenerarCorazon():
	# Comprobar que haya una escena de corazón asignada.
	if escenaCorazon == null:
		return
	
	# Limitar la cantidad de corazones en pantalla.
	if get_tree().get_nodes_in_group("Corazon").size() >= 2:
		return
	
	# Evitar generar corazones durante los primeros 2000 puntos de distancia.
	if gameManager.distancia < 2000:
		return
		
		# Comprobar aleatoriamente si se genera un corazón.
	if randf() < probGenerarCorazon:
		
		# Obtener el ancho de la ventana.
		var anchoVentana = get_viewport_rect().size.x
		var margen = 20
		
		# Calcular una posición horizontal aleatoria.
		var randomX = randf_range(margen, anchoVentana - margen)
		var posCorazon = Vector2(randomX, -20)
		
		# Evitar generar el corazón demasiado cerca de un enemigo.
		if DetectarEnemigo(posCorazon):
			return
		
		# Crear y agregar el corazón a la escena.
		var corazon = escenaCorazon.instantiate()
		corazon.global_position = posCorazon
		get_tree().current_scene.add_child(corazon)

func DetectarEnemigo(posicion: Vector2):
	# Recorrer todos los enemigos.
	for enemigo in get_tree().get_nodes_in_group("Enemigo"):
		# Calcular la distancia entre el enemigo y la posición elegida.
		var distancia = enemigo.global_position.distance_to(posicion)
		
		# Comprobar si el eneimgo está demasiado cerca.
		if distancia < distanciaMinEnemigo:
			print(distancia)
			return true
	
	# Indicar que no se encontraron enemigos cerca.
	return false
