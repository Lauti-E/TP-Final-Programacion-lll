extends Enemigo

# Escena del proyectil.
@export var escenaProyectil: PackedScene

# Configuración de velocidad y proyectil.
@export var velocidadProyectil: float = 0.0
@export var danioProyectil: int = 0

func _ready():
	super()
	
	# Iniciar animación "Idle".
	$Nave.play("idle")
	
	# Agregar al enemigo al grupo.
	add_to_group("Enemigo")

func Disparo():
	# Crear una instancia del proyectil.
	var proyectil = escenaProyectil.instantiate()
	
	# Configurar la velocidad y daño del proyectil.
	proyectil.velProyectil = velocidadProyectil
	proyectil.danio = danioProyectil
	
	# Agregar el proyectil a la escena.
	get_tree().current_scene.add_child(proyectil)
	
	# Establecer la posición inicial del proyectil.
	proyectil.global_position = $"Punto Disparo".global_position
	
	# Apuntar al jugador si existe.
	if jugador != null:
		proyectil.ApuntarA(jugador.global_position)
