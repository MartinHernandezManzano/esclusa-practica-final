extends Node2D

const BATERIAS_NECESARIAS: int = 3

var activaciones: int = 0
var baterias: int = 0
var terminado: bool = false

func _ready() -> void:
	# las cinco baterias usan la misma funcion para recogerse
	for bateria: Area2D in [$BateriaA, $BateriaB, $BateriaC, $BateriaD, $BateriaE]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()

func _on_sensor_body_entered(cuerpo: Node2D) -> void:
	# si la puerta ya se abrio, no se vuelve a contar
	if activaciones > 0:
		return
	# regla nueva: sin tres baterias la puerta no se abre
	if baterias < BATERIAS_NECESARIAS:
		$Estado.text = "Necesitas %d baterías para abrir (llevas %d). Sal y vuelve a entrar." % [BATERIAS_NECESARIAS, baterias]
		return
	activaciones += 1
	$Puerta/Forma.set_deferred("disabled", true)
	$Puerta.hide()
	$Estado.text = "%s ha activado el sensor." % cuerpo.name
	_actualizar_marcador()

func _recoger_bateria(_cuerpo: Node2D, bateria: Area2D) -> void:
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_marcador()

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
