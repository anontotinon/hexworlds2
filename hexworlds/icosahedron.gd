class_name Icosahedron
extends Node3D

const golden_ratio: float = (1.0+sqrt(5.0))/2.0
var a: float
var ab: float
var plane_vertices: PackedVector3Array
enum IDX_OFFSET {
	X=0,
	Y=4,
	Z=8
}

var vertices: PackedVector3Array

func _init(b: float):
	a = golden_ratio*b
	ab = a+b
	plane_vertices = [
		#X
		Vector3(0, -ab/2, -a/2),
		Vector3(0, -ab/2, a/2),
		Vector3(0, ab/2, a/2),
		Vector3(0, ab/2, -a/2),
		
		#Y
		Vector3(-a/2, 0, -ab/2), 
		Vector3(a/2, 0, -ab/2),
		Vector3(a/2, 0, ab/2), 
		Vector3(-a/2, 0, ab/2),

		
		#Z
		Vector3(-ab/2, -a/2, 0),
		Vector3(-ab/2, a/2, 0),
		Vector3(ab/2, a/2, 0),
		Vector3(ab/2, -a/2, 0),
	]
	var idxs = [
		IDX_OFFSET.Y+3, IDX_OFFSET.Y+2, IDX_OFFSET.X+1, 
		IDX_OFFSET.X+2, IDX_OFFSET.Y+2, IDX_OFFSET.Y+3, 
		IDX_OFFSET.X+3, IDX_OFFSET.Y+0, IDX_OFFSET.Y+1, 
		IDX_OFFSET.Y+1, IDX_OFFSET.Y+0, IDX_OFFSET.X+0, 
		IDX_OFFSET.Z+1, IDX_OFFSET.X+3, IDX_OFFSET.X+2, 
		IDX_OFFSET.Z+2, IDX_OFFSET.X+2, IDX_OFFSET.X+3, 
		IDX_OFFSET.X+0, IDX_OFFSET.X+1, IDX_OFFSET.Z+3, 
		IDX_OFFSET.X+1, IDX_OFFSET.X+0, IDX_OFFSET.Z+0, 
		IDX_OFFSET.Y+0, IDX_OFFSET.Z+1, IDX_OFFSET.Z+0, 
		IDX_OFFSET.Z+0, IDX_OFFSET.Z+1, IDX_OFFSET.Y+3, 
		IDX_OFFSET.Z+2, IDX_OFFSET.Z+3, IDX_OFFSET.Y+2, 
		IDX_OFFSET.Y+1, IDX_OFFSET.Z+3, IDX_OFFSET.Z+2, 
		IDX_OFFSET.Y+0, IDX_OFFSET.X+3, IDX_OFFSET.Z+1, 
		IDX_OFFSET.Z+1, IDX_OFFSET.X+2, IDX_OFFSET.Y+3, 
		IDX_OFFSET.Z+3, IDX_OFFSET.X+1, IDX_OFFSET.Y+2, 
		IDX_OFFSET.Y+1, IDX_OFFSET.X+0, IDX_OFFSET.Z+3, 
		IDX_OFFSET.Y+2, IDX_OFFSET.X+2, IDX_OFFSET.Z+2, 
		IDX_OFFSET.Z+2, IDX_OFFSET.X+3, IDX_OFFSET.Y+1, 
		IDX_OFFSET.Z+0, IDX_OFFSET.X+0, IDX_OFFSET.Y+0, 
		IDX_OFFSET.Y+3, IDX_OFFSET.X+1, IDX_OFFSET.Z+0
	]
	
	for i in idxs:
		vertices.append(plane_vertices[i])
