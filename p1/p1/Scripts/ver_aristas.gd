
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends Node3D

func _ready():
	aplicar_wireframe(self)

func aplicar_wireframe(nodo):
	for child in nodo.get_children():
		if child is MeshInstance3D and child.mesh:
			var mat = StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.wireframe = true
			mat.albedo_color = Color(1, 1, 1)
			child.material_override = mat
		elif child is Node3D:
			aplicar_wireframe(child)
