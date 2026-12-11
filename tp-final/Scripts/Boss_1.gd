extends Boss

# Referencia a las escenas.
@export var escenaProyectil: PackedScene

# Variables para la velocidad del boss.
@export var velLateral: float = 0.0

# Variables relacionadas a los poderes/habilidades y disparos del boss.
@export var tiempoDisparos: float = 0.0
@export var cantidadDisparos: int = 0
@export var velocidadProyectil: float = 0.0
@export var danioProyectil: int = 0

# Variables relacionadas con la Fase 2 del boss.
@export var multiVel: float = 0.0
@export var multiProy: float = 0.0
@export var multiCad: float = 0.0

var ataques = []

# Variables generales.
var dir: int = 1

# Variables para el cambio repentino de dirección.
@export_range(0, 100) var probCambioDir := 40
var cambio := false

func _ready():
	super() # Ejecuta el ready del padre.
	$Boss1.play("idle") # Ejecuta la animación idle.
	sprite = $Boss1 # Asignar el sprite correcto.
	
	# Se agregan habilidades y disparos al array.
	ataques.append(Callable(self, "Disparar"))
	ataques.append(Callable(self, "Rafaga"))

func _physics_process(_delta):
	super(_delta) # Ejecuta el physics_process del padre.
	
	if !entrando:
		# Movimiento lateral.
		velocity.x = velLateral * dir
		velocity.y = 0

		# Tamaño de la ventana.
		var tamVentana = get_viewport_rect().size
		var centro = tamVentana.x / 2

		if global_position.x <= 30:
			dir = 1
		elif global_position.x >= tamVentana.x -30:
			dir = -1

		# Probabilidad de cambiar de dirección al pasar por el centro.
		if fase2:
			if abs(global_position.x - centro) < 20 and !cambio:
				if randi_range(1, 100) <= probCambioDir:
					dir *= -1
				
				cambio = true

			if abs(global_position.x - centro) > 40:
				cambio = false

# Iniciar el temporizador de disparo.
func InicioCombate():
	$"Timer Disparo".start()

func RecibirDanio(cantidad: int, daEnergia: bool = false):
	# Evitar recibir daño mientras el jefde está entrando.
	if entrando:
		return

	vidaActual -= cantidad
	barraBoss.value = vidaActual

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

# Hace que el sprite brille para demostrar que recibió daño.
func FlashLoop():
	$Boss1.modulate = Color(2,2,2)
	
	await get_tree().create_timer(0.05).timeout
	
	$Boss1.modulate = Color(1,1,1)

# Dispara un proyectil.
func Disparar():
	# Crea una instancia de la escena del proyectil.
	var proyectil = escenaProyectil.instantiate()
	
	# Configurar la velocidad y daño del proyectil.
	proyectil.velProyectil = velocidadProyectil
	proyectil.danio = danioProyectil
	
	# Agrega el proyectil a la escena actual.
	get_tree().current_scene.add_child(proyectil)
	
	# Coloca el proyectil en el punto de disparo asignado.
	proyectil.global_position = $"Punto Disparo".global_position
	
	# Si el jugador existe, disparar el proyectil a su posición.
	if jugador != null:
		proyectil.ApuntarA(jugador.global_position)

func Rafaga():
	for i in cantidadDisparos:
		Disparar()
		if i != cantidadDisparos - 1:
			await get_tree().create_timer(tiempoDisparos).timeout

# Selecciona aleatoriamente una de las habilidades del array.
func ElegirAtaque():
	if ataques.is_empty():
		return
	
	var indice = randi_range(0, ataques.size() - 1)
	
	ataques[indice].call()

func _on_timer_disparo_timeout():
	ElegirAtaque()

func _on_area_deteccion_body_entered(body):
	# Detectar al jugador si colisiona, al colisionar, empujarlo.
	if body.is_in_group("Player"):
		var direccion = (body.global_position - global_position).normalized()
		
		body.Empujar(direccion, fuerzaEmpuje)
		body.RecibirDan(danColision)

func Fase2():
	fase2 = true
	
	# Aumentar la velocidad de movimiento lateral.
	velLateral *= multiVel
	
	# Aumentar la velocidad de los proyectiles.
	velocidadProyectil *= multiProy
	
	# Reduce el tiempo entre disparos.
	$"Timer Disparo".wait_time *= multiCad
