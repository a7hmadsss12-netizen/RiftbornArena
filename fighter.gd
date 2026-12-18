extends Node3D
class_name RiftFighter

var hp: float = 100
var energy: float = 65
var surge: float = 35
var awakened: float = 0
var guard: bool = false
var stun: float = 0
var cooldown: float = 0
var action: String = ""
var action_time: float = 0
var action_duration: float = 0
var connected: bool = false
var combo: int = 0
var combo_time: float = 0
var velocity: Vector3 = Vector3.ZERO
var vertical: float = 0
var target: RiftFighter
var body: Node3D
var hips: Node3D
var head: Node3D
var arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
var legs: Array[Node3D] = []
var shins: Array[Node3D] = []
var scarf: Node3D
var aura: Node3D
var transformation: Node3D
var evade_direction=Vector3.ZERO
var aura_rings: Array[MeshInstance3D] = []
var accent: Color
var character_name: String
var primary: Material
var trim: Material
var darker: Material
var clock: float = 0
var moving: float = 0
var coat_tails:Array[Node3D]=[]
var run_phase:float=0
var motion:Vector3=Vector3.ZERO
var dodge_charges:int=3
var dodge_regen:float=0
var block_fx:float=0
var hit_stop:float=0
var special_charge:float=0
var material_cache:Dictionary={}
var outline:ShaderMaterial
var busy_pose:float=0
var charging:bool=false
var form_materials:Array[ShaderMaterial]=[]
var form_light:OmniLight3D
var form_wings:Array[Node3D]=[]
var headwear:Node3D
var hair_tail:Node3D
var base_body_scale:Vector3=Vector3.ONE
var ground_shadow:MeshInstance3D
var charge_glow:MeshInstance3D
var guard_meter:float=100
var perfect_guard:float=0
var guard_before:bool=false
var form_title:String=""
var special_title:String=""
var style_title:String=""



func mat(c: Color, emission: float = 0.0) -> Material:
	var key=str(c)+str(emission)
	if material_cache.has(key):return material_cache[key]
	var m:Material
	if emission>0:
		var e=StandardMaterial3D.new()
		e.albedo_color=c
		e.emission_enabled=true
		e.emission=c
		e.emission_energy_multiplier=emission
		e.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m=e
	else:
		var toon=ShaderMaterial.new()
		toon.shader=preload("res://cel.gdshader")
		toon.set_shader_parameter("base",c)
		toon.set_shader_parameter("aura_color",accent)
		form_materials.append(toon)
		if outline==null:
			outline=ShaderMaterial.new()
			outline.shader=preload("res://outline.gdshader")
			outline.set_shader_parameter("width",0.0042)
		toon.next_pass=outline
		m=toon
	material_cache[key]=m
	return m

func obj(parent: Node3D, mesh: Mesh, p: Vector3, m: Material, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	parent.add_child(n)
	n.position = p
	n.scale = scale_value
	return n

func box(parent: Node3D, p: Vector3, size: Vector3, m: Material) -> MeshInstance3D:
	var b = BoxMesh.new()
	b.size = size
	return obj(parent,b,p,m)

func oval(parent: Node3D, p: Vector3, size: Vector3, m: Material) -> MeshInstance3D:
	var s = SphereMesh.new()
	s.radius = 0.5
	s.height = 1
	s.radial_segments = 20
	s.rings = 12
	return obj(parent,s,p,m,size)

func cone(parent: Node3D, p: Vector3, top: float, bottom: float, length: float, m: Material, facets: int = 8) -> MeshInstance3D:
	var c = CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = length
	c.radial_segments = facets
	return obj(parent,c,p,m)

func pivot(parent: Node3D,p: Vector3) -> Node3D:
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func sculpt(parent:Node3D, p:Vector3, rows:Array, m:Material, segments:int=24)->MeshInstance3D:
	return obj(parent,CharacterMesh.profile(rows,segments),p,m)

func lock(parent:Node3D, points:Array, widths:Array, m:Material, depth:float=0.65)->MeshInstance3D:
	return obj(parent,CharacterMesh.strand(points,widths,depth,10),Vector3.ZERO,m)

func paint(parent:Node3D, points:Array, m:Material)->MeshInstance3D:
	return obj(parent,CharacterMesh.patch(points),Vector3.ZERO,m)

func flat(c:Color)->StandardMaterial3D:
	var m=StandardMaterial3D.new()
	m.albedo_color=c
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func setup(n: String, colors: Array, start: Vector3):
	character_name=n
	accent=colors[1]
	var is_kael=n=="KAEL"
	var is_sera=n=="SERA"
	special_title="TEMPEST BREAK" if is_kael else ("LUNAR PRISM" if is_sera else "EMBER FALL")
	form_title="STORM ASCENSION" if is_kael else ("MOON VEIL" if is_sera else "INFERNO FORM")
	style_title="STORM VANGUARD" if is_kael else ("LUNAR DUELIST" if is_sera else "EMBER WARDEN")
	base_body_scale=Vector3(0.92,1.06,0.94) if is_kael else (Vector3(0.83,1.02,0.84) if is_sera else Vector3(1.08,1.12,1.08))
	primary=mat(colors[0])
	trim=mat(accent)
	darker=mat(colors[2])
	var skin=mat(Color("#e5ad8d") if is_kael else (Color("#e9bda0") if is_sera else Color("#c28e72")))
	var skin_shadow=flat(Color("#875c56") if is_kael or is_sera else Color("#78564e"))
	var hair=mat(colors[3])
	var hair_light=mat(colors[3].lightened(0.15))
	var cloth=mat(Color("#252c3d") if is_kael else (Color("#27233d") if is_sera else Color("#3b3036")))
	var lining=mat(Color("#9aeee1") if is_kael else (Color("#d2c9ff") if is_sera else Color("#e1b16d")))
	var medal=mat(Color("#e2c08c"))
	var white=flat(Color("#eff9ea"))
	var eye_dark=flat(Color("#17242f"))
	var iris=flat(accent.darkened(0.18))
	var glow=mat(accent,2.8)
	position=start
	body=pivot(self,Vector3.ZERO)
	body.scale=base_body_scale
	hips=pivot(body,Vector3(0,1.10,0))
	# Fitted tunic with anatomically contoured shoulders, chest, and waist.
	sculpt(hips,Vector3.ZERO,[[-0.25,0.03,0.03,0],[-0.14,0.28,0.18,-0.02],[0.03,0.30,0.195,0],[0.16,0.26,0.16,0],[0.30,0.285,0.18,0.012],[0.52,0.39,0.235,0.015],[0.66,0.408,0.20,-0.01],[0.75,0.30,0.145,-0.015],[0.82,0.14,0.13,0],[0.84,0.02,0.02,0]],primary)
	sculpt(hips,Vector3.ZERO,[[0.055,0.29,0.195,0],[0.14,0.294,0.195,0],[0.19,0.267,0.17,0]],darker)
	# Layered diagonal coat lapels and detailed fasteners.
	for side in [-1,1]:
		var x=float(side)
		lock(hips,[Vector3(x*0.24,0.72,0.14),Vector3(x*0.17,0.52,0.237),Vector3(x*0.10,0.36,0.21),Vector3(x*0.035,0.18,0.184)],[0.065,0.053,0.043,0.015],darker,0.23)
		lock(hips,[Vector3(x*0.245,0.72,0.15),Vector3(x*0.19,0.52,0.245),Vector3(x*0.1,0.33,0.22),Vector3(x*0.035,0.18,0.194)],[0.024,0.026,0.021,0.007],trim,0.22)
		for j in range(3):
			oval(hips,Vector3(x*0.26,0.31+j*0.085,0.17+j*0.012),Vector3(0.06,0.047,0.037),medal)
		# Tails hang from the belt and swing independently.
		var tail=pivot(hips,Vector3(x*0.235,0.06,-0.08))
		coat_tails.append(tail)
		lock(tail,[Vector3(0,0,0),Vector3(x*0.025,-0.20,-0.04),Vector3(x*0.06,-0.43,-0.075),Vector3(x*0.13,-0.57,-0.15)],[0.12,0.13,0.115,0.005],primary,0.28)
		lock(tail,[Vector3(x*0.10,-0.04,-0.01),Vector3(x*0.14,-0.25,-0.05),Vector3(x*0.18,-0.46,-0.11),Vector3(x*0.13,-0.56,-0.15)],[0.014,0.014,0.012,0.004],trim,0.5)
	# Waist clasp and back insignia.
	var badge=box(hips,Vector3(0,0.125,0.212),Vector3(0.15,0.14,0.065),medal)
	badge.rotation.z=PI/4
	var emblem=box(hips,Vector3(0,0.125,0.255),Vector3(0.075,0.075,0.026),darker)
	emblem.rotation.z=PI/4
	for k in range(3):
		var stripe=box(hips,Vector3(0,0.53-k*0.10,-0.224+k*0.018),Vector3(0.20-k*0.04,0.046,0.035),trim)
		stripe.rotation.z=0.39
	sculpt(hips,Vector3.ZERO,[[0.73,0.18,0.15,0],[0.82,0.17,0.15,0],[0.92,0.115,0.105,0],[0.99,0.115,0.10,0]],skin)
	sculpt(hips,Vector3.ZERO,[[0.73,0.186,0.16,0],[0.84,0.188,0.15,0],[0.89,0.127,0.11,0]],darker)
	# Anime-inspired face geometry, sculpted jaw and cheekbones.
	head=pivot(hips,Vector3(0,1.105,0))
	head.scale=Vector3(0.96,1.0,0.96) if is_sera else Vector3(0.94,0.99,0.94)
	sculpt(head,Vector3.ZERO,[[-0.29,0.015,0.035,0.073],[-0.26,0.088,0.095,0.05],[-0.19,0.16,0.15,0.027],[-0.105,0.205,0.174,0.013],[-0.025,0.225,0.191,0],[0.075,0.222,0.189,-0.005],[0.18,0.205,0.17,-0.02],[0.25,0.13,0.12,-0.037],[0.29,0.015,0.025,-0.04]],skin,32)
	# Nose, lips, and angular eyes. Patch materials are two-sided.
	sculpt(head,Vector3.ZERO,[[-0.106,0.019,0.008,0.192],[-0.083,0.042,0.042,0.194],[-0.048,0.032,0.038,0.194],[0.014,0.016,0.009,0.202],[0.049,0.011,0.004,0.190]],skin,12)
	paint(head,[Vector3(-0.05,-0.169,0.174),Vector3(0.0,-0.160,0.188),Vector3(0.055,-0.170,0.173),Vector3(0.0,-0.177,0.183)],skin_shadow)
	for side in [-1,1]:
		var x=float(side)
		oval(head,Vector3(x*0.225,-0.025,-0.005),Vector3(0.105,0.16,0.095),skin)
		oval(head,Vector3(x*0.254,-0.025,0.035),Vector3(0.037,0.08,0.021),skin_shadow)
		var eye_pos=Vector3(x*0.10,0.018,0.185)
		paint(head,[Vector3(x*0.035,0.017,0.197),Vector3(x*0.073,0.041,0.194),Vector3(x*0.154,0.055,0.157),Vector3(x*0.17,0.036,0.15),Vector3(x*0.129,-0.005,0.181),Vector3(x*0.053,-0.012,0.195)],eye_dark)
		paint(head,[Vector3(x*0.042,0.016,0.201),Vector3(x*0.081,0.032,0.198),Vector3(x*0.151,0.044,0.167),Vector3(x*0.145,0.015,0.176),Vector3(x*0.103,0.001,0.193),Vector3(x*0.06,-0.004,0.198)],white)
		oval(head,eye_pos+Vector3(0,0.005,0.016),Vector3(0.041,0.052,0.017),iris)
		oval(head,eye_pos+Vector3(0,0.006,0.026),Vector3(0.019,0.039,0.012),eye_dark)
		oval(head,eye_pos+Vector3(-0.007,0.017,0.036),Vector3(0.012,0.014,0.007),white)
		lock(head,[Vector3(x*0.04,0.073,0.197),Vector3(x*0.096,0.09,0.194),Vector3(x*0.172,0.105,0.15)],[0.018,0.023,0.003],hair,0.32)
	if not is_kael:
		for i in range(2):
			var x=0.138+i*0.012
			lock(head,[Vector3(x,0.008,0.18),Vector3(x-0.016,-0.055,0.19),Vector3(x-0.024,-0.104,0.18)],[0.009,0.009,0.004],skin_shadow,0.18)
	# Sculpted hair cap and swept separate locks.
	sculpt(head,Vector3.ZERO,[[-0.14,0.04,0.05,-0.15],[-0.065,0.205,0.152,-0.093],[0.035,0.247,0.202,-0.055],[0.15,0.255,0.235,-0.008],[0.25,0.23,0.20,-0.025],[0.32,0.15,0.13,-0.028],[0.36,0.01,0.01,-0.02]],hair,32)
	for i in range(7):
		var s=float(i)/6.0
		var startx=lerpf(-0.17,0.20,s)
		var endx=lerpf(-0.24,0.045,s) if is_kael else lerpf(-0.045,0.25,s)
		var tip_y=0.085+0.065*absf(s-0.5)
		if i==0 or i==6: tip_y=-0.045
		var a=Vector3(startx,0.30+sin(s*PI)*0.045,0.025)
		var b=Vector3(startx+(-0.07 if is_kael else 0.065),0.235,0.19)
		var c=Vector3(endx,0.135,0.203)
		var d=Vector3(endx,tip_y,0.19)
		lock(head,[a,b,c,d],[0.063,0.074,0.053,0.003],hair_light if i%3==0 else hair,0.62)
	for i in range(5 if is_kael else 3):
		var a=float(i)*TAU/(5 if is_kael else 3)
		var root=Vector3(sin(a)*0.10,0.24,cos(a)*0.095-0.07)
		var mid=Vector3(sin(a)*0.24,0.36+0.06*sin(a),cos(a)*0.22-0.07)
		var tip=mid+Vector3(sin(a)*0.11,0.045 if is_kael else 0.04,cos(a)*0.11-0.025)
		lock(head,[root,mid,tip],[0.11,0.083,0.002],hair if i%2==0 else hair_light)
	if is_sera:
		# Long flowing side locks and a tied ponytail create a distinct silhouette.
		for side in [-1,1]:
			var x=float(side)
			lock(head,[Vector3(x*0.16,0.23,0.05),Vector3(x*0.24,0.03,0.11),Vector3(x*0.23,-0.22,0.11),Vector3(x*0.15,-0.50,-0.02)],[0.083,0.071,0.057,0.003],hair_light,0.66)
		hair_tail=pivot(head,Vector3(0,0.12,-0.22))
		lock(hair_tail,[Vector3(0,0,0),Vector3(0,0.06,-0.23),Vector3(0.09,-0.26,-0.42),Vector3(0.10,-0.58,-0.46),Vector3(-0.02,-0.80,-0.38)],[0.11,0.14,0.13,0.09,0.002],hair,0.70)
		oval(head,Vector3(0,0.13,-0.24),Vector3(0.19,0.13,0.13),medal)
		oval(head,Vector3(0,0.19,0.225),Vector3(0.075,0.095,0.042),medal)
	elif not is_kael:
		# Vesper's high back collar and asymmetric steel face trim.
		lock(head,[Vector3(-0.19,-0.07,0.02),Vector3(-0.18,-0.18,0.08),Vector3(-0.09,-0.24,0.15)],[0.060,0.045,0.005],darker,0.45)
	# Lean articulated limbs: shaped sleeves, hands, guards and boots.
	for side in [-1,1]:
		var x=float(side)
		var a=pivot(hips,Vector3(x*0.37,0.63,0))
		arms.append(a)
		sculpt(a,Vector3.ZERO,[[-0.48,0.077,0.075,0],[-0.40,0.102,0.112,0],[-0.30,0.119,0.12,0.00],[-0.17,0.15,0.142,-0.005],[-0.045,0.159,0.16,0],[0.07,0.105,0.11,0],[0.11,0.01,0.01,0]],primary,20)
		if side==1 or (not is_kael and not is_sera):
			var shoulder=oval(a,Vector3(x*0.033,-0.06,0.025),Vector3(0.35,0.27,0.37),darker)
			shoulder.rotation.z=x*0.30
			lock(a,[Vector3(x*0.06,0.08,0.15),Vector3(x*0.12,-0.06,0.18),Vector3(x*0.04,-0.2,0.12)],[0.032,0.03,0.007],medal,0.40)
		var f=pivot(a,Vector3(0,-0.44,0))
		forearms.append(f)
		sculpt(f,Vector3.ZERO,[[-0.37,0.087,0.08,0],[-0.29,0.098,0.095,0],[-0.18,0.123,0.113,0.0],[-0.07,0.124,0.11,0],[0.02,0.094,0.093,0],[0.07,0.015,0.01,0]],darker,20)
		for j in range(3):
			var y=-0.06-j*0.092
			sculpt(f,Vector3.ZERO,[[y-0.022,0.113,0.108,0],[y,0.124,0.12,0],[y+0.022,0.111,0.105,0]],lining,16)
		lock(f,[Vector3(0,-0.015,-0.11),Vector3(0,-0.14,-0.145),Vector3(0,-0.29,-0.11)],[0.067,0.08,0.04],primary,0.36)
		oval(f,Vector3(0,-0.382,0.018),Vector3(0.19,0.19,0.18),darker)
		for j in range(4):
			oval(f,Vector3(-0.066+j*0.043,-0.433,0.065),Vector3(0.050,0.10,0.095),darker)
		oval(f,Vector3(x*0.082,-0.369,0.066),Vector3(0.07,0.112,0.09),darker)
		var l=pivot(hips,Vector3(x*0.173,-0.06,0))
		legs.append(l)
		sculpt(l,Vector3.ZERO,[[-0.54,0.105,0.09,0],[-0.47,0.123,0.12,0],[-0.31,0.156,0.146,-0.015],[-0.11,0.17,0.159,0],[0.04,0.159,0.147,0],[0.10,0.04,0.035,0]],cloth,20)
		lock(l,[Vector3(x*0.104,-0.10,0.12),Vector3(x*0.113,-0.25,0.13),Vector3(x*0.093,-0.46,0.10)],[0.026,0.023,0.013],primary,0.38)
		var sh=pivot(l,Vector3(0,-0.50,0))
		shins.append(sh)
		sculpt(sh,Vector3.ZERO,[[-0.45,0.08,0.095,0.01],[-0.36,0.099,0.109,-0.015],[-0.19,0.124,0.12,-0.025],[-0.08,0.12,0.12,-0.012],[0.04,0.10,0.105,0],[0.10,0.015,0.015,0]],darker,20)
		oval(sh,Vector3(0,-0.035,0.10),Vector3(0.22,0.21,0.102),primary)
		lock(sh,[Vector3(0,-0.105,0.11),Vector3(0,-0.22,0.135),Vector3(0,-0.35,0.096)],[0.089,0.080,0.047],primary,0.32)
		lock(sh,[Vector3(0,-0.10,0.15),Vector3(0,-0.21,0.16),Vector3(0,-0.31,0.135)],[0.018,0.025,0.009],trim,0.35)
		sculpt(sh,Vector3.ZERO,[[-0.565,0.10,0.19,0.08],[-0.535,0.125,0.215,0.08],[-0.49,0.128,0.213,0.08],[-0.43,0.105,0.16,0.045],[-0.39,0.083,0.09,0],[ -0.36,0.01,0.02,0]],darker,20)
		sculpt(sh,Vector3.ZERO,[[-0.566,0.105,0.19,0.08],[-0.55,0.13,0.22,0.08],[-0.525,0.13,0.22,0.08]],cloth,20)
	scarf=pivot(hips,Vector3(0,0.84,-0.13))
	lock(scarf,[Vector3(0,0,0),Vector3(-0.13,0.14,-0.26),Vector3(-0.21,0.09,-0.57),Vector3(-0.15,-0.02,-0.92)],[0.105,0.125,0.093,0.007],trim,0.26)
	lock(scarf,[Vector3(0.06,0,0),Vector3(0.13,-0.1,-0.24),Vector3(0.20,-0.19,-0.52),Vector3(0.31,-0.17,-0.74)],[0.075,0.085,0.07,0.003],lining,0.27)
	# Character-specific accessories and weapon silhouettes.
	if is_kael:
		var weapon=pivot(hips,Vector3(0.22,0.26,-0.28))
		weapon.rotation.z=-0.42
		lock(weapon,[Vector3(0,-0.40,0.0),Vector3(0,-0.12,0),Vector3(0,0.52,0),Vector3(0.055,0.80,0)],[0.055,0.053,0.047,0.002],darker,0.62)
		lock(weapon,[Vector3(0,0.19,-0.035),Vector3(0,0.55,-0.035),Vector3(0.055,0.80,0)],[0.022,0.019,0.001],trim,0.22)
	elif is_sera:
		for i in range(2):
			var sleeve=forearms[i]
			var ring_mesh=TorusMesh.new()
			ring_mesh.inner_radius=0.12
			ring_mesh.outer_radius=0.155
			ring_mesh.rings=24
			obj(sleeve,ring_mesh,Vector3(0,-0.18,0),medal)
	else:
		for i in range(2):
			var fore=forearms[i]
			lock(fore,[Vector3(0,-0.02,0.13),Vector3(0,-0.18,0.19),Vector3(0,-0.38,0.11)],[0.095,0.13,0.055],darker,0.48)
			lock(fore,[Vector3(0,-0.03,0.18),Vector3(0,-0.18,0.23),Vector3(0,-0.36,0.17)],[0.025,0.035,0.012],medal,0.35)
	# Energy form: full-body flowing energy shell, luminous armor and halo.
	aura=pivot(self,Vector3.ZERO)
	var shell=SphereMesh.new()
	shell.radius=0.62
	shell.height=2.85
	shell.radial_segments=30
	shell.rings=20
	var am=ShaderMaterial.new()
	am.shader=preload("res://aura.gdshader")
	am.set_shader_parameter("tint",accent)
	var shell_node=obj(aura,shell,Vector3(0,1.22,0),am,Vector3(1.38,1.12,1.38))
	shell_node.name="EnergyShell"
	shell_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(4):
		var tor=TorusMesh.new()
		tor.inner_radius=0.60+i*0.11
		tor.outer_radius=0.63+i*0.11
		tor.rings=40
		tor.ring_segments=8
		aura_rings.append(obj(aura,tor,Vector3(0,0.18+i*0.39,0),glow))
	transformation=pivot(hips,Vector3.ZERO)
	for side in [-1,1]:
		var x=float(side)
		for j in range(3):
			lock(transformation,[Vector3(x*0.27,0.48+j*0.16,-0.18),Vector3(x*(0.67+j*0.11),0.70+j*0.25,-0.32-j*0.07),Vector3(x*(0.95+j*0.13),0.95+j*0.35,-0.6-j*0.1)],[0.14,0.085,0.002],glow,0.36)
		lock(transformation,[Vector3(x*0.12,1.22,-0.08),Vector3(x*0.28,1.53,-0.10),Vector3(x*0.33,1.74,-0.16)],[0.095,0.061,0.003],glow,0.56)
		lock(transformation,[Vector3(x*0.25,0.64,0.19),Vector3(x*0.13,0.45,0.25),Vector3(0.0,0.25,0.20)],[0.073,0.063,0.01],glow,0.24)
	oval(transformation,Vector3(0,0.48,0.27),Vector3(0.15,0.23,0.10),glow)
	# Distinct silhouettes in the awakened state.
	for side in [-1,1]:
		var x=float(side)
		var wing=pivot(transformation,Vector3(x*0.29,0.53,-0.22))
		form_wings.append(wing)
		if is_sera:
			for j in range(4):
				var q=Vector3(x*(0.50+0.13*j),0.60+0.12*j,-0.19-0.08*j)
				lock(wing,[Vector3.ZERO,q,q+Vector3(x*0.33,-0.23,-0.32)],[0.085,0.13,0.002],glow,0.24)
		elif not is_kael:
			for j in range(4):
				var q=Vector3(x*(0.29+0.1*j),0.35+0.13*j,-0.10)
				lock(wing,[Vector3.ZERO,q,q+Vector3(x*0.24,0.43,-0.13)],[0.17,0.12,0.002],glow,0.54)
		else:
			for j in range(3):
				var q=Vector3(x*(0.44+0.17*j),0.42+j*0.15,-0.27)
				lock(wing,[Vector3.ZERO,q,q+Vector3(x*0.42,0.29,-0.24)],[0.075,0.11,0.002],glow,0.22)
		# Physical transformed gauntlets mounted to animated forearms.
		var plate=pivot(forearms[0 if side==-1 else 1],Vector3.ZERO)
		plate.name="AwakenArmor"
		lock(plate,[Vector3(0,0.02,-0.08),Vector3(0,-0.20,-0.17),Vector3(0,-0.45,-0.14)],[0.12,0.16,0.055],glow,0.45)
		plate.hide()
	var qm=QuadMesh.new()
	qm.size=Vector2(1.75,1.75)
	var shm=ShaderMaterial.new()
	shm.shader=preload("res://shadow.gdshader")
	ground_shadow=obj(self,qm,Vector3(0,0.018,0),shm)
	ground_shadow.rotation.x=-PI/2
	ground_shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	form_light=OmniLight3D.new()
	form_light.light_color=accent
	form_light.light_energy=0
	form_light.omni_range=4.1
	form_light.shadow_enabled=false
	add_child(form_light)
	form_light.position=Vector3(0,1.13,0)
	transformation.hide()
	aura.hide()

func reset_fighter(p: Vector3):
	position = p
	hp = 100
	energy = 65
	surge = 35
	awakened = 0
	stun = 0
	action = ""
	action_time = 0
	cooldown = 0
	guard = false
	velocity = Vector3.ZERO
	vertical = 0
	combo = 0
	combo_time = 0
	dodge_charges=3
	dodge_regen=0
	guard_meter=100
	perfect_guard=0
	guard_before=false
	charging=false
	transformation.hide()
	aura.hide()

func face_target():
	var d = target.position-position
	d.y = 0
	if d.length_squared()>0.02:
		rotation.y = atan2(d.x,d.z)

func start_action(kind: String, duration: float) -> bool:
	if action != "" or stun > 0 or cooldown > 0 or hp <= 0:
		return false
	action = kind
	action_time = 0
	action_duration = duration
	connected = false
	guard = false
	return true

func hit(amount: float, direction: Vector3, force: float) -> float:
	if hp <= 0:
		return 0
	if action == "evade" or action=="phase" or (action=="dash" and action_time<0.12):
		return 0
	if guard:
		if perfect_guard>0:
			amount*=0.04
			force*=0.1
			energy=minf(100,energy+7)
		else:
			guard_meter=maxf(0,guard_meter-amount*1.75)
			amount *= 0.24
			force *= 0.23
			energy = maxf(0,energy-6)
			if guard_meter<=0:
				guard=false
				stun=0.92
				amount+=8
				force+=3
	else:
		stun = 0.25 if force < 5 else 0.55
		action = ""
		vertical = 2.4 if force >= 7 else 0
	hp = maxf(0,hp-amount)
	surge = minf(100,surge+amount*1.5)
	velocity = direction*force
	return amount

func tick(delta: float):
	clock += delta
	if guard and not guard_before and guard_meter>10:perfect_guard=0.19
	guard_before=guard
	perfect_guard=maxf(0,perfect_guard-delta)
	if not guard:guard_meter=minf(100,guard_meter+delta*13)
	cooldown = maxf(0,cooldown-delta)
	stun = maxf(0,stun-delta)
	combo_time = maxf(0,combo_time-delta)
	if combo_time == 0:
		combo = 0
	awakened = maxf(0,awakened-delta)
	energy = minf(100,energy+delta*(39 if charging else (8 if guard else 5.0)))
	if dodge_charges<3:
		dodge_regen+=delta
		if dodge_regen>=9:
			dodge_charges+=1
			dodge_regen=0
	surge = minf(100,surge+delta*1.8)
	if vertical != 0 or position.y>0:
		vertical -= 14*delta
		position.y += vertical*delta
		if position.y < 0:
			position.y = 0
			vertical = 0
	if action != "":
		action_time += delta
		if action_time >= action_duration:
			action = ""
			action_time = 0
			cooldown = 0.07
	position += velocity*delta
	velocity = velocity.move_toward(Vector3.ZERO,delta*20)
	var h = Vector2(position.x,position.z)
	if h.length()>14.6:
		h = h.normalized()*14.6
		position.x = h.x
		position.z = h.y
	animate(delta)

func animate(delta:float):
	var t=clock
	var m=clampf(moving,0,1)
	run_phase+=delta*(10+7*m)
	var stride=sin(run_phase)
	var bob=absf(cos(run_phase))
	var br=Vector3(0.14*m,0.04*sin(t*3),0)
	var y=1.10-0.07*m+0.025*sin(t*5)+0.07*bob*m
	var ar:Array[Vector3]=[]
	var fr:Array[Vector3]=[]
	var lr:Array[Vector3]=[]
	var sr:Array[Vector3]=[]
	var hr=Vector3(-0.04,0.04*sin(t*2),0)
	for i in range(2):
		var side=float(-1 if i==0 else 1)
		ar.append(Vector3(-0.42+stride*side*0.82*m,0,side*(0.23+0.055*m)))
		fr.append(Vector3(-0.74-0.56*m,0,0))
		lr.append(Vector3(-0.14-stride*side*0.86*m,0,side*0.07))
		sr.append(Vector3(0.18+maxf(0,stride*side)*0.98*m,0,0))
	if guard:
		br=Vector3(0.23,0,-0.03)
		y-=0.12
		for i in range(2):
			var side=float(-1 if i==0 else 1)
			ar[i]=Vector3(-1.20,side*0.15,-side*0.10)
			fr[i]=Vector3(-1.42,0,side*0.10)
			lr[i]=Vector3(-0.35,0,side*0.13)
			sr[i]=Vector3(0.6,0,0)
	if action!="":
		var p=clampf(action_time/maxf(0.01,action_duration),0,1)
		var wave=sin(p*PI)
		var wind=sin(clampf(p/0.36,0,1)*PI)
		var strike=sin(clampf((p-0.13)/0.72,0,1)*PI)
		var hand=combo%2
		var side=1.0 if hand==0 else -1.0
		match action:
			"strike":
				y-=0.10*wave
				match combo:
					1,2:
						br=Vector3(0.10+0.22*strike,side*(strike*1.02-wind*0.68),-side*0.10*strike)
						ar[hand]=Vector3(-0.43-1.38*strike+wind*0.45,-side*0.38*wind,side*(0.22+0.12*strike))
						fr[hand]=Vector3(-0.95*wind-0.08,0,0)
						ar[1-hand]=Vector3(-0.65,0,-side*0.25)
						fr[1-hand]=Vector3(-1.28,0,0)
						lr[hand]=Vector3(0.32*wave,0,side*0.08)
						lr[1-hand]=Vector3(-0.50*wave,0,-side*0.08)
						sr[hand]=Vector3(0.3*wave,0,0)
						sr[1-hand]=Vector3(0.45*wave,0,0)
					3:
						br=Vector3(-0.23*strike,wave*1.6,-0.36*strike)
						ar[0]=Vector3(-0.65,0,-0.78*wave)
						ar[1]=Vector3(0.2,0,0.9*wave)
						fr[0]=Vector3(-1.13,0,0)
						lr[1]=Vector3(-2.02*strike,0,0.51*wave)
						sr[1]=Vector3(0.95*wind,0,0)
						lr[0]=Vector3(-0.22,0,0)
					4:
						br=Vector3(-0.25*strike,-1.0*wave,0.18*wave)
						ar[0]=Vector3(-0.25-2.15*strike,-0.3,-0.34)
						fr[0]=Vector3(-0.34-0.9*wind,0,0)
						ar[1]=Vector3(-0.9,0,0.24)
						fr[1]=Vector3(-1.2,0,0)
						y-=0.2*wind
					5:
						br=Vector3(0.65*strike,TAU*p,0.25*wave)
						ar[0]=Vector3(-1.17,0,-0.42)
						ar[1]=Vector3(-1.8*wind,0,0.45)
						lr[0]=Vector3(-1.68*strike,0,-0.50*wave)
						sr[0]=Vector3(0.7*wind,0,0)
						lr[1]=Vector3(0.52*strike,0,0.1)
					6:
						br=Vector3(0.26*strike,-1.25*wave,0.28*wave)
						ar[0]=Vector3(-1.85*strike,0,-0.30)
						ar[1]=Vector3(-1.25*wind,0,0.55)
						lr[1]=Vector3(-1.15*strike,0,0.22)
					7:
						br=Vector3(0.85*strike,2.4*wave,-0.20)
						ar[0]=Vector3(-2.40*wave,0,-0.35)
						ar[1]=Vector3(-2.40*wave,0,0.35)
						fr[0]=Vector3(-0.55*wind,0,0)
						fr[1]=Vector3(-0.55*wind,0,0)
						lr[0]=Vector3(-1.2*wave,0,-0.08)
						lr[1]=Vector3(-0.7*wave,0,0.16)
			"counter":
				br=Vector3(0.20*strike,-0.95*wave,0.12)
				ar[0]=Vector3(-0.6-1.5*strike,0,-0.24)
				fr[0]=Vector3(-0.8*wind,0,0)
				ar[1]=Vector3(-1.1,0,0.28)
				fr[1]=Vector3(-1.2,0,0)
				lr[1]=Vector3(-0.58*wave,0,0.18)
			"dash":
				br=Vector3(0.70,0,0)
				y-=0.18
				for i in range(2):
					var side2=float(-1 if i==0 else 1)
					ar[i]=Vector3(0.97,0,side2*0.31)
					fr[i]=Vector3(-0.18,0,0)
					lr[i]=Vector3(sin(t*27+float(i)*PI)*1.1,0,side2*0.09)
					sr[i]=Vector3(maxf(0,sin(t*27+float(i)*PI))*1.1,0,0)
			"evade":
				br=Vector3(0.1,0,0.48*wave)
				y-=0.28*wave
				ar[0]=Vector3(-0.9,0,-0.38)
				ar[1]=Vector3(0.5,0,0.65)
				lr[0]=Vector3(-0.9*wave,0,-0.32)
				lr[1]=Vector3(0.35,0,0.31)
				sr[0]=Vector3(1.0*wave,0,0)
				sr[1]=Vector3(0.6*wave,0,0)
			"bolt":
				br=Vector3(-0.17*wind+0.14*strike,0.4*wind-0.5*strike,0)
				ar[0]=Vector3(-0.8-0.85*strike,0,-0.18)
				fr[0]=Vector3(-0.65*wind,0,0)
				ar[1]=Vector3(-0.8,0,0.7*wind)
				fr[1]=Vector3(-1.45*wind-0.3,0,0)
				y-=0.09*wave
			"ultimate":
				br=Vector3(-0.18*wind+0.24*strike,0.2*wave,0)
				for i in range(2):
					var side2=float(-1 if i==0 else 1)
					ar[i]=Vector3(-0.8-0.95*strike,0,side2*(0.27+0.66*wind))
					fr[i]=Vector3(-1.15*wind,0,0)
				y-=0.12*wave
			"awaken":
				br=Vector3(-0.17*wave,0,0)
				for i in range(2):
					ar[i]=Vector3(-0.40*wave,0,float(-1 if i==0 else 1)*(0.45+1.16*wave))
					fr[i]=Vector3(-0.32+0.15*wave,0,0)
			"phase":
				br=Vector3(-0.16,0,0.17)
				y-=0.12*wave
	if charging:
		y-=0.11
		br=Vector3(0.14,0,0)
		for i in range(2):
			var side2=float(-1 if i==0 else 1)
			ar[i]=Vector3(-0.7,0,side2*0.21)
			fr[i]=Vector3(-1.2,0,0)
	if position.y>0.10 and action!="strike":
		br.x-=0.12
		lr[0]=Vector3(-0.90,0,-0.11)
		sr[0]=Vector3(1.37,0,0)
		lr[1]=Vector3(0.20,0,0.10)
		sr[1]=Vector3(0.61,0,0)
	if stun>0:
		br=Vector3(-0.40,0,sin(t*24)*0.12)
		ar[0]=Vector3(0.3,0,-0.51)
		ar[1]=Vector3(-0.18,0,0.48)
		hr.x=-0.14
		y-=0.11
	if hp<=0:
		br=Vector3(-1.48,0,0)
		y=0.25
	var smoothing=minf(1.0,delta*(22 if action!="" else 13))
	hips.position.y=lerpf(hips.position.y,y,smoothing)
	body.rotation=body.rotation.lerp(br,minf(1,delta*30))
	head.rotation=head.rotation.lerp(hr,smoothing)
	for i in range(2):
		arms[i].rotation=arms[i].rotation.lerp(ar[i],smoothing)
		forearms[i].rotation=forearms[i].rotation.lerp(fr[i],smoothing)
		legs[i].rotation=legs[i].rotation.lerp(lr[i],smoothing)
		shins[i].rotation=shins[i].rotation.lerp(sr[i],smoothing)
		coat_tails[i].rotation=Vector3(-0.25*m+sin(t*9+i)*0.10,0.10*sin(t*6+i),sin(t*6+i)*0.08)
	scarf.rotation=Vector3(-0.17-0.40*m+0.34*sin(t*8),0.32*sin(t*5),0.05)
	aura.visible=awakened>0 or action=="awaken" or charging
	transformation.visible=awakened>0
	body.scale=body.scale.lerp(base_body_scale*(1.145 if awakened>0 else 1.0),minf(1,delta*9))
	var form_strength=1.0 if awakened>0 else 0.0
	for material in form_materials:
		material.set_shader_parameter("awakened",form_strength)
	if is_instance_valid(hair_tail):hair_tail.rotation=Vector3(-0.26*m+0.14*sin(t*7),0.18*sin(t*6),0.12*sin(t*5))
	for i in range(form_wings.size()):
		form_wings[i].rotation=Vector3(0.12*sin(t*6+i),sin(t*5+i)*0.10,0.17*sin(t*7+i))
	for f in forearms:
		var plate=f.get_node_or_null("AwakenArmor")
		if is_instance_valid(plate):plate.visible=awakened>0
	form_light.light_energy=lerpf(form_light.light_energy,(1.1 if awakened>0 else (0.44 if charging else 0.0)),minf(1,delta*7))
	ground_shadow.position.y=-position.y+0.025
	ground_shadow.scale=Vector3.ONE*clampf(1.0-position.y*0.15,0.35,1.0)
	for i in range(aura_rings.size()):
		aura_rings[i].rotation=Vector3(sin(t*4+i)*0.42,t*3+i,cos(t*4+i)*0.42)
		aura_rings[i].scale=Vector3.ONE*(1.0+sin(t*8+i)*0.13)
