
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends Node3D

@export var tecla_activar := "girar_estrella"     
@export var velocidad := 2.5

var activado := false                          

# Radio donde se colocan las puntas y los conos
const RADIO_ESTRELLA := 1.0

# Coordenadas del centro de la estrella (el eje X es 0 porque está en el plano Y-Z)
const COORD_X_ESTRELLA := 0.0
const COORD_Y_ESTRELLA := 0.0
const COORD_Z_ESTRELLA := 0.0

func _ready() -> void:
	
	const N := 64
	const N_PUNTAS := 10
	const R_CONO := 0.1
	const H_CONO := 0.25

	# Crear estrella 
	var estrella = MeshInstance3D.new()
	estrella.mesh = ArrayMeshEstrellaYZ(N_PUNTAS)
	add_child(estrella)

	# Crear un único ArrayMesh para el cono (compartido)
	var cono_mesh = crear_cono_revolucion(R_CONO, H_CONO, N)
	
	for i in range(N_PUNTAS):
		
		var ang = TAU * float(i) / float(N_PUNTAS)
		var x = COORD_X_ESTRELLA
		var y = COORD_Y_ESTRELLA + RADIO_ESTRELLA * cos(ang)
		var z = COORD_Z_ESTRELLA + RADIO_ESTRELLA * sin(ang)
		var pos = Vector3(x, y, z)

		# Instancia que usa la misma malla
		var instancia := MeshInstance3D.new()
		instancia.mesh = cono_mesh
		instancia.position = pos

		# Dirección radial desde el centro
		# Es un vector que va desde el centro hasta la punta, cuyo
		# módulo es 1
		var dir = pos.normalized()

		# Calcular el ángulo entre el vector de la punta (dir) y el eje Y.
		var ang_x = atan2(dir.z, dir.y)
		instancia.rotate_x(ang_x)

		# Añadir como hijo de la estrella / GrafoEstrellaX
		estrella.add_child(instancia)

func _process(delta: float) -> void:

	# Alternar encendido/apagado de la rotación
	if Input.is_action_just_pressed(tecla_activar):
		activado = !activado

	# Rotación alrededor del eje X (requisito del enunciado)
	if activado:
		var estrella = get_child(0)
		estrella.rotate_x(TAU * velocidad * delta)

# -------------------------------------------------------
# Genera una malla indexada en forma de estrella plana
# con N puntas, en el plano X-Y (Z = 0)
# -------------------------------------------------------
func ArrayMeshEstrellaYZ(n: int) -> ArrayMesh:
	
	# -------------------------------------------------------------------------
	# 1) DECLARACIÓN DE ARRAYS
	# -------------------------------------------------------------------------
	var vertices := PackedVector3Array([])
	var indices := PackedInt32Array([])
	var colores := PackedColorArray([])
	var normales := PackedVector3Array([])
	
	# --- Centro de la estrella ---
	var centro = Vector3(COORD_X_ESTRELLA, COORD_Y_ESTRELLA, COORD_Z_ESTRELLA)
	colores.append(Color(1, 1, 1))   	# blanco
	normales.append(Vector3(0, 0, 1)) 	# normal hacia +Z
	vertices.append(centro)

	# --- Vértices del contorno (alternando radio largo y corto) ---
	for i in range(2 * n): # Importante: hay 2*N vértices en TOTAL!!
		
		# Ángulo de cada vértice 
		var ang = TAU * float(i) / (2 * n)

		# Radio largo = 0.5 (puntas), corto = 0.25 (puntos entre puntas)
		var radio
		if i % 2 == 0:
			radio = RADIO_ESTRELLA
		else:
			radio = RADIO_ESTRELLA / 2

		# Coordenadas (plano X-Y)
		var x = 0
		var y = COORD_Y_ESTRELLA + radio * cos(ang)
		var z = COORD_Z_ESTRELLA + radio * sin(ang)
		var p = Vector3(x, y, z)

		# Color según coordenadas (x, y, z)
		colores.append(Color(x, y, z))
		normales.append(Vector3(1, 0, 0)) # Eje X+
		vertices.append(p)

	# --- Triángulos --- 
	for i in range(2 * n):
		var j = i + 1
		var indice_centro_estrella = 0
		var a = j
		var b = (j % (2*n)) + 1     # siguiente al actual 
		indices.append_array([indice_centro_estrella, a, b])                       
	
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = indices
	tablas[Mesh.ARRAY_COLOR] = colores
	tablas[Mesh.ARRAY_NORMAL] = normales
	
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	
	malla.surface_set_material(0, mat)
	
	return malla

# -------------------------------------------------------
#  Genera el perfil de un cono TAPADO
# -------------------------------------------------------
func generar_perfil_cono(radio: float, altura: float) -> PackedVector2Array:
	
	var perfil := PackedVector2Array()

	# Vértice del cono
	perfil.append(Vector2(0, altura))

	# Borde de la base
	perfil.append(Vector2(radio, 0))

	# Centro de la base (cierra la tapa)
	perfil.append(Vector2(0, 0))

	return perfil

# -------------------------------------------------------
#  Generar el cono por revolución
# -------------------------------------------------------
func crear_cono_revolucion(radio: float, altura: float, pasos: int) -> ArrayMesh:
	
	# 1. Obtener el perfil 2D del cono
	var perfil = generar_perfil_cono(radio, altura)

	# 2. Arrays vacíos donde se generará la malla
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()

	# 3. Revolución
	Utilidades2.generar_malla_revolucion(perfil, pasos, vertices, indices)

	# 4. Calcular normales
	var normales := Utilidades.calcNormales(vertices, indices)

	# 5. Crear tabla de arrays
	var tablas := []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = indices
	tablas[Mesh.ARRAY_NORMAL] = normales

	# 6. Crear malla
	var malla_cono := ArrayMesh.new()
	malla_cono.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)

	# 7. Material
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	mat.metallic = 0.3
	mat.roughness = 0.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	malla_cono.surface_set_material(0, mat)

	# 8. Devolver solo la MALLA
	return malla_cono
