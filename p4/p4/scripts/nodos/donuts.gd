
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends Node3D

@export var n: int = 3          # copias en X
@export var m: int = 3          # copias en Z

@export var sep: float = 4.0    # separación entre donuts

@export var textura1: Texture2D = load("res://texturas/textura1.jpg")        # ALBEDO
@export var textura2: Texture2D = load("res://texturas/textura2.jpg")        # ALBEDO
@export var normal_map: Texture2D = load("res://texturas/mapanormales.jpg")  # NORMAL MAP

func _ready() -> void:
	
	# Array con las texturas disponibles 
	var array_texturas: Array[Texture2D] = [textura1, textura2]

	# 1) Generar la mesh del donut (incluyendo UVs, normales e índices).
	var mesh_donut: ArrayMesh = generarMeshDonut()

	var padre := Node3D.new()
	add_child(padre)

	var ancho_total := sep * float(n - 1)
	var prof_total  := sep * float(m - 1)
	
	var centro := Vector3(ancho_total / 2.0, 0.0, prof_total / 2.0)

	# Colores asignados por fila cuando NO se usa textura (solo para filas 0..n-2).
	var colores_fila: Array[Color] = [
		Color(0.733, 0.2, 1.0, 1.0),   # fila 0
		Color(0.2, 1.0, 0.2, 0.55),    # fila 1
		Color(0.533, 1.0, 0.2, 1.0)    # fila 2
	]

	# Valores de metalicidad por columna (j).
	var metallic_col: Array[float]  = [0.1, 0.6, 1.0]

	# Valores de rugosidad por columna (j).
	var roughness_col: Array[float] = [0.9, 0.4, 0.1]

	for i in range(n):
		for j in range(m):
			
			# Crear una instancia de mesh para este donut.
			var donut := MeshInstance3D.new()

			# Asignar la misma geometría (mesh) a todos (eficiente).
			donut.mesh = mesh_donut

			# Posicionar el donut en el grid según i (X) y j (Z),
			# y restar el centro para que el grid quede centrado.
			donut.position = Vector3(sep * i, 0.0, sep * j) - centro

			# Rotar el donut 90º en X (para orientarlo correctamente).
			donut.rotation.x = PI / 2.0

			# Añadir el donut al nodo padre.
			padre.add_child(donut)

			# Crear un material estándar para este donut.
			var mat := StandardMaterial3D.new()

			# Sombreado por píxel (mejor calidad que por vértice).
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL

			# ---- (2) Aplicar texturas a los objetos ----

			# Si estamos en la última fila (i == n-1), usar textura de albedo.
			if i == n - 1:
				
				# Poner albedo_color en blanco para no teñir la textura.
				mat.albedo_color = Color.WHITE

				# Elegir textura alternando con j (columna) usando módulo.
				# Si m>2, irá repitiendo textura1, textura2, textura1, ...
				mat.albedo_texture = array_texturas[j % array_texturas.size()]

				mat.normal_enabled = true
				mat.normal_texture = normal_map
				mat.normal_scale = 1.0
			else:
				# En el resto de filas: usar color plano según la fila.
				mat.albedo_color = colores_fila[clamp(i, 0, colores_fila.size() - 1)]

			# Metallic/roughness por columna para TODOS los donuts.
			mat.metallic  = metallic_col[clamp(j, 0, metallic_col.size() - 1)]
			mat.roughness = roughness_col[clamp(j, 0, roughness_col.size() - 1)]

			# Transparencia para la fila central (fila i==1)
			if i == 1:
				# Activar modo transparencia por alfa.
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				# Desactivar sombras.
				donut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

			# Aplicar el material al donut.
			donut.material_override = mat

	# --- Creación del suelo ---

	# Crear un MeshInstance para el suelo.
	var suelo := MeshInstance3D.new()

	# Usar un plano (PlaneMesh) como geometría base.
	suelo.mesh = PlaneMesh.new()

	# Calcular el tamaño en X.
	var size_x: float = sep * float(n - 1) - 2.0

	# Calcular el tamaño en Z.
	var size_z: float = sep * float(m - 1) - 2.0

	suelo.scale = Vector3(size_x, 1.0, size_z)
	suelo.position = Vector3(0.0, -0.5, 0.0)
	var suelo_mat := StandardMaterial3D.new()
	suelo_mat.albedo_color = Color(0.6, 0.1, 0.1, 1.0)
	suelo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# Asignar material al suelo.
	suelo.material_override = suelo_mat

	# Añadir el suelo a la escena.
	add_child(suelo)

# Función que construye la geometría del donut devolviendo una ArrayMesh.
func generarMeshDonut() -> ArrayMesh:
	
	var vertices   := PackedVector3Array([])
	var triangulos := PackedInt32Array([])

	Utilidades.generarDonut(vertices, triangulos)

	# Calcular UVs para texturizado
	var uvs := Utilidades.CalcUVCamposAlturas(vertices)

	# Calcular normales por vértice 
	var normales := Utilidades.calcNormales(vertices, triangulos)
	
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	
	tablas[Mesh.ARRAY_VERTEX] = vertices     # posiciones
	tablas[Mesh.ARRAY_INDEX] = triangulos    # índices
	tablas[Mesh.ARRAY_NORMAL] = normales     # normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs          # UVs

	var mesh = ArrayMesh.new()
	
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	
	return mesh
