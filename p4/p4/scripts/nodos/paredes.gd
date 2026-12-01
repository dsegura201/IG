
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends Node3D

@export var textura: Texture2D
 
func _ready():
	
	crear_plano_uv(6, 1.0, 90, 0,  Vector3(0, 5.5, -6.0))
	crear_plano_uv(6, 4,   90, 90, Vector3(6.0, 5.5, 0))

# Función que CONSTRUYE un plano procedimentalmente (con SurfaceTool),
# asignando vértices, normales y coordenadas UV, y luego lo instancia en la escena.
#
# Parámetros:
# - size: "semilado" del plano en X y Z (el plano va de -size a +size).
# - escala_uv: factor para escalar las UVs (sirve para repetir la textura).
# - rx: rotación en grados sobre el eje X del MeshInstance creado.
# - rz: rotación en grados sobre el eje Z del MeshInstance creado.
# - pos: posición final del plano en el mundo/escena.
func crear_plano_uv( size: float, escala_uv: float,rx:float, rz:float, pos : Vector3 ):
	
	# Crear SurfaceTool para construir la malla
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Normal del plano (hacia arriba)
	var normal = Vector3.UP

	# Vértices del plano (en XZ)
	var p0 = Vector3(-size, 0, -size)
	var p1 = Vector3( size, 0, -size)
	var p2 = Vector3( size, 0,  size)
	var p3 = Vector3(-size, 0,  size)

	# Coordenadas UV (escaladas para repetir textura)
	var uv0 = Vector2(0, 0)
	var uv1 = Vector2(escala_uv, 0)
	var uv2 = Vector2(escala_uv, escala_uv)
	var uv3 = Vector2(0, escala_uv)

	# Primer triángulo
	st.set_normal(normal)
	st.set_uv(uv0)
	st.add_vertex(p0)

	st.set_normal(normal)
	st.set_uv(uv1)
	st.add_vertex(p1)

	st.set_normal(normal)
	st.set_uv(uv2)
	st.add_vertex(p2)

	# Segundo triángulo
	st.set_normal(normal)
	st.set_uv(uv2)
	st.add_vertex(p2)

	st.set_normal(normal)
	st.set_uv(uv3)
	st.add_vertex(p3)

	st.set_normal(normal)
	st.set_uv(uv0)
	st.add_vertex(p0)

	# Crear la malla
	var mesh = st.commit()

	# Instancia de la malla
	var mi = MeshInstance3D.new()
	mi.mesh = mesh

	# Crear material con textura
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = textura
	mat.uv1_offset = Vector3.ZERO
	
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	mat.uv1_scale = Vector3(1, 1, 1)

	mi.material_override = mat

	# Rotación y posición
	mi.rotation.x = deg_to_rad(rx)
	mi.rotation.z = deg_to_rad(rz)
	mi.position = pos

	add_child(mi)
