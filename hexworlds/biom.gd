class_name Biom

extends Node

var water_material = preload("res://water_shader_mat.tres")

var type: int
var polygons: Array[WorldPolygon]

func _init(_type: int, _polygons: Array[WorldPolygon]) -> void:
	type = _type
	polygons = _polygons
	
func get_vertices():
	var verts: PackedVector3Array = []
	for p in polygons:
		verts.append_array(p.vertices)
	return verts
		
func get_reduced_vertices():
	var verts: PackedVector3Array = []
	for p in polygons:
		verts.append_array(p.reduced_vertices)
	return verts
			 
func get_indices():
	var indices: PackedInt32Array = []
	var offset: int = 0
	
	for p in polygons:
		for i in p.indices:
			indices.append(i+offset)
		offset += p.next_index
	return indices

#TODO #Maybe call the polygon calc uvs from here rather than directly?
func get_uvs():
	var uvs: PackedVector2Array = []
	for p in polygons:
		uvs.append_array(p.uv_mapping)
	return uvs

func get_edges():
	var edges: PackedVector3Array = []
	for p in polygons:
		edges.append_array(p.edge_vertices)
	return edges
