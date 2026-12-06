extends Node2D

var activaciones: int = 0
var baterias: int = 0
var terminado: bool = false
var timer
@onready var label: Label = $Label
	

func _ready() -> void:
	for bateria: Area2D in [$BateriaA, $BateriaB]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout) 
	timer.set_wait_time(5) 
	add_child(timer) 
	timer.start() 

func _process(delta: float) -> void:
		label.text = "%.2f" % timer.time_left
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()

func _on_sensor_body_entered(cuerpo: CharacterBody2D) -> void:
	if baterias==2:
		activaciones = 1
		$Puerta/Forma.set_deferred("disabled", true)
		$Puerta.hide()
		$Estado.text = "%s ha activado el sensor." % cuerpo.name
	_actualizar_marcador()
func game_over():
	get_tree().change_scene_to_file("res://control.tscn")
func _recoger_bateria(_cuerpo: Node2D, bateria: Area2D) -> void:
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_marcador()

func _on_salida_body_entered(_cuerpo: Node2D) -> void:
	if terminado:
		return
	if baterias < 2:
		$Estado.text = "Te faltan baterías. Recógelas y vuelve a entrar."
		return
	terminado = true
	$Estado.text = "Entrega completada. Pulsa R para repetir."
	timer.stop()
	

func _actualizar_marcador() -> void:
	$Marcador.text = "Baterías %d/2     ·     Activaciones %d" % [baterias, activaciones]
	





func _on_timer_timeout():
	game_over()
   
