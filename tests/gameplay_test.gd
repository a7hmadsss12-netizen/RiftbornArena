extends SceneTree
var g:Node
func _initialize():
	call_deferred("run")
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.hud.size=Vector2(1280,720)
	g.hud.layout()
	assert(g.roster.size()==3)
	for info in g.hud.buttons.values():
		assert(info[0].x>640)
	assert(g.hud.menu_rect.position.x>640)
	assert(g.hud.switch_rect.position.x>640)
	assert(g.hud.practice_rect.position.x>640)
	assert(g.hud.pause_rect.position.x>640)
	var p0=g.player
	g.switch_fighter()
	assert(g.player!=p0)
	g.switch_fighter()
	assert(g.player.character_name=="SERA")
	g.switch_fighter()
	assert(g.player==p0)
	g.begin_or_resume()
	var p=g.player
	var e=g.enemy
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
	print("DUEL: Combo ",p.combo," enemy HP ",e.hp)
	assert(e.hp<60)
	p.action=""
	p.stun=0
	p.cooldown=0
	p.surge=100
	g.act(p,"awaken")
	assert(p.awakened==20)
	p.animate(0.016)
	assert(p.transformation.visible)
	assert(p.forearms[0].get_node("AwakenArmor").visible)
	p.action=""
	p.cooldown=0
	g.act(p,"strike")
	assert(p.combo==6)
	p.action=""
	p.cooldown=0
	g.act(p,"strike")
	assert(p.combo==7)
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
	p.guard=true
	p.guard_meter=10
	p.perfect_guard=0
	p.hit(15,Vector3.FORWARD,3)
	assert(p.guard_meter==0 and not p.guard and p.stun>0)
	p.stun=0
	p.action=""
	p.cooldown=0
	p.energy=100
	g.act(p,"counter")
	assert(p.action=="counter" and p.energy==84)
	p.action=""
	p.stun=0
	p.cooldown=0
	p.energy=100
	e.hp=100
	e.guard=false
	e.position=Vector3(0,0,-3)
	p.position=Vector3(0,0,2)
	g.act(p,"ultimate")
	assert(p.action=="ultimate" and p.energy==35)
	p.action_time=0.65
	g.handle_action(p,0.016)
	assert(g.projectiles.size()==1)
	for i in range(50):g.update_fx(0.016)
	assert(e.hp<100)
	print("SPECIAL: ",e.hp," after Kael")
	g.to_menu()
	g.switch_fighter()
	var vesper=g.player
	g.begin_or_resume()
	vesper.energy=100
	g.act(vesper,"ultimate")
	vesper.action_time=0.65
	g.handle_action(vesper,0.016)
	assert(g.projectiles.size()==3)
	assert(g.projectiles[0].style=="meteor")
	g.to_menu()
	g.switch_fighter()
	g.start_practice()
	assert(g.practice and g.player.character_name=="SERA")
	g.player.energy=100
	g.act(g.player,"ultimate")
	g.player.action_time=0.65
	g.handle_action(g.player,0.016)
	assert(g.projectiles.size()==3)
	assert(g.projectiles[0].style=="prism")
	print("PASS: 3 fighters, 7-hit transformed combo, guard break, counter, phase, three signature attacks, practice, right-side controls")
	g.queue_free()
	await process_frame
	quit()
