
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready() -> void:
	
	const N := 5
	
	var vertices := PackedVector3Array([])
	var triangulos := PackedInt32Array([])
	var colores := PackedColorArray([])

	# --- Generar la pirámide con base estrellada ---
	generarPiramideEstrellaZ(N, vertices, triangulos, colores)

	# --- Calcular normales ---
	var normales := Utilidades.calcNormales(vertices, triangulos)

	# --- Crear las tablas del ArrayMesh ---
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = triangulos
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_COLOR]  = colores

	# --- Crear y asignar la malla ---
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)

	# --- Material sin iluminación ---
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED  # <- dibuja las dos caras!!
	
	material_override = mat
	
# -----------------------------------------------------------------------------
# Genera una pirámide con base en forma de estrella (Z es el eje de altura)
# -----------------------------------------------------------------------------
func generarPiramideEstrellaZ(n: int, vertices: PackedVector3Array, indices: PackedInt32Array, colores: PackedColorArray) -> void:
	
	var coord_centro_x = 0.5
	var coord_centro_y = 0.5
	var coord_centro_z = 0.0
	
	# --- Centro ---
	var centro = Vector3(coord_centro_x, coord_centro_y, coord_centro_z)
	vertices.append(centro)
	colores.append(Color(1, 1, 1))  # centro blanco

	# --- Vértices del contorno ---
	for i in range(2 * n):
		
		# Ángulo de cada vértice 
		var ang = TAU * float(i) / (2 * n)
		
		# Radio largo = 0.5 (puntas), corto = 0.25 (puntos entre puntas)
		var radio
		
		if i % 2 == 0:
			radio = 0.5
		else:
			radio = 0.25

		var x = coord_centro_x + radio * cos(ang)
		var y = 0.5 + radio * sin(ang)
		var z = 0
		var p = Vector3(x, y, z)
		vertices.append(p)
		colores.append(Color(x, y, 0))   # color RGB = coordenadas
		
	# --- Ápice ---
	var coord_apice_x = 0.5
	var coord_apice_y = 0.5
	var coord_apice_z = 0.5
	
	var apice = Vector3(coord_apice_x, coord_apice_y, coord_apice_z)
	var indice_apice = vertices.size() # el último
	
	vertices.append(apice)
	colores.append(Color(1, 1, 1))  # blanco

	# --- Triángulos de la cara superior (CCW) ---
	for i in range(2 * n):
		var j = i + 1
		var indice_centro_estrella = 0
		var v1 = j
		var v2 = (j % (2 * n)) + 1
		indices.append_array([indice_centro_estrella, v2, v1])

	# --- Triángulos desde cada vértice al ápice
	for i in range(2 * n):
		var j = i + 1
		var v1 = j
		var v2 = (j % (2 * n)) + 1
		indices.append_array([indice_apice, v2, v1])
