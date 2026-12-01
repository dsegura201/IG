
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready():
	
	var pir_mesh = MeshInstance3D.new()
	pir_mesh.mesh = ArrayMeshPiramide()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = Utilidades.CargarTextura("res://texturas/logo-ugr-cuadr-opaco.png")
	pir_mesh.material_override = mat
	add_child(pir_mesh)
	
# Función que genera y devuelve una malla (ArrayMesh) con forma de pirámide.
# La pirámide tiene:
# - 4 caras laterales triangulares
# - 1 base cuadrada (compuesta por 2 triángulos)
func ArrayMeshPiramide() -> ArrayMesh:

	# Semitamaño de la base.
	# La base va de -D a +D en X y Z, y la altura es 2*D.
	const D := 1

	# Lista de vértices de la pirámide.
	# Cada cara lateral tiene 3 vértices (triángulo),
	# y la base tiene 4 vértices (cuadrado).
	#
	# Los vértices se duplican entre caras para permitir UVs y normales independientes.
	var vertices := PackedVector3Array([

		# Cara lateral 1 (frontal)
		Vector3(-D, 0,  D),
		Vector3( D, 0,  D),
		Vector3( 0, 2*D, 0),   # vértice superior (ápice)

		# Cara lateral 2 (trasera)
		Vector3(-D, 0, -D),
		Vector3( D, 0, -D),
		Vector3( 0, 2*D, 0),

		# Cara lateral 3 (derecha)
		Vector3( D, 0,  D),
		Vector3( D, 0, -D),
		Vector3( 0, 2*D, 0),

		# Cara lateral 4 (izquierda)
		Vector3(-D, 0, -D),
		Vector3(-D, 0,  D),
		Vector3( 0, 2*D, 0),

		# Base de la pirámide (cuadrado)
		Vector3(-D, 0,  D),
		Vector3( D, 0,  D),
		Vector3( D, 0, -D),
		Vector3(-D, 0, -D),
	])

	# Índices de triángulos.
	# Cada grupo de 3 índices define un triángulo.
	# Las 4 primeras líneas son las caras laterales.
	# Las 2 últimas líneas forman la base (2 triángulos).
	var triangulos := PackedInt32Array([
		0, 2, 1,     # cara lateral 1
		3, 4, 5,     # cara lateral 2
		6, 8, 7,     # cara lateral 3
		9, 11, 10,   # cara lateral 4

		15, 13, 14,  # base (triángulo 1)
		15, 12, 13   # base (triángulo 2)
	])

	# Calcular normales por vértice para iluminación correcta.
	var normales := Utilidades.calcNormales(vertices, triangulos)

	# Coordenadas UV para una cara lateral triangular.
	# El vértice superior usa U=0.5 para centrar la textura.
	var uv_cara := PackedVector2Array([
		Vector2(0, 1),    # inferior-izquierda
		Vector2(1, 1),    # inferior-derecha
		Vector2(0.5, 0),  # ápice
	])

	# Coordenadas UV para la base cuadrada.
	var uv_base := PackedVector2Array([
		Vector2(0, 1),  # inferior-izquierda
		Vector2(1, 1),  # inferior-derecha
		Vector2(1, 0),  # superior-derecha
		Vector2(0, 0)   # superior-izquierda
	])

	# Array final de UVs (uno por vértice).
	var uvs := PackedVector2Array([])

	# Añadir las UVs de las 4 caras laterales.
	for i in range(4):
		uvs.append_array(uv_cara)

	# Añadir las UVs de la base.
	uvs.append_array(uv_base)

	# Crear la tabla de arrays requerida por ArrayMesh.
	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)

	# Rellenar los buffers de la malla.
	tablas[Mesh.ARRAY_VERTEX] = vertices   # posiciones
	tablas[Mesh.ARRAY_INDEX]  = triangulos # índices
	tablas[Mesh.ARRAY_NORMAL] = normales   # normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs        # UVs

	# Crear la malla final y añadir la superficie de triángulos.
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)

	# Devolver la malla lista para usar.
	return mesh
