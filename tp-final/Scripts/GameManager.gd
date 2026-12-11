extends Node2D
class_name GameManager

# Referencias.
@onready var nodoNivelActual = $"../NivelActual"
@onready var menuPausa = $"../CanvasPausa"
@onready var pantallaFinal = $"../UI/PantallaFinal"
@onready var mensajeFinal: Label = pantallaFinal.get_node("MensajeFinal")

var partidaTerminada: bool = false
static var nivelReintentar: int = 1
static var reinicioPorReintento: bool = false

# Variables relacionadas al nivel.
@export var escenaNivel2: PackedScene
@export var escenaNivel3: PackedScene
@export var velNivel: float = 0.0
@export var nivelActual: int = 0
var nivelActivo

# Variable distancia para la generación del nivel.
@export var distancia: float = 0.0

# Variables relacionadas al boss.
@export var escenaBoss: Array[PackedScene]

# Condiciones del boss.
var eventoBossActivo: bool = false
var bossGenerado: bool = false

func _ready():
	# Agregar al grupo GameManager.
	add_to_group("GameManager")
	
	# Ocultar el mouse.
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	
	# Comprobar si el nivel se reinicia por un reintento.
	if reinicioPorReintento:
		nivelActual = nivelReintentar
		reinicioPorReintento = false
	
	# Reproduce la música correspondiente al nivel actual.
	match nivelActual:
		1:
			AudioManager.ReproducirMusica(AudioManager.musicaNivel1)
		2:
			AudioManager.ReproducirMusica(AudioManager.musicaNivel2)
		3:
			AudioManager.ReproducirMusica(AudioManager.musicaNivel3)
	
	# Obtener el nivel que está dentro del contenedor.
	nivelActivo = nodoNivelActual.get_child(0)
	
	# Comprobar si debe reemplazar el nivel inicial por otro.
	if nivelActual == 2:
		nodoNivelActual.get_child(0).queue_free()
		var nuevoNivel = escenaNivel2.instantiate()
		nodoNivelActual.add_child(nuevoNivel)
		nivelActivo = nuevoNivel
	elif nivelActual == 3:
		nodoNivelActual.get_child(0).queue_free()
		var nuevoNivel = escenaNivel3.instantiate()
		nodoNivelActual.add_child(nuevoNivel)
		nivelActivo = nuevoNivel
	
	# Premitir que el GameManager siga funcionando durante la pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Ocultar el menú de pausa al iniciar.
	menuPausa.visible = false

func _process(delta):
	# Aumentar la distancia del nivel constantemente, menos cuando esté en pausa.
	if distancia <= 10000 and !get_tree().paused:
		distancia += velNivel * delta
	
	nivelActivo.ConfigurarNivel()
	
	# Activar el evento del boss cuando se alcance cierta distancia.
	if distancia >= 10000 and !eventoBossActivo:
		eventoBossActivo = true
		GenerarBoss()

func _physics_process(_delta):
	# Abrir o cerrar el menú de pausa al presionar Escape.
	if Input.is_action_just_pressed("ui_cancel") and partidaTerminada == false:
		EnPausa()

func GenerarBoss():
	# Evitar generar más de un jefe.
	if bossGenerado:
		return
	
	# Seleccionar la escena del jefe según el nivel actual.
	var escenaBossActual = escenaBoss[nivelActual - 1]
	
	# Crear una instancia del jefe.
	var boss = escenaBossActual.instantiate()
	
	# Obtener el tamaño de la ventana.
	var tamVentana = get_viewport_rect().size
	
	# Ubicar al jefe en el centro fuera de la ventana.
	boss.global_position = Vector2(tamVentana.x / 2, -100)
	
	# Agregar el jefe a la escena.
	get_tree().current_scene.add_child(boss)
	
	# Indicar que el jefe fue generado.
	bossGenerado = true

func EnPausa():
	# Comprobar si el juego está pausado.
	if get_tree().paused:
		# Reanudar el juego y ocultar el menú.
		get_tree().paused = false
		menuPausa.visible = false
		
		# Ocultar el mouse.
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		# Pausxar el juego y mostrar el menú.
		get_tree().paused = true
		menuPausa.visible = true
		
		# Mostrar el mouse.
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)

func Derrota():
	# Mostrar el mouse.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Indicar que la partida terminó.
	partidaTerminada = true
	
	# Mostrar la pantalla final.
	pantallaFinal.visible = true
	
	# Mostrar el botón de reintentar.
	var botonReintentar: Button = pantallaFinal.get_node("BotonReintentar")
	botonReintentar.visible = true
	
	# Ocultar el botón para avanzar el nivel.
	var botonSigLvl: Button = pantallaFinal.get_node("BotonSigLvl")
	botonSigLvl.visible = false
	
	# Mostrar el botón para salir.
	var botonSalir: Button = pantallaFinal.get_node("BotonSalir")
	botonSalir.visible = true
	
	# Configurar el mensaje de derrota en color rojo.
	mensajeFinal.self_modulate = Color(1, 0, 0)
	mensajeFinal.text = "DERROTA"
	
	# Pausar el juego.
	get_tree().paused = true

func Victoria():
	# Mostrar el mouse.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Indicar que la partida terminó.
	partidaTerminada = true
	
	# Mostrar la pantalla final.
	pantallaFinal.visible = true
	
	# Detener el procesamiento del jugador.
	var jugador: Jugador = get_tree().get_first_node_in_group("Player")
	jugador.set_physics_process(false)
	jugador.set_process(false)
	
	# Ocultar el botón de reintentar.
	var botonReintentar: Button = pantallaFinal.get_node("BotonReintentar")
	botonReintentar.visible = false
	
	# Mostrar el botón de siguiente nivel menos en el último.
	var botonSigLvl: Button = pantallaFinal.get_node("BotonSigLvl")
	botonSigLvl.visible = nivelActual != 3
	
	# Mostrar el botón de salir únicamente en el último nivel.
	var botonSalir: Button = pantallaFinal.get_node("BotonSalir")
	botonSalir.visible = nivelActual == 3
	
	# Configurar el mensaje de victoria en color verde.
	mensajeFinal.self_modulate = Color(0, 1, 0)
	mensajeFinal.text = "VICTORIA"

func Reintentar():
	# Despausar el juego antes de reiniciar la escena.
	get_tree().paused = false
	
	# Guardar el nivel que se debe volver a cargar.
	nivelReintentar = nivelActual
	reinicioPorReintento = true
	
	# Reiniciar la distancia.
	distancia = 0
	
	# Recargar la escena actual.
	get_tree().reload_current_scene()

func SiguienteNivel():
	# Si el nivel actual es el 3, mostrar victoria.
	if nivelActual == 3:
		Victoria()
		return
	
	# Configuración de la "transición" de nivel.
	var transicion = $"../UI/TransicionNivel"
	transicion.visible = true
	transicion.modulate.a = 0
	
	var tween = create_tween()
	tween.tween_property(transicion, "modulate:a", 1.0, 2.0)
	
	await tween.finished
	
	# Eliminar los recolectables en pantalla al avanzar de nivel.
	for corazon in get_tree().get_nodes_in_group("Corazon"):
		corazon.queue_free()
	for powerUp in get_tree().get_nodes_in_group("PowerUp"):
		powerUp.queue_free()
		
	# Eliminar los enemigos y asteroides en pantalla al avanzar de nivel.
	for enemigo in get_tree().get_nodes_in_group("Enemigo"):
		enemigo.queue_free()
	for asteroide in get_tree().get_nodes_in_group("Asteroide"):
		asteroide.queue_free()
	for proyectil in get_tree().get_nodes_in_group("Proyectil Enemigo"):
		proyectil.queue_free()
	
	# Reiniciamos los valores.
	nivelActual += 1
	distancia = 0
	
	eventoBossActivo = false
	bossGenerado = false
	pantallaFinal.visible = false
	partidaTerminada = false
	
	# Configuración de niveles.
	nodoNivelActual.get_child(0).queue_free()
	
	# Cambiar el nivel actual.
	var nuevoNivel
	
	# Comprobar el nivel a cargar y reproducir su música.
	if nivelActual == 2:
		AudioManager.ReproducirMusica(AudioManager.musicaNivel2)
		nuevoNivel = escenaNivel2.instantiate()
		nodoNivelActual.add_child(nuevoNivel)
		nivelActivo = nuevoNivel
	elif nivelActual == 3:
		AudioManager.ReproducirMusica(AudioManager.musicaNivel3)
		nuevoNivel = escenaNivel3.instantiate()
		nodoNivelActual.add_child(nuevoNivel)
		nivelActivo = nuevoNivel
	
	# Crear una transición de pantalla.
	var tween2 = create_tween()
	tween2.tween_property(transicion, "modulate:a", 0.0, 3.0)
	
	 # Obtener al jugador y devolverlo a la posición inicial.
	var jugador: Jugador = get_tree().get_first_node_in_group("Player")
	jugador.global_position = Vector2(88, 166)
	
	# Reactivar el procesamiento del jugador.
	jugador.set_physics_process(true)
	jugador.set_process(true)
	
	# Restaurar los valores iniciales del jugador.
	jugador.vidaActual = jugador.vidaMax
	jugador.energiaActual = 0
	jugador.danioActual = jugador.danioBase
	
	# Actualizar las barras de vida y energía.
	jugador.barraVida.value = jugador.vidaActual
	jugador.barraEnergia.value = jugador.energiaActual

func Salir():
	# Cerrar el juego.
	get_tree().quit()

func _on_boton_salir_pressed():
	# Ejecutar la función para salir del juego.
	Salir()
