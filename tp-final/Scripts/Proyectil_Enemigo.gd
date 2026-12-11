extends Area2D

@export var textura: Texture2D

# Variables para el proyectil.
@export var rebotaEnBordes: bool = false
var velProyectil: float
var danio: int

var direccion: Vector2 = Vector2.DOWN

func _ready():
	# Asignar la tectura.
	$Sprite2D.texture = textura
	
	# Agregarlo al grupo.
	add_to_group("Proyectil Enemigo")

func _process(delta):
	# Mover el proyectil en la dirección establecida.
	global_position += direccion * velProyectil * delta
	
	# Obtener el ancho de la ventana.
	var anchoVentana = get_viewport_rect().size.x
	
	# Comprobar si el proyectil debe rebotar en los bordes.
	if rebotaEnBordes:
		# Invertir la dirección horizontal al alcanzar el borde derecho.
		if global_position.x >= anchoVentana:
			if direccion.x > 0:
				direccion.x *= -1
		# Invertir la dirección horizontal al alcanzar el borde izquierdo.
		elif global_position.x <= 0:
			if direccion.x < 0:
				direccion.x *= -1

	# Eliminar el proyectil al salir de la ventana.
	if global_position.y > 250:
		queue_free()

func _on_body_entered(body):
	# Comprobar si el  cuerpo que recibió el impacto es el jugador.
	if body.is_in_group("Player"):
		body.RecibirDan(danio)
		queue_free()

# Calcular la dirección del proyectil hacia el objetivo.
func ApuntarA(objetivo: Vector2):
	direccion = (objetivo - global_position).normalized()
