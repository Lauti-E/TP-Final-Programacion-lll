extends Area2D

# Variables para la curación y velocidad en Y del corazón.
@export var cantCuracion: int = 0
@export var velCaida: float = 0.0

func _process(delta):
	# Mover el corazón en Y.
	position.y += velCaida * delta
	
	# Obtener el alto de la ventana.
	var altoPantalla = get_viewport_rect().size.y

	# Eliminar el corazón si sale de la ventana.
	if global_position.y > altoPantalla:
		queue_free()

func _on_body_entered(body):
	# Comprobar si el cuerpo que colisionó fue el del jugador.
	if body.is_in_group("Player"):
		# Recuperar la cantidad de vida asignada.
		body.RecuperarVida(cantCuracion)
		
		# Asignar el sonido de curación.
		AudioManager.ReproducirSonido(AudioManager.sonidoCuracion)
		
		# Eliminar el corazón.
		queue_free()
