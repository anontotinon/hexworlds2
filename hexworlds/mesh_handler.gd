class_name MeshHandler

extends Node



var mesh_instance: MeshInstance3D
var surface_array
var colors: PackedColorArray
var color: Color
var vertices: PackedVector3Array
var edge_data: PackedByteArray
var indices: PackedInt32Array
var normals: PackedVector3Array
var uvs: PackedVector2Array
var reduced: bool
var center: Vector3

func _init(	_vertices: PackedVector3Array, 
			_color: Color, 
			_reduced: bool, 
			_indices: PackedInt32Array = [], 
			_uvs: PackedVector2Array = [],
			_edge_data: PackedByteArray = [],
			material = null
			) -> void:
	
	vertices = _vertices
	color = _color
	reduced = _reduced
	indices = _indices
	edge_data = _edge_data
	uvs = _uvs
	
	calculate_center()
	set_simple_normals()
	set_simple_colors()
	
		
	# Initialize the ArrayMesh.
	var arr_mesh = ArrayMesh.new()
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	if reduced:
		arrays[Mesh.ARRAY_INDEX] = indices
	
	if not uvs.is_empty():
		arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_CUSTOM0] = edge_data
	
	# Create the Mesh.
	arr_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh_instance = MeshInstance3D.new()
	
	# Create material and set to object
	if material != null:
		arr_mesh.surface_set_material(0, material)
	else:
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		arr_mesh.surface_set_material(0, mat)
	
	# Finito
	mesh_instance.mesh = arr_mesh	

func calculate_center():
	for v in vertices:
		center += v
	center = center/len(vertices)

func set_simple_normals():
	for v in vertices:
		normals.append((v-center).normalized())

func set_simple_colors():
	for v in vertices:
		colors.append(color)
