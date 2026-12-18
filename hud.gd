extends Control
class_name RiftHUD

var game: Node3D
var joy: Vector2 = Vector2.ZERO
var joy_id: int = -1
var joy_origin: Vector2 = Vector2.ZERO
var held: Dictionary = {}
var fingers: Dictionary = {}
var buttons: Dictionary = {}
var font: Font = preload("res://fonts/Barlow-Bold.ttf")
var title_font:Font=preload("res://fonts/Bebas.ttf")
var small: float = 1.0
var menu_rect: Rect2
var pause_rect: Rect2
var switch_rect: Rect2
var cyan = Color("#64e8df")
var orange = Color("#fbbd74")
var fg = Color("#f3f5e9")
var dim = Color("#b8c2cc")

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_d: float):
	queue_redraw()

func layout():
	small = clampf(size.y/720.0,0.65,1.65)
	var s = small
	joy_origin = Vector2(130*s,size.y-130*s)
	buttons = {
		"strike": [Vector2(size.x-84*s,size.y-100*s),51*s,"HIT"],
		"dash": [Vector2(size.x-204*s,size.y-113*s),40*s,"RUSH"],
		"jump": [Vector2(size.x-72*s,size.y-228*s),35*s,"JUMP"],
		"guard": [Vector2(size.x-194*s,size.y-210*s),36*s,"GUARD"],
		"bolt": [Vector2(size.x-321*s,size.y-105*s),39*s,"BOLT"],
		"ultimate": [Vector2(size.x-302*s,size.y-212*s),42*s,"NOVA"],
		"awaken": [Vector2(size.x-415*s,size.y-125*s),43*s,"SHIFT"],
		"charge": [Vector2(size.x-415*s,size.y-224*s),38*s,"CHARGE"],
		"phase": [Vector2(251*s,size.y-223*s),38*s,"PHASE"]
	}
	menu_rect = Rect2(size.x/2-155*s,size.y*0.66,310*s,61*s)
	switch_rect = Rect2(size.x/2-110*s,size.y*0.76,220*s,45*s)
	if is_instance_valid(game) and game.mode=="menu":
		menu_rect=Rect2(57*s,size.y*0.65,310*s,61*s)
		switch_rect=Rect2(57*s,size.y*0.76,310*s,49*s)
	pause_rect = Rect2(size.x/2-23*s,74*s,46*s,34*s)

func str_at(t: String, p: Vector2, sz: float, color: Color=Color.WHITE, centered: bool=false):
	var fsize = int(sz*small)
	if centered:
		p.x -= font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize).x/2
	draw_string(font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,color)

func title_at(t:String,p:Vector2,sz:float,c:Color,centered:bool=false):
	var fsize=int(sz*small)
	if centered:p.x-=title_font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize).x/2
	draw_string(title_font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,c)

func panel(r: Rect2, c: Color, radius: float=8):
	var st = StyleBoxFlat.new()
	st.bg_color = c
	st.corner_radius_top_left = int(radius*small)
	st.corner_radius_top_right = int(radius*small)
	st.corner_radius_bottom_left = int(radius*small)
	st.corner_radius_bottom_right = int(radius*small)
	draw_style_box(st,r)

func bar(x: float,y: float,w: float,h: float,value: float,c: Color,reverse: bool=false):
	var r = Rect2(x,y,w,h)
	panel(r,Color("#17232c"),4)
	var amount = w*clampf(value/100,0,1)
	panel(Rect2(x+w-amount if reverse else x,y,amount,h),c,4)
	draw_rect(r,Color(1,1,1,0.17),false,1.0)

func icon(center: Vector2, kind: String, c: Color):
	var s=small
	match kind:
		"charge":
			draw_arc(center,14*s,0.25,TAU-0.25,40,c,2.3*s,true)
			draw_colored_polygon(PackedVector2Array([center+Vector2(1,-10)*s,center+Vector2(-7,2)*s,center+Vector2(0,1)*s,center+Vector2(-2,11)*s,center+Vector2(8,-3)*s,center+Vector2(1,-2)*s]),c)
		"phase":
			for i in range(3):
				var r=4.0+i*5.0
				draw_arc(center,r*s,-1.0+i*0.8,3.6+i*0.8,25,c,2*s,true)
		"strike":
			draw_polyline(PackedVector2Array([center+Vector2(-12,4)*s,center+Vector2(-9,-10)*s,center+Vector2(10,-10)*s,center+Vector2(13,2)*s,center+Vector2(3,13)*s,center+Vector2(-9,12)*s,center+Vector2(-12,4)*s]),c,2.6*s,true)
			for i in range(3):
				draw_line(center+Vector2(-5+i*6,-10)*s,center+Vector2(-5+i*6,-1)*s,c,2*s,true)
		"dash":
			for i in range(2):
				var o=Vector2(i*10-5,0)*s
				draw_polyline(PackedVector2Array([center+o+Vector2(-7,-10)*s,center+o+Vector2(4,0)*s,center+o+Vector2(-7,10)*s]),c,3*s,true)
		"guard":
			draw_polyline(PackedVector2Array([center+Vector2(0,-13)*s,center+Vector2(12,-8)*s,center+Vector2(9,5)*s,center+Vector2(0,13)*s,center+Vector2(-9,5)*s,center+Vector2(-12,-8)*s,center+Vector2(0,-13)*s]),c,2.4*s,true)
		"jump":
			draw_polyline(PackedVector2Array([center+Vector2(-11,-1)*s,center+Vector2(0,-12)*s,center+Vector2(11,-1)*s]),c,3*s,true)
			draw_line(center,center+Vector2(0,13)*s,c,3*s,true)
		"bolt":
			draw_colored_polygon(PackedVector2Array([center+Vector2(3,-16)*s,center+Vector2(-11,1)*s,center+Vector2(0,1)*s,center+Vector2(-3,16)*s,center+Vector2(12,-4)*s,center+Vector2(1,-4)*s]),c)
		"ultimate":
			draw_arc(center,11*s,0,TAU,32,c,2*s,true)
			for i in range(8):
				var d=Vector2.from_angle(i*TAU/8)
				draw_line(center+d*14*s,center+d*19*s,c,2*s,true)
			draw_circle(center,4*s,c)
		"awaken":
			draw_polyline(PackedVector2Array([center+Vector2(0,-17)*s,center+Vector2(13,2)*s,center+Vector2(0,16)*s,center+Vector2(-13,2)*s,center+Vector2(0,-17)*s]),c,2.5*s,true)
			draw_circle(center,5*s,c)

func _draw():
	layout()
	if not is_instance_valid(game) or not is_instance_valid(game.player):
		return
	var s = small
	var p = game.player
	var e = game.enemy
	var w = size.x
	var h = size.y
	var bw = minf(w*0.34,410*s)
	var side=32*s
	var bx=w-side-bw
	if game.mode=="menu":
		for i in range(48):
			var t=float(i)/48.0
			var alpha=0.8*pow(1.0-t,1.7)
			draw_rect(Rect2(w*0.69*t,0,w*0.69/48.0+1,h),Color(0.025,0.045,0.075,alpha))
		draw_rect(Rect2(55*s,h*0.24,5*s,87*s),cyan)
		str_at("RIFTBORN   /   MOBILE ARENA",Vector2(70*s,h*0.23),18,cyan)
		title_at("RIFTBORN",Vector2(69*s,h*0.40),112,fg)
		title_at("ARENA",Vector2(70*s,h*0.50),56,orange)
		str_at("FIGHTER  /  "+p.character_name.to_upper(),Vector2(70*s,h*0.58),21,fg)
		panel(menu_rect,Color("#c8ffeb"),8)
		str_at("FIGHT",menu_rect.get_center()+Vector2(0,8*s),30,Color("#14292c"),true)
		panel(switch_rect,Color(0.08,0.17,0.24,0.92),7)
		draw_rect(switch_rect,Color(cyan,0.5),false,1.2*s)
		str_at("SWITCH FIGHTER",switch_rect.get_center()+Vector2(0,7*s),20,fg,true)
		str_at("V0.2  /  OFFLINE DUEL",Vector2(57*s,h-25*s),14,dim)
		return
	# slim top HUD
	panel(Rect2(side-10*s,17*s,bw+20*s,100*s),Color(0.035,0.08,0.11,0.83),12)
	panel(Rect2(bx-10*s,17*s,bw+20*s,100*s),Color(0.035,0.08,0.11,0.83),12)
	str_at(p.character_name.to_upper(),Vector2(side,39*s),20,fg)
	str_at(e.character_name.to_upper(),Vector2(bx+ bw/2,39*s),20,fg,true)
	bar(side,48*s,bw,17*s,p.hp,Color("#60e5aa"))
	bar(bx,48*s,bw,17*s,e.hp,Color("#ed8069"),true)
	bar(side,73*s,bw,8*s,p.energy,cyan)
	bar(bx,73*s,bw,8*s,e.energy,orange,true)
	bar(side,87*s,bw,6*s,p.surge,Color("#f9c45c"))
	bar(bx,87*s,bw,6*s,e.surge,Color("#f9c45c"),true)
	for i in range(3):
		var x=side+float(i)*19*s
		draw_colored_polygon(PackedVector2Array([Vector2(x,101*s),Vector2(x+10*s,101*s),Vector2(x+15*s,107*s),Vector2(x+10*s,113*s),Vector2(x,113*s)]),cyan if i<p.dodge_charges else Color("#31484f"))
	str_at("PHASE",Vector2(side+62*s,111*s),12,dim)
	str_at("RIVAL",Vector2(bx+bw/2,109*s),11,dim,true)
	panel(Rect2(w/2-36*s,17*s,72*s,54*s),Color("#14242c"))
	str_at(str(int(ceil(game.round_time))),Vector2(w/2,52*s),28,fg,true)
	panel(pause_rect,Color(0.04,0.09,0.12,0.65),6)
	draw_line(pause_rect.get_center()+Vector2(-4,-7)*s,pause_rect.get_center()+Vector2(-4,7)*s,fg,3*s,true)
	draw_line(pause_rect.get_center()+Vector2(4,-7)*s,pause_rect.get_center()+Vector2(4,7)*s,fg,3*s,true)
	if game.mode=="fight":
		var ar=joy_origin
		draw_circle(ar,90*s,Color(0.02,0.07,0.10,0.30))
		draw_arc(ar,90*s,0,TAU,64,Color(0.65,0.9,0.9,0.32),2*s,true)
		draw_arc(ar,60*s,0,TAU,48,Color(0.65,0.9,0.9,0.12),1*s,true)
		draw_circle(ar+joy*61*s,31*s,Color(0.28,0.69,0.70,0.42))
		draw_arc(ar+joy*61*s,31*s,0,TAU,40,cyan,2*s,true)
		for k in buttons:
			var v=buttons[k]
			var center:Vector2=v[0]
			var radius:float=v[1]
			var ready=true
			if k=="ultimate": ready = p.energy>=65
			if k=="bolt": ready = p.energy>=22
			if k=="awaken": ready = p.surge>=100 and p.awakened<=0
			if k=="phase":ready=p.dodge_charges>0
			var c=cyan if k=="bolt" or k=="dash" or k=="charge" or k=="phase" else (orange if k=="ultimate" or k=="awaken" else fg)
			if not ready: c=Color(c,0.38)
			draw_circle(center,radius,Color(0.03,0.08,0.11,0.76) if not held.get(k,false) else Color(0.25,0.61,0.63,0.65))
			draw_arc(center,radius,0,TAU,48,Color(c,0.60),2*s,true)
			icon(center+Vector2(0,-8*s),k,c)
			str_at(v[2],center+Vector2(0,23*s),14,c,true)
			if k=="awaken" and p.surge<100:
				draw_arc(center,radius+4*s,-PI/2,-PI/2+TAU*p.surge/100,48,orange,3*s,true)
		if p.awakened>0:
			panel(Rect2(w/2-99*s,126*s,198*s,30*s),Color(0.035,0.10,0.14,0.8))
			str_at("RIFT FORM  "+str(int(ceil(p.awakened)))+"s",Vector2(w/2,148*s),21,cyan,true)
		if game.skill_time>0:
			var a=clampf(game.skill_time*2.0,0,1)
			draw_colored_polygon(PackedVector2Array([Vector2(w*0.17,h*0.33),Vector2(w*0.83,h*0.33),Vector2(w*0.79,h*0.46),Vector2(w*0.13,h*0.46)]),Color(0.025,0.05,0.08,a*0.85))
			title_at(game.skill_title,Vector2(w/2,h*0.425),48,Color(orange,a),true)
		if game.combo_count>1 and game.combo_display>0:
			title_at(str(game.combo_count)+" HIT COMBO",Vector2(40*s,185*s),42,orange)
		if game.notice_time>0:
			str_at(game.notice,Vector2(w/2,h*0.20),24,fg,true)
		if game.flash>0:
			draw_rect(Rect2(Vector2.ZERO,size),Color(1,0.91,0.65,game.flash*0.13))
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.02,0.06,0.09,0.72))
	var title="RIFTBORN"
	var subtitle="A R E N A   /   M O B I L E   D E M O"
	var button_text = "ENTER THE ARENA"
	if game.mode=="pause":
		title="PAUSED"
		subtitle="THE RIFT CAN WAIT"
		button_text="RESUME"
	elif game.mode=="end":
		title="VICTORY" if p.hp>e.hp else ("DRAW" if p.hp==e.hp else "DEFEAT")
		subtitle="THE DUEL IS OVER"
		button_text="FIGHT AGAIN"
	str_at(subtitle,Vector2(w/2,h*0.32),16,cyan,true)
	title_at(title,Vector2(w/2,h*0.47),94,fg,true)
	if game.mode=="menu":
		str_at("Choose your fighter · Clash with a rival · Unleash your Rift Form",Vector2(w/2,h*0.55),19,dim,true)
	panel(menu_rect,Color("#c4f7e4"),12)
	str_at(button_text,menu_rect.get_center()+Vector2(0,8*s),23,Color("#14292c"),true)
	if game.mode=="menu":
		panel(switch_rect,Color(0.05,0.16,0.20,0.9),8)
		str_at("SWITCH  /  "+p.character_name.to_upper(),switch_rect.get_center()+Vector2(0,5*s),16,fg,true)
		str_at("Offline · 1 vs 1",Vector2(w/2,h-22*s),13,dim,true)
	elif game.mode=="pause":
		str_at("Tap pause again to resume",Vector2(w/2,h*0.79),15,dim,true)

func touch_press(id: int, pos: Vector2):
	layout()
	if game.mode!="fight":
		if menu_rect.has_point(pos):
			game.begin_or_resume()
		elif game.mode=="menu" and switch_rect.has_point(pos):
			game.switch_fighter()
		return
	if pause_rect.has_point(pos):
		game.mode="pause"
		return
	if pos.distance_to(joy_origin)<125*small and joy_id==-1:
		joy_id=id
		joy=(pos-joy_origin).limit_length(65*small)/(65*small)
		return
	for k in buttons:
		var b=buttons[k]
		if pos.distance_to(b[0])<b[1]+10*small:
			held[k]=true
			fingers[id]=k
			game.request(k)
			return

func touch_release(id:int):
	if id==joy_id:
		joy_id=-1
		joy=Vector2.ZERO
	if fingers.has(id):
		held[fingers[id]]=false
		fingers.erase(id)

func _input(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed: touch_press(event.index,event.position)
		else: touch_release(event.index)
	elif event is InputEventScreenDrag:
		if event.index==joy_id:
			joy=(event.position-joy_origin).limit_length(65*small)/(65*small)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ENTER:
			if game.mode!="fight": game.begin_or_resume()
		elif event.keycode==KEY_ESCAPE:
			game.mode="pause" if game.mode=="fight" else "fight"
		else:
			var mapping={KEY_J:"strike",KEY_K:"dash",KEY_L:"bolt",KEY_I:"ultimate",KEY_U:"awaken",KEY_SPACE:"jump",KEY_SHIFT:"guard",KEY_E:"phase",KEY_C:"charge"}
			if mapping.has(event.keycode): game.request(mapping[event.keycode])
