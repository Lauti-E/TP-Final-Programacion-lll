extends CharacterBody2D

# Variables generales del asteroide.
@export var velCaida: float = 0.0
@export var danColision: int = 0

func _ready():
	# Agrega el asteroide al grupo.
	add_to_group("Asteroide")

func _physics_process(_delta):
	# Establecer la velocidad en Y.
	velocity = Vector2(0, velCaida)
	
	# Moverlo.
	move_and_slide()
	
	# Obtener el alto de la ventana.
	var altoPantalla = get_viewport_rect().size.y
	
	# Eliminar el asteroide si sale de la ventana.
	if global_position.y > altoPantalla + 100:
		queue_free()

func _on_area_2d_body_entered(body):
	# Comprobar si el cuerpo que entró fue el Jugador.
	if body.is_in_group("Player"):
		
		# Aplicar daño al jugador si colisiona.
		if body.has_method("RecibirDan"):
			body.RecibirDan(danColision)
		
		# Lo aturde por 2 segundos.
		if body.has_method("Aturdir"):
			body.Aturdir(2.0)
		
		# Eliminar el asteroide.
		queue_free()
