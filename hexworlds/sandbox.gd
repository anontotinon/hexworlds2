extends Node3D

var worldgen: WorldGenerator
var mesh_handler: MeshHandler
var biom_types: int
var color: Color
var vertices: PackedVector3Array
var indices: PackedInt32Array

func _ready() -> void:
	#biom_types = WorldPolygon.BIOM_TYPES
	
	worldgen = WorldGenerator.new(12, 100)
	
	#TODO Move all this to worldgen?
	for biom in worldgen.bioms:
		#vertices = biom.get_vertices()
		vertices = biom.get_reduced_vertices()
		
		#FIXME Ugly vars
		var reduced: PackedVector3Array = biom.get_reduced_vertices()
		var uvs: PackedVector2Array = biom.get_uvs()
		var material = null
		
		indices = biom.get_indices()
		if biom.type == 2:
			
			material = load("res://water_shader_mat.tres")
			color = Color.AQUA
		else:
			color = Color.WEB_GREEN
		
		if len(vertices) > 0:
			mesh_handler = MeshHandler.new(reduced, color, true, indices, uvs, get_edge_data(biom.get_edges(), reduced), material) #uvs
			add_child(mesh_handler.mesh_instance)

func get_edge_data(poly_edges, reduced_vertices):
	
	var edge_data: PackedByteArray
	var edge = 0
	var true_edge = 0	
	#var v: Vector3
	for v in reduced_vertices:
		#v = reduced_vertices[i]
		if poly_edges.has(v):
			edge = 255
			true_edge = int(len(worldgen.vertex_information[v]) > 1) * 255
		else:
			edge = 0
			true_edge = 0
		edge_data.append_array([edge, true_edge, 0, 0])
	return edge_data
	
