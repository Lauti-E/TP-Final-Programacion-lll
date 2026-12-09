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
	if entrando:
		velocity = Vector2(0, velEntrada)

		if global_position.y >= posCombateY:
			velocity = Vector2.ZERO

			entrando = false
			barraBoss.visible = true
			InicioCombate()
	move_and_slide()

func InicioCombate():
	pass

func RecibirDanio(cantidad: int, daEnergia: bool = false):
	if entrando:
		return

	vidaActual -= cantidad
	barraBoss.value = vidaActual

	HitFlash()

	if vidaActual <= (vidaMax / 2.0) and !fase2:
		Fase2()

	if vidaActual <= 0:
		barraBoss.visible = false
		Morir(daEnergia)

func Morir(_daEnergia: bool = false):
	if escenaExplosion != null:
		var explosion = escenaExplosion.instantiate()

		explosion.global_position = global_position

		get_tree().current_scene.add_child(explosion)
	
	var gameManager: GameManager = get_tree().get_first_node_in_group("GameManager")
	gameManager.Victoria()
	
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
		
		body.Empujar(direccion, fuerzaEmpuje)

func Fase2():
	pass
