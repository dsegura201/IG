
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends Node3D

@export var tecla_activar := "mover_cable"
@export var ritmo := 2.0
@export var desplazamiento_max := 1.0


var oscilando := false
var contador := 0.0

func _process(delta: float) -> void:

	# Alternar movimiento al pulsar la acción configurada
	if Input.is_action_just_pressed(tecla_activar):
		oscilando = !oscilando

	# Si está activado, realizar la oscilación
	if oscilando:
		contador += delta * ritmo
		position.x = sin(contador) * desplazamiento_max
