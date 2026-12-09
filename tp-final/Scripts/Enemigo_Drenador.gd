extends Enemigo

# Variables para el consumo de energía al jugador.
@export var consumoEnergia: int = 5
@onready var rayoEnergia = $RayoEnergia

var enRango: bool = false

func _ready():
	super()
	
	$Nave.play("idle")
	add_to_group("Enemigo")

func _process(_delta):
	if enRango == true:
		ActualizarRayo()

func _on_area_detector_jug_body_entered(body):
	if body.is_in_group("Player"):
		enRango = true
		rayoEnergia.visible = true
		$"Tiempo Consumo".start()

func _on_area_detector_jug_body_exited(body):
	if body.is_in_group("Player"):
		enRango = false
		rayoEnergia.visible = false
		$"Tiempo Consumo".stop()

func _on_tiempo_consumo_timeout():
	if enRango:
		jugador.PerderEnergia(consumoEnergia)

func ActualizarRayo():
	rayoEnergia.set_point_position(0, Vector2(0, 10))
	rayoEnergia.set_point_position(1, rayoEnergia.to_local(jugador.global_position))
