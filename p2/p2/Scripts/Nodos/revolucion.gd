
## Nombre: David, 
## Apellidos: Segura Sánchez, 
## Titulación: GIM
## Email: dsegura201@correo.ugr.es, 
## DNI o pasaporte: 77034074J

extends MeshInstance3D

func _ready():
	
	const N := 64
	
	# const RADIO_ESFERA := 0.5
	# const N_SEGMENTOS := 64
	
	const RADIO_CILINDRO := 0.5
	const ALTURA_CILINDRO := 1.5
	
	var vertices := PackedVector3Array([])
	var indices := PackedInt32Array([])
	
	# var perfil_1 = generar_perfil_objeto()
	var perfil_2 = generar_perfil_cilindro(RADIO_CILINDRO, ALTURA_CILINDRO)

	Utilidades2.generar_malla_revolucion(perfil_2, N, vertices, indices)
	var normales = Utilidades.calcNormales(vertices, indices)

	# Crear la tabla de arrays que describe la superficie
	var tablas := []
	tablas.resize(Mesh.ARRAY_MAX)
	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = indices
	tablas[Mesh.ARRAY_NORMAL] = normales
	
	mesh = ArrayMesh.new() ## crea malla en modo diferido, vacía
	mesh.add_surface_from_arrays( Mesh.PRIMITIVE_TRIANGLES, tablas )
	
	## Crear un material
	var mat := StandardMaterial3D.new() 
	mat.albedo_color = Color(0.489, 0.0, 0.89, 1.0)
	mat.metallic = 0.3
	mat.roughness = 0.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL	
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	material_override = mat

##############################################################################
##############################################################################

## Genera el perfil de un objeto cualquiera
func generar_perfil_objeto() -> PackedVector2Array:
	
	var perfil := PackedVector2Array()

	# Añadimos punto a punto 
	perfil.append(Vector2(0.0, 0.0))
	perfil.append(Vector2(0.3, 0.0))
	perfil.append(Vector2(0.3, 0.2))
	perfil.append(Vector2(0.15, 0.25))
	perfil.append(Vector2(0.15, 0.4))
	perfil.append(Vector2(0.25, 0.45))
	perfil.append(Vector2(0.1, 0.6))
	perfil.append(Vector2(0.0, 0.6))

	return perfil

##############################################################################

## Genera el perfil de una esfera (semicírculo) en el plano X-Y.
func generar_perfil_esfera(radio: float, segmentos: int) -> PackedVector2Array:
	
	var perfil := PackedVector2Array()
	
	for i in range(segmentos + 1):
		var ang := PI * float(i) / segmentos                 
		var x := radio * sin(ang)         
		var y := radio * cos(ang)          
		perfil.append(Vector2(x, y))
	
	return perfil
	
##############################################################################

## Genera el perfil de un cilindro
func generar_perfil_cilindro(radio: float, altura: float) -> PackedVector2Array:
	
	var p := PackedVector2Array()

	# Tapa superior 
	p.append(Vector2(0,  altura * 0.5))
	
	# Borde superior
	p.append(Vector2(radio, altura * 0.5))
	
	# Borde inferior
	p.append(Vector2(radio, -altura * 0.5))
	
	# Tapa inferior 
	p.append(Vector2(0, -altura * 0.5))

	return p
	
##############################################################################

## Genera el perfil de un cono TAPADO
func generar_perfil_cono(radio: float, altura: float) -> PackedVector2Array:
	
	var perfil := PackedVector2Array()

	# Vértice del cono
	perfil.append(Vector2(0, altura))

	# Borde de la base
	perfil.append(Vector2(radio, 0))

	# Centro de la base (cierra la tapa)
	perfil.append(Vector2(0, 0))

	return perfil

##############################################################################
##############################################################################
