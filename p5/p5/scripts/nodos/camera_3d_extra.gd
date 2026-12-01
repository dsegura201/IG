
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es,
## DNI o pasaporte: 77034074

extends Camera3D

@export var activo: bool = false  # <-- si es false, este script no hace nada

# =========================================================
# PARÁMETROS DE LA CÁMARA ORBITAL
# =========================================================
const ANG_TECLA := 2.0
const ANG_RATON := 0.4

var boton_der := false
var distancia := 6.0
var angulos := Vector2.ZERO   # (horizontal, vertical)

# =========================================================
# VARIABLES DE INTERACCIÓN
# =========================================================
@onready var rayo_seleccion: RayCast3D = $RayCast3D

var nodo_activo: Node3D = null
var lista_partes: Array[String] = []
var indice_actual := 0

# =========================================================
# ACTUALIZACIÓN DE LA CÁMARA
# =========================================================
func actualizar_camara() -> void:
	var ang_h := deg_to_rad(45.0 + angulos.x)
	var ang_v := deg_to_rad(30.0 + angulos.y)

	var t := Transform3D().translated(Vector3(0, 0, distancia))
	var rx := Transform3D().rotated(Vector3.RIGHT, -ang_v)
	var ry := Transform3D().rotated(Vector3.UP, ang_h)

	transform = ry * rx * t

func _ready() -> void:
	
	# Si esta cámara no está activa, no inicializa nada.
	if not activo:
		return

	actualizar_camara()

	rayo_seleccion.collide_with_areas = true
	rayo_seleccion.collide_with_bodies = false

	lista_partes = [
		"NodoBase",
		"NodoBrazoPrinc",
		"BrazoPrincipalMesh",
		"RectanguloMesh"
	]

	if lista_partes.size() > 0:
		activar_parte_por_nombre(lista_partes[0])

# ACTIVAR UNA PARTE
func activar_parte(nodo: Node3D) -> void:
	if not activo:
		return
	nodo_activo = nodo
	if nodo_activo:
		print("Parte activa:", nodo_activo.name)

# ACTIVAR POR NOMBRE
func activar_parte_por_nombre(nombre: String) -> void:
	if not activo:
		return

	var raiz := get_tree().current_scene
	var encontrado := raiz.find_child(nombre, true, false)

	if encontrado and encontrado is Node3D:
		activar_parte(encontrado)
	else:
		print("No se encontró:", nombre)

# SELECCIÓN MEDIANTE RAYO
func seleccionar_con_rayo(origen: Vector3, destino: Vector3) -> void:
	if not activo:
		return

	rayo_seleccion.global_position = origen
	rayo_seleccion.look_at(destino)
	rayo_seleccion.target_position = Vector3(0, 0, -1000)
	rayo_seleccion.force_raycast_update()

	if rayo_seleccion.is_colliding():
		var col = rayo_seleccion.get_collider()
		if col is Area3D:
			activar_parte(col.get_parent())
		elif col is Node3D:
			activar_parte(col)

# TECLADO: O / P
func _unhandled_key_input(ev: InputEvent) -> void:
	if not activo:
		return

	if ev is InputEventKey and not ev.pressed:
		if lista_partes.size() == 0:
			return

		if ev.keycode == KEY_O:
			indice_actual = (indice_actual + 1) % lista_partes.size()
			activar_parte_por_nombre(lista_partes[indice_actual])
			print("Seleccion:", lista_partes[indice_actual])

		if ev.keycode == KEY_P:
			indice_actual = (indice_actual - 1 + lista_partes.size()) % lista_partes.size()
			activar_parte_por_nombre(lista_partes[indice_actual])
			print("Seleccion:", lista_partes[indice_actual])

# RATÓN: CÁMARA + INTERACCIÓN
func _input(ev: InputEvent) -> void:
	if not activo:
		return

	var actualizar := true

	var pos_raton := get_viewport().get_mouse_position()
	var origen := project_ray_origin(pos_raton)
	var dir := origen + project_ray_normal(pos_raton) * 1000.0

	if ev is InputEventMouseButton:
		match ev.button_index:
			MOUSE_BUTTON_RIGHT:
				boton_der = ev.pressed
				actualizar = false

			MOUSE_BUTTON_LEFT:
				if ev.pressed:
					seleccionar_con_rayo(origen, dir)
				actualizar = false

			MOUSE_BUTTON_WHEEL_UP:
				distancia = max(distancia / 1.1, 0.2)

			MOUSE_BUTTON_WHEEL_DOWN:
				distancia *= 1.1

	elif ev is InputEventMouseMotion:
		if boton_der:
			angulos += ANG_RATON * Vector2(-ev.relative.x, ev.relative.y)
		else:
			actualizar = false

		if nodo_activo:
			var delta := Vector3(ev.relative.x * 0.01, 0, ev.relative.y * 0.01)
			nodo_activo.position += delta
			nodo_activo.position.x = clamp(nodo_activo.position.x, -10.0, 10.0)
			nodo_activo.position.z = clamp(nodo_activo.position.z, -10.0, 10.0)

	else:
		actualizar = false

	if actualizar:
		actualizar_camara()
