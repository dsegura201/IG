
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends Node3D

@export var tecla_activar := "mover_brazo_secundario"
@export var ritmo := 1.2
@export var inclinacion_max := 7.0

var oscilando := false
var contador := 0.0

func _process(delta: float) -> void:
	
	# Si se pulsa la tecla configurada, se alterna entre mover y parar
	if Input.is_action_just_pressed(tecla_activar):
		oscilando = !oscilando

	# Si el estado es "oscilando", aplicar movimiento de vaivén
	if oscilando:
		
		contador += delta * ritmo

		# Movimiento suave usando una función seno
		rotation_degrees.z = sin(contador) * inclinacion_max
