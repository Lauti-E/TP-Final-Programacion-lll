extends Area2D

@export var textura: Texture2D

@export var rebotaEnBordes: bool = false
var velProyectil: float
var danio: int

var direccion: Vector2 = Vector2.DOWN

func _ready():
	$Sprite2D.texture = textura
	
	add_to_group("Proyectil Enemigo")

func _process(delta):
	global_position += direccion * velProyectil * delta
	
	var anchoVentana = get_viewport_rect().size.x
	
	if rebotaEnBordes:
		if global_position.x >= anchoVentana:
			if direccion.x > 0:
				direccion.x *= -1
		elif global_position.x <= 0:
			if direccion.x < 0:
				direccion.x *= -1

	# Eliminar el proyectil al salir de la ventana.
	if global_position.y > 250:
		queue_free()


func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.RecibirDan(danio)
		queue_free()

func ApuntarA(objetivo: Vector2):
	direccion = (objetivo - global_position).normalized()
