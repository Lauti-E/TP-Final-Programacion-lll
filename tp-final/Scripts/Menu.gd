extends Control

@onready var sliderMusica: HSlider = $PanelAudio/SliderMusica
@onready var sliderSonido: HSlider = $PanelAudio/SliderSonido

func _ready():
	AudioManager.ReproducirMusica(AudioManager.musicaMenu)
	sliderMusica.value = AudioManager.volMusica
	sliderSonido.value = AudioManager.volSonido

func Jugar():
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().change_scene_to_file("res://Escenas/Game.tscn")

func Controles():
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().change_scene_to_file("res://Escenas/Controles.tscn")

func Salir():
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().quit()

func _on_slider_musica_value_changed(valor):
	AudioManager.CambiarVolumenMusica(valor)

func _on_slider_sonido_value_changed(valor):
	AudioManager.CambiarVolumenSonido(valor)
