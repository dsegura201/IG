## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends Node

## -----------------------------------------------------------------------------
## Función que calcula las normales promedio de los vértices de una malla, 
## a partir de la tabla de posiciones de vértices y la tabla de triángulos
##
## Devuelve un PackedVector3Array con una normal por vértice.
## -----------------------------------------------------------------------------
func calcNormales(verts: PackedVector3Array, 
				  tris: PackedInt32Array) -> PackedVector3Array:
	# Paso 1: comprobar precondiciones
	assert(verts.size() >= 3, "CalcNormales: la malla debe tener al menos 3 vértices")
	assert(tris.size() % 3 == 0, "CalcNormales: el número de enteros en 'tris' debe ser múltiplo de 3")
	
	var nv: int = verts.size()       # número de vértices
	var nt: int = tris.size() / 3    # número de triángulos
	
	# Paso 2: inicializa normales a cero
	var normales := PackedVector3Array()
	normales.resize(nv)
	for i in range(nv):
		normales[i] = Vector3.ZERO
	
	# Paso 3: sumar en cada vértice las normales de sus triángulos adyacentes
	for it in range(nt):
		var t := Vector3i(tris[3*it+0], tris[3*it+1], tris[3*it+2])
		var a := verts[t.x]
		var b := verts[t.y]
		var c := verts[t.z]
		
		# IMPORTANTE: usar (b - a).cross(c - a) para normales correctas CCW
		var normalv := (c - a).cross(b - a).normalized()
		
		for iv in [t.x, t.y, t.z]:
			normales[iv] += normalv
	
	# Paso 4: normalizar normales
	for iv in range(nv):
		normales[iv] = normales[iv].normalized()
	
	return normales

## -----------------------------------------------------------------------------
##
## Función de parametrización de un toroide o donut 
##
##    u = 1er parámetro (entre 0 y 1)
##    v = 2o parámetro (entre 0 y 1)
##    R  = radio mayor 
##    r  = radio menor
##
## Devuelve la posición 3D correspondiente a (u, v).
## -----------------------------------------------------------------------------
func ParamDonut(u: float, v: float, r: float, R: float) -> Vector3:
	var cu := cos(2.0 * PI * u)
	var su := sin(2.0 * PI * u)
	var cv := cos(2.0 * PI * v)
	var sv := sin(2.0 * PI * v)
	return Vector3((R + r * cv) * cu, (R + r * cv) * su, r * sv)

## -----------------------------------------------------------------------------
## 
## Genera una tabla de triángulos (índices) con topología toroidal.
## Añade los índices a 'indices'.
##
##    nu = número de divisiones del 1er parámetro
##    nv = número de divisiones del 2º parámetro	
## -----------------------------------------------------------------------------
func GenTriToroidal(nu: int, nv: int, indices: PackedInt32Array) -> void:
	for i in range(nu):
		var isig = (i + 1) % nu
		for j in range(nv):
			var jsig = (j + 1) % nv
			var i00 = i    * nv + j
			var i01 = i    * nv + jsig
			var i10 = isig * nv + j
			var i11 = isig * nv + jsig
			
			# Dos triángulos por cuadrilátero
			indices.append(i00); indices.append(i11); indices.append(i10)
			indices.append(i00); indices.append(i01); indices.append(i11)

## -----------------------------------------------------------------------------
## 
## Función que genera un toroide (Donut), con 'nu x nv' vértices 
## (como una malla indexada con vértices compartidos entre triángulos adyacentes)
##
##    vertices : tabla de vértices (añade)
##    indices  : tabla de índices (añade)
##    nu       : divisiones en dirección U
##    nv       : divisiones en dirección V
##    R        : radio mayor 
##    r        : radio menor
## -----------------------------------------------------------------------------
func generarDonut(vertices: PackedVector3Array, 
				  indices: PackedInt32Array, 
				  nu: int = 128, nv: int = 32,   
				  R: float = 1.2, r: float = 0.4) -> void:
	
	# Genera vértices con la geometría de un donut
	for i in range(nu):
		for j in range(nv):
			vertices.append(ParamDonut(float(i)/nu, float(j)/nv, r, R)) 

	# Genera los triángulos con topología toroidal (la de un donut)	
	GenTriToroidal(nu, nv, indices)

## -----------------------------------------------------------------------------
## Genera un cubo usando 8 vértices compartidos y 12 triángulos (6 caras)
## INDEXADA
## -----------------------------------------------------------------------------
func generarCubo8(vertices: PackedVector3Array, indices: PackedInt32Array) -> void:
	
	const V := 1.0  

	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------

	# --- VÉRTICES INFERIORES (y = -V) ---
	vertices.append(Vector3(-V, -V,  V)) # 0: Frente - Izquierda - Abajo
	vertices.append(Vector3( V, -V,  V)) # 1: Frente - Derecha  - Abajo
	vertices.append(Vector3( V, -V, -V)) # 2: Atrás  - Derecha  - Abajo
	vertices.append(Vector3(-V, -V, -V)) # 3: Atrás  - Izquierda- Abajo

	# --- VÉRTICES SUPERIORES (y = +V) ---
	vertices.append(Vector3(-V,  V,  V)) # 4: Frente - Izquierda - Arriba
	vertices.append(Vector3( V,  V,  V)) # 5: Frente - Derecha  - Arriba
	vertices.append(Vector3( V,  V, -V)) # 6: Atrás  - Derecha  - Arriba
	vertices.append(Vector3(-V,  V, -V)) # 7: Atrás  - Izquierda- Arriba

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	
	# --- CARA FRONTAL (z = +V) ---
	indices.append_array([0, 5, 1, 
	0, 4, 5])

	# --- CARA DERECHA (x = +V) ---
	indices.append_array([1, 6, 2, 
	1, 5, 6])

	# --- CARA TRASERA (z = -V) ---
	indices.append_array([2, 7, 3, 
	2, 6, 7])

	# --- CARA IZQUIERDA (x = -V) ---
	indices.append_array([3, 4, 0, 
	3, 7, 4])

	# --- CARA SUPERIOR (y = +V) ---
	indices.append_array([5, 7, 6, 
	5, 4, 7])

	# --- CARA INFERIOR (y = -V) ---
	indices.append_array([3, 0, 1, 
	3, 1, 2])

## -----------------------------------------------------------------------------
## Genera un cubo con 24 vértices (4 por cada cara) — útil para normales y UVs independientes
## NO INDEXADA
## -----------------------------------------------------------------------------
func generarCubo24(vertices: PackedVector3Array, indices: PackedInt32Array) -> void:
	
	const V := 1.0  # Semilado del cubo

	# -------------------------------------------------------------------------
	# 1) CREACIÓN DE VÉRTICES
	# -------------------------------------------------------------------------

	# --- VÉRTICES INFERIORES (y = -V) ---

	# Adelante - Izquierda - Abajo
	vertices.append(Vector3(-V, -V,  V)) #  0: frontal
	vertices.append(Vector3(-V, -V,  V)) #  1: inferior
	vertices.append(Vector3(-V, -V,  V)) #  2: izquierda

	# Adelante - Derecha - Abajo
	vertices.append(Vector3( V, -V,  V)) #  3: frontal
	vertices.append(Vector3( V, -V,  V)) #  4: inferior
	vertices.append(Vector3( V, -V,  V)) #  5: derecha

	# Atrás - Derecha - Abajo
	vertices.append(Vector3( V, -V, -V)) #  6: trasera
	vertices.append(Vector3( V, -V, -V)) #  7: inferior
	vertices.append(Vector3( V, -V, -V)) #  8: derecha

	# Atrás - Izquierda - Abajo
	vertices.append(Vector3(-V, -V, -V)) #  9: trasera
	vertices.append(Vector3(-V, -V, -V)) # 10: inferior
	vertices.append(Vector3(-V, -V, -V)) # 11: izquierda

	# --- VÉRTICES SUPERIORES (y = +V) ---

	# Adelante - Izquierda - Arriba
	vertices.append(Vector3(-V,  V,  V)) # 12: frontal
	vertices.append(Vector3(-V,  V,  V)) # 13: superior
	vertices.append(Vector3(-V,  V,  V)) # 14: izquierda

	# Adelante - Derecha - Arriba
	vertices.append(Vector3( V,  V,  V)) # 15: frontal
	vertices.append(Vector3( V,  V,  V)) # 16: superior
	vertices.append(Vector3( V,  V,  V)) # 17: derecha

	# Atrás - Derecha - Arriba
	vertices.append(Vector3( V,  V, -V)) # 18: trasera
	vertices.append(Vector3( V,  V, -V)) # 19: superior
	vertices.append(Vector3( V,  V, -V)) # 20: derecha

	# Atrás - Izquierda - Arriba
	vertices.append(Vector3(-V,  V, -V)) # 21: trasera
	vertices.append(Vector3(-V,  V, -V)) # 22: superior
	vertices.append(Vector3(-V,  V, -V)) # 23: izquierda

	# -------------------------------------------------------------------------
	# 2) DEFINICIÓN DE TRIÁNGULOS (ÍNDICES)
	# -------------------------------------------------------------------------
	
	# --- CARA FRONTAL ---
	indices.append_array([0, 15, 3, 
	0, 12, 15])

	# --- CARA DERECHA ---
	indices.append_array([5, 20, 8, 
	5, 17, 20])

	# --- CARA TRASERA ---
	indices.append_array([6, 21, 9, 
	6, 18, 21])

	# --- CARA IZQUIERDA ---
	indices.append_array([11, 14, 2, 
	11, 23, 14])

	# --- CARA SUPERIOR ---
	indices.append_array([16, 22, 19, 
	16, 13, 22])

	# --- CARA INFERIOR ---
	indices.append_array([10, 1, 4, 
	10, 4, 7])
