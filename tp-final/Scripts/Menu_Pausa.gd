extends Control

# Referencias a los controles de volumen de música y sonido.
@onready var sliderMusica: HSlider = $PanelAudio/SliderMusica
@onready var sliderSonido: HSlider = $PanelAudio/SliderSonido

func _ready():
	# Permitir que el menú de pausa funcione mientras el juego está pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Cargar los valores de volumen guardados en AudioManager.
	sliderMusica.value = AudioManager.volMusica
	sliderSonido.value = AudioManager.volSonido

func _on_reanudar_pressed():
	# Reanudar partida y cerrar menú de pausa.
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().get_first_node_in_group("GameManager").EnPausa()

func _on_salir_pressed():
	# Cerrar el juego.
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().quit()

# Actualizar el volumen de la música cuando cambia el slider.
func _on_slider_musica_value_changed(valor):
	AudioManager.CambiarVolumenMusica(valor)

# Actualizar el volumen de los sonidos cuando cambia el slider.
func _on_slider_sonido_value_changed(valor):
	AudioManager.CambiarVolumenSonido(valor)
