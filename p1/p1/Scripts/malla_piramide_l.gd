
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends MeshInstance3D

var material = StandardMaterial3D.new()   # Creamos un material estándar

func _ready():
	
	# Construimos la malla indexada 
	var piramide = crear_piramide_L_indexada()

	mesh = piramide
	
	material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	
	# Modo sin iluminación
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	
	# Forzamos que toda la malla use nuestro material
	material_override = material
	
	# Añadimos el MeshInstance3D como hijo del nodo actual
	# add_child(mesh_instance) -> solo si hubieramos creado un nuevo mesh

# ----- FUNCIÓN QUE CREA UNA MALLA PIRAMIDAL EN FORMA DE L, INDEXADA -----
func crear_piramide_L_indexada() -> ArrayMesh:
	
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# --- Vértices base ---
	var p0 = Vector3(0, 0, 0)
	var p1 = Vector3(1, 0, 0)
	var p2 = Vector3(1, 0, 0.5)
	var p3 = Vector3(0.5, 0, 0.5)
	var p4 = Vector3(0.5, 0, 1)
	var p5 = Vector3(0, 0, 1)
	var apex = Vector3(0, 1, 0)

	# --- Añadimos los vértices ---
	var vertices = [p0, p1, p2, p3, p4, p5, apex]
	var UP = Vector3(0, 1, 0)	# Normal apuntando hacia arriba
	
	for v in vertices:
		st.set_normal(UP) # valor inicial
		st.add_vertex(v)

	# Triángulos para la base
	# todos los triángulos que se añaden con add_index() usarán normal DOWN, 
	# hasta que se llama otra vez a set_normal() con otro valor.
	var DOWN = Vector3(0, -1, 0)   # Normal de la base, que mira hacia abajo
	st.set_normal(DOWN)  # Establecemos la normal para los triángulos de la base
	
	st.add_index(0)  # p0
	st.add_index(5)  # p4
	st.add_index(4)  # p5

	st.add_index(0)
	st.add_index(4)
	st.add_index(3)

	st.add_index(0)
	st.add_index(3)
	st.add_index(1)

	st.add_index(1)
	st.add_index(3)
	st.add_index(2)

	# Caras laterales (usando apex = índice 6)
	st.set_normal(UP)
	st.add_index(6); st.add_index(4); st.add_index(5)
	st.add_index(6); st.add_index(3); st.add_index(4)
	st.add_index(6); st.add_index(2); st.add_index(3)
	st.add_index(6); st.add_index(1); st.add_index(2)
	st.add_index(6); st.add_index(0); st.add_index(1)
	st.add_index(6); st.add_index(5); st.add_index(0)

	return st.commit()
