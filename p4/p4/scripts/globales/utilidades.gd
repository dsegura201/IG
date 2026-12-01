
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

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
## generarDonutUV(tipo, eps, reps_u, reps_v)
##
## Genera un donut (toro) como ArrayMesh y le asigna UVs en dos modos:
##  - tipo == 0: UVs por proyección cartesiana (usa CalcUVCamposAlturas)
##  - tipo != 0: UVs por parametrización (usa CalcUV) y luego aplica repeticiones
##
## Devuelve:
##  - ArrayMesh con vértices, índices, normales y UVs
## -----------------------------------------------------------------------------
func generarDonutUV(tipo: int, eps: float = 0.001, reps_u: float = 1.0, reps_v: float = 1.0) -> ArrayMesh:
	
	var vertices := PackedVector3Array([])
	var indices := PackedInt32Array([])

	# Generar geometría base del donut 
	generarDonut(vertices, indices)

	# Calcular normales por vértice a partir de la malla indexada
	var normales := calcNormales(vertices, indices)

	# Calcular UVs según modo
	var uvs: PackedVector2Array
	if tipo == 0:
		uvs = CalcUVCamposAlturas(vertices, eps, reps_u, reps_v)
	else:
		uvs = CalcUV(vertices)

		# Aplicar repeticiones multiplicando u y v
		for k in range(uvs.size()):
			var u := uvs[k].x * reps_u
			var v := uvs[k].y * reps_v
			uvs[k] = Vector2(u, v)

	# Construir tablas de arrays para ArrayMesh
	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = indices
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	return mesh
	
## -----------------------------------------------------------------------------
## ArrayMeshDiscoUV(n, m, r_max)
##
## Genera un disco (plano circular) usando anillos concéntricos:
##  - n: divisiones angulares (puntos alrededor)
##  - m: divisiones radiales (anillos desde el centro al borde)
##  - r_max: radio máximo
##
## UVs:
##  - u proporcional al ángulo (0..1)
##  - v proporcional al radio (0..1)
##
## Devuelve:
##  - ArrayMesh de un disco con UVs y normales
## -----------------------------------------------------------------------------
func ArrayMeshDiscoUV(n: int, m: int, r_max: float) -> ArrayMesh:
	
	assert(n >= 3, "n debe ser >= 3 (divisiones angulares)")
	assert(m >= 1, "m debe ser >= 1 (divisiones radiales)")
	assert(r_max > 0.0, "r_max debe ser > 0")

	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var uvs := PackedVector2Array()

	# ------------------------------------------------------------
	# 1) Vértices + UVs (anillos concéntricos)
	#   - (m+1) anillos, desde r=0 hasta r=r_max
	#   - n puntos por anillo
	# ------------------------------------------------------------
	
	for ir in range(m + 1):
		var r := r_max * float(ir) / float(m)
		var v_tex := float(ir) / float(m)   # v proporcional al radio

		for ia in range(n):
			var ang := 2.0 * PI * float(ia) / float(n)
			var x := r * cos(ang)
			var z := r * sin(ang)
			vertices.append(Vector3(x, 0.0, z))

			var u_tex := float(ia) / float(n)  # u proporcional al ángulo
			uvs.append(Vector2(u_tex, v_tex))

	# ------------------------------------------------------------
	# 2) Índices (2 triángulos por celda entre anillos)
	#    total: n*m pares de triángulos
	# ------------------------------------------------------------
	
	for ir in range(m):
		for ia in range(n):
			var ia2 := (ia + 1) % n

			var i00 := ir * n + ia
			var i01 := ir * n + ia2
			var i10 := (ir + 1) * n + ia
			var i11 := (ir + 1) * n + ia2

			# Dos triángulos por cuadrilátero
			indices.append_array([i00, i11, i10])
			indices.append_array([i00, i01, i11])

	# ------------------------------------------------------------
	# 3) Normales
	# ------------------------------------------------------------
	
	var normales := Utilidades.calcNormales(vertices, indices)

	# ------------------------------------------------------------
	# 4) Crear ArrayMesh
	# ------------------------------------------------------------
	
	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = indices
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	return mesh

## -----------------------------------------------------------------------------
## revolucionaUV(perfil, n)
##
## Genera una superficie de revolución a partir de un perfil 2D (radio, altura).
## - perfil: PackedVector2Array donde:
##      x = radio (distancia al eje Y)
##      y = altura
## - n: número de divisiones angulares (columnas)
##
## Crea:
##  - (n+1) columnas (para incluir el cierre en 360º en posición, aunque luego
##    NO conecta la última con la primera en índices, ver paso 3)
##
## UVs:
##  - u = i/n (0..1) alrededor
##  - v = distancia acumulada a lo largo del perfil (0..1), invertida (1-v)
##
## Devuelve:
##  - ArrayMesh con vértices, índices, normales, UVs
## -----------------------------------------------------------------------------
func revolucionaUV(perfil: PackedVector2Array, n: int = 200) -> ArrayMesh:
	
	assert(perfil.size() >= 2, "perfil debe tener al menos 2 puntos")
	assert(n >= 3, "n debe ser >= 3")

	var nv := perfil.size()        # vértices por perfil
	var ncols := n + 1             # copia extra a 360°
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var uvs := PackedVector2Array()

	vertices.resize(ncols * nv)
	uvs.resize(ncols * nv)

	# ------------------------------------------------------------
	# 1) Precalcular v (distancia acumulada a lo largo del perfil)
	# ------------------------------------------------------------
	
	var dist := PackedFloat32Array()
	dist.resize(nv)
	dist[0] = 0.0

	var total := 0.0
	for j in range(1, nv):
		total += perfil[j].distance_to(perfil[j - 1])
		dist[j] = total

	if total < 1e-6:
		total = 1.0

	# ------------------------------------------------------------
	# 2) Generar vértices + UVs a la vez
	#     u = i/n  (0..1)
	#     v = dist[j]/total (0..1)
	# ------------------------------------------------------------
	
	for i in range(ncols):
		var u := float(i) / float(n)       # i=0 -> 0, i=n -> 1
		var ang := 2.0 * PI * u
		var ca := cos(ang)
		var sa := sin(ang)

		for j in range(nv):
			var r := perfil[j].x
			var y := perfil[j].y

			var x := r * ca
			var z := r * sa

			var k := i * nv + j
			vertices[k] = Vector3(x, y, z)

			var v := dist[j] / total
			uvs[k] = Vector2(u, 1.0 - v)
	# ------------------------------------------------------------
	# 3) Índices: rejilla "abierta" (NO conectar última con primera)
	# ------------------------------------------------------------
	
	for i in range(n):               # solo 0..n-1 conectando con i+1
		var inext := i + 1
		for j in range(nv - 1):
			var i00 := i     * nv + j
			var i01 := i     * nv + (j + 1)
			var i10 := inext * nv + j
			var i11 := inext * nv + (j + 1)

			indices.append_array([i00, i11, i10])
			indices.append_array([i00, i01, i11])

	# ------------------------------------------------------------
	# 4) Normales + ArrayMesh
	# ------------------------------------------------------------
	
	var normales := Utilidades.calcNormales(vertices, indices)

	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX]  = indices
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	return mesh

## -----------------------------------------------------------------------------
## CalcUVCamposAlturas(vertices, eps, reps_u, reps_v)
##
## Calcula UVs mediante proyección cartesiana:
##  - u depende de x (normalizado entre min_x..max_x)
##  - v depende de z (normalizado entre min_z..max_z)
##
## Además permite repeticiones reps_u / reps_v (tiling).
## eps se usa como pequeño umbral (aunque aquí realmente no “corrige” mucho,
## solo hace un if por si cae muy cerca de 0).
##
## Devuelve:
##  - PackedVector2Array de UVs (uno por vértice)
## -----------------------------------------------------------------------------
func CalcUVCamposAlturas(vertices: PackedVector3Array, eps: float = 0.001, reps_u: float = 1.0, reps_v: float = 1.0) -> PackedVector2Array:
	
	assert(vertices.size() != 0, "necesito mas de 0 vertices")
	assert(reps_u != 0 or reps_v != 0, "No puedo poner texturas si no pongo una vez")

	var uvs := PackedVector2Array([])

	# Buscar mínimos y máximos en X y Z para normalizar
	var min_x = INF
	var max_x = -INF
	var min_z = INF
	var max_z = -INF

	for v in vertices:
		min_x = min(min_x, v.x)
		max_x = max(max_x, v.x)
		min_z = min(min_z, v.z)
		max_z = max(max_z, v.z)

	# Rangos; si alguno es 0, se fuerza a 1 para evitar división por cero
	var range_x = max_x - min_x
	var range_z = max_z - min_z
	if range_x == 0.0:
		range_x = 1.0
	if range_z == 0.0:
		range_z = 1.0

	# Para cada vértice, normalizar a [0,1] y aplicar repeticiones
	for v in vertices:
		var u_norm = (v.x - min_x) / range_x
		var v_norm = (v.z - min_z) / range_z

		# Aplicar repeticiones (tiling)
		var u = u_norm * reps_u
		if u < eps:
			u += 0.0  # (no cambia nada realmente; sirve de “umbral” simbólico)

		var vv = v_norm * reps_v
		if vv < eps:
			vv += 0.0  # idem

		uvs.append(Vector2(u, vv))

	return uvs

## -----------------------------------------------------------------------------
## CargarTextura(arch)
##
## Carga una imagen desde archivo (res://...) y la convierte en ImageTexture.
## Es útil cuando no exportas Texture2D y quieres cargar manualmente.
##
## Devuelve:
##  - ImageTexture lista para usar en materiales (albedo_texture, normal_texture, etc.)
## -----------------------------------------------------------------------------
func CargarTextura( arch : String ) -> ImageTexture :
	
	## Crear un objeto 'Image' con la imgen
	var imagen := Image.new()
	assert( imagen.load(arch) == OK, "Error cargando '"+arch+"'." )
	
	## Crear un objeto 'ImageTexture' a partir del objeto 'Image'
	var textura := ImageTexture.create_from_image( imagen )
	#print("Textura cargada desde archivo: '",arch,"'.")
	
	## devolver la textura
	return textura
	
## -----------------------------------------------------------------------------
## CalcUV(vertices)  (STATIC)
##
## Calcula UVs usando:
##  - u: ángulo alrededor del eje Y (atan2(z,x)), normalizado a [0,1]
##  - v: altura en Y normalizada a [0,1]
##
## Es típico para superficies de revolución / objetos “cilíndricos”.
##
## Devuelve:
##  - PackedVector2Array con UVs por vértice
## -----------------------------------------------------------------------------
static func CalcUV(vertices: PackedVector3Array) -> PackedVector2Array:
	var uvs := PackedVector2Array()

	# Escalas máximas 
	var max_u = 1.0
	var max_v = 1.0

	# Encontrar min_y y max_y para normalizar v
	var min_y = INF
	var max_y = -INF
	for p in vertices:
		min_y = min(min_y, p.y)
		max_y = max(max_y, p.y)

	# Evitar división por cero
	var denom = max_y - min_y
	if abs(denom) < 1e-6:
		denom = 1.0

	# Calcular UV por vértice
	for vtx in vertices:
		# u: ángulo alrededor del eje Y, mapeado a [0,1]
		var phi = atan2(vtx.z, vtx.x)
		var u = max_u * ((phi / (2 * PI)) + 0.5)

		# v: altura (y) normalizada a [0,1]
		var v = max_v * ((vtx.y - min_y) / denom)

		uvs.append(Vector2(u, v))

	return uvs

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
