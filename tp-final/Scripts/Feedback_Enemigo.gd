extends Control

# Cantidad de carriles y barras de cada uno.
var cantCarriles: int
var cantBarras = []

func RecibirCarriles(cantidad: int):
	# Guardar la cantidad de carriles recibidos.
	cantCarriles = cantidad

# Evitar crear barras si ya existen.
	if cantBarras.size() == cantCarriles:
		return

	# Obtener el tamaño de la ventana.
	var tamVentana = get_viewport_rect().size

	var anchoVentana = tamVentana.x
	var anchoCarril = anchoVentana / cantCarriles
	
	# Crear una barra inferior por cada carril.
	for i in cantCarriles:
		var barraInferior = ColorRect.new()
		barraInferior.color = Color(1, 0, 0, 0)
		barraInferior.size = Vector2(anchoCarril, 5)
		
		# Ubicar la barra en la parte inferior.
		barraInferior.position = Vector2(i * anchoCarril, tamVentana.y - 5)
		
		self.add_child(barraInferior)
		cantBarras.append(barraInferior)

func ActualizarBarra(carril):
	# Esperar un frame para actualizar las posiciones de los enemigos.
	await get_tree().process_frame
	
	var mayorY = 0.0
	
	# Buscar al enemigo que se encuentre más abajo en el carril.
	for enemigo in get_tree().get_nodes_in_group("Enemigo"):
		if "carril" in enemigo:
			if enemigo.carril == carril:
				if enemigo.global_position.y > mayorY:
					mayorY = enemigo.global_position.y
	
	# Si no hay enemigos en el carril, ocultar la barra.
	if mayorY == 0:
		cantBarras[carril].color = Color(1, 0, 0, 0)
		return
	
	# Obtener el tamaño de la ventana.
	var tamVentana = get_viewport_rect().size
	
	# Calcular la intensidad según cercanía del enemigo al borde inferior.
	var intensidad = inverse_lerp(tamVentana.y - 150, tamVentana.y, mayorY)
	
	# Actualizar la transparencia de la barra.
	cantBarras[carril].color = Color(1, 0, 0, intensidad)
