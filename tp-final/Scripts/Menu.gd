extends Control

# Referencias a los controles de volumen de música y sonido.
@onready var sliderMusica: HSlider = $PanelAudio/SliderMusica
@onready var sliderSonido: HSlider = $PanelAudio/SliderSonido

func _ready():
	# Mostrar el mouse.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Reproducir la música del menú.
	AudioManager.ReproducirMusica(AudioManager.musicaMenu)
	
	# Cargar los valores de volumen guardados en AudioManager.
	sliderMusica.value = AudioManager.volMusica
	sliderSonido.value = AudioManager.volSonido

func Jugar():
	# Comenzar el juego.
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().change_scene_to_file("res://Escenas/Game.tscn")

func Controles():
	# Abrir controles.
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().change_scene_to_file("res://Escenas/Controles.tscn")

func Salir():
	# Cerrar el juego.
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().quit()

# Actualizar el volumen de la música cuando cambia el slider.
func _on_slider_musica_value_changed(valor):
	AudioManager.CambiarVolumenMusica(valor)

# Actualizar el volumen de los sonidos cuando cambia el slider.
func _on_slider_sonido_value_changed(valor):
	AudioManager.CambiarVolumenSonido(valor)
