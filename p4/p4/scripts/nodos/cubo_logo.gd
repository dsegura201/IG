
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends MeshInstance3D

func _ready():
	
	var cubo = MeshInstance3D.new()
	cubo.mesh = ArrayMeshCubo24_CCT()
	
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = CargarTextura("res://texturas/logo-ugr-cuadr-opaco.png")
	cubo.material_override = mat
	
	add_child(cubo)

# Función que carga una textura desde un archivo usando Image -> ImageTexture.
#
# Parámetros:
# - arch: ruta del recurso (res://...)
#
# Devuelve:
# - ImageTexture lista para usar en materiales.
func CargarTextura( arch : String ) -> ImageTexture :
	
	## Crear un objeto 'Image' con la imgen
	var imagen := Image.new()
	assert( imagen.load(arch) == OK, "Error cargando '"+arch+"'." )
	
	## Crear un objeto 'ImageTexture' a partir del objeto 'Image'
	var textura := ImageTexture.create_from_image( imagen )
	#print("Textura cargada desde archivo: '",arch,"'.")
	
	## devolver la textura
	return textura

# Función que construye y devuelve un ArrayMesh de un cubo.
# "Cubo24" significa: 6 caras * 4 vértices por cara = 24 vértices.
# Esto es importante para UVs: cada cara tiene sus UVs independientes (no comparte vértices).
#
# Devuelve:
# - ArrayMesh con vértices, triángulos, normales y UVs.
func ArrayMeshCubo24_CCT() -> ArrayMesh:
	
	const D := 1
	
	var vertices := PackedVector3Array([
		Vector3(-D,-D, D), 
		Vector3( D,-D, D), 
		Vector3( D, D, D), 
		Vector3(-D, D, D), 

		Vector3( D,-D,-D), 
		Vector3(-D,-D,-D),
		Vector3(-D, D,-D), 
		Vector3( D, D,-D), 

		Vector3( D,-D, D), 
		Vector3( D,-D,-D),
		Vector3( D, D,-D), 
		Vector3( D, D, D),
		
		Vector3(-D,-D,-D),
		Vector3(-D,-D, D), 
		Vector3(-D, D, D), 
		Vector3(-D, D,-D), 
		
		Vector3(-D, D, D),
		Vector3( D, D, D), 
		Vector3( D, D,-D), 
		Vector3(-D, D,-D), 

		Vector3(-D,-D,-D),
		Vector3( D,-D,-D), 
		Vector3( D,-D, D), 
		Vector3(-D,-D, D)  
	])
	
	var triangulos := PackedInt32Array([
		
		0,2,1,  0,3,2,
		4,6,5,  4,7,6,
		8,10,9, 8,11,10,
		12,14,13, 12,15,14,
		16,18,17, 16,19,18,
		20,22,21, 20,23,22
	])
	
	var normales := Utilidades.calcNormales(vertices, triangulos)
	
	var uv_cara := PackedVector2Array([
		Vector2(0,1),  # infe-izq
		Vector2(1,1),  # inf-dcha 
		Vector2(1,0),  # sup-dcha
		Vector2(0,0)   # sup-izq
	])
	
	# Array final de UVs para los 24 vértices.
	var uvs := PackedVector2Array([])
	
	# Repetir el patrón uv_cara 6 veces (una por cara).
	for i in range(6):
		uvs.append_array(uv_cara)
	
	var tablas : Array = []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX]   = vertices
	tablas[Mesh.ARRAY_INDEX]    = triangulos
	tablas[Mesh.ARRAY_NORMAL]   = normales
	tablas[Mesh.ARRAY_TEX_UV]   = uvs  
	
	# Crear y devolver el ArrayMesh.
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tablas)
	
	return mesh
