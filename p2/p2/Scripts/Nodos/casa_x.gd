
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready() -> void:
	
	var vertices := PackedVector3Array([])
	var triangulos := PackedInt32Array([])
	var colores := PackedColorArray([])   # <- añadimos la tabla de colores

	# --- Generar la casa ---
	generarCasa(vertices, triangulos)

	# --- Asignar color según coordenadas ---
	for v in vertices:
		colores.append(Color(v.x, v.y, v.z))   # Color RGB = (x, y, z)

	# --- Calcular normales promedio ---
	var normales := Utilidades.calcNormales(vertices, triangulos)

	# --- Crear tabla de arrays para la malla ---
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = triangulos
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_COLOR]  = colores      # <- añadimos los colores

	# --- Crear y asignar la malla ---
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)

	# --- Material sin iluminación (usa colores por vértice) ---
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true                # usa los colores
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_override = mat


## -----------------------------------------------------------------------------
## Función para generar la casa (malla indexada)  
## -----------------------------------------------------------------------------
func generarCasa(vertices: PackedVector3Array, indices: PackedInt32Array) -> void:
	
	const V := 1.0  

	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------

	vertices.append(Vector3(0, 0,  0))   # 0
	vertices.append(Vector3(0, V,  0))   # 1
	vertices.append(Vector3(2*V, V, 0))    # 2
	vertices.append(Vector3(2*V, 0, 0)) 	 # 3

	vertices.append(Vector3(0, 0, V))    # 4
	vertices.append(Vector3(0, V, V))    # 5
	vertices.append(Vector3(2*V, 0, V))    # 6
	vertices.append(Vector3(2*V, V, V))    # 7
	
	vertices.append(Vector3(0, 2*V, V/2))    # 8
	vertices.append(Vector3(2*V, 2*V, V/2))    # 9

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	
	indices.append_array([5, 6, 4, 
	6, 5, 7])

	indices.append_array([7, 3, 6, 
	7, 2, 3])
	
	# Arriba
	#indices.append_array([5, 1, 2, 
	#5, 2, 7])

	indices.append_array([4, 0, 5, 
	0, 1, 5])

	indices.append_array([0, 3, 1, 
	1, 3, 2])
	
	# Abajo
	#indices.append_array([0, 6, 3, 
	#4, 6, 0])
	
	indices.append_array([7, 9, 2])
	indices.append_array([5, 9, 7])
	indices.append_array([5, 8, 9])
	indices.append_array([9, 1, 2])
	indices.append_array([8, 1, 9])
	indices.append_array([5, 1, 8])

# -----------------------------------------------------------------------------
# Genera una pirámide con base en forma de L
# -----------------------------------------------------------------------------
func generarPiramideL_indexada(vertices: PackedVector3Array, indices: PackedInt32Array) -> void:
	
	# --- Vértices de la base (plano Y=0) ---
	var p0 = Vector3(0, 0, 0)
	var p1 = Vector3(1, 0, 0)
	var p2 = Vector3(1, 0, 0.5)
	var p3 = Vector3(0.5, 0, 0.5)
	var p4 = Vector3(0.5, 0, 1)
	var p5 = Vector3(0, 0, 1)
	var apex = Vector3(0, 1, 0)

	vertices.append_array([p0, p1, p2, p3, p4, p5, apex])

	# --- Base (mirando hacia abajo, orden horario visto desde arriba) ---
	indices.append_array([
		0, 5, 4,
		0, 4, 3,
		0, 3, 2,
		0, 2, 1
	])

	# --- Caras laterales (CCW desde fuera, normales hacia fuera) ---
	indices.append_array([
		6, 4, 5,
		6, 3, 4,
		6, 2, 3,
		6, 1, 2,
		6, 0, 1,
		6, 5, 0
	])
