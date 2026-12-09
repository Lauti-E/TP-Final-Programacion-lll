extends Boss

# Escena y textura del proyectil.
@export var escenaProyectil: PackedScene
@export var texturaProyectil: Texture2D

# Variables para la velocidad del boss.
@export var velLateral: float = 0.0

# Variables para la embestida.
var embistiendo: bool = false
var regresando: bool = false
@export var velEmbestida: float = 0.0

# Variables para las propiedades del proyectil.
@export var velocidadProyectil: float = 0.0
@export var danioProyectil: float = 0.0

# Contador de los proyectiles.
var proyectilesDisparados: int = 0
var proyectilesMax: int = 10

# Variables generales.
var dir: int = 1
var ataques = []

func _ready():
	super() # Ejecuta el ready del padre.
	$Boss2.play("idle") # Ejecuta la animación idle.
	sprite = $Boss2 # Asignar el sprite correcto.
	
	# Se agregan habilidades y disparos al array.
	ataques.append(Callable(self, "Embestir"))
	ataques.append(Callable(self, "DisparosMultiples"))

func _physics_process(_delta):
	super(_delta) # Ejecuta el physics_process del padre.
	
	# El boss puede moverse y embetir cuando termine su entrada.
	if !entrando:
		# Durante la embestida, avanza hacia abajo hasta alcanzar el punto definido.
		if embistiendo:
			velocity.x = 0
			if global_position.y >= 210:
				# Finaliza la embestida y empieza el regreso.
				embistiendo = false
				regresando = true
				velocity.y = -20
				velocity.x = 0
		# Durante el regreso, el boss sube hasta la posición de combate.
		elif regresando:
			velocity.x = 0
			velocity.y = -80
			if global_position.y <= posCombateY:
				# Finaliza el regreso y programa la siguiente habilidad.
				regresando = false
				velocity.y = 0
				$"Timer Siguiente Ataque".start()
		# Si no está embistiendo ni regresando, se mueve normalmente.
		elif !embistiendo:
			# Movimiento lateral.
			velocity.x = velLateral * dir
			velocity.y = 0
		
			# Tamaño de la ventana.
			var tamVentana = get_viewport_rect().size
			
			# Cambia la dirección al alcanzar el borde izquierdo o derecho.
			if global_position.x <= 30:
				dir = 1
			elif global_position.x >= tamVentana.x -30:
				dir = -1

func InicioCombate():
	# Inicia los temporizadores para elegir el ataque.
	$"Timer Disparo".start()
	$"Timer Siguiente Ataque".start()

# Llama a la función para mostrar cuando se recibe el golpe.
func HitFlash():
	FlashLoop()

# Hace que el sprite brille para demostrar que recibió daño.
func FlashLoop():
	$Boss2.modulate = Color(2,2,2)
	
	await get_tree().create_timer(0.05).timeout
	
	$Boss2.modulate = Color(1,1,1)

# Selecciona aleatoriamente una de las habilidades del array.
func ElegirAtaque():
	if ataques.is_empty():
		return
	
	var indice = randi_range(0, ataques.size() - 1)
	
	# Ejecuta la habilidad en la posición seleccionada.
	ataques[indice].call()

# Genera dos proyectiles en este caso (dependiendo el sprite del boss.)
func Disparar():
	var puntosDisparo = [$PuntoDisparoIzq, $PuntoDisparoDer]
	
	# Recorre los dos puntos de disparo del boss.
	for punto in puntosDisparo:
		# Crea una instancia de la escena del proyectil.
		var proyectil = escenaProyectil.instantiate()
		proyectil.textura = texturaProyectil
		
		# Configurar la velocidad y daño del proyectil.
		proyectil.velProyectil = velocidadProyectil
		proyectil.danio = danioProyectil
		
		# Agrega el proyectil a la escena actual.
		get_tree().current_scene.add_child(proyectil)
		
		# Coloca el proyectil en el punto de disparo asignado.
		proyectil.global_position = punto.global_position
		
		# Si el jugador existe, disparar el proyectil a su posición.
		if jugador != null:
			proyectil.ApuntarA(jugador.global_position)

func DisparosMultiples():
	proyectilesDisparados = 0
	
	# Pausa los disparos normales mientras se ejecuta la habilidad.
	$"Timer Disparo".stop()
	
	# Inicia el temporizador para la habilidad.
	$"Timer Rafaga".start()
	
	# Guarda los puntos de disparo dentro de un array.
	var puntosDisparo = [$PuntoDisparoIzq, $PuntoDisparoDer]
	
	# Crea un proyectil inicial desde cada punto de disparo.
	for punto in puntosDisparo:
		var proyectil = escenaProyectil.instantiate()
		proyectil.textura = texturaProyectil
		
		# Configurar las propiedades del proyectil.
		proyectil.velProyectil = velocidadProyectil
		proyectil.danio = danioProyectil
		proyectil.rebotaEnBordes = true
		
		# Coloca y agrega el proyectil en la escena.
		proyectil.global_position = punto.global_position
		get_tree().current_scene.add_child(proyectil)
		
		# Se disparan los proyectiles en diagonal hacia afuera.
		if punto == $PuntoDisparoIzq:
			proyectil.direccion = Vector2(-1, 1).normalized()
		elif punto == $PuntoDisparoDer:
			proyectil.direccion = Vector2(1, 1).normalized()
		
func Embestir():
	# Pausa los disparos normales mientras se ejecuta la habilidad.
	$"Timer Disparo".stop()
	embistiendo = true
	
	# Establecer la velocidad de la embestida.
	velocity.y = velEmbestida
	
func _on_timer_disparo_timeout():
	Disparar()

func _on_timer_rafaga_timeout():
	# Comprueba si ya se alcanzó el límite de proyectiles.
	if proyectilesDisparados >= proyectilesMax * 2:
		# Detiene la ráfaga y reanuda los disparos normales.
		$"Timer Rafaga".stop()
		$"Timer Disparo".start()
		
		# Se elige la siguiente habilidad con el Timer.
		$"Timer Siguiente Ataque".start()
		return
	
	# Variable para alternar entre el punto izquierdo y derecho.
	var punto
	
	if proyectilesDisparados % 2 == 0:
		punto = $PuntoDisparoIzq
	else:
		punto = $PuntoDisparoDer
	
	# Crea y configura el siguiente proyectil de la ráfaga.
	var proyectil = escenaProyectil.instantiate()
	proyectil.textura = texturaProyectil
	
	proyectil.velProyectil = velocidadProyectil
	proyectil.danio = danioProyectil
	proyectil.rebotaEnBordes = true
	
	# Colocar el proyectil en la escena.
	proyectil.global_position = punto.global_position
	get_tree().current_scene.add_child(proyectil)
	
	# Dispara en diagonal hacia afuera según su lado.
	if punto == $PuntoDisparoIzq:
		proyectil.direccion = Vector2(-1, 1).normalized()
	elif punto == $PuntoDisparoDer:
		proyectil.direccion = Vector2(1, 1).normalized()
	
	# Actualiza la cantidad de proyectiles disparados.
	proyectilesDisparados += 1

# Elegir una habilidad cuando se llega al tiempo de espera.
func _on_timer_siguiente_ataque_timeout():
	ElegirAtaque()

func _on_area_deteccion_body_entered(body):
	# Detectar al jugador si colisiona, al colisionar, empujarlo.
	if body.is_in_group("Player"):
		var direccion = (body.global_position - global_position).normalized()
		
		body.Empujar(direccion, fuerzaEmpuje)
		body.RecibirDan(danColision)
