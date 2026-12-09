extends Node

var reproductorMusica: AudioStreamPlayer

var volMusica: float = 100.0
var volSonido: float = 100.0

var musicaMenu = preload("res://Audio/Musica Menu.mp3")
var musicaNivel1 = preload("res://Audio/Musica Nivel 1.mp3")
var musicaNivel2 = preload("res://Audio/Musica Nivel 2.mp3")
var musicaNivel3 = preload("res://Audio/Musica Nivel 3.mp3")

func _ready():
	reproductorMusica = AudioStreamPlayer.new()
	reproductorMusica.bus = "Musica"
	add_child(reproductorMusica)
	
	reproductorMusica.finished.connect(RepertirMusica)

func ReproducirMusica(pista: AudioStream):
	if reproductorMusica.stream == pista and reproductorMusica.playing:
		return
	
	reproductorMusica.stream = pista
	reproductorMusica.play()

func RepertirMusica():
	reproductorMusica.play()

func CambiarVolumenMusica(valor):
	volMusica = valor
	var volumen = linear_to_db(valor / 100)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musica"), volumen)

func CambiarVolumenSonido(valor):
	volSonido = valor
	var volumen = linear_to_db(valor / 100)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sonido"), volumen)
