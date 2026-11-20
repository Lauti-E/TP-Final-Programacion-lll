extends Enemigo

# Variables para el consumo de energía al jugador.
@export var consumoEnergia: int = 5

var enRango: bool = false

func _ready():
	super()
	
	$Nave.play("idle")
	add_to_group("Enemigo")

func _on_area_detector_jug_body_entered(body):
	if body.is_in_group("Player"):
		enRango = true
		$"Tiempo Consumo".start()

func _on_area_detector_jug_body_exited(body):
	if body.is_in_group("Player"):
		enRango = false
		$"Tiempo Consumo".stop()

func _on_tiempo_consumo_timeout():
	if enRango:
		jugador.PerderEnergia(consumoEnergia)
