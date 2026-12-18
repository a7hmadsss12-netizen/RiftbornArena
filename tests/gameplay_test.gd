extends SceneTree
var g:Node
func _initialize():
	call_deferred("run")
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.begin_or_resume()
	var p=g.player
	var e=g.enemy
	p.position=Vector3(0,0,1)
	e.position=Vector3(0,0,-1)
	e.start_action("guardtest",10)
	p.surge=100
	for i in range(5):
		p.position=Vector3(0,0,1)
		e.position=Vector3(0,0,-1)
		p.action=""
		p.stun=0
		p.cooldown=0
		e.guard=false
		e.stun=0
		e.velocity=Vector3.ZERO
		g.act(p,"strike")
		assert(p.combo==i+1)
		p.action_time=p.action_duration*0.5
		g.handle_action(p,0.016)
		assert(p.connected)
	print("Combo: ",p.combo," enemy HP: ",e.hp)
	assert(e.hp<60)
	p.action=""
	p.stun=0
	p.cooldown=0
	p.surge=100
	g.act(p,"awaken")
	assert(p.awakened==18)
	p.animate(0.016)
	assert(p.transformation.visible)
	p.action=""
	p.cooldown=0
	p.stun=0.5
	var charges=p.dodge_charges
	g.act(p,"phase")
	assert(p.stun==0 and p.dodge_charges==charges-1)
	p.action=""
	p.cooldown=0
	p.energy=100
	p.awakened=0
	e.hp=100
	e.guard=false
	e.position=Vector3(0,0,-3)
	p.position=Vector3(0,0,2)
	g.act(p,"ultimate")
	assert(p.action=="ultimate" and p.energy==35)
	p.action_time=0.65
	g.handle_action(p,0.016)
	assert(g.projectiles.size()==1)
	for i in range(50):
		g.update_fx(0.016)
	assert(e.hp<100)
	print("Special HP: ",e.hp," phase charges: ",p.dodge_charges)
	g.hud.layout()
	assert(g.hud.buttons.has("charge") and g.hud.buttons.has("phase"))
	print("PASS: combo, transform, dodge, special, HUD")
	quit()
