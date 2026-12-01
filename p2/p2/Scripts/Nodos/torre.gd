
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready() -> void:
	
	# --- Declaramos el número de plantas ---
	const N := 3
	
	var vertices := PackedVector3Array([])
	var triangulos := PackedInt32Array([])

	# --- Generar la torre ---
	ArrayMeshTorre(vertices, triangulos, N)  
	var normales := Utilidades.calcNormales(vertices, triangulos)

	# --- Crear tabla de arrays para la malla ---
	var tablas : Array = []   ## tabla vacía incialmente
	tablas.resize( Mesh.ARRAY_MAX ) ## redimensionar al tamaño adecuado
	tablas[ Mesh.ARRAY_VERTEX ] = vertices
	tablas[ Mesh.ARRAY_INDEX  ] = triangulos
	tablas[ Mesh.ARRAY_NORMAL ] = normales 

	## crear e inicialzar el objeto 'mesh' de este nodo 
	mesh = ArrayMesh.new() ## crea malla en modo diferido, vacía
	mesh.add_surface_from_arrays( Mesh.PRIMITIVE_TRIANGLES, tablas)

	# --- Material completamente blanco sin iluminación ---
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1)   # blanco puro
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED # para verlas por dentro
	material_override = mat


# -----------------------------------------------------------------------------
# Genera una torre de planta cuadrada formada por n secciones apiladas
# -----------------------------------------------------------------------------
func ArrayMeshTorre(vertices: PackedVector3Array, indices: PackedInt32Array, n: int) -> void:
	
	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------
	
	# Cada planta tiene 4 vértices, total = 4 * (n + 1), ya que me faltan los 
	# de arriba!!
	for i in range(n + 1):
		
		var y = float(i)
		# Cuadrado de lado 1 en cada nivel
		vertices.append(Vector3(0, y, 0))   # esquina 0
		vertices.append(Vector3(1, y, 0))   # esquina 1
		vertices.append(Vector3(1, y, 1))   # esquina 2
		vertices.append(Vector3(0, y, 1))   # esquina 3

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS
	# -------------------------------------------------------------------------
	
	# Cada planta genera 8 triángulos (2 por cada cara)
	for nivel in range(n):

		var base = nivel * 4
		var top  = base + 4

		# Cara X = 0
		indices.append_array([base + 0, top + 0, base + 3])
		indices.append_array([base + 3, top + 0, top + 3])

		# Cara Z = 1
		indices.append_array([base + 3, top + 3, base + 2])
		indices.append_array([base + 2, top + 3, top + 2])

		# Cara X = 1
		indices.append_array([base + 2, top + 2, base + 1])
		indices.append_array([base + 1, top + 2, top + 1])

		# Cara Z = 0
		indices.append_array([base + 1, top + 1, base + 0])
		indices.append_array([base + 0, top + 1, top + 0])
