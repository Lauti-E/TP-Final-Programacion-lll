extends CharacterBody2D
class_name Boss

# Referencia a las escenas.
@export var escenaExplosion: PackedScene

# Referencia al jugador.
var jugador: Node2D

# Referencia al sprite del Boss.
var sprite: AnimatedSprite2D

# Llamada a la barra de vida.
@onready var barraBoss = $"../UI/BarraBoss"

# Variables para la vida del boss.
@export var vidaMax: int = 0
var vidaActual: int

# Variables para la velocidad del boss.
@export var velEntrada: float = 0.0

# Posición en combate después de la presentación.
@export var posCombateY: float = 0.0

# Variables generales.
var entrando: bool = true
var fase2: bool = false

@export var danColision: int = 0
@export var fuerzaEmpuje: float = 0.0

func _ready():
	add_to_group("Enemigo")

	# Asignar las variables de vida.
	vidaActual = vidaMax
	barraBoss.max_value = vidaMax
	barraBoss.value = vidaActual

	jugador = get_tree().get_first_node_in_group("Player")

func _physics_process(_delta):
	# Controlar el movimiento inicial del jefe hasta la posición de entrada.
	if entrando:
		velocity = Vector2(0, velEntrada)
		
		# Detener al jefe cuando alcanza la posición.
		if global_position.y >= posCombateY:
			velocity = Vector2.ZERO

			entrando = false
			
			# Mostrar la barra de vida e iniciar el combate.
			barraBoss.visible = true
			InicioCombate()
	move_and_slide()

# Función para iniciar el combate de cada jefe.
func InicioCombate():
	pass

func RecibirDanio(cantidad: int, daEnergia: bool = false):
	# Evitar recibir daño mientras el jefde está entrando.
	if entrando:
		return

	vidaActual -= cantidad
	barraBoss.value = vidaActual

# Mostrar efecto de impacto.
	HitFlash()
	
	# Activar la segunda fase al llegar a la mitad de vida.
	if vidaActual <= (vidaMax / 2.0) and !fase2:
		Fase2()
	
	# Comprobar si el jefe murió.
	if vidaActual <= 0:
		barraBoss.visible = false
		Morir(daEnergia)

func Morir(_daEnergia: bool = false):
	# Mostrar la animación de explosión.
	if escenaExplosion != null:
		var explosion = escenaExplosion.instantiate()

		explosion.global_position = global_position

		get_tree().current_scene.add_child(explosion)
	
	# Notificar al GameManager que el jefe fue derrotado.
	var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")
	gameManager.Victoria()
	
	# Eliminar al jefe.
	queue_free()

# Llama a la función para mostrar cuando se recibe el golpe.
func HitFlash():
	FlashLoop()

func FlashLoop():
	sprite.modulate = Color(2,2,2)
	
	await get_tree().create_timer(0.05).timeout
	
	sprite.modulate = Color(1,1,1)

func _on_area_deteccion_body_entered(body):
	if body.is_in_group("Player"):
		var direccion = (body.global_position - global_position).normalized()
		
		# Calcular la dirección de empuje.
		body.Empujar(direccion, fuerzaEmpuje)

# Cambiar a Fase 2 si el jefe tiene.
func Fase2():
	pass
