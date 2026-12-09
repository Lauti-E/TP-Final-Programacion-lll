extends Boss

# Referencias.
@onready var rayoLaser = $"Rayo Laser"
@onready var laserIzq = $"Laser Izquierdo"
@onready var laserDer = $"Laser Derecho"

@onready var cargaLaser = $"Carga Laser"

# Referencias a las áreas y colliders de los lásers.
@onready var areaLaser = $AreaLaser
@onready var colLaser = $AreaLaser/ColisionLaser

@onready var areaLaserIzq = $AreaLaserIzq
@onready var colLaserIzq = $AreaLaserIzq/ColisionLaserIzq
@onready var colReboteIzq = $AreaLaserIzq/ColisionReboteIzq

@onready var areaLaserDer = $AreaLaserDer
@onready var colLaserDer = $AreaLaserDer/ColisionLaserDer
@onready var colReboteDer = $AreaLaserDer/ColisionReboteDer

# Variables del láser.
@export var danLaser: int = 0
var dirLaser: Vector2
var cargandoLaser: bool = false

# Variables para la habilidad de los láser.
@export var probAtaqueMultiple: float = 0.0
var ataqueMultiple: bool = false

# Variables para detectar los rebotes.
var reboteIzq: bool = false
var reboteDer: bool = false

# Variables para la fase 2.
@export var multiTeletransporte: float = 0.0
@export var multiCad: float = 0.0

func _ready():
	super() # Ejecuta el ready del padre.
	$Boss3.play("idle") # Ejecuta la animación idle.
	sprite = $Boss3 # Asignar el sprite correcto.
	
	# Mostrar o no los láser.
	rayoLaser.visible = false
	laserIzq.visible = false
	laserDer.visible = false
	
	# Dibujar el círculo.
	DibujarCirculo()
	
	# Propiedades de la carga láser.
	cargaLaser.scale = Vector2.ZERO
	cargaLaser.visible = false
	
	colLaser.set_deferred("disabled", true)
	colLaserIzq.disabled = true
	colLaserDer.disabled = true

func _process(_delta):
	if cargandoLaser:
		dirLaser = (jugador.global_position + Vector2(0, -15) - global_position).normalized()
		
		if ataqueMultiple:
			var dirIzq = dirLaser.rotated(deg_to_rad(-30))
			var dirDer = dirLaser.rotated(deg_to_rad(30))
			
			DibujarLaser(rayoLaser, dirLaser)
			DibujarLaser(laserIzq, dirIzq, "izq")
			DibujarLaser(laserDer, dirDer, "der")
		else:
			ActualizarLaser()

func Teletransportar():
	# Obtener los tamaños de la ventana.
	var tamVentana = get_viewport_rect().size
	
	# Mover el Boss a una nueva posición en X.
	var nuevaX = randi_range(20, tamVentana.x - 20)
	
	global_position.x = nuevaX

func InicioCombate():
	# Desactivar las colisiones al desaparecer.
	$CollisionPolygon2D.set_deferred("disabled", true)
	$AreaDeteccion/CollisionPolygon2D.set_deferred("disabled", true)
	
	# Llamada a las funciones respetando los await.
	await Desaparecer()
	Teletransportar()
	await Aparecer()
	$"Timer Teletransporte".start()
	
	# Activar las colisiones al aparecer.
	$CollisionPolygon2D.set_deferred("disabled", false)
	$AreaDeteccion/CollisionPolygon2D.set_deferred("disabled", false)
	
	$"Timer Laser".start()

func Desaparecer():
	# Crear un tween para desaparecer el sprite.
	var tween = create_tween()
	tween.tween_property($Boss3, "modulate:a", 0.0, 0.5)
	await tween.finished

func Aparecer():
	# Crear un tween para aparecer el sprite.
	var tween = create_tween()
	tween.tween_property($Boss3, "modulate:a", 1.0, 0.5)
	await tween.finished

func DispararLaser():
	$"Timer Teletransporte".stop()
	$"Timer Laser".stop()
	
	cargandoLaser = true
	rayoLaser.visible = false
	
	# Configuración del láser.
	rayoLaser.default_color = Color(1, 0, 0, 0.3)
	rayoLaser.modulate.a = 0.2
	rayoLaser.visible = true
	
	# Configuración de la carga.
	cargaLaser.visible = true
	cargaLaser.scale = Vector2.ZERO
	
	# Tween de la carga.
	var tweenCarga = create_tween()
	tweenCarga.tween_property(cargaLaser, "scale", Vector2.ONE, 0.8)
	await get_tree().create_timer(0.6).timeout
	cargandoLaser = false
	await tweenCarga.finished
	
	cargaLaser.visible = false
	
	# Configuración del láser.
	rayoLaser.modulate.a = 1.0
	rayoLaser.default_color = Color(1, 0, 0, 1)
	
	ActualizarLaser()
	ActualizarColisionLaser(colLaser, rayoLaser)
	
	colLaser.set_deferred("disabled", false)
	
	rayoLaser.visible = true
	
	# Mostrar el láser por x cantidad de tiempo, simulando un disparo.
	await get_tree().create_timer(0.5).timeout
	rayoLaser.visible = false
	colLaser.set_deferred("disabled", true)
	$"Timer Teletransporte".start()
	#$"Timer Laser".start()

func DispararLaserMultiple():
	$"Timer Teletransporte".stop()
	$"Timer Laser".stop()
	
	cargandoLaser = true
	ataqueMultiple = true
	reboteIzq = false
	reboteDer = false
	
	rayoLaser.visible = false
	laserIzq.visible = false
	laserDer.visible = false
	
	# Configuración de los láser.
	ConfigurarRayos(0.1)
	
	rayoLaser.visible = true
	laserIzq.visible = true
	laserDer.visible = true
	
	cargaLaser.visible = true
	cargaLaser.scale = Vector2.ZERO
	
	var tweenCarga = create_tween()
	tweenCarga.tween_property(cargaLaser, "scale", Vector2.ONE, 0.8)
	
	await get_tree().create_timer(0.5).timeout
	
	cargandoLaser = false
	ataqueMultiple = false
	
	await tweenCarga.finished
	
	cargaLaser.visible = false
	
	ConfigurarRayos(1.0)
	
	ActualizarColisionLaser(colLaser, rayoLaser)
	ActualizarColisionLaser(colLaserIzq, laserIzq, colReboteIzq)
	ActualizarColisionLaser(colLaserDer, laserDer, colReboteDer)
	
	ActivarColisionesRayos(true)
	
	rayoLaser.visible = true
	laserIzq.visible = true
	laserDer.visible = true
	
	await get_tree().create_timer(0.5).timeout
	
	rayoLaser.visible = false
	laserIzq.visible = false
	laserDer.visible = false
	
	ActivarColisionesRayos(false)
	
	$"Timer Teletransporte".start()
	#$"Timer Laser".start()

func ActualizarLaser():
	var puntoFinal = global_position + dirLaser * 300
	# Actualizar la posición del láser desde el boss hasta la posición del jugador.
	rayoLaser.set_point_position(0, Vector2(0, 5))
	rayoLaser.set_point_position(1, rayoLaser.to_local(puntoFinal))

func ActualizarColisionLaser(col: CollisionShape2D, rayo: Line2D, colRebote: CollisionShape2D = null):
	# Primer tramo del punto 0 al 1.
	var inicio = rayo.to_global(rayo.get_point_position(0))
	var impacto = rayo.to_global(rayo.get_point_position(1))
	
	# Configurar la primer colisión.
	col.global_position = (inicio + impacto) / 2
	col.global_rotation = (impacto - inicio).angle()
	col.shape.size = Vector2(inicio.distance_to(impacto), rayo.width)
	
	# Segundo tramo del punto 1 al 2.
	if colRebote != null:
		var final = rayo.to_global(rayo.get_point_position(2))
		
		# Configurar la colisión después del rebote.
		colRebote.global_position = (impacto + final) / 2
		colRebote.global_rotation = (final - impacto).angle()
		colRebote.shape.size = Vector2(impacto.distance_to(final), rayo.width)

func DibujarLaser(rayo: Line2D, dir: Vector2, lateral: String = ""):
	# Calcular el punto inicial del rayo en coordenadas globales.
	var inicio = rayo.to_global(Vector2(0, 5))
	
	# Calcular donde terminaría el rayo si recorre los 300 píxeles sin rebotar.
	var puntoFinal = global_position + dir * 300
	
	# (Origen del rayo).
	rayo.set_point_position(0, Vector2(0, 5))
	
	# Comprobar si el rayo es uno de los laterales.
	# Si no es ninguno, es el central.
	if lateral != "":
		
		# Consulatamos si el rayo rebotó durante el ataque.
		var yaReboto = reboteIzq if lateral == "izq" else reboteDer
		
		# Si ya rebotó, ignorar.
		if yaReboto:
			return
		
		# Determinar que borde lateral tiene que alcanzar según dirección.
		# Izquierda: El borde es 0.
		# Derecha: El borde es el ancho de la ventana.
		var borde = 0.0 if dir.x < 0 else get_viewport_rect().size.x
		
		# Evitar dividir por 0 si el rayo no tiene dirección horizontal.
		if abs(dir.x) > 0.001:
			# Calcular cuanta distancia debe recorrer para llegar al borde.
			var distancia = (borde - inicio.x) / dir.x
			
			# Comprobar que el borde esté dentro de los 300 píxeles.
			if distancia >= 0 and distancia <= 300:
				
				# Calcular el punto donde el rayo toca el borde.
				var impacto = inicio + dir * distancia
				
				# Calcular el recorrido pendiente después del impacto.
				var restante = 300 - distancia
				
				# Invertir el componente horizontal de la dirección.
				var dirRebote = Vector2(-dir.x, dir.y)
				
				# Calcular el punto final después del rebote.
				puntoFinal = impacto + dirRebote * restante
				
				# Posicionar el segundo punto donde impacta.
				rayo.set_point_position(1, rayo.to_local(impacto))
				
				# Posicionar el tercer punto al final del recorrido.
				rayo.set_point_position(2, rayo.to_local(puntoFinal))
				
				# Marcar que el rayo ya rebotó.
				if lateral == "izq":
					reboteIzq = true
				else:
					reboteDer = true
				
				# Mostrar el rayo.
				rayo.visible = true
				return
		
		# Si no alcanzó el borde, no dibujar el rebote.
		rayo.set_point_position(1, rayo.to_local(puntoFinal))
		rayo.set_point_position(2, rayo.to_local(puntoFinal))
	else:
		# Si es el rayo normal, dibujar su recorrido normal.
		rayo.set_point_position(1, rayo.to_local(puntoFinal))
	
	# Mostrar el rayo.
	rayo.visible = true

func DibujarCirculo():
	var radio = 3.0 # Tamaño del círculo.
	var cantPuntos = 32 # Cantidad de puntos a dibujar.
	var puntos = PackedVector2Array()
	
	for i in range(cantPuntos):
		var ang = TAU * i / cantPuntos # TAU: Representa una vuelta completa (360°)
		var punto = Vector2(cos(ang), sin(ang)) * radio # Calcular la posición de cada punto.
		puntos.append(punto)
	
	cargaLaser.polygon = puntos

func ConfigurarRayos(alpha: float):
	for rayo in [rayoLaser, laserIzq, laserDer]:
		rayo.default_color = Color(1, 0, 0, alpha)
		rayo.modulate.a = 1.0

func ActivarColisionesRayos(activar: bool):
	colLaser.set_deferred("disabled", !activar)
	
	# Colisiones del rayo izquierdo.
	colLaserIzq.set_deferred("disabled", !activar)
	colReboteIzq.set_deferred("disabled", !activar)
	
	# Colisiones del rayo derecho.
	colLaserDer.set_deferred("disabled", !activar)
	colReboteDer.set_deferred("disabled", !activar)

func _on_timer_teletransporte_timeout():
	# Desactivar las colisiones al desaparecer.
	$CollisionPolygon2D.set_deferred("disabled", true)
	$AreaDeteccion/CollisionPolygon2D.set_deferred("disabled", true)
	
	$"Timer Laser".stop()
	
	# Llamada a las funciones respetando los await.
	await Desaparecer()
	Teletransportar()
	await Aparecer()
	
	# Activar las colisiones al aparecer.
	$CollisionPolygon2D.set_deferred("disabled", false)
	$AreaDeteccion/CollisionPolygon2D.set_deferred("disabled", false)
	
	$"Timer Laser".start()

func _on_area_deteccion_body_entered(body):
	# Detectar al jugador si colisiona, al colisionar, empujarlo.
	if body.is_in_group("Player"):
		var direccion = (body.global_position - global_position).normalized()
		
		body.Empujar(direccion, fuerzaEmpuje)
		body.RecibirDan(danColision)

func _on_timer_laser_timeout():
	if randf() <= probAtaqueMultiple:
		DispararLaserMultiple()
	else:
		DispararLaser()

func _on_area_laser_body_entered(body):
	if body.is_in_group("Player"):
		body.RecibirDan(danLaser)

func Fase2():
	fase2 = true
	
	$"Timer Teletransporte".wait_time *= multiTeletransporte
	$"Timer Laser".wait_time *= multiCad
