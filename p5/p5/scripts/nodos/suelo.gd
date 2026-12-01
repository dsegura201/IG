
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready():
	
	var plano_mesh = MeshInstance3D.new()
	plano_mesh.mesh = ArrayMeshRejilla(50, 50)
	plano_mesh.transform = Transform3D().rotated(Vector3(1,0,0),PI)
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.5,0.7,0.5)
	material.metallic = 0.0
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	plano_mesh.material_override = material

	add_child(plano_mesh)
	
	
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
