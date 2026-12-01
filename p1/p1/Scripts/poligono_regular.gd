
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends MeshInstance3D

var material = StandardMaterial3D.new()  # Creamos un material estándar

func _ready():
	
	const N = 6    # Número de lados del polígono
	
	# Construimos la malla indexada
	var poligono = ArrayMeshPoligonoRegular(N)
	# var mesh_instance = MeshInstance3D.new()
	mesh = poligono
	
	# Desactiva la iluminación, el color se verá tal cual
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	
	# Indicamos que el color del material debe provenir de los colores 
	# de los vértices
	# Esto permite ver los colores RGB definidos en la malla
	material.vertex_color_use_as_albedo = true
	
	# No es necesario, pero quiero que se vea por detras:
	material.cull_mode = BaseMaterial3D.CULL_DISABLED

	material_override = material
	# add_child(mesh_instance)

# -----------------------------------------------------
# FUNCIÓN QUE CREA UN POLÍGONO REGULAR USANDO MALLA INDEXADA
# -----------------------------------------------------
func ArrayMeshPoligonoRegular(n: int) -> ArrayMesh:
	
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var coord_centro_x = 0.5
	var coord_centro_y = 0.5
	var coord_centro_z = 0.0
	
	var radio_circulo = 0.5
	
	# --- Centro del polígono ---
	var centro = Vector3(coord_centro_x, coord_centro_y, coord_centro_z)
	st.set_color(Color(1, 1, 1))  # blanco
	st.set_normal(Vector3(0, 0, 1))
	st.add_vertex(centro)

	# --- Vértices del contorno ---
	for i in range(n):
		
		# TAU = 2π, se divide el círculo en n segmentos iguales.
		# Si N = 6 (360/6=60) -> (0,60,120,180,240,300)
		var ang = TAU * float(i) / n 
		
		# Coordenadas de un punto en un círculo de centro 
		# (coord_centro_x, coord_centro_y) y radio (radio_circulo).
		var x = coord_centro_x + radio_circulo * cos(ang)
		var y = coord_centro_y + radio_circulo * sin(ang)
		var z = 0
		
		var p = Vector3(x, y, z)
		
		# El color del vértice depende de sus coords  
		st.set_color(Color(x, y, 0))  # color = (x,y,0)
		
		st.set_normal(Vector3(0, 0, 1)) # Normal apuntando al eje Z+
		st.add_vertex(p)

	# --- Triángulos --- 
		# TABLA PARA n = 6
		#  i | a=i+1 | b=(i+1)%6+1
		# -------------------------
		#  0 |   1   |     2
		#  1 |   2   |     3
		#  2 |   3   |     4
		#  3 |   4   |     5
		#  4 |   5   |     6
		#  5 |   6   |     1   ← vuelve al primero
		
	for i in range(n):
		var j = i + 1 # porque el 0 es el centro
		var indice_centro_poligono = 0
		var a = j
		var b = (j % n) + 1      # siguiente al actual
		st.add_index(indice_centro_poligono)
		st.add_index(a)
		st.add_index(b)

	return st.commit()
