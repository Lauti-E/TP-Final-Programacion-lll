extends Enemigo

# Variables para el consumo de energía al jugador.
@export var consumoEnergia: int = 5
@onready var rayoEnergia = $RayoEnergia

# Indicador si el jugador está dentro del rango.
var enRango: bool = false

func _ready():
	super()
	
	# Iniciar la animación "Idle".
	$Nave.play("idle")
	
	# Agregar el enemigo al grupo.
	add_to_group("Enemigo")

func _process(_delta):
	# Actualizar la posición del rayo mientras esté en rango.
	if enRango == true:
		ActualizarRayo()

func _on_area_detector_jug_body_entered(body):
	if body.is_in_group("Player"):
		enRango = true
		
		# Mostrar el rayo y comienza el temporizador de consumo.
		rayoEnergia.visible = true
		$"Tiempo Consumo".start()

func _on_area_detector_jug_body_exited(body):
	if body.is_in_group("Player"):
		enRango = false
		
		# Ocultar el rayo y detiene el consumo de energía.
		rayoEnergia.visible = false
		$"Tiempo Consumo".stop()

# Reducir la energía del jugador cuando termina el temporizador.
func _on_tiempo_consumo_timeout():
	if enRango:
		jugador.PerderEnergia(consumoEnergia)

# Acutalizar los puntos del rayo para que siga al jugador.
func ActualizarRayo():
	rayoEnergia.set_point_position(0, Vector2(0, 10))
	rayoEnergia.set_point_position(1, rayoEnergia.to_local(jugador.global_position))
