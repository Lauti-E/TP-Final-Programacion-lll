extends Area2D

# Escena de la onda.
@export var escenaOnda: PackedScene

# Velocidad de desplazamiento.
@export var velocidad: float = 0.0

func _process(delta):
	# Mover el proyectil hacia arriba.
	global_position.y -= velocidad * delta
	
	# Eliminar el proyectil al salir de la ventana.
	if global_position.y < -10:
		queue_free()

func CrearOnda():
	# Comprobar que haya una escena asignada.
	if escenaOnda == null:
		return
	
	# Crear una instancia de la onda.
	var onda = escenaOnda.instantiate()
	onda.global_position = global_position
	
	# Agregar la onda a la escena.
	get_tree().current_scene.add_child(onda)
	
	# Eliminar el proyectil.
	queue_free()

func _on_body_entered(body):
	# Comprobar si impactó contra un enemigo o asteroide.
	if body.is_in_group("Enemigo") or body.is_in_group("Asteroide"):
		# Crear la onda.
		call_deferred("CrearOnda")
