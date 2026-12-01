
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends Node

## -----------------------------------------------------------------------------
## Genera una malla por revolución alrededor del eje Y.
##
##  - perfil   : puntos en el plano X-Y (PackedVector2Array).
##              Cada punto es (x,y), donde:
##                  x = distancia al eje Y (radio)
##                  y = altura
##  - n_copias : número de divisiones angulares de la revolución (≥ 3).
##  - vertices : salida → tabla de vértices en 3D (PackedVector3Array).
##  - indices  : salida → tabla de índices de triángulos (PackedInt32Array).
##
## La función:
##   1) “clona” el perfil girándolo en torno al eje Y, generando todos
##      los vértices de la superficie.
##   2) conecta los puntos entre copias consecutivas formando cuadriláteros,
##      que se dividen en 2 triángulos (malla indexada).
## -----------------------------------------------------------------------------
static func generar_malla_revolucion(
		perfil: PackedVector2Array, 
		n_copias: int,
		vertices: PackedVector3Array, 
		indices: PackedInt32Array) -> void:
	
	# Número de puntos del perfil original (en 2D)
	var n_puntos = perfil.size()

	# Comprobación básica: hace falta al menos un segmento (2 puntos)
	# y al menos 3 copias para que exista “volumen” al girar.
	if n_puntos < 2 or n_copias < 3:
		push_error("Perfil demasiado corto o pocas copias")
		return


	# -------------------------------------------------------------------------
	# 1) GENERACIÓN DE VÉRTICES 3D POR REVOLUCIÓN
	# -------------------------------------------------------------------------
	#
	# Recorremos cada “copia” angular del perfil.
	# Para cada copia calculamos un ángulo theta, y giramos todos los puntos.
	#
	# Fórmula de revolución alrededor del eje Y:
	#   (x, y)  →  ( x * cos(theta), y, x * sin(theta) )
	# -------------------------------------------------------------------------
	for i in range(n_copias):

		# Ángulo de esta copia (de 0 a 2π)
		var theta = TAU * i / float(n_copias)  # TAU = 2π (constante de Godot)

		# Precalculamos coseno y seno para no repetir operaciones en el bucle.
		var cos_t = cos(theta)
		var sin_t = sin(theta)
		
		# Recorremos todos los puntos del perfil original
		for p in perfil:
			var x = p.x  # radio horizontal (distancia al eje Y)
			var y = p.y  # altura

			# Aplica la transformación por revolución
			var vx = x * cos_t    # coordenada X tras girar
			var vy = y            # Y se mantiene (altura)
			var vz = x * sin_t    # coordenada Z tras girar

			# Añadimos el vértice 3D a la lista de vértices
			vertices.append(Vector3(vx, vy, vz))


	# -------------------------------------------------------------------------
	# 2) GENERACIÓN DE TRIÁNGULOS (MALLA INDEXADA)
	# -------------------------------------------------------------------------
	#
	# Cada pareja de copias consecutivas del perfil define una “franja” de
	# cuadriláteros (uno por cada segmento del perfil 2D).
	# Cada cuadrilátero se divide en 2 triángulos:
	#
	#   a ---- d
	#   |    / |
	#   |   /  |
	#   |  /   |
	#   b ---- c
	#
	# donde:
	#   a = vértice j de la copia i
	#   b = vértice j de la copia siguiente
	#   c = vértice j+1 de la copia siguiente
	#   d = vértice j+1 de la copia i
	#
	# Indices en el array de vértices:
	#   - cada copia aporta n_puntos vértices
	#   - por eso el índice base de la copia i es: i * n_puntos
	# -------------------------------------------------------------------------
	for i in range(n_copias):

		# Índice de la copia siguiente (con módulo para cerrar la malla:
		# la última copia se conecta con la primera).
		var siguiente = (i + 1) % n_copias

		# Recorremos los segmentos del perfil (entre punto j y j+1)
		for j in range(n_puntos - 1):

			# Índices de los 4 vértices del cuadrilátero en el array global
			var a = i         * n_puntos + j
			var b = siguiente * n_puntos + j
			var c = siguiente * n_puntos + (j + 1)
			var d = i         * n_puntos + (j + 1)

			# Primer triángulo: a, b, c
			indices.append(a)
			indices.append(b)
			indices.append(c)

			# Segundo triángulo: a, c, d
			indices.append(a)
			indices.append(c)
			indices.append(d)
