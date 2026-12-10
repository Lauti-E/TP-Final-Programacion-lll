extends Node

# Reproductores que se encargan de reproducir la música y el sonido.
var reproductorMusica: AudioStreamPlayer
var reproductorSonido: AudioStreamPlayer

# Valores de la música y sonido.
var volMusica: float = 100.0
var volSonido: float = 100.0

# Carga anticipada de las pistas de música.
var musicaMenu = preload("res://Audio/Musica Menu.mp3")
var musicaNivel1 = preload("res://Audio/Musica Nivel 1.mp3")
var musicaNivel2 = preload("res://Audio/Musica Nivel 2.mp3")
var musicaNivel3 = preload("res://Audio/Musica Nivel 3.mp3")

# Carga anticipada de las pistas de sonido.
var sonidoPowerUp = preload("res://Audio/Sonido PowerUp.mp3")
var sonidoCuracion = preload("res://Audio/Sonido Curacion.mp3")
var sonidoBoton = preload("res://Audio/Sonido Click.mp3")

func _ready():
	# Crear un reproductor de audio.
	reproductorMusica = AudioStreamPlayer.new()
	reproductorSonido = AudioStreamPlayer.new()
	
	# Asignar los reproductores a la música y sonido.
	reproductorMusica.bus = "Musica"
	reproductorSonido.bus = "Sonido"
	
	# Agregar el reproductor como hijo del nodo.
	add_child(reproductorMusica)
	add_child(reproductorSonido)
	
	# Al terminar la pista, se llama a RepetirMusica.
	reproductorMusica.finished.connect(RepertirMusica)

func ReproducirMusica(pista: AudioStream):
	# Evitar reiniciar la música si ya se está reproduciendo.
	if reproductorMusica.stream == pista and reproductorMusica.playing:
		return
	
	# Asignar la nueva pista y reproducirla.
	reproductorMusica.stream = pista
	reproductorMusica.play()

func ReproducirSonido(sonido: AudioStream):
	 # Asignar el sonido y reproducirlo.
	reproductorSonido.stream = sonido
	reproductorSonido.play()

# Volver a repetir la música.
func RepertirMusica():
	reproductorMusica.play()

func CambiarVolumenMusica(valor):
	# Guardar el volumen recibido.
	volMusica = valor
	
	# Convertir el porcentaje a decibelios.
	var volumen = linear_to_db(valor / 100)
	
	# Aplcar el volumen al bus de música.
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musica"), volumen)

func CambiarVolumenSonido(valor):
	# Guardar el volumen recibido.
	volSonido = valor
	
	# Convertir el porcentaje a decibelios.
	var volumen = linear_to_db(valor / 100)
	
	# Aplicar el volumen al bus de sonido.
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sonido"), volumen)
