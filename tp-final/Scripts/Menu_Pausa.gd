extends Control

@onready var sliderMusica: HSlider = $PanelAudio/SliderMusica
@onready var sliderSonido: HSlider = $PanelAudio/SliderSonido

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	sliderMusica.value = AudioManager.volMusica
	sliderSonido.value = AudioManager.volSonido

func _on_reanudar_pressed():
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().get_first_node_in_group("GameManager").EnPausa()

func _on_salir_pressed():
	AudioManager.ReproducirSonido(AudioManager.sonidoBoton)
	get_tree().quit()

func _on_slider_musica_value_changed(valor):
	AudioManager.CambiarVolumenMusica(valor)

func _on_slider_sonido_value_changed(valor):
	AudioManager.CambiarVolumenSonido(valor)
