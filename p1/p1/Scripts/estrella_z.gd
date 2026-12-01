
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends MeshInstance3D

var material = StandardMaterial3D.new()

func _ready():
	
	# Número de puntas de la estrella
	const N = 6

	# Generamos la malla de la estrella usando N puntas
	var estrella = ArrayMeshEstrellaZ(N)

	mesh = estrella

	# Configuramos el material sin iluminación 
	# y usando los colores de los vértices
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material_override = material
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	# Añadimos el MeshInstance3D a la escena
	# add_child(mesh_instance) -> el nodo es de tipo Mesh!

# -------------------------------------------------------
# Genera una malla indexada en forma de estrella plana
# con N puntas, en el plano X-Y (Z = 0)
# -------------------------------------------------------
func ArrayMeshEstrellaZ(n: int) -> ArrayMesh:
	
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var coord_centro_x = 0.5
	var coord_centro_y = 0.5
	var coord_centro_z = 0.0

	# --- Centro de la estrella ---
	var centro = Vector3(coord_centro_x, coord_centro_y, coord_centro_z)
	st.set_color(Color(1, 1, 1))   	# blanco
	st.set_normal(Vector3(0, 0, 1)) 	# normal hacia +Z
	st.add_vertex(centro)

	# --- Vértices del contorno (alternando radio largo y corto) ---
	for i in range(2 * n): # Importante: hay 2*N vértices en TOTAL!!
		
		# Ángulo de cada vértice 
		var ang = TAU * float(i) / (2 * n)

		# Radio largo = 0.5 (puntas), corto = 0.25 (puntos entre puntas)
		var radio
		if i % 2 == 0:
			radio = 0.5
		else:
			radio = 0.25

		# Coordenadas (plano X-Y)
		var x = coord_centro_x + radio * cos(ang)
		var y = coord_centro_y + radio * sin(ang)
		var z = 0
		var p = Vector3(x, y, z)

		# Color según coordenadas (x, y, z)
		st.set_color(Color(x, y, z))
		st.set_normal(Vector3(0, 0, 1)) # Eje Z+
		st.add_vertex(p)

	# --- Triángulos --- 
	for i in range(2 * n):
		var j = i + 1
		var indice_centro_estrella = 0
		var a = j
		var b = (j % (2*n)) + 1     # siguiente al actual
		st.add_index(indice_centro_estrella)
		st.add_index(a)
		st.add_index(b)                          
		
	return st.commit()
