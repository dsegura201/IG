
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Node3D

# ------------------------------------------------------------
# PARÁMETROS CONFIGURABLES
# ------------------------------------------------------------

# Permite activar o desactivar todo el comportamiento
@export var habilitado: bool = true

# Cantidad 
@export var num_anillos: int = 4

# Número de esferas por anillo
@export var esferas_por_anillo: int = 5

# Radio del primero
@export var radio_base: float = 1.0

# Distancia radial 
@export var separacion_anillos: float = 2.0

# Tamaño de cada esfera
@export var tam_esfera: float = 0.5

# Sensibilidad del movimiento vertical con el ratón
@export var sensibilidad_arrastre: float = 0.01

# ------------------------------------------------------------
# VARIABLES INTERNAS
# ------------------------------------------------------------

var contenedor: Node3D

# Estado de selección
var esfera_activa: MeshInstance3D = null
var material_original: Material = null

# ------------------------------------------------------------
# INICIALIZACIÓN
# ------------------------------------------------------------
func _ready() -> void:
	
	contenedor = Node3D.new()
	add_child(contenedor)

	# Material base para las esferas
	var mat_base := StandardMaterial3D.new()
	mat_base.albedo_color = Color(0.145, 0.945, 0.702, 1.0)
	mat_base.roughness = 0.0
	mat_base.metallic = 0.5

	# Crear anillos y esferas
	for anillo in range(1, num_anillos + 1):
		for idx in range(1, esferas_por_anillo + 1):

			var angulo := TAU * float(idx) / float(esferas_por_anillo)
			var distancia := radio_base + float(anillo - 1) * separacion_anillos
			var posicion := distancia * Vector3(cos(angulo), 0, sin(angulo))

			var esfera := generar_esfera(posicion, tam_esfera)
			esfera.material_override = mat_base

			# Guardar índices para identificación
			esfera.set_meta("anillo", anillo)
			esfera.set_meta("indice", idx)

			# Crear cuerpo físico para detección
			var cuerpo := StaticBody3D.new()
			var colision := CollisionShape3D.new()
			var forma := SphereShape3D.new()
			forma.radius = tam_esfera
			colision.shape = forma

			cuerpo.add_child(colision)
			esfera.add_child(cuerpo)

			contenedor.add_child(esfera)

# ------------------------------------------------------------
# GESTIÓN DE INPUT
# ------------------------------------------------------------
func _input(event: InputEvent) -> void:
	
	if not habilitado:
		return

	# Clic izquierdo: seleccionar / soltar
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			intentar_seleccion(event.position)
		else:
			limpiar_seleccion()

	# Arrastre vertical de la esfera seleccionada
	elif event is InputEventMouseMotion:
		if esfera_activa != null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			esfera_activa.position.y -= event.relative.y * sensibilidad_arrastre

# ------------------------------------------------------------
# SELECCIÓN MEDIANTE RAYCAST
# ------------------------------------------------------------
func intentar_seleccion(pos_mouse: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return

	var origen := cam.project_ray_origin(pos_mouse)
	var destino := origen + cam.project_ray_normal(pos_mouse) * 1000.0

	var consulta := PhysicsRayQueryParameters3D.create(origen, destino)
	consulta.collide_with_bodies = true

	var espacio := get_world_3d().direct_space_state
	var resultado := espacio.intersect_ray(consulta)

	if resultado.is_empty():
		return

	var cuerpo := resultado["collider"] as Node
	var esfera := cuerpo.get_parent() as MeshInstance3D
	if esfera == null:
		return

	limpiar_seleccion()

	esfera_activa = esfera
	material_original = esfera_activa.material_override

	var mat_sel := StandardMaterial3D.new()
	mat_sel.albedo_color = Color.RED
	esfera_activa.material_override = mat_sel

	var a := int(esfera_activa.get_meta("anillo"))
	var b := int(esfera_activa.get_meta("indice"))
	print("Esfera seleccionada: %d, %d" % [a, b])

# ------------------------------------------------------------
# DESELECCIÓN
# ------------------------------------------------------------
func limpiar_seleccion() -> void:
	if esfera_activa == null:
		return

	esfera_activa.material_override = material_original
	esfera_activa = null
	material_original = null

# ------------------------------------------------------------
# CREACIÓN DE ESFERAS
# ------------------------------------------------------------
func generar_esfera(pos: Vector3, radio: float) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radio
	mesh.height = radio * 2.0
	instancia.mesh = mesh
	instancia.position = pos
	return instancia
