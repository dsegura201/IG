
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends MeshInstance3D

## Aunque solo se pedía crear un cubo, con el objetivo de estudiar y 
## comprender un poco mejor lo que se estaba haciendo, se han creado
## 2 cubos diferentes: uno azul y otro rojo.

func _ready() -> void:

	############################################################
	# --- CUBO 1 --- (color rojo)
	############################################################

	var vertices1 := PackedVector3Array([])
	var indices1 := PackedInt32Array([])

	Utilidades.generarCubo8(vertices1, indices1)
	var normales1 := Utilidades.calcNormales(vertices1, indices1)

	var tablas1 : Array = []
	tablas1.resize(Mesh.ARRAY_MAX)
	tablas1[Mesh.ARRAY_VERTEX] = vertices1
	tablas1[Mesh.ARRAY_INDEX]  = indices1
	tablas1[Mesh.ARRAY_NORMAL] = normales1

	############################################################
	# --- CUBO 2 --- (color azul)
	############################################################

	var vertices2 := PackedVector3Array([])
	var indices2 := PackedInt32Array([])

	Utilidades.generarCubo8(vertices2, indices2)

	# Desplazar el cubo 2 para verlo separado
	for i in range(vertices2.size()):
		vertices2[i] += Vector3(3, 0, 0)

	var normales2 := Utilidades.calcNormales(vertices2, indices2)

	var tablas2 : Array = []
	tablas2.resize(Mesh.ARRAY_MAX)
	tablas2[Mesh.ARRAY_VERTEX] = vertices2
	tablas2[Mesh.ARRAY_INDEX]  = indices2
	tablas2[Mesh.ARRAY_NORMAL] = normales2

	############################################################
	# --- UNA SOLA MALLA CON DOS SUPERFICIES ---
	############################################################

	mesh = ArrayMesh.new()

	# Superficie 0 = cubo 1
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas1)

	# Superficie 1 = cubo 2
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas2)

	############################################################
	# --- ASIGNAR MATERIALES DIFERENTES A CADA SUPERFICIE ---
	############################################################

	# Material del cubo 1
	var mat1 := StandardMaterial3D.new()
	mat1.albedo_color = Color(1, 0.2, 0.2)  # rojo
	mat1.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mesh.surface_set_material(0, mat1)

	# Material del cubo 2
	var mat2 := StandardMaterial3D.new()
	mat2.albedo_color = Color(0.2, 0.2, 1)  # azul
	mat2.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mesh.surface_set_material(1, mat2)
