class_name WorldPolygon

extends Node3D

#Variables
var vertices: PackedVector3Array = []
var reduced_vertices: PackedVector3Array = []
var indices: PackedInt32Array = []
var edge_vertices: PackedVector3Array = []
var center: Vector3 = Vector3.ZERO
var neighbours: Array[WorldPolygon]
var uv_mapping: PackedVector2Array = []
var is_pentagon : bool
var wgen_util: WorldGeneratorUtilizer
var next_index: int = 0
#NOTE Move to dict or new class. Will this crash?
enum BIOM_TYPES {PLAINS=0, FOREST=1, WATER=2, MOUNTAIN=3, WILDCARD=4, PENTAGON=5}
var biom : BIOM_TYPES

#Subdivide verts? 
func _init(_vertices: PackedVector3Array, _center: Vector3, _biom: BIOM_TYPES, _wgen_util: WorldGeneratorUtilizer) -> void:
	self.indices = []
	self.wgen_util = _wgen_util
	self.vertices = _vertices
	self.vertices = wgen_util.subdivide(4, _vertices) 
	self.center = _center
	self.biom = _biom
	self.is_pentagon = len(vertices) == 3*5
	
	#Force change to pentagon biom
	if self.is_pentagon:
		self.biom = BIOM_TYPES.PENTAGON
	
	
	
	#append_reduced_vertices()
	
	#Needs to happen first since call to vertex neighbours. 
	#Won't work with reduced vertices, I think.
	append_edge_vertices()
	reduce_vertices()
	set_uv_mappings()
		
#NOTE Local indices. Will need to be adjusted for biom mesh.
func reduce_vertices():
	var lookup: Dictionary = {}
	var red_verts: PackedVector3Array = []
	var i: int = 0
	for v in vertices:
		if not lookup.has(v):
			red_verts.append(v)
			lookup[v] = i
			i+=1
		indices.append(lookup[v])	
	reduced_vertices = red_verts#PackedVector3Array(lookup.keys())
	next_index = i
	
func append_edge_vertices():
	var n_table = wgen_util.create_vertex_neighbour_table(vertices)
	for k in n_table.keys():
		if len(n_table[k]) <= 4:
			if !edge_vertices.has(k):
				edge_vertices.append(k)
		
	#edge_vertices = reduced_vertices.duplicate()
	#edge_vertices.remove_at(0) #Remove center

func add_neighbour(n: WorldPolygon):
	neighbours.append(n)
	
func phash():
	return hash(self.center)

func equals(o: WorldPolygon):
	return self.center == o.center

#NOTE Only for reduced vertices atm
func set_uv_mappings():
	# Normal for the hexagon
	var edge1: Vector3 = reduced_vertices[1] - reduced_vertices[0]
	var edge2: Vector3 =  reduced_vertices[2] - reduced_vertices[1]
	var normal: Vector3 = edge1.cross(edge2).normalized()
	
	#uv axes
	var u_axis: Vector3 = (reduced_vertices[2] - center).normalized()
	var v_axis: Vector3 = normal.cross(u_axis).normalized()
	
	#uv's
	var u: float
	var v: float
	 
	var us: Array[float]
	var vs: Array[float]
	
	var min_u: float = INF
	var max_u: float = -INF
	var min_v: float = INF
	var max_v: float = -INF
	
	# calculate local uvs and min/max
	var local_vertex: Vector3
	for vert in reduced_vertices:
		local_vertex = vert - center
		
		u = local_vertex.dot(u_axis)
		v = local_vertex.dot(v_axis)
		us.append(u)
		vs.append(v)
		min_u = min(min_u, u)
		max_u = max(max_u, u)
		min_v = min(min_v, v)
		max_v = max(max_v, v)
	
	# set mappings in uv space	
	for i in range(len(us)):
		uv_mapping.append(
			Vector2(
			(us[i] - min_u) / (max_u - min_u),
			(vs[i] - min_v) / (max_v - min_v)
			)
		) 
