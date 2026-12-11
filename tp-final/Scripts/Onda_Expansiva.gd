extends Area2D

# Variables generales de la onda.
@export var escalaFinal: float = 0.0
@export var duracion: float = 0.0
@export var dan: int = 0

func _ready():
	# Establecer el tamaño inicial de la onda.
	scale = Vector2.ONE * 0.1
	
	# Crear un tween para controlar las animaciones.
	var crecimiento = create_tween()
	crecimiento.set_parallel(true)
	
	# Aumentar el tamaño de la onda hasta alcanzar la escala final.
	crecimiento.tween_property(self, "scale", Vector2.ONE * escalaFinal, duracion)
	
	# Reduce la transparencia del sprite hasta desaparecer.
	crecimiento.tween_property($Sprite2D, "modulate:a", 0.0, duracion)
	
	# Esperar que terminen ambas animaciones.
	await crecimiento.finished
	
	# Eliminar la onda de la escena.
	queue_free()

func _on_body_entered(body):
	# Aplicar daño si el cuerpo tiene el método correspondiente.
	if body.has_method("RecibirDanio"):
		body.RecibirDanio(dan, false)
