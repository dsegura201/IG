
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Camera3D

@export var activo: bool = false              # ← APAGAR TODO
@export var crear_cubos_activo: bool = false  # ← controla solo la creación

# ------------------------------------------------------------
# CONSTANTES
# ------------------------------------------------------------

# Incremento angular por pulsación de teclado (rotación)
const at := 2.5

# Sensibilidad del ratón al orbitar con botón derecho
const ar := 0.5

# ------------------------------------------------------------
# VARIABLES DE ESTADO
# ------------------------------------------------------------

# Indica si el botón derecho del ratón está pulsado
var bdrp := false

# Distancia de la cámara al centro (zoom)
var dz := 3.0

# Desplazamiento angular acumulado (horizontal y vertical)
var dxy := Vector2(0.0, 0.0)

@onready var ray: RayCast3D = $RayCast3D

# ------------------------------------------------------------
# FUNCIÓN QUE ACTUALIZA LA TRANSFORMACIÓN DE LA CÁMARA
# ------------------------------------------------------------
func _actualiza_transf_vista() -> void:
	
	# Convertimos los ángulos de grados a radianes
	var ahr := ((45.0 + dxy.x) * 2.0 * PI) / 360.0
	var avr := ((30.0 + dxy.y) * 2.0 * PI) / 360.0

	# Traslación de la cámara en el eje Z (zoom)
	var tras := Transform3D().translated(Vector3(0.0, 0.0, dz))

	# Rotación vertical (arriba / abajo)
	var rotx := Transform3D().rotated(Vector3.RIGHT, -avr)

	# Rotación horizontal (izquierda / derecha)
	var roty := Transform3D().rotated(Vector3.UP, ahr)

	# Combinamos rotaciones y traslación para obtener la vista final
	transform = roty * rotx * tras

func _ready() -> void:
	randomize()
	# Coloca la cámara en su posición inicial
	_actualiza_transf_vista()

# ------------------------------------------------------------
# FUNCIÓN DE ENTRADA DE EVENTOS (teclado y ratón)
# ------------------------------------------------------------
func _input(event: InputEvent) -> void:

	# APAGADO DEL SCRIPT
	if not activo:
		return

	var av := true

	# ENTRADA POR TECLADO
	if event is InputEventKey and event.pressed:
		match event.keycode:

			# Rotación vertical
			KEY_UP:
				dxy += Vector2(0, -at)
			KEY_DOWN:
				dxy += Vector2(0, +at)

			# Rotación horizontal
			KEY_RIGHT:
				dxy += Vector2(-at, 0)
			KEY_LEFT:
				dxy += Vector2(at, 0)

			# Zoom alejando la cámara
			KEY_MINUS, KEY_PAGEDOWN, KEY_KP_SUBTRACT:
				dz *= 1.05

			# Zoom acercando la cámara
			KEY_PLUS, KEY_PAGEUP, KEY_KP_ADD:
				dz = max(dz / 1.05, 0.1)

			# Si la tecla no afecta a la cámara
			_:
				av = false

	# ENTRADA POR RATÓN (BOTONES Y RUEDA)
	elif event is InputEventMouseButton:
		match event.button_index:

			# BOTÓN DERECHO: activar modo orbitar
			MOUSE_BUTTON_RIGHT:
				bdrp = event.pressed
				av = false

			# BOTÓN IZQUIERDO: selección y creación
			MOUSE_BUTTON_LEFT:
				if event.pressed:

					# Posición del ratón en pantalla
					var mouse_pos = get_viewport().get_mouse_position()

					# Origen del rayo desde la cámara
					var from = project_ray_origin(mouse_pos)

					# Dirección del rayo hacia la escena
					var to = from + project_ray_normal(mouse_pos) * 1000.0

					# Configuración del RayCast
					ray.global_position = from
					ray.look_at(to)
					ray.target_position = Vector3(0, 0, -1000)
					ray.force_raycast_update()

					# Si el rayo colisiona con algo
					if ray.is_colliding():
						var objeto = ray.get_collider()

						# Si el objeto es el suelo
						if objeto.name == "SueloArea":
							var p := ray.get_collision_point()

							# Crear cubo solo si está activado
							if crear_cubos_activo:
								crear_cubo_en(p)

						# Si se selecciona otro objeto
						else:
							print("Seleccionado: ", objeto.name)
					else:
						print("No selecciona nada")

				av = false

			# RUEDA DEL RATÓN: zoom
			MOUSE_BUTTON_WHEEL_DOWN:
				dz *= 1.05
			MOUSE_BUTTON_WHEEL_UP:
				dz = max(dz / 1.05, 0.1)

			_:
				av = false

	# MOVIMIENTO DEL RATÓN CON BOTÓN DERECHO PULSADO
	elif event is InputEventMouseMotion and bdrp:
		
		# Ajusta la rotación según el desplazamiento del ratón
		dxy += ar * Vector2(-event.relative.x, event.relative.y)

	else:
		av = false

	# ACTUALIZAR CÁMARA SI ES NECESARIO
	if av:
		_actualiza_transf_vista()

# ------------------------------------------------------------
# FUNCIÓN PARA CREAR UN CUBO EN UNA POSICIÓN
# ------------------------------------------------------------
func crear_cubo_en(pos: Vector3) -> void:

	# Crear una instancia de MeshInstance3D
	var nuevo_cubo := MeshInstance3D.new()

	# Asignar una malla de tipo cubo
	nuevo_cubo.mesh = BoxMesh.new()

	# Elevar ligeramente el cubo para que no atraviese el suelo
	nuevo_cubo.global_position = pos + Vector3.UP * 0.5

	# Crear un material con color aleatorio
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(randf(), randf(), randf())

	# Aplicar el material al cubo
	nuevo_cubo.material_override = mat

	# Añadir el cubo a la escena actual
	get_tree().current_scene.add_child(nuevo_cubo)
