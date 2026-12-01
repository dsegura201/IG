
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074

extends Node

## -----------------------------------------------------------------------------
## Genera una malla por revolución alrededor del eje Y
## perfil   : puntos en el plano XY (PackedVector2Array)
## n_copias : número de divisiones en la revolución (>=3)
## vertices : salida -> PackedVector3Array
## indices  : salida -> PackedInt32Array
## -----------------------------------------------------------------------------
static func generar_malla_revolucion(
		perfil: PackedVector2Array, 
		n_copias: int,
		vertices: PackedVector3Array, 
		indices: PackedInt32Array) -> void:
	
	var n_puntos = perfil.size()
	if n_puntos < 2 or n_copias < 3:
		push_error("Perfil demasiado corto o pocas copias")
		return

	# Crear vértices
	for i in range(n_copias):
		var theta = TAU * i / float(n_copias)  # TAU = 2π
		var cos_t = cos(theta)
		var sin_t = sin(theta)
		
		for p in perfil:
			var x = p.x
			var y = p.y
			var vx = x * cos_t
			var vy = y
			var vz = x * sin_t
			vertices.append(Vector3(vx, vy, vz))

	# Crear triángulos (dos por cada cuadrilátero)
	for i in range(n_copias):
		var siguiente = (i + 1) % n_copias
		for j in range(n_puntos - 1):
			var a = i * n_puntos + j
			var b = siguiente * n_puntos + j
			var c = siguiente * n_puntos + (j + 1)
			var d = i * n_puntos + (j + 1)

			indices.append(a); indices.append(b); indices.append(c)  # triángulo 1
			indices.append(a); indices.append(c); indices.append(d)  # triángulo 2
