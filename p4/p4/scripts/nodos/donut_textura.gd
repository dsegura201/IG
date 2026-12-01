
## Nombre: David,
## Apellidos: Segura Sánchez,
## Titulación: GIM
## Email: dsegura201@correo.ugr.es
## DNI o pasaporte: 77034074

extends MeshInstance3D

# Tipo de mapeado UV:
# 0 -> UVs basadas en ángulo / radio
# 1 -> UVs basadas en coordenadas cartesianas
@export_enum("Polar", "Cartesiano") var modo_uv: int = 0

# Número de repeticiones de la textura en el eje U.
@export var tile_u: float = 3.0

# Número de repeticiones de la textura en el eje V.
@export var tile_v: float = 1.5

# Pequeño valor epsilon para evitar problemas numéricos
# (por ejemplo divisiones por cero o vértices degenerados).
@export var epsilon: float = 0.0005

func _ready() -> void:

	mesh = Utilidades.generarDonutUV(modo_uv, epsilon, tile_u, tile_v)

	var material := StandardMaterial3D.new()

	# Cargar una textura desde disco y asignarla como albedo.
	material.albedo_texture = Utilidades.CargarTextura(
		"res://texturas/ea-textura-cuadricula.jpeg"
	)

	material.cull_mode = BaseMaterial3D.CULL_DISABLED

	# Aplicar el material al objeto.
	material_override = material
