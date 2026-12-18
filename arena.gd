extends Node3D

var player: RiftFighter
var enemy: RiftFighter
var camera: Camera3D
var hud: RiftHUD
var mode: String = "menu"
var round_time: float = 120
var notice: String = ""
var notice_time: float = 0
var combo_count: int = 0
var combo_display: float = 0
var flash: float = 0
var shake: float = 0
var ai_time: float = 0
var ai_guard: float = 0
var clock: float = 0
var fx: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var rng=RandomNumberGenerator.new()
var cam_dir = Vector3(0,0,-1)
var cinematic: float = 0
var swapped: bool = false
var sound: Dictionary = {}
var sfx_bus: AudioStreamPlayer
var smoke_material: Material
var floor_material: Material
var last_cam_position: Vector3
var input_move=Vector2.ZERO
var hit_pause:float=0
var camera_focus:float=0
var buffered_attack:float=0
var last_positions:Dictionary={}
var materials:Dictionary={}
var shared_sphere:SphereMesh
var skill_title:String=""
var skill_time:float=0
var victory_timer:float=0


func mat(c: Color, emission: float=0.0) -> StandardMaterial3D:
	var key=str(c)+str(emission)
	if materials.has(key):return materials[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=1
	if emission>0:
		m.emission_enabled=true
		m.emission=c
		m.emission_energy_multiplier=emission
	materials[key]=m
	return m

func mesh_obj(mesh: Mesh,p: Vector3,m: Material,parent: Node3D=self) -> MeshInstance3D:
	var o=MeshInstance3D.new()
	o.mesh=mesh
	o.material_override=m
	parent.add_child(o)
	o.position=p
	return o

func cylinder(p:Vector3,r1:float,r2:float,h:float,m:Material,segments:int=16,parent:Node3D=self):
	var mesh=CylinderMesh.new()
	mesh.top_radius=r1
	mesh.bottom_radius=r2
	mesh.height=h
	mesh.radial_segments=segments
	return mesh_obj(mesh,p,m,parent)

func cube(p:Vector3,sz:Vector3,m:Material,parent:Node3D=self):
	var mesh=BoxMesh.new()
	mesh.size=sz
	return mesh_obj(mesh,p,m,parent)

func sphere(p:Vector3,r:float,m:Material,parent:Node3D=self):
	if shared_sphere==null:
		shared_sphere=SphereMesh.new()
		shared_sphere.radius=1
		shared_sphere.height=2
		shared_sphere.radial_segments=12
		shared_sphere.rings=8
	var node=mesh_obj(shared_sphere,p,m,parent)
	node.scale=Vector3.ONE*r
	return node

func torus(p:Vector3,r:float,width:float,m:Material,parent:Node3D=self):
	var mesh=TorusMesh.new()
	mesh.inner_radius=maxf(0.01,r-width)
	mesh.outer_radius=r+width
	mesh.rings=40
	mesh.ring_segments=6
	return mesh_obj(mesh,p,m,parent)

func _ready():
	rng.randomize()
	build_world()
	player=RiftFighter.new()
	enemy=RiftFighter.new()
	add_child(player)
	add_child(enemy)
	player.setup("KAEL",[Color("#244e66"),Color("#55e8e1"),Color("#172c3c"),Color("#233243")],Vector3(0,0,4.5))
	enemy.setup("VESPER",[Color("#983a42"),Color("#ffb85e"),Color("#352934"),Color("#c9bbad")],Vector3(0,0,-4.5))
	player.target=enemy
	enemy.target=player
	player.face_target()
	enemy.face_target()
	camera=Camera3D.new()
	add_child(camera)
	camera.fov=57
	camera.current=true
	camera.position=Vector3(7,5.2,10.5)
	camera.look_at(Vector3(0,1,0))
	var canvas=CanvasLayer.new()
	add_child(canvas)
	hud=RiftHUD.new()
	canvas.add_child(hud)
	hud.game=self
	sfx_bus=AudioStreamPlayer.new()
	sfx_bus.volume_db=-8
	add_child(sfx_bus)
	sound["hit"]=make_sound(0.17,80,36,0.56)
	sound["dash"]=make_sound(0.24,220,65,0.33)
	sound["bolt"]=make_sound(0.40,520,145,0.23)
	sound["nova"]=make_sound(0.65,130,35,0.47)
	sound["guard"]=make_sound(0.13,840,320,0.22)
	sound["shift"]=make_sound(0.72,90,530,0.12)
	if "--smoke-test" in OS.get_cmdline_user_args():
		mode="fight"
		player.position=Vector3(0,0,1)
		enemy.position=Vector3(0,0,-1)
		player.surge=100
		request("strike")
	if "--preview" in OS.get_cmdline_user_args():
		mode="fight"

func build_world():
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sm=ShaderMaterial.new()
	sm.shader=preload("res://sky.gdshader")
	sky.sky_material=sm
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#b9d6eb")
	env.ambient_light_energy=0.87
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.fog_enabled=true
	env.fog_light_color=Color("#97a9a5")
	env.fog_density=0.011
	world.environment=env
	add_child(world)
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("#ffe1b6")
	sun.light_energy=1.15
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=55
	add_child(sun)
	sun.rotation_degrees=Vector3(-45,-42,0)
	var rim=DirectionalLight3D.new()
	rim.light_color=Color("#79d8ef")
	rim.light_energy=0.75
	add_child(rim)
	rim.rotation_degrees=Vector3(-18,155,0)
	var foundation=mat(Color("#33424a"))
	var rock=mat(Color("#515f64"))
	var stone=mat(Color("#8e9186"))
	var dark=mat(Color("#273e43"))
	var brass=mat(Color("#9b8052"))
	var grass=mat(Color("#40564e"))
	var foliage=mat(Color("#576b60"))
	var pale=mat(Color("#a2a38c"))
	var luminous=mat(Color("#65c2c0"),1.2)
	floor_material=mat(Color("#777d71"))
	cylinder(Vector3(0,-0.72,0),16.2,16.0,1.30,foundation,64)
	cylinder(Vector3(0,-0.20,0),15.6,15.9,0.30,floor_material,64)
	var textured=ShaderMaterial.new()
	textured.shader=preload("res://stone.gdshader")
	textured.set_shader_parameter("stone",Color("#989b8b"))
	cylinder(Vector3(0,-0.052,0),14.8,14.8,0.085,textured,96)
	# layered stone rings, decorative octagonal inlay.
	for r in [3.0,6.2,10.8,14.5,15.2]:
		torus(Vector3(0,-0.006,0),r,0.035 if r<12 else 0.075,brass if r in [3.0,14.5] else dark)
	for i in range(48):
		var a=i*TAU/48
		var d=Vector3(sin(a),0,cos(a))
		var slab=cube(d*15.55+Vector3.UP*0.06,Vector3(1.82,0.22,0.5),rock)
		slab.rotation.y=a
		if i%4==0:
			var marker=cube(d*14.05+Vector3.UP*0.018,Vector3(0.11,0.029,0.64),brass)
			marker.rotation.y=a
	for i in range(8):
		var a=i*TAU/8
		var d=Vector3(sin(a),0,cos(a))
		var line=cube(d*7.8+Vector3.UP*0.005,Vector3(0.045,0.02,10.2),dark)
		line.rotation.y=a
		var b=cube(d*5+Vector3.UP*0.025,Vector3(0.25,0.035,0.25),brass)
		b.rotation.y=a+PI/4
	# original mountain sanctuary perimeter
	for i in range(12):
		var a=i*TAU/12
		var d=Vector3(sin(a),0,cos(a))
		var p=d*17.5
		cube(p+Vector3.UP*0.24,Vector3(1.8,0.48,1.8),foundation)
		var height=rng.randf_range(3.0,5.8)
		var col=cylinder(p+Vector3.UP*(height/2+0.35),0.45,0.55,height,rock,6)
		col.rotation.y=a
		cube(p+Vector3.UP*(height+0.38),Vector3(1.35,0.40,1.35),stone).rotation.y=a
		if i%3==0:
			cylinder(p+Vector3.UP*(height+0.8),0.12,0.42,0.75,luminous,5)
			for s in [-1,1]:
				var pos=p+Vector3(cos(a)*s*0.58,height-0.4,-sin(a)*s*0.58)
				cube(pos,Vector3(0.15,1.2,0.12),brass)
	cylinder(Vector3(0,-1.9,0),45,48,1.25,grass,48)
	# anchored wind flags around the shrine
	for i in range(4):
		var a=i*PI/2+PI/4
		var p=Vector3(sin(a)*18.9,0,cos(a)*18.9)
		cylinder(p+Vector3.UP*2.9,0.07,0.09,5.8,brass,8)
		var flag=cube(p+Vector3.UP*4.55+Vector3(cos(a),0,-sin(a))*0.55,Vector3(1.12,1.75,0.045),mat(Color("#84664f") if i%2==0 else Color("#3c7379")))
		flag.rotation.y=a
		var mark=cube(flag.position+Vector3(0,0.05,0.035),Vector3(0.12,1.05,0.04),pale)
		mark.rotation.y=a
	smoke_material=mat(Color("#c3ba98"))
	add_landscape()

func rock_shape(p:Vector3,r:float,h:float,m:Material)->MeshInstance3D:
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var layers=[]
	var sides=9
	for j in range(4):
		var layer=[]
		var rad=[1.0,0.84,0.46,0.06][j]
		for i in range(sides):
			var a=TAU*float(i)/sides+j*0.21
			var rr=r*rad*rng.randf_range(0.71,1.34)
			layer.append(Vector3(sin(a)*rr+h*0.07*j,h*float(j)/3.0+rng.randf_range(-0.06,0.06)*h,cos(a)*rr))
		layers.append(layer)
	for j in range(3):
		for i in range(sides):
			var k=(i+1)%sides
			for v in [layers[j][i],layers[j+1][k],layers[j][k],layers[j][i],layers[j+1][i],layers[j+1][k]]:
				st.add_vertex(v)
	st.generate_normals()
	var node=mesh_obj(st.commit(),p,m)
	return node

func branch(parent:Node3D,a:Vector3,b:Vector3,r:float,m:Material):
	var d=b-a
	var n=cylinder((a+b)*0.5,r*0.58,r,d.length(),m,7,parent)
	n.quaternion=Quaternion(Vector3.UP,d.normalized())

func tree_at(p:Vector3,h:float,wood:Material,fol:Material,lightfol:Material):
	var tree=Node3D.new()
	add_child(tree)
	tree.position=p
	var b=Vector3(rng.randf_range(-0.4,0.4),h*0.64,rng.randf_range(-0.4,0.4))
	branch(tree,Vector3.ZERO,b,h*0.064,wood)
	for i in range(5):
		var a=i*TAU/5.0+rng.randf_range(-0.3,0.3)
		var end=b+Vector3(sin(a)*h*0.29,h*rng.randf_range(0.10,0.31),cos(a)*h*0.29)
		branch(tree,b-Vector3.UP*h*0.19,end,h*0.032,wood)
		var l=sphere(end,h*0.21,fol if i%2==0 else lightfol,tree)
		l.scale*=Vector3(1.52,0.72,1.25)
	var top=sphere(b+Vector3.UP*h*0.32,h*0.23,lightfol,tree)
	top.scale*=Vector3(1.2,0.78,1.1)

func stone_gate(p:Vector3,a:float):
	var gate=Node3D.new()
	add_child(gate)
	gate.position=p
	gate.rotation.y=a
	var slate=mat(Color("#4b555a"))
	var cap=mat(Color("#2d444a"))
	var gold=mat(Color("#b39462"))
	var crystal=mat(Color("#86dbcf"),1.7)
	for side in [-1,1]:
		var x=float(side)*2.35
		cube(Vector3(x,0.24,0),Vector3(1.8,0.5,2.2),slate,gate)
		for j in range(5):
			var b=cube(Vector3(x,0.81+float(j)*0.86,0),Vector3(0.99-0.065*j,0.83,1.12-0.065*j),slate,gate)
			b.rotation.y=0.03*sin(j*3.0)
		cube(Vector3(x,5.02,0),Vector3(1.38,0.34,1.5),gold,gate)
		var rune=cube(Vector3(x,3.2,0.60),Vector3(0.24,1.1,0.035),crystal,gate)
		rune.rotation.z=side*0.18
	cube(Vector3(0,5.4,0),Vector3(6.9,0.55,1.55),cap,gate)
	for j in range(3):
		cube(Vector3(0,5.79+j*0.20,0),Vector3(7.4-j*0.74,0.24,1.84-j*0.12),cap,gate)
	for side in [-1,1]:
		var roof=cube(Vector3(side*3.24,5.75,0),Vector3(1.53,0.24,1.83),cap,gate)
		roof.rotation.z=side*0.21
	var icon=cube(Vector3(0,5.42,0.82),Vector3(0.63,0.63,0.08),gold,gate)
	icon.rotation.z=PI/4
	var inner=cube(Vector3(0,5.42,0.89),Vector3(0.34,0.34,0.08),crystal,gate)
	inner.rotation.z=PI/4

func add_landscape():
	var grass=mat(Color("#526849"))
	var leaves=mat(Color("#69845b"))
	var leaves2=mat(Color("#8a9a62"))
	var darkleaves=mat(Color("#435d4b"))
	var wood=mat(Color("#50483d"))
	var distant=mat(Color("#576b79"))
	var rock=mat(Color("#6e7775"))
	for i in range(18):
		var a=TAU*i/18.0
		var radius=rng.randf_range(47,80)
		var p=Vector3(sin(a)*radius,-4.0,cos(a)*radius)
		rock_shape(p,rng.randf_range(7,13),rng.randf_range(13,27),distant)
	for i in range(16):
		var a=TAU*i/16.0+0.09
		var radius=rng.randf_range(21.3,32)
		var p=Vector3(sin(a)*radius,-1.15,cos(a)*radius)
		rock_shape(p,rng.randf_range(1.5,3.1),rng.randf_range(1.5,5.5),rock)
	for i in range(22):
		var a=TAU*i/22.0
		var radius=rng.randf_range(22.5,35)
		var p=Vector3(sin(a)*radius,-0.8,cos(a)*radius)
		tree_at(p,rng.randf_range(4.5,8.0),wood,leaves if i%3==0 else darkleaves,leaves2 if i%2==0 else leaves)
	for i in range(80):
		var a=rng.randf_range(0,TAU)
		var radius=rng.randf_range(16.6,26)
		var p=Vector3(sin(a)*radius,-0.20,cos(a)*radius)
		var n=sphere(p,rng.randf_range(0.36,0.75),grass)
		n.scale*=Vector3(1.55,0.55,0.95)
	stone_gate(Vector3(0,0,-19.6),0.0)
	stone_gate(Vector3(0,0,19.6),PI)
	# glowing ground crystals at the entrance and perimeter.
	var gem=mat(Color("#79d9d5"),1.5)
	for i in range(8):
		var a=i*TAU/8.0+0.4
		var p=Vector3(sin(a)*16.3,0.05,cos(a)*16.3)
		var root=cylinder(p+Vector3.UP*0.21,0.31,0.46,0.45,rock,6)
		root.rotation.y=a
		var light=cylinder(p+Vector3.UP*0.61,0.01,0.18,0.65,gem,6)
		light.rotation.z=0.15


func make_sound(duration: float, freq: float, finish: float, noise: float) -> AudioStreamWAV:
	var wav=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=22050
	var data=PackedByteArray()
	var count=int(duration*22050)
	data.resize(count*2)
	var phase=0.0
	for i in range(count):
		var t=float(i)/count
		phase+=TAU*lerpf(freq,finish,t)/22050.0
		var envelope=minf(1,t*35)*pow(1-t,2)
		var v=(sin(phase)*0.56+sin(phase*2.01)*0.16+rng.randf_range(-noise,noise))*envelope
		data.encode_s16(i*2,int(clampf(v,-1,1)*22000))
	wav.data=data
	return wav

func audio(k:String):
	if sound.has(k):
		var a=AudioStreamPlayer.new()
		add_child(a)
		a.stream=sound[k]
		a.volume_db=-10
		a.pitch_scale=rng.randf_range(0.92,1.09)
		a.finished.connect(a.queue_free)
		a.play()

func switch_fighter():
	var t=player
	player=enemy
	enemy=t
	swapped=not swapped
	player.reset_fighter(Vector3(0,0,4.5))
	enemy.reset_fighter(Vector3(0,0,-4.5))
	player.face_target()
	enemy.face_target()

func begin_or_resume():
	if mode=="pause":
		mode="fight"
		return
	player.reset_fighter(Vector3(0,0,4.5))
	enemy.reset_fighter(Vector3(0,0,-4.5))
	hit_pause=0
	buffered_attack=0
	skill_time=0
	cinematic=0
	for item in projectiles:
		if is_instance_valid(item.node): item.node.queue_free()
	projectiles.clear()
	for item in fx:
		if is_instance_valid(item.node): item.node.queue_free()
	fx.clear()
	round_time=120
	ai_time=0.6
	ai_guard=0
	combo_count=0
	combo_display=0
	notice="DUEL!"
	notice_time=1.1
	mode="fight"

func request(kind: String):
	if mode!="fight": return
	if kind=="guard":
		player.guard=true
	elif kind=="charge":
		player.charging=true
	elif kind=="strike":
		buffered_attack=0.26
		act(player,kind)
	else:
		act(player,kind)

func act(f: RiftFighter,kind: String):
	if f.hp<=0:return
	match kind:
		"strike":
			var next_combo=(f.combo%5)+1
			var durations=[0.30,0.33,0.38,0.39,0.56]
			if f.start_action("strike",durations[next_combo-1]*(0.82 if f.awakened>0 else 1.0)):
				f.combo=next_combo
				f.combo_time=1.25
				if f==player: buffered_attack=0
				if f.combo==5 and f.position.y<0.05:f.vertical=3.5
				audio("dash")
		"dash":
			if f==player and (absf(input_move.x)>0.55 or input_move.y>0.55) and f.energy>=8:
				if f.start_action("evade",0.28):
					var d=direction(f)
					f.evade_direction=(Vector3(-d.z,0,d.x)*input_move.x-d*input_move.y).normalized()
					f.energy-=8
					audio("dash")
					burst(f.position+Vector3.UP*0.8,f.accent,7,2.0)
				return
			if f.energy>=8 and f.start_action("dash",0.33):
				f.energy-=8
				audio("dash")
				burst(f.position+Vector3.UP*0.8,f.accent,7,2.0)
		"phase":
			if f.dodge_charges>0 and f.hp>0:
				var former=f.position
				f.dodge_charges-=1
				f.action="phase"
				f.action_time=0
				f.action_duration=0.32
				f.connected=false
				f.stun=0
				f.cooldown=0
				f.velocity=Vector3.ZERO
				f.position=f.target.position+direction(f)*2.1
				f.position.y=0
				f.vertical=0
				burst(former+Vector3.UP*0.8,f.accent,17,3.5)
				ring(f.position+Vector3.UP*0.1,f.accent,2.9,0.34)
				audio("dash")
				if f==player:
					notice="PHASE STEP"
					notice_time=0.65
		"jump":
			if f.position.y<0.1 and f.stun<=0:
				f.vertical=6.5
				audio("dash")
		"bolt":
			if f.energy>=22 and f.start_action("bolt",0.56):
				f.energy-=22
				audio("bolt")
		"ultimate":
			if f.energy>=65 and f.start_action("ultimate",1.05):
				f.energy-=65
				if f==player:
					cinematic=1.15
					skill_title="TEMPEST BREAK" if f.character_name=="KAEL" else "EMBER FALL"
					skill_time=1.6
					notice=""
					notice_time=0
				audio("shift")
		"awaken":
			if f.surge>=100 and f.awakened<=0 and f.start_action("awaken",0.85):
				f.surge=0
				f.awakened=18
				f.energy=minf(100,f.energy+35)
				ring(f.position+Vector3.UP*0.1,f.accent,4.2,0.7)
				burst(f.position+Vector3.UP,f.accent,20,3.0)
				if f==player:
					notice="RIFT FORM!"
					notice_time=1.5
					cinematic=0.98
					skill_title="RIFT ASCENSION"
					skill_time=1.2
				audio("shift")

func direction(f:RiftFighter)->Vector3:
	var d=f.target.position-f.position
	d.y=0
	return d.normalized()

func handle_action(f:RiftFighter,dt:float):
	if f.action=="": return
	var d=direction(f)
	var distance=f.position.distance_to(f.target.position)
	match f.action:
		"strike":
			var progress=f.action_time/f.action_duration
			if distance>1.55 and distance<5.4 and progress<0.48:
				f.position+=d*minf((15.5 if f.combo>=4 else 12.0)*dt,distance-1.45)
			if progress>0.40 and not f.connected:
				f.connected=true
				var v=f.position+d*0.80+Vector3.UP*(1.03 if f.combo!=3 else 0.92)
				slash(v,f.accent,d,f.combo)
				if distance<2.92:
					var dmg=[5.8,6.5,8.2,9.5,15.0][f.combo-1]
					var force=[1.9,2.0,2.8,3.1,11.0][f.combo-1]
					damage(f,f.target,dmg*(1.0 if f==player else 0.78),d,force)
					if f.combo==4 and not f.target.guard:
						f.target.vertical=5.3
						f.vertical=3.4
					if f.combo==5:
						ring(f.target.position+Vector3.UP*0.06,f.accent,3.9,0.39)
						burst(f.target.position+Vector3.UP*0.9,f.accent,18,4.5)
		"evade":
			f.position+=f.evade_direction*14.5*dt
			if rng.randf()<0.55:
				trail(f.position+Vector3.UP*0.8,f.accent)
		"dash":
			if distance>1.45:
				f.position+=d*minf(19*dt,distance-1.35)
				if rng.randf()<0.48:
					trail(f.position+Vector3.UP*0.8,f.accent)
		"bolt":
			if f.action_time>=0.28 and not f.connected:
				f.connected=true
				spawn_bolt(f,1.0)
		"ultimate":
			if f.action_time<0.55:
				if rng.randf()<0.5:
					burst(f.position+Vector3.UP*1.3+d*0.65,f.accent,2,0.6)
			elif not f.connected:
				f.connected=true
				spawn_bolt(f,2.4)
				ring(f.position+Vector3.UP*0.1,f.accent,4.5,0.6)
				shake=0.6
				flash=0.7
				audio("nova")

func damage(from:RiftFighter,to:RiftFighter,amount:float,d:Vector3,force:float):
	if from.awakened>0: amount*=1.45
	var blocked=to.guard
	var actual=to.hit(amount,d,force)
	if actual<=0:return
	from.surge=minf(100,from.surge+actual*1.8)
	from.energy=minf(100,from.energy+3)
	var p=to.position+Vector3.UP*1.1
	if blocked:ring(p,Color("#ddffef"),1.13,0.25)
	burst(p,Color("#eaf8e1") if blocked else from.accent,8 if blocked else 15,2.8)
	ring(p,from.accent,1.65,0.26)
	shake=maxf(shake,0.15 if blocked else (0.67 if force>6 else 0.31))
	hit_pause=maxf(hit_pause,0.026 if blocked else (0.075 if force>6 else 0.042))
	flash=maxf(flash,0.25)
	audio("guard" if blocked else "hit")
	if from==player and not blocked:
		combo_count=combo_count+1 if combo_display>0 else 1
		combo_display=1.8

func burst(p:Vector3,c:Color,count:int,speed:float):
	var m=mat(c,2.1)
	for i in range(count):
		var n=sphere(p,rng.randf_range(0.035,0.095),m)
		var v=Vector3(rng.randf_range(-1,1),rng.randf_range(-0.2,1.2),rng.randf_range(-1,1)).normalized()*speed*rng.randf_range(0.5,1.4)
		var life=rng.randf_range(0.2,0.42)
		fx.append({"node":n,"vel":v,"life":life,"total":life,"kind":"spark","scale":1.0})

func ring(p:Vector3,c:Color,r:float,life:float):
	var n=torus(p,1,0.035,mat(c,2.0))
	n.scale=Vector3.ONE*0.25
	fx.append({"node":n,"vel":Vector3.ZERO,"life":life,"total":life,"kind":"ring","scale":r})

func slash(p:Vector3,c:Color,d:Vector3,combo:int=1):
	var n=Node3D.new()
	add_child(n)
	n.position=p
	n.rotation=Vector3(0.3 if combo%2==0 else 0.9,atan2(d.x,d.z),0.35*combo)
	var material=mat(c,2.4)
	var white=mat(Color("#f3ffff"),2.8)
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rad=1.16+0.11*combo
	for i in range(25):
		var t=float(i)/25
		var u=float(i+1)/25
		var a=lerpf(-1.8,1.35,t)
		var b=lerpf(-1.8,1.35,u)
		var w=0.18*sin(t*PI)
		var w2=0.18*sin(u*PI)
		var v0=Vector3(cos(a)*rad,sin(a)*rad,0)
		var v1=Vector3(cos(a)*(rad-w),sin(a)*(rad-w),0)
		var v2=Vector3(cos(b)*rad,sin(b)*rad,0)
		var v3=Vector3(cos(b)*(rad-w2),sin(b)*(rad-w2),0)
		for v in [v0,v1,v2,v1,v3,v2,v0,v2,v1,v1,v2,v3]:
			st.add_vertex(v)
	st.generate_normals()
	mesh_obj(st.commit(),Vector3.ZERO,material,n)
	var line=torus(Vector3.ZERO,rad*0.97,0.017,white,n)
	line.rotation.x=PI/2
	fx.append({"node":n,"vel":d*1.5,"life":0.20,"total":0.20,"kind":"slash","scale":1.45})

func trail(p:Vector3,c:Color):
	var n=sphere(p,0.18,mat(c,1.8))
	n.scale=Vector3(0.14,0.14,0.48)
	fx.append({"node":n,"vel":Vector3.ZERO,"life":0.20,"total":0.20,"kind":"spark","scale":1.0})

func spawn_bolt(f:RiftFighter,power:float):
	var d=direction(f)
	var n=Node3D.new()
	add_child(n)
	n.position=f.position+Vector3.UP*1.15+d*1.0
	sphere(Vector3.ZERO,0.28*power,mat(f.accent,2.5),n)
	sphere(Vector3.ZERO,0.14*power,mat(Color("#f4fff0"),2.0),n)
	for i in range(4):
		var r=torus(Vector3.ZERO,0.31*power,0.025*power,mat(f.accent,2.0),n)
		r.rotation=Vector3(i*PI/3,i*PI/3,0)
	if power>2:
		for i in range(6):
			var a=float(i)*TAU/6
			var shard=cylinder(Vector3(cos(a)*0.76,sin(a)*0.76,0),0.008,0.115,0.64,mat(f.accent,2.3),5,n)
			shard.rotation=Vector3(0,0,a-PI/2)
			var orb=sphere(Vector3(cos(a)*0.58,sin(a)*0.58,0.24),0.085,mat(Color("#fff8dc"),1.8),n)
	projectiles.append({"node":n,"owner":f,"dir":d,"power":power,"life":2.0})

func update_fx(dt:float):
	for i in range(fx.size()-1,-1,-1):
		var d=fx[i]
		d.life-=dt
		if d.life<=0:
			d.node.queue_free()
			fx.remove_at(i)
			continue
		d.node.position+=d.vel*dt
		var progress=1-d.life/d.total
		if d.kind=="ring":
			d.node.scale=Vector3.ONE*lerpf(0.25,d.scale,progress)
		elif d.kind=="slash":
			d.node.rotate_z(dt*10)
			d.node.scale=Vector3.ONE*(1+progress*0.5)
		else:
			d.node.scale*=maxf(0.7,1.0-dt*4)
	for i in range(projectiles.size()-1,-1,-1):
		var b=projectiles[i]
		b.life-=dt
		var target_f:RiftFighter=b.owner.target
		var aim=(target_f.position+Vector3.UP*1.1-b.node.position).normalized()
		b.dir=b.dir.lerp(aim,minf(1,dt*2.4)).normalized()
		b.node.position+=b.dir*dt*(13.5 if b.power<2 else 11.5)
		b.node.rotate_y(dt*10)
		if rng.randf()<0.72:
			trail(b.node.position,b.owner.accent)
			if b.power>2:burst(b.node.position,b.owner.accent,2,1.4)
		if b.node.position.distance_to(target_f.position+Vector3.UP)<0.78+b.power*0.28:
			damage(b.owner,target_f,12 if b.power<2 else 34,b.dir,5 if b.power<2 else 12)
			ring(b.node.position,b.owner.accent,b.power*1.6,0.45)
			if b.power>2:
				ring(Vector3(b.node.position.x,0.06,b.node.position.z),b.owner.accent,6.0,0.70)
				burst(b.node.position,b.owner.accent,32,6.3)
			burst(b.node.position,b.owner.accent,10,4.2)
			b.life=0
		if b.life<=0:
			b.node.queue_free()
			projectiles.remove_at(i)

func control_player(dt:float):
	var k=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	input_move=(hud.joy+k).limit_length(1)
	player.charging=(hud.held.get("charge",false) or Input.is_physical_key_pressed(KEY_C)) and player.action=="" and player.stun<=0
	player.guard=(hud.held.get("guard",false) or Input.is_physical_key_pressed(KEY_SHIFT)) and player.action=="" and player.stun<=0 and not player.charging
	if hud.held.get("strike",false) or Input.is_physical_key_pressed(KEY_J) or buffered_attack>0:
		act(player,"strike")
	var d=direction(player)
	var right=Vector3(-d.z,0,d.x)
	var step=right*input_move.x-d*input_move.y
	player.moving=0
	if player.action=="" and player.stun<=0 and player.hp>0 and not player.charging:
		var speed=2.25 if player.guard else (7.1 if player.awakened>0 else 5.65)
		player.position+=step*dt*speed
		player.moving=input_move.length()
	if (player.awakened>0 or player.charging) and rng.randf()<dt*16:
		burst(player.position+Vector3.UP*rng.randf_range(0.2,2.2),player.accent,1,1.3)

func control_enemy(dt:float):
	enemy.moving=0
	enemy.charging=false
	ai_time-=dt
	if enemy.stun>0:
		if enemy.dodge_charges>0 and player.combo>=3 and rng.randf()<dt*1.4:act(enemy,"phase")
		return
	if enemy.action!="":return
	var d=direction(enemy)
	var dist=enemy.position.distance_to(player.position)
	ai_guard=maxf(0,ai_guard-dt)
	enemy.guard=ai_guard>0
	if ai_guard>0: return
	if ai_time<=0:
		ai_time=rng.randf_range(0.32,0.66)
		if enemy.surge>=100 and rng.randf()<0.65:
			act(enemy,"awaken")
		elif player.action=="ultimate" and rng.randf()<0.8:
			enemy.guard=true
			ai_guard=0.45
		elif dist<2.6:
			if player.action=="strike" and rng.randf()<0.36:
				enemy.guard=true
				ai_guard=0.35
			else:
				act(enemy,"strike")
		elif enemy.energy>=65 and dist<10 and rng.randf()<0.09:
			act(enemy,"ultimate")
		elif enemy.energy>=22 and dist>4.8 and rng.randf()<0.20:
			act(enemy,"bolt")
		elif dist>6.5 and rng.randf()<0.25:
			act(enemy,"dash")
	if enemy.action=="" and not enemy.guard:
		if dist>1.75:
			var sideways=Vector3(-d.z,0,d.x)*sin(clock*1.7)*0.40
			enemy.position+=(d+sideways)*dt*3.6
			enemy.moving=0.75
		elif player.guard:
			enemy.position+=Vector3(-d.z,0,d.x)*dt*2.5
			enemy.moving=0.7

func _physics_process(dt:float):
	clock+=dt
	if not is_instance_valid(player):return
	if mode=="fight":
		buffered_attack=maxf(0,buffered_attack-dt)
		skill_time=maxf(0,skill_time-dt)
		if hit_pause>0:
			hit_pause-=dt
			update_camera(dt)
			return
		round_time=maxf(0,round_time-dt)
		notice_time=maxf(0,notice_time-dt)
		combo_display=maxf(0,combo_display-dt)
		control_player(dt)
		control_enemy(dt)
		for f in [player,enemy]:
			f.face_target()
			handle_action(f,dt)
			f.tick(dt)
		var diff=enemy.position-player.position
		diff.y=0
		if diff.length()<1.25 and diff.length()>0.01:
			var push=diff.normalized()*(1.25-diff.length())*0.5
			player.position-=push
			enemy.position+=push
		update_fx(dt)
		if player.hp<=0 or enemy.hp<=0 or round_time<=0:
			mode="end"
	elif mode=="menu":
		player.clock+=dt
		enemy.clock+=dt
		player.animate(dt)
		enemy.animate(dt)
	elif mode=="end":
		player.animate(dt)
		enemy.animate(dt)
	update_camera(dt)
	if "--smoke-test" in OS.get_cmdline_user_args():
		if clock>1 and clock<1.1: request("bolt")
		if clock>2 and clock<2.1: request("awaken")
		if clock>4 and clock<4.1: request("ultimate")
		if clock>6:
			print("SMOKE_PASS player ",player.hp," enemy ",enemy.hp," mode ",mode)
			get_tree().quit()

func update_camera(dt:float):
	if mode=="pause": return
	shake=maxf(0,shake-dt*2.7)
	flash=maxf(0,flash-dt*2)
	cinematic=maxf(0,cinematic-dt)
	var d=direction(player)
	if d.length()<0.1:d=Vector3(0,0,-1)
	cam_dir=cam_dir.lerp(d,minf(1,dt*5)).normalized()
	var gap=player.position.distance_to(enemy.position)
	var mid=player.position.lerp(enemy.position,0.33)
	var right=Vector3(-cam_dir.z,0,cam_dir.x)
	var pos=player.position-cam_dir*(4.7+gap*0.35)+right*1.75+Vector3.UP*(2.8+gap*0.18)
	var target=mid+Vector3.UP*1.15
	if mode=="menu":
		var front=Vector3(sin(player.rotation.y),0,cos(player.rotation.y))
		pos=player.position+front*5.1+Vector3(-front.z,0,front.x)*2.4+Vector3.UP*1.8
		target=player.position+Vector3.UP*1.03+Vector3(-front.z,0,front.x)*1.25
	elif cinematic>0:
		var orbit=cam_dir.rotated(Vector3.UP,1.05*sin(cinematic*PI*0.5))
		pos=player.position-orbit*3.9+Vector3.UP*2.1
		target=player.position+Vector3.UP*1.15
	pos+=Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1))*shake*0.33
	camera.position=camera.position.lerp(pos,minf(1,dt*(11 if cinematic>0 else 7)))
	if camera.position.distance_to(target)>0.5:
		camera.look_at(target)
	camera.fov=lerpf(camera.fov,45 if cinematic>0 or mode=="menu" else clampf(53+gap*0.5,53,67),minf(1,dt*5))
