extends Area2D

# Tipos de PowerUp.
enum TipoPowerUp {
	VelocidadAtaque,
	AumentoDanio
}

# Referencia al sprite del PowerUp.
@onready var sprite: Sprite2D = $Sprite2D

# Texturas correspondientes a cada PowerUp.
@export var texturaVelocidadAtq: Texture2D
@export var texturaDanio: Texture2D

# Tipi y duración del PowerUp.
@export var tipo: TipoPowerUp
@export var duracion: float = 0.0

# Velocidad en la que cae en Y.
@export var velCaida: float = 0.0

func _ready():
	# Agregar el PowerUp al grupo.
	add_to_group("PowerUp")
	
	# Asignar la textura según el tipo del PowerUp.
	match tipo:
		TipoPowerUp.VelocidadAtaque:
			sprite.texture = texturaVelocidadAtq
		TipoPowerUp.AumentoDanio:
			sprite.texture = texturaDanio

func _process(delta):
	# Mover el PowerUp hacia abajo.
	position.y += velCaida * delta

# Obtener el alto de la ventana.
	var altoPantalla = get_viewport_rect().size.y

# Eliminar el PowerUp si sale de la ventana.
	if global_position.y > altoPantalla:
		queue_free()

func _on_body_entered(body):
	# Comprobar si el cuerpo que colisionó fue el del jugador.
	if body.is_in_group("Player"):
		# Aplicar el efecto del PowerUp recibido.
		body.RecibirPowerUp(tipo, duracion)
		
		# Reproducir el sonido al recoger un PowerUp.
		AudioManager.ReproducirSonido(AudioManager.sonidoPowerUp)
		
		# Eliminar el PowerUp.
		queue_free()
