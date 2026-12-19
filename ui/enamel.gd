extends RefCounted
# Batch a fixed stack of rounded faces into a single coloured 2D mesh.
# Its one-pixel transparency fringe follows the curved edge at any scale.
var points=PackedVector2Array()
var colors=PackedColorArray()
var triangles=PackedInt32Array()

func layer(x,y,w,h,r,top,bottom=null):
	var end=top if bottom==null else bottom
	var radius=minf(r,minf(w,h)*.5)
	var corners=[Vector2(x+w-radius,y+radius),Vector2(x+w-radius,y+h-radius),
		Vector2(x+radius,y+h-radius),Vector2(x+radius,y+radius)]
	var segments=clampi(ceili(radius*.42),3,14)
	var first=points.size()
	for q in 4:
		for i in segments+1:
			var ray=Vector2.from_angle((q-1+float(i)/segments)*PI*.5)
			var p=corners[q]+ray*radius
			var c=top.lerp(end,(p.y-y)/h)
			points.append(p)
			colors.append(c)
			points.append(p+ray*.91)
			colors.append(Color(c,0.))
	var total=points.size()-first
	for i in range(0,total,2):
		var a=first+i
		var b=first+(i+2)%total
		if i>0 and b!=first:
			triangles.append(first)
			triangles.append(a)
			triangles.append(b)
		triangles.append(a)
		triangles.append(a+1)
		triangles.append(b)
		triangles.append(b)
		triangles.append(a+1)
		triangles.append(b+1)

func finish():
	var mesh=ArrayMesh.new()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=triangles
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
