
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Node3D

# Acción del teclado/botón que activará o detendrá el movimiento
@export var tecla_disparo := "mover_base"

# Velocidad con la que avanzará el objeto
@export var velocidad := 1.0

# Distancia máxima hacia la derecha (límite)
@export var limite_derecha := 2

# Distancia máxima hacia la izquierda (límite)
@export var limite_izquierda := -2

# Indica si el objeto está moviéndose o no
var en_movimiento := false

# Dirección del desplazamiento: 1 = derecha, -1 = izquierda
var sentido := 1.0

func _process(delta):

	# Cuando se pulsa la acción, se alterna entre mover y detener
	if Input.is_action_just_pressed(tecla_disparo):
		en_movimiento = !en_movimiento

	# Si estamos en modo "movimiento", ejecutar el desplazamiento
	if en_movimiento:

		# Si hemos llegado al límite derecho, invertimos dirección
		if position.x == limite_derecha:
			sentido = -1.0

		# Si hemos llegado al límite izquierdo, invertimos dirección
		if position.x == limite_izquierda:
			sentido = 1.0

		# Aplicar movimiento en el eje X global
		position.x += velocidad * sentido * delta

		# Asegurar que nunca se salga del rango permitido
		position.x = clamp(position.x, limite_izquierda, limite_derecha)
