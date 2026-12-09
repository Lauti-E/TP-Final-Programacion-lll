extends Node2D
class_name GameManager

# Referencias.
@onready var nodoNivelActual = $"../NivelActual"
@onready var menuPausa = $"../CanvasPausa"
@onready var pantallaFinal = $"../UI/PantallaFinal"
@onready var mensajeFinal: Label = pantallaFinal.get_node("MensajeFinal")

var partidaTerminada: bool = false
static var nivelReintentar: int = 1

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
	add_to_group("GameManager")
	
	AudioManager.ReproducirMusica(AudioManager.musicaNivel1)
	
	nivelActivo = nodoNivelActual.get_child(0)
	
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
	
	process_mode = Node.PROCESS_MODE_ALWAYS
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
	if Input.is_action_just_pressed("ui_cancel") and partidaTerminada == false:
		EnPausa()

func GenerarBoss():
	if bossGenerado:
		return
	
	var escenaBossActual = escenaBoss[nivelActual - 1]
	
	var boss = escenaBossActual.instantiate()
	
	var tamVentana = get_viewport_rect().size
	
	boss.global_position = Vector2(tamVentana.x / 2, -100)

	get_tree().current_scene.add_child(boss)

	bossGenerado = true

func EnPausa():
	if get_tree().paused:
		get_tree().paused = false
		menuPausa.visible = false
	else:
		get_tree().paused = true
		menuPausa.visible = true

func Derrota():
	partidaTerminada = true
	pantallaFinal.visible = true
	
	var botonReintentar: Button = pantallaFinal.get_node("BotonReintentar")
	botonReintentar.visible = true
	
	var botonSigLvl: Button = pantallaFinal.get_node("BotonSigLvl")
	botonSigLvl.visible = false
	
	mensajeFinal.self_modulate = Color(1, 0, 0)
	mensajeFinal.text = "DERROTA"
	get_tree().paused = true

func Victoria():
	partidaTerminada = true
	pantallaFinal.visible = true
	
	var jugador: Jugador = get_tree().get_first_node_in_group("Player")
	jugador.set_physics_process(false)
	jugador.set_process(false)
	
	var botonReintentar: Button = pantallaFinal.get_node("BotonReintentar")
	botonReintentar.visible = false
	
	var botonSigLvl: Button = pantallaFinal.get_node("BotonSigLvl")
	botonSigLvl.visible = nivelActual != 3
	
	var botonSalir: Button = pantallaFinal.get_node("BotonSalir")
	botonSalir.visible = nivelActual == 3
	
	mensajeFinal.self_modulate = Color(0, 1, 0)
	mensajeFinal.text = "VICTORIA"

func Reintentar():
	get_tree().paused = false
	
	nivelReintentar = nivelActual
	distancia = 0
	
	get_tree().reload_current_scene()

func SiguienteNivel():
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
	
	var tween2 = create_tween()
	tween2.tween_property(transicion, "modulate:a", 0.0, 3.0)
	
	var jugador: Jugador = get_tree().get_first_node_in_group("Player")
	jugador.global_position = Vector2(88, 166)
	jugador.set_physics_process(true)
	jugador.set_process(true)
	
	jugador.vidaActual = jugador.vidaMax
	jugador.energiaActual = 0
	jugador.danioActual = jugador.danioBase
	
	jugador.barraVida.value = jugador.vidaActual
	jugador.barraEnergia.value = jugador.energiaActual

func Salir():
	get_tree().quit()

func _on_boton_salir_pressed():
	Salir()
