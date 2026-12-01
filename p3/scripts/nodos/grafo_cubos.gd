
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Node3D

func _ready() -> void:
	
	# Crear cubo principal
	var cubo_central = Node3D.new()
	
	# Añadir ese nodo como hijo del nodo actual
	add_child(cubo_central)
	
	## Crear un material para los cubos blancos
	var mat := StandardMaterial3D.new() 
	mat.albedo_color = Color( 1, 1, 1 )
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	
	# Crear un único cubo blanco
	var cubo_blanco = ArrayMeshCubo24()
	
	# Crear una única reijlla para todas las caras
	const M := 20
	const N := 20
	var caras_cubo = ArrayMeshRejilla(N, M)
	
	# ------------------------------------------------------------------
	# ------------------------------------------------------------------
	
	# ============================================================
	# ESTRUCTURA JERÁRQUICA COMPLETA  
	# ============================================================
	#
	# Node3D  
	# └── cubo_central  (Node3D)
	#      ├── abajo                        (MeshInstance3D)
	#      │    └── cubo_blanco_abajo       (MeshInstance3D)
	#      │
	#      ├── arriba                        (MeshInstance3D)
	#      │    └── cubo_blanco_arriba       (MeshInstance3D)
	#      │
	#      ├── izquierda                     (MeshInstance3D)
	#      │    └── cubo_blanco_izquierda    (MeshInstance3D)
	#      │
	#      ├── derecha                       (MeshInstance3D)
	#      │    └── cubo_blanco_derecha      (MeshInstance3D)
	#      │
	#      ├── delantera                     (MeshInstance3D)
	#      │    └── cubo_blanco_delantera    (MeshInstance3D)
	#      │
	#      └── trasera                       (MeshInstance3D)
	#           └── cubo_blanco_trasera      (MeshInstance3D)
	#
	# ============================================================

	
	# ------------------------------------------------------------------
	# Cara de abajo
	# ------------------------------------------------------------------
	
	# Estructura jerárquica de la cara de abajo:
	#
	# Node3D 
	# └── cubo_central (Node3D)
	#      └── abajo (MeshInstance3D)
	#           └── cubo_blanco_abajo (MeshInstance3D)

	var abajo = MeshInstance3D.new() 
	
	# Asignamos la rejilla a la cara
	abajo.mesh = caras_cubo 
	
	var cubo_blanco_abajo = MeshInstance3D.new() 
	cubo_blanco_abajo.mesh = cubo_blanco 
	cubo_blanco_abajo.material_override = mat 
	abajo.add_child(cubo_blanco_abajo) 
	
	# Configurarlo para que esté donde deba estar
	cubo_blanco_abajo.scale = Vector3(0.2, 0.4, 0.2) 
	cubo_blanco_abajo.rotate_x(PI) 
	cubo_blanco_abajo.position = Vector3(0.5, -0.4, 0.5) 
	
	cubo_central.add_child(abajo)
	
	# ------------------------------------------------------------------
	# Cara de arriba
	# ------------------------------------------------------------------
	
	var arriba = MeshInstance3D.new()
	
	arriba.mesh = caras_cubo 
	arriba.position = Vector3(0,1,0) # 1 == V
	
	var cubo_blanco_arriba = MeshInstance3D.new() 
	cubo_blanco_arriba.mesh = cubo_blanco 
	cubo_blanco_arriba.material_override = mat 
	arriba.add_child(cubo_blanco_arriba) 
	
	cubo_blanco_arriba.scale = Vector3(0.2, 0.4, 0.2) 
	cubo_blanco_arriba.rotate_x(0) 
	cubo_blanco_arriba.position = Vector3(0.5, 0.4, 0.5) 
	
	cubo_central.add_child(arriba)
	
	# ------------------------------------------------------------------
	# Cara izquierda
	# ------------------------------------------------------------------
	
	var izquierda = MeshInstance3D.new()
	
	izquierda.mesh = caras_cubo
	izquierda.position = Vector3(0, 0, 0) 
	
	var cubo_blanco_izquierda = MeshInstance3D.new()
	cubo_blanco_izquierda.mesh = cubo_blanco
	cubo_blanco_izquierda.material_override = mat
	izquierda.add_child(cubo_blanco_izquierda)
	
	cubo_blanco_izquierda.scale = Vector3(0.2, 0.4, 0.2)
	izquierda.rotate_z(PI / 2)
	cubo_blanco_izquierda.position = Vector3(0.5, 0.4, 0.5)
	
	cubo_central.add_child(izquierda)
	
	# ------------------------------------------------------------------
	# Cara derecha
	# ------------------------------------------------------------------
	
	var derecha = MeshInstance3D.new()
	
	derecha.mesh = caras_cubo
	derecha.position = Vector3(1, 1, 0)
	derecha.rotate_z(-PI / 2)
	
	var cubo_blanco_derecha = MeshInstance3D.new()
	cubo_blanco_derecha.mesh = cubo_blanco
	cubo_blanco_derecha.material_override = mat
	derecha.add_child(cubo_blanco_derecha)
	
	cubo_blanco_derecha.scale = Vector3(0.2, 0.4, 0.2)
	cubo_blanco_arriba.rotate_x(0) 
	cubo_blanco_derecha.position = Vector3(0.5, 0.4, 0.5)
	
	cubo_central.add_child(derecha)
	
	# ------------------------------------------------------------------
	# Cara delantera
	# ------------------------------------------------------------------
	
	var delantera = MeshInstance3D.new()
	
	delantera.mesh = caras_cubo
	delantera.position = Vector3(0, 0, 1)
	delantera.rotate_x(-PI / 2) 
	
	var cubo_blanco_delantera = MeshInstance3D.new()
	cubo_blanco_delantera.mesh = cubo_blanco
	cubo_blanco_delantera.material_override = mat
	delantera.add_child(cubo_blanco_delantera)
	
	cubo_blanco_delantera.scale = Vector3(0.2, 0.4, 0.2)
	cubo_blanco_delantera.rotate_x(0)
	cubo_blanco_delantera.position = Vector3(0.5, -0.4, 0.5)
	
	cubo_central.add_child(delantera)
	
	# ------------------------------------------------------------------
	# Cara trasera
	# ------------------------------------------------------------------
	
	var trasera = MeshInstance3D.new()
	
	trasera.mesh = caras_cubo
	trasera.position = Vector3(0, 1, 0)
	trasera.rotate_x(PI / 2)
	
	var cubo_blanco_trasera = MeshInstance3D.new()
	cubo_blanco_trasera.mesh = cubo_blanco
	cubo_blanco_trasera.material_override = mat
	trasera.add_child(cubo_blanco_trasera)
	
	cubo_blanco_trasera.scale = Vector3(0.2, 0.4, 0.2)
	cubo_blanco_trasera.position = Vector3(0.5, -0.4, 0.5)
	cubo_blanco_trasera.rotate_x(0)
	
	cubo_central.add_child(trasera)
	
	# ------------------------------------------------------------------
	# ------------------------------------------------------------------
	
@export var rotation_speed := 6

var mover_izquierda : bool = false
var mover_derecha : bool = false

func _process(delta: float) -> void:

	# Activar / desactivar rotación a la derecha
	if Input.is_action_just_pressed("mover_derecha") and !mover_izquierda:
		mover_derecha = !mover_derecha
		
	if mover_derecha:
		# Recorremos las 6 caras del cubo central
		for i in range(6):
			var cubo_blanco = get_child(0).get_child(i).get_child(0)
			
			# Rota en el espacio local de cada cubo blanco!!
			cubo_blanco.rotate(Vector3(0, 1, 0), rotation_speed * delta)

	# Activar / desactivar rotación a la izquierda
	if Input.is_action_just_pressed("mover_izquierda") and !mover_derecha:
		mover_izquierda = !mover_izquierda

	if mover_izquierda:
		for i in range(6):
			var cubo_blanco = get_child(0).get_child(i).get_child(0)
			cubo_blanco.rotate(Vector3(0, 1, 0), -rotation_speed * delta)

# -----------------------------------------------------------------------------
# Genera una rejilla cuadrada perpendicular al eje Y
# Cada celda son dos triángulos. Todos los vértices tienen Y = 0
# -----------------------------------------------------------------------------
func ArrayMeshRejilla(m: int, n: int) -> ArrayMesh:
	
	assert(n > 1 and m > 1, "La rejilla necesita al menos 2x2 divisiones")

	# -------------------------------------------------------------------------
	# 1) DECLARACIÓN DE ARRAYS
	# -------------------------------------------------------------------------
	var vertices := PackedVector3Array([])
	var indices := PackedInt32Array([])
	var colores := PackedColorArray([])
	var normales := PackedVector3Array([])

	# -------------------------------------------------------------------------
	# 2) CREACIÓN DE VÉRTICES, COLORES Y NORMALES
	# -------------------------------------------------------------------------
	for i in range(n):
		for j in range(m):
			var x = float(i) / float(n - 1)
			var z = float(j) / float(m - 1)
			vertices.append(Vector3(x, 0, z))
			colores.append(Color(x, 0, z))
			normales.append(Vector3(0, 1, 0))    

	# -------------------------------------------------------------------------
	# 3) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	for i in range(n - 1):
		for j in range(m - 1):
			var i0 = i * m + j
			var i1 = i * m + j + 1
			var i2 = (i + 1) * m + j
			var i3 = (i + 1) * m + j + 1
			indices.append_array([i0, i2, i1, i1, i2, i3])

	# -------------------------------------------------------------------------
	# 4) CREACIÓN DE TABLAS DE ARRAYS PARA LA MALLA
	# -------------------------------------------------------------------------
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = indices
	tablas[Mesh.ARRAY_COLOR] = colores
	tablas[Mesh.ARRAY_NORMAL] = normales

	# -------------------------------------------------------------------------
	# 5) CREACIÓN DE LA MALLA Y DEL MATERIAL
	# -------------------------------------------------------------------------
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true

	malla.surface_set_material(0, mat)

	return malla

## -----------------------------------------------------------------------------
## Genera un cubo con 24 vértices 
## -----------------------------------------------------------------------------
func ArrayMeshCubo24() -> ArrayMesh:
	
	var vertices   := PackedVector3Array([])
	var triangulos := PackedInt32Array([])
	
	const V := 1.0  # Semilado del cubo

	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------

	# --- VÉRTICES INFERIORES (y = -V) ---

	# Adelante - Izquierda - Abajo
	vertices.append(Vector3(-V, -V,  V)) #  0: frontal
	vertices.append(Vector3(-V, -V,  V)) #  1: inferior
	vertices.append(Vector3(-V, -V,  V)) #  2: izquierda

	# Adelante - Derecha - Abajo
	vertices.append(Vector3( V, -V,  V)) #  3: frontal
	vertices.append(Vector3( V, -V,  V)) #  4: inferior
	vertices.append(Vector3( V, -V,  V)) #  5: derecha

	# Atrás - Derecha - Abajo
	vertices.append(Vector3( V, -V, -V)) #  6: trasera
	vertices.append(Vector3( V, -V, -V)) #  7: inferior
	vertices.append(Vector3( V, -V, -V)) #  8: derecha

	# Atrás - Izquierda - Abajo
	vertices.append(Vector3(-V, -V, -V)) #  9: trasera
	vertices.append(Vector3(-V, -V, -V)) # 10: inferior
	vertices.append(Vector3(-V, -V, -V)) # 11: izquierda

	# --- VÉRTICES SUPERIORES (y = +V) ---

	# Adelante - Izquierda - Arriba
	vertices.append(Vector3(-V,  V,  V)) # 12: frontal
	vertices.append(Vector3(-V,  V,  V)) # 13: superior
	vertices.append(Vector3(-V,  V,  V)) # 14: izquierda

	# Adelante - Derecha - Arriba
	vertices.append(Vector3( V,  V,  V)) # 15: frontal
	vertices.append(Vector3( V,  V,  V)) # 16: superior
	vertices.append(Vector3( V,  V,  V)) # 17: derecha

	# Atrás - Derecha - Arriba
	vertices.append(Vector3( V,  V, -V)) # 18: trasera
	vertices.append(Vector3( V,  V, -V)) # 19: superior
	vertices.append(Vector3( V,  V, -V)) # 20: derecha

	# Atrás - Izquierda - Arriba
	vertices.append(Vector3(-V,  V, -V)) # 21: trasera
	vertices.append(Vector3(-V,  V, -V)) # 22: superior
	vertices.append(Vector3(-V,  V, -V)) # 23: izquierda

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	
	# --- CARA FRONTAL ---
	triangulos.append_array([0, 15, 3, 
	0, 12, 15])

	# --- CARA DERECHA ---
	triangulos.append_array([5, 20, 8, 
	5, 17, 20])

	# --- CARA TRASERA ---
	triangulos.append_array([6, 21, 9, 
	6, 18, 21])

	# --- CARA IZQUIERDA ---
	triangulos.append_array([11, 14, 2, 
	11, 23, 14])

	# --- CARA SUPERIOR ---
	triangulos.append_array([16, 22, 19, 
	16, 13, 22])

	# --- CARA INFERIOR ---
	triangulos.append_array([10, 1, 4, 
	10, 4, 7])
	
	# Normales
	var normales := Utilidades.calcNormales(vertices, triangulos)
	
	var tablas : Array = []    
	tablas.resize(Mesh.ARRAY_MAX)  
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = triangulos
	tablas[Mesh.ARRAY_NORMAL] = normales
	
	var mesh = ArrayMesh.new() 
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	
	return mesh
