class_name WorldGeneratorUtilizer

extends Node

# Subdivides a triangle into multiple triangles.
func subdivide(n: int, vertices: PackedVector3Array):
	var round_vec: Callable = func(v: Vector3):
		var digits :int = 3
		var factor :float = pow(10, digits)
		return Vector3(round(v.x * factor) / factor, round(v.y * factor) / factor, round(v.z * factor) / factor)
	
	var subdivided_verts: PackedVector3Array = []
	var triangle: PackedVector3Array
	var v0: Vector3
	var v1: Vector3
	var v2: Vector3
	var e01_offset: Vector3
	var e21_offset: Vector3
	var line_offset: Vector3
	
	for v_i in range(0,len(vertices),3):
	
		triangle = [vertices[v_i], vertices[v_i+1], vertices[v_i+2]]
		v0 = triangle[0]
		v1 = triangle[1]
		v2 = triangle[2]

		e01_offset = (v1-v0) / (n)
		e21_offset = (v1-v2) / (n) 
				
		for i in range(n):
			line_offset = ((v2 + e21_offset*i) - (v0 + e01_offset*i)) / (n-i)

			for j in range(n-i):
				#Up triangle
				subdivided_verts.append_array([
					round_vec.call(v0 + e01_offset*i + line_offset*j), 
					round_vec.call( v0 + e01_offset*(i+1) + line_offset*j), 
					round_vec.call(v0 + e01_offset*i + line_offset*(j+1)) 
				])

				#Down triangle
				if j < n-i-1: #Always one less
					subdivided_verts.append_array([
						round_vec.call(v0 + e01_offset*i + line_offset*(j+1)),
						round_vec.call(v0 + e01_offset*(i+1) + line_offset*(j)),
						round_vec.call(v0 + e01_offset*(i+1) + line_offset*(j+1)),
					])
	
	return subdivided_verts

# Lookup table for v -> triangle
func create_vertex_triangle_table(vertices: PackedVector3Array):
	var lookup_table: Dictionary = {}
	for v in vertices:
		lookup_table[v] = []	
	
	for i in range(0,len(vertices),3):
		lookup_table[vertices[i]].append([vertices[i], vertices[i+1], vertices[i+2]])
		lookup_table[vertices[i+1]].append([vertices[i], vertices[i+1], vertices[i+2]])
		lookup_table[vertices[i+2]].append([vertices[i], vertices[i+1], vertices[i+2]])
	
	return lookup_table

func create_vertex_neighbour_table(vertices: PackedVector3Array):
	
	var lookup_table: Dictionary = {}
	var triangle: PackedVector3Array
	
	var vertex_neighs: Callable = func(tri, i, nvis):
		if not lookup_table.has(tri[i]):
			lookup_table[tri[i]] = []
		
		for v_i in nvis:
			if not lookup_table[tri[i]].has(tri[v_i]):
				lookup_table[tri[i]].append(tri[v_i])
	
	for i in range(0,len(vertices),3):
		triangle = [vertices[i], vertices[i+1], vertices[i+2]]
		vertex_neighs.call(triangle, 0, [1,2])
		vertex_neighs.call(triangle, 1, [0,2])
		vertex_neighs.call(triangle, 2, [1,0])

	return lookup_table
