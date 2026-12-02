extends Node2D

const BATERIAS_NECESARIAS: int = 3

var activaciones: int = 0
var baterias: int = 0
var terminado: bool = false
var cuerpos_encima: int = 0
var puerta_abierta: bool = false

func _ready() -> void:
	# las cinco baterias usan la misma funcion para recogerse
	for bateria: Area2D in [$BateriaA, $BateriaB, $BateriaC, $BateriaD, $BateriaE]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()

func _on_sensor_body_entered(_cuerpo: Node2D) -> void:
	# alguien (jugador o dron) se ha subido al sensor
	cuerpos_encima += 1
	_actualizar_puerta()

func _on_sensor_body_exited(_cuerpo: Node2D) -> void:
	# alguien se ha bajado del sensor
	cuerpos_encima -= 1
	_actualizar_puerta()

func _actualizar_puerta() -> void:
	# abierta solo si hay alguien encima y el jugador lleva tres baterias
	var debe_abrirse: bool = cuerpos_encima > 0 and baterias >= BATERIAS_NECESARIAS
	if debe_abrirse and not puerta_abierta:
		puerta_abierta = true
		activaciones += 1
		$Puerta/Forma.set_deferred("disabled", true)
		$Puerta.hide()
		$Estado.text = "La puerta está abierta."
	elif not debe_abrirse and puerta_abierta:
		puerta_abierta = false
		# si el jugador esta debajo de la puerta al cerrarse, lo aplasta
		if not terminado and _jugador_en_puerta():
			_aplastar_jugador()
		$Puerta/Forma.set_deferred("disabled", false)
		$Puerta.show()
		if not terminado:
			$Estado.text = "La puerta se ha cerrado."
	elif cuerpos_encima > 0 and baterias < BATERIAS_NECESARIAS:
		$Estado.text = "Necesitas %d baterías para abrir (llevas %d)." % [BATERIAS_NECESARIAS, baterias]
	_actualizar_marcador()

func _recoger_bateria(_cuerpo: Node2D, bateria: Area2D) -> void:
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_puerta()

func _on_salida_body_entered(_cuerpo: Node2D) -> void:
	if terminado:
		return
	if baterias < BATERIAS_NECESARIAS:
		$Estado.text = "Te faltan baterías. Recógelas y vuelve a entrar."
		return
	terminado = true
	$Estado.text = "Entrega completada. Pulsa R para repetir."

func _actualizar_marcador() -> void:
	$Marcador.text = "Baterías %d/5     ·     Activaciones %d" % [baterias, activaciones]

func _jugador_en_puerta() -> bool:
	# choque de rectangulos: mitad del jugador (14) + mitad de la puerta (10 y 48)
	var distancia: Vector2 = $Jugador.position - $Puerta.position
	return absf(distancia.x) < 24.0 and absf(distancia.y) < 62.0

func _aplastar_jugador() -> void:
	terminado = true
	var pos: Vector2 = $Jugador.position
	# quitamos al jugador: ni se ve, ni se mueve, ni choca
	$Jugador.hide()
	$Jugador.set_physics_process(false)
	$Jugador/Forma.set_deferred("disabled", true)

	# charco que crece debajo de la puerta
	var charco := Polygon2D.new()
	charco.color = Color(0.55, 0.02, 0.05, 1)
	charco.polygon = _forma_mancha(30.0, 14)
	charco.position = pos
	charco.scale = Vector2(0.1, 0.1)
	add_child(charco)
	move_child(charco, $Puerta.get_index())
	var crecer := create_tween()
	crecer.tween_property(charco, "scale", Vector2(1.6, 1.1), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# gotas que salen disparadas en todas direcciones
	for i in 14:
		var gota := Polygon2D.new()
		gota.color = Color(0.75, 0.05, 0.08, 1)
		gota.polygon = _forma_mancha(randf_range(3.0, 7.0), 8)
		gota.position = pos
		add_child(gota)
		var destino: Vector2 = pos + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 90.0)
		var salpicar := create_tween()
		salpicar.tween_property(gota, "position", destino, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	$Estado.text = "¡La puerta te ha aplastado! Pulsa R para repetir."

func _forma_mancha(radio: float, puntos: int) -> PackedVector2Array:
	# circulo con el radio un poco aleatorio en cada punto para que parezca una mancha
	var forma := PackedVector2Array()
	for i in puntos:
		var angulo: float = TAU * i / puntos
		forma.append(Vector2.from_angle(angulo) * radio * randf_range(0.7, 1.2))
	return forma
