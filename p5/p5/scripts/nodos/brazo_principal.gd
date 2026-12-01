
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Node3D

@export var activar := "mover_brazo_principal"
@export var rotation_speed := 60.0

var activa := false

func _process(delta):
	
	if Input.is_action_just_pressed(activar):
		
		# Si pulsamos la acción definida en "activar",
		# cambiamos el estado de rotación (encender/apagar).
		activa = !activa

	if activa:
		
		# Si la rotación está activada,
		# aumentamos la rotación en el eje Y.
		# Convertimos grados a radianes porque Godot usa radianes internamente.
		rotation.y += deg_to_rad(rotation_speed * delta)
