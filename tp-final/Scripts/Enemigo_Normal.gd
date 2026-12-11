extends Enemigo

func _ready():
	super()
	# Iniciar la animación "Idle".
	$Nave.play("idle")
	
	# Agregar el enemigo al grupo.
	add_to_group("Enemigo")
