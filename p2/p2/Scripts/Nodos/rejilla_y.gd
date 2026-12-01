
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready() -> void:
	
	# --- Generar la rejilla ---
	const M := 10
	const N := 10
	
	var rejilla := ArrayMeshRejilla(M, N)
	mesh = rejilla

	# --- Material sin iluminación (usa colores por vértice) ---
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true     # usa los colores RGB = XYZ
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_override = mat

# -----------------------------------------------------------------------------
# Genera una rejilla cuadrada perpendicular al eje Y
# Cada celda son dos triángulos. Todos los vértices tienen Y=0
# -----------------------------------------------------------------------------
func ArrayMeshRejilla(m: int, n: int) -> ArrayMesh:
	
	var vertices := PackedVector3Array([])
	var indices := PackedInt32Array([])
	var colores := PackedColorArray([])

	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------
	for i in range(m):
		for j in range(n):
			var x = float(i) / float(m - 1)
			var z = float(j) / float(n - 1)
			vertices.append(Vector3(x, 0, z))
			colores.append(Color(x, 0, z))   # RGB = (X, Y, Z)

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	for i in range(m - 1):
		for j in range(n - 1):
			var i0 = i * n + j
			var i1 = i * n + j + 1
			var i2 = (i + 1) * n + j
			var i3 = (i + 1) * n + j + 1

			# Dos triángulos por celda
			indices.append_array([i0, i2, i1, i1, i2, i3])

	# -------------------------------------------------------------------------
	# 3) CREAR TABLAS DE ARRAYS PARA LA MALLA
	# -------------------------------------------------------------------------
	var normales := Utilidades.calcNormales(vertices, indices)
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = indices
	tablas[Mesh.ARRAY_NORMAL ] = normales
	tablas[Mesh.ARRAY_COLOR] = colores

	# -------------------------------------------------------------------------
	# 4) CREAR Y DEVOLVER MALLA
	# -------------------------------------------------------------------------
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	return malla
