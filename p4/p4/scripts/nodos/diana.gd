
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends MeshInstance3D

# Subdivisiones angulares.
@export var segmentos_ang: int = 128

# Subdivisiones radiales.
@export var anillos_rad: int = 72

# Radio máximo del disco.
@export var radio: float = 1.25

# Tipo de mapeado UV:
# 0 -> polar (u=ángulo, v=radio)
# 1 -> cartesiano (u,v a partir de x,z)
@export_enum("Polar", "Cartesiano") var modo_uv: int = 0

@export var tiling_u: float = 2.0
@export var tiling_v: float = 1.5

# Textura a aplicar 
@export var tex_albedo: Texture2D = load("res://texturas/ea-textura-cuadricula.jpeg")

# Si es true, rota el disco para que quede "vertical" (tipo pared).
# Si es false, lo deja como suelo (plano XZ).
@export var poner_vertical: bool = true

func _ready() -> void:

	mesh = construir_disco_uv(segmentos_ang, anillos_rad, radio, modo_uv, tiling_u, tiling_v)

	# Orientación opcional:
	# - Vertical: rota 90º alrededor de X.
	# - Horizontal: no se rota.
	if poner_vertical:
		transform = Transform3D().rotated(Vector3(1, 0, 0), PI * 0.5)

	var material := StandardMaterial3D.new()
	material.albedo_texture = tex_albedo
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material
	
# Crea un disco con:
# - (anillos + 1) anillos de vértices (incluye el centro r=0)
# - cada anillo tiene (seg_ang) vértices alrededor
# - índices generados en tiras entre anillos: 2 triángulos por "celda"
#
# Parámetros:
#  seg_ang: divisiones alrededor (mínimo 3)
#  anillos: divisiones hacia fuera (mínimo 1)
#  r_max: radio máximo (>0)
#  uv_mode: 0 polar, 1 cartesiano
#  rep_u, rep_v: repeticiones UV
func construir_disco_uv(seg_ang: int, anillos: int, r_max: float, uv_mode: int, rep_u: float, rep_v: float) -> ArrayMesh:

	# Comprobaciones para evitar mallas inválidas.
	assert(seg_ang >= 3, "segmentos_ang debe ser >= 3")
	assert(anillos >= 1, "anillos_rad debe ser >= 1")
	assert(r_max > 0.0, "radio debe ser > 0")

	var vertices := PackedVector3Array()
	var idx := PackedInt32Array()
	var uv := PackedVector2Array()

	# ------------------------------------------------------------
	# 1) GENERACIÓN DE VÉRTICES Y UVs
	# ------------------------------------------------------------
	# Creamos anillos desde el centro (ir=0) hasta el borde (ir=anillos).
	# Para cada anillo, creamos seg_ang puntos repartidos en [0, 2PI).
	
	for ir in range(anillos + 1):

		# t_r es una interpolación 0..1 que indica "qué lejos del centro" estamos.
		var t_r: float = float(ir) / float(anillos)

		# Radio real del anillo actual.
		var r: float = r_max * t_r

		for ia in range(seg_ang):

			# t_a es una interpolación 0..1 a lo largo del ángulo.
			var t_a: float = float(ia) / float(seg_ang)

			# Ángulo en radianes.
			var ang: float = TAU * t_a  # TAU = 2*PI 

			# Coordenadas del punto en el plano XZ.
			var px: float = r * cos(ang)
			var pz: float = r * sin(ang)

			# Añadimos el vértice en Y=0 (disco en plano XZ).
			vertices.append(Vector3(px, 0.0, pz))

			# UVs según modo:
			if uv_mode == 0:
				# UV POLAR:
				#  U avanza con el ángulo (0..1 -> 0..rep_u)
				#  V avanza con el radio  (0..1 -> 0..rep_v)
				uv.append(Vector2(t_a * rep_u, t_r * rep_v))
			else:
				# UV CARTESIANO:
				# Normalizamos px,pz a [0,1] usando r_max para que el disco ocupe el cuadrado UV.
				# Luego multiplicamos por repeticiones.
				var u := (((px / r_max) + 1.0) * 0.5) * rep_u
				var v := (((pz / r_max) + 1.0) * 0.5) * rep_v
				uv.append(Vector2(u, v))

	# ------------------------------------------------------------
	# 2) GENERACIÓN DE ÍNDICES (TRIÁNGULOS)
	# ------------------------------------------------------------
	
	# Entre el anillo ir y el ir+1 hay una "tira" de quads.
	# Cada quad se triangula en 2 triángulos.
	#
	# NOTA:
	# Usamos (ia_next = (ia+1)%seg_ang) para cerrar el círculo.
	for ir in range(anillos):
		for ia in range(seg_ang):

			var ia_next := (ia + 1) % seg_ang

			# Índices de la celda (quad) formada por:
			# (ir, ia) ---- (ir, ia_next)
			#    |              |
			# (ir+1, ia) -- (ir+1, ia_next)
			var i00 := ir * seg_ang + ia
			var i01 := ir * seg_ang + ia_next
			var i10 := (ir + 1) * seg_ang + ia
			var i11 := (ir + 1) * seg_ang + ia_next

			# Triángulos:
			# Elegimos un orden para que las normales salgan bien.
			# tri1: i00 - i11 - i10
			# tri2: i00 - i01 - i11
			idx.append_array([i00, i11, i10])
			idx.append_array([i00, i01, i11])

	# ------------------------------------------------------------
	# 3) NORMALES
	# ------------------------------------------------------------
	
	# Calculamos normales por vértice en base a la geometría y los triángulos.
	var normales := Utilidades.calcNormales(vertices, idx)

	# ------------------------------------------------------------
	# 4) CONSTRUIR ArrayMesh
	# ------------------------------------------------------------
	
	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)

	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = idx
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_TEX_UV] = uv

	var resultado := ArrayMesh.new()
	resultado.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	return resultado
