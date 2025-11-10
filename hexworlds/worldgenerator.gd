class_name WorldGenerator

extends Node

var world_gen_utilizer : WorldGeneratorUtilizer

#This is public mainly for debugging
var icosahedron : Icosahedron
var subdivided_icosahedron_vertices : PackedVector3Array
var polyhedron_vertices : PackedVector3Array
var vertex_triangle_table : Dictionary
var vertex_neighbour_table : Dictionary
var world_polygons : Array[WorldPolygon]
var bioms: Array[Biom]
var vertex_information: Dictionary


var biom_types = WorldPolygon.BIOM_TYPES.values()

func _init(world_subdivision_level: int, radius: float) -> void:
	
	world_gen_utilizer = WorldGeneratorUtilizer.new()
	icosahedron = Icosahedron.new(100.0)
	subdivided_icosahedron_vertices = world_gen_utilizer.subdivide(world_subdivision_level, icosahedron.vertices)
	polyhedron_vertices = geofy(subdivided_icosahedron_vertices, radius)
	vertex_triangle_table = world_gen_utilizer.create_vertex_triangle_table(polyhedron_vertices)
	vertex_neighbour_table = world_gen_utilizer.create_vertex_neighbour_table(polyhedron_vertices)
	polyfy()
	biom_divide()
	enrich_vertex_data()
	#Each vertex will have a set of bioms as well. 
	#This is for determining if the vertex is edge to another biom.
	#We only need to store this for the edges of each polygon.

func enrich_vertex_data():
	vertex_information = {}
	for b in bioms:
		for wp in b.polygons:
			for ev in wp.edge_vertices:
				if vertex_information.has(ev):
					if not vertex_information[ev].has(wp.biom):
						vertex_information[ev].append(wp.biom)
				else:
					vertex_information[ev] = [wp.biom]
					
func biom_divide():
	#for p in world_polygons:
		
	var rng = RandomNumberGenerator.new()
	rng.randi_range(0,4)
	var biom_dict: Dictionary = {}
	var l: Array[WorldPolygon] = []
	var b: Biom
	
	for t in WorldPolygon.BIOM_TYPES.values():
		l = []
		biom_dict[t] = l
	for world_poly in world_polygons:
		biom_dict[world_poly.biom].append(world_poly)
	for t in WorldPolygon.BIOM_TYPES.values():
		b = Biom.new(t, biom_dict[t])
		bioms.append(b)
		
func geofy(vertices: PackedVector3Array, r: float):
	var origin := Vector3.ZERO
	var geo_vertices :PackedVector3Array = []
	
	for v in vertices:
		origin += v
	origin = origin/len(vertices)
	
	for v in vertices:
		var dir :Vector3 = (v-origin).normalized()
		geo_vertices.append(origin + (dir*r))

	return geo_vertices	
	
func polyfy():
	
	var rng = RandomNumberGenerator.new()
	var polygon: PackedVector3Array = []
	var mid_points: PackedVector3Array = []
	var angle_lookup: Dictionary = {}
	var mp0: Vector3
	var mp: Vector3
	var ang: float
	var sorted_angle_lookup: Dictionary
	var start_end: Vector3
	var current_center: Vector3
	
	var mid_point: Callable = func(vs):
		var local_sum := Vector3.ZERO
		for v in vs:
			local_sum += v
		return local_sum/len(vs)	

	var sort_by_value: Callable = func(d: Dictionary):
		
		var values: Array = d.values()
		var k: Vector3
		values.sort()
		
		var sorted_dict := {}
		for v in values:
			k = d.find_key(v)
			sorted_dict[k] = v
		return sorted_dict

	for v in vertex_triangle_table.keys():
		polygon = []
		mid_points = []
		for triangle in vertex_triangle_table[v]:
			mid_points.append(mid_point.call(triangle))
		
		angle_lookup = {}
		mp0 = mid_points[0]
		for i in range(1, len(mid_points)):
			
			mp = mid_points[i]
			ang = (mp).signed_angle_to(mp0, v)
			
			if ang < 0:
				ang = ang + 2*PI
			angle_lookup[mp] = ang
		
		sorted_angle_lookup = sort_by_value.call(angle_lookup)	
		start_end = mp0
		
		current_center = mid_point.call(vertex_neighbour_table[v])
		for mp_i in sorted_angle_lookup.keys():
			polygon.append_array([current_center, mp0, mp_i])	
			mp0 = mp_i
			
		polygon.append_array([current_center,mp0, start_end])

		world_polygons.append(WorldPolygon.new(polygon, current_center, rng.randi_range(biom_types[0], biom_types[-2]), world_gen_utilizer))
