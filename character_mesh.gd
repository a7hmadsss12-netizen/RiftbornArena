extends RefCounted
class_name CharacterMesh

# Each cross section is [height, radius x, radius z, center z].
static func profile(rows:Array, segments:int=24) -> ArrayMesh:
	# Subdivide organic cross sections, so faces and clothing no longer step between hard rings.
	if rows.size()>=5:
		var smooth:Array=[]
		for j in range(rows.size()-1):
			var r0=rows[maxi(0,j-1)]
			var r1=rows[j]
			var r2=rows[j+1]
			var r3=rows[mini(rows.size()-1,j+2)]
			for k in range(3):
				var t=float(k)/3.0
				var row:Array=[]
				row.append(lerpf(float(r1[0]),float(r2[0]),t))
				for a in range(1,4):
					var v=cubic_interpolate(float(r1[a]),float(r2[a]),float(r0[a]),float(r3[a]),t)
					row.append(maxf(0.002,v) if a<3 else v)
				smooth.append(row)
		smooth.append(rows[-1])
		rows=smooth
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for j in range(rows.size()-1):
		for i in range(segments):
			var a=float(i)*TAU/segments
			var b=float(i+1)*TAU/segments
			var v0=point(rows[j],a)
			var v1=point(rows[j],b)
			var v2=point(rows[j+1],b)
			var v3=point(rows[j+1],a)
			# Godot clockwise: outward around rings.
			for v in [v0,v1,v2,v0,v2,v3]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()

static func point(r:Array,a:float) -> Vector3:
	return Vector3(cos(a)*float(r[1]),float(r[0]),sin(a)*float(r[2])+float(r[3]))

# Sculpted tapered curved blade/lock, with elliptical cross sections.
static func strand(points:Array,widths:Array,depth:float=0.65, sides:int=8) -> ArrayMesh:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rings:Array=[]
	for i in range(points.size()):
		var prev:Vector3=points[maxi(0,i-1)]
		var next:Vector3=points[mini(points.size()-1,i+1)]
		var d=(next-prev).normalized()
		var cross=d.cross(Vector3.FORWARD).normalized()
		if cross.length()<0.01: cross=d.cross(Vector3.RIGHT).normalized()
		var cross2=d.cross(cross).normalized()
		var ring:Array=[]
		for j in range(sides):
			var a=float(j)*TAU/sides
			ring.append(points[i]+cross*cos(a)*widths[i]+cross2*sin(a)*widths[i]*depth)
		rings.append(ring)
	for i in range(rings.size()-1):
		for j in range(sides):
			var k=(j+1)%sides
			for v in [rings[i][j],rings[i+1][k],rings[i][k],rings[i][j],rings[i+1][j],rings[i+1][k]]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()

static func patch(points:Array) -> ArrayMesh:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,points.size()-1):
		for v in [points[0],points[i],points[i+1]]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()
