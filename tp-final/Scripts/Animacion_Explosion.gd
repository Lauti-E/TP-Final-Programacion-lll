extends Node2D

func _ready():
	# Obtener los frames de la animación.
	var frames = $Explosion.sprite_frames
	
	# Configurar las dos animaciones 
	frames.set_animation_loop("Flash", false)
	frames.set_animation_loop("Explosion", false)
	
	# Iniciar la animación "Flash".
	$Explosion.play("Flash")

func _on_explosion_animation_finished() -> void:
	# Cuando termina "Flash" reproducir "Explosion".
	if $Explosion.animation == "Flash":
		$Explosion.play("Explosion")
		
		# Cuando termina "Explosion", eliminar el nodo.
	elif $Explosion.animation == "Explosion":
		queue_free()
