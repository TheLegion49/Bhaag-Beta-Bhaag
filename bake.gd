# Build the production kit from the procedural meshes and baseline GLBs.
# Use a rendering device so imported mesh arrays are available.
extends SceneTree
const Art=preload("res://art.gd")
func _initialize():
	call_deferred("bake")

func bake():
	var kit=Resource.new()
	var art=Art.new()
	var roads=[]
	for area in 10:
		for variant in 3:roads.append(art.street(area,variant))
	kit.set_meta("roads",roads)
	var props=[]
	for i in 42:
		if i<12:props.append(art.prop(i))
		elif i in [12,13,15]:props.append(props[{12:9,13:6,15:10}[i]])
		elif i in [17,36]:props.append(null)
		else:props.append(art.extra(i))
	kit.set_meta("props",props)
	var interiors=[]
	for i in 6:interiors.append(art.interior(i))
	kit.set_meta("interiors",interiors)
	# Keep limbs separate for animation, collapse their opaque colour surfaces.
	var actors=[]
	var skin:StandardMaterial3D
	for i in 5:
		var actor=load("res://mummy.glb" if i==4 else "res://chintu.glb").instantiate()
		var parts={}
		for part in actor.get_children():
			if not part is MeshInstance3D:continue
			var st=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			if not skin:
				skin=part.mesh.surface_get_material(0).duplicate()
				skin.albedo_color=Color.WHITE
				skin.vertex_color_use_as_albedo=true
				skin.vertex_color_is_srgb=true
			st.set_material(skin)
			for surface in part.mesh.get_surface_count():
				var a=part.mesh.surface_get_arrays(surface)
				var mat=part.mesh.surface_get_material(surface)
				st.set_color(color(mat,i))
				for index in a[Mesh.ARRAY_INDEX]:
					st.set_normal(a[Mesh.ARRAY_NORMAL][index])
					st.add_vertex(a[Mesh.ARRAY_VERTEX][index])
			st.index()
			st.optimize_indices_for_cache()
			parts[part.name]=st.commit()
			bake_depth(parts[part.name])
		actors.append(parts)
		actor.free()
	kit.set_meta("actors",actors)
	for mesh in roads+interiors+props:
		if mesh and not mesh.shadow_mesh:bake_depth(mesh)
	var err=ResourceSaver.save(kit,"res://kit.res",ResourceSaver.FLAG_COMPRESS)
	print("Bake ",error_string(err)," meshes ",roads.size()," + ",props.size()," actors ",actors.size())
	quit(0 if err==OK else 1)

const KEYS=["fff3d6","24304c","00aacc","ff5224"]
const COLORS=[["299cf2","18306b","f5a927","fe4643"],["ffc220","193d38","e53962","7f1848"],["95f5c7","463194","b84385","ffe979"]]
static func color(mat,index):
	if index in [1,2,3] and mat.resource_name in KEYS:
		return Color(COLORS[index-1][KEYS.find(mat.resource_name)])
	return mat.albedo_color

# Keep every triangle in the shadow pass. Vertices with different colours or
# normals at the same point can share a single position in this pass.
func bake_depth(mesh):
	var data=mesh.surface_get_arrays(0)
	var depth=SurfaceTool.new()
	depth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in data[Mesh.ARRAY_INDEX]:
		depth.add_vertex(data[Mesh.ARRAY_VERTEX][index])
	depth.index()
	depth.optimize_indices_for_cache()
	mesh.shadow_mesh=depth.commit()
