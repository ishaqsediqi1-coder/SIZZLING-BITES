extends Node3D

const PORTRAIT = preload("res://assets/player_portrait.png")
var player: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var money := 50
var stars := 0
var inventory: Array[String] = []
var stations: Array[Dictionary] = []
var message_label: Label
var money_label: Label
var star_label: Label
var interact_button: Button
var move_vector := Vector2.ZERO
var hold_dirs := {}
var music_enabled := true
var audio_player: AudioStreamPlayer
var cooking_time := 0.0

func _ready():
    _setup_input()
    _build_world()
    _build_player()
    _build_camera()
    _build_hud()
    _show_message("Welcome to SIZZLING BITES! Walk to a station and tap INTERACT.")

func _setup_input():
    for action in ["move_forward", "move_back", "move_left", "move_right", "interact"]:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
    _key("move_forward", KEY_W)
    _key("move_forward", KEY_UP)
    _key("move_back", KEY_S)
    _key("move_back", KEY_DOWN)
    _key("move_left", KEY_A)
    _key("move_left", KEY_LEFT)
    _key("move_right", KEY_D)
    _key("move_right", KEY_RIGHT)
    _key("interact", KEY_E)

func _key(action: String, keycode: Key):
    var ev := InputEventKey.new()
    ev.physical_keycode = keycode
    InputMap.action_add_event(action, ev)

func _mat(color: Color, roughness := 0.72, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _mesh(parent: Node, mesh: Mesh, material: Material, pos: Vector3, scale := Vector3.ONE) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = material
    mi.position = pos
    mi.scale = scale
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(mi)
    return mi

func _box(parent: Node, size: Vector3, color: Color, pos: Vector3, roughness := 0.72, metallic := 0.0):
    var mesh := BoxMesh.new()
    mesh.size = size
    return _mesh(parent, mesh, _mat(color, roughness, metallic), pos)

func _cylinder(parent: Node, radius: float, height: float, color: Color, pos: Vector3, metallic := 0.0):
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 32
    return _mesh(parent, mesh, _mat(color, 0.42, metallic), pos)

func _static_box(parent: Node, size: Vector3, pos: Vector3, color: Color):
    var body := StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var shape := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = size
    shape.shape = box_shape
    body.add_child(shape)
    _box(body, size, color, Vector3.ZERO)

func _build_world():
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.58, 0.68)
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

    _static_box(self, Vector3(24, 0.35, 22), Vector3(0, -0.2, 0), Color(0.37, 0.36, 0.35))
    _static_box(self, Vector3(24, 7, 0.35), Vector3(0, 3.3, -10.8), Color(0.12, 0.13, 0.17))
    _static_box(self, Vector3(0.35, 7, 22), Vector3(-12, 3.3, 0), Color(0.14, 0.15, 0.19))
    _static_box(self, Vector3(0.35, 7, 22), Vector3(12, 3.3, 0), Color(0.68, 0.08, 0.12))
    _static_box(self, Vector3(24, 0.35, 22), Vector3(0, 7, 0), Color(0.055, 0.06, 0.075))
    _box(self, Vector3(24, 0.22, 0.5), Color(0.78, 0.06, 0.1), Vector3(0, 6.55, -10.55))

    # Ceiling beams and bright ring lights
    for x in [-9.0, -4.5, 0.0, 4.5, 9.0]:
        _box(self, Vector3(0.12, 0.12, 20), Color(0.62, 0.64, 0.67), Vector3(x, 6.82, 0))
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 6.0, 0)
        lamp.light_color = Color(1.0, 0.88, 0.73)
        lamp.light_energy = 1.1
        lamp.omni_range = 8
        add_child(lamp)
        _box(self, Vector3(1.5, 0.08, 0.12), Color(1.0, 0.95, 0.83), Vector3(x, 6.05, 0))

    # Menu panels
    for i in range(4):
        var x := -8.1 + i * 5.4
        _box(self, Vector3(5.0, 1.35, 0.18), Color(0.025, 0.03, 0.045), Vector3(x, 5.45, -10.52))
        _box(self, Vector3(4.7, 1.04, 0.05), [Color(0.08,0.22,0.38),Color(0.68,0.04,0.08),Color(0.08,0.22,0.38),Color(0.68,0.04,0.08)][i], Vector3(x, 5.45, -10.40))

    # Service counter and sneeze guard
    _box(self, Vector3(15, 0.95, 1.5), Color(0.83, 0.83, 0.8), Vector3(0, 1.05, -5.1), 0.28, 0.15)
    _box(self, Vector3(15, 0.12, 1.65), Color(0.7, 0.73, 0.76), Vector3(0, 1.58, -5.1), 0.25, 0.65)
    _box(self, Vector3(15, 0.9, 0.16), Color(0.3, 0.17, 0.12), Vector3(0, 0.65, -4.35))
    for x in [-6,-3,0,3,6]:
        _box(self, Vector3(0.06, 0.75, 0.08), Color(0.08,0.08,0.09), Vector3(x,0.65,-4.24))
    for x in [-6.8, 0, 6.8]:
        _box(self, Vector3(0.08, 1.5, 0.08), Color(0.65,0.7,0.74), Vector3(x,2.35,-5.7))
    _box(self, Vector3(14,0.06,0.06), Color(0.7,0.75,0.8), Vector3(0,3.1,-5.7))

    # Industrial oven
    _box(self, Vector3(3.2,1.65,1.45), Color(0.58,0.61,0.64), Vector3(-7,1.2,-8.1), 0.28,0.7)
    _box(self, Vector3(2.9,0.1,0.08), Color(0.08,0.09,0.1), Vector3(-7,1.6,-7.35))
    for i in range(3):
        _cylinder(self,0.11,0.1,Color(0.08,0.08,0.09),Vector3(-8+i,1.95,-7.32))
        _cylinder(self,0.055,0.05,Color(0.8,0.08,0.08),Vector3(-8+i,2.03,-7.32))

    # Heavy duty flat-top grill, steel splash guards and heat glow
    _box(self, Vector3(3.6,1.1,1.8), Color(0.64,0.67,0.69), Vector3(-2.5,1.05,-8.05),0.25,0.72)
    _box(self, Vector3(3.35,0.16,1.52), Color(0.12,0.13,0.15), Vector3(-2.5,1.72,-8.05),0.22,0.6)
    _box(self, Vector3(3.1,0.04,1.28), Color(0.36,0.37,0.38), Vector3(-2.5,1.83,-8.05),0.2,0.65)
    _box(self, Vector3(3.4,0.75,0.12), Color(0.68,0.71,0.73), Vector3(-2.5,2.18,-8.9),0.3,0.65)
    for i in range(3):
        _cylinder(self,0.16,0.13,Color(0.08,0.08,0.09),Vector3(-3.35+i*0.85,0.62,-7.08))
        _cylinder(self,0.095,0.045,Color(0.78,0.08,0.08),Vector3(-3.35+i*0.85,0.72,-7.08))
    var grill_light := OmniLight3D.new()
    grill_light.position = Vector3(-2.5,2.0,-8.0)
    grill_light.light_color = Color(1.0,0.25,0.07)
    grill_light.light_energy = 1.4
    grill_light.omni_range = 3.5
    add_child(grill_light)

    # Fryers
    for i in range(2):
        var x := 1.2 + i * 1.7
        _box(self,Vector3(1.35,1.4,1.35),Color(0.62,0.65,0.68),Vector3(x,1.15,-8.1),0.28,0.65)
        _box(self,Vector3(1.05,0.12,0.95),Color(0.08,0.09,0.1),Vector3(x,1.92,-8.1))
        _box(self,Vector3(0.65,0.04,0.6),Color(0.52,0.35,0.12),Vector3(x,2.01,-8.1))
        _cylinder(self,0.08,0.12,Color(0.8,0.08,0.08),Vector3(x,1.1,-7.38))

    # Rice warmers
    for i in range(2):
        var x := 5.3 + i * 1.35
        _cylinder(self,0.52,0.82,Color(0.68,0.71,0.73),Vector3(x,1.2,-8.05))
        _cylinder(self,0.55,0.12,Color(0.09,0.1,0.12),Vector3(x,1.67,-8.05))
        _cylinder(self,0.08,0.05,Color(0.8,0.08,0.08),Vector3(x,1.75,-8.05))

    # Drink dispenser
    _box(self,Vector3(1.6,2.5,1),Color(0.08,0.09,0.11),Vector3(9.2,1.55,-7.9))
    _box(self,Vector3(1.35,0.65,0.08),Color(0.75,0.04,0.08),Vector3(9.2,2.15,-7.35))
    _box(self,Vector3(1.2,0.05,0.05),Color(0.7,0.75,0.8),Vector3(9.2,1.45,-7.34))

    # Dining area: tables, chairs, stools
    for p in [Vector2(-7,1),Vector2(-2,1),Vector2(3,1),Vector2(8,1),Vector2(-5,5),Vector2(1,5),Vector2(7,5)]:
        _make_table(Vector3(p.x,0,p.y))

    # Front windows / entrance and sign
    _box(self,Vector3(8,2.7,0.14),Color(0.06,0.12,0.16),Vector3(0,1.6,10.7),0.18,0.25)
    _box(self,Vector3(8,0.16,0.2),Color(0.7,0.72,0.74),Vector3(0,3.0,10.6),0.25,0.6)
    _box(self,Vector3(8,1.0,0.25),Color(0.035,0.04,0.055),Vector3(0,5.4,-10.45))
    _box(self,Vector3(7.6,0.75,0.08),Color(0.78,0.045,0.08),Vector3(0,5.4,-10.28))
    _add_label_3d("SIZZLING BITES",Vector3(0,5.35,-10.20),0.48,Color.WHITE)

    # Customers at tables
    _make_customer(Vector3(-7,0,0.3))
    _make_customer(Vector3(3,0,0.3))
    _make_customer(Vector3(7,0,4.2))

    stations = [
        {"name":"FLAT TOP GRILL","food":"Grilled chicken / lamb","pos":Vector3(-2.5,0,-6.8),"reward":18},
        {"name":"CHICKEN TENDER FRYER","food":"Chicken tenders","pos":Vector3(2.0,0,-6.6),"reward":15},
        {"name":"YELLOW RICE COOKER","food":"Yellow rice","pos":Vector3(5.3,0,-6.7),"reward":10},
        {"name":"WHITE RICE COOKER","food":"White rice","pos":Vector3(6.65,0,-6.7),"reward":10},
        {"name":"SERVING COUNTER","food":"Platter","pos":Vector3(0,0,-3.35),"reward":25}
    ]

func _make_table(p: Vector3):
    _box(self,Vector3(2.15,0.14,1.45),Color(0.82,0.83,0.81),p+Vector3(0,1.05,0),0.28,0.12)
    for dx in [-0.82,0.82]:
        for dz in [-0.48,0.48]:
            _box(self,Vector3(0.12,1.0,0.12),Color(0.08,0.08,0.09),p+Vector3(dx,0.5,dz))
    for side in [-1,1]:
        for dz in [-0.48,0.48]:
            var c := p+Vector3(side*1.55,0,dz)
            _box(self,Vector3(0.95,0.18,0.9),Color(0.78,0.06,0.1),c+Vector3(0,0.58,0))
            _box(self,Vector3(0.95,0.85,0.14),Color(0.07,0.08,0.1),c+Vector3(0,0.98,-side*0.35))
            for dx in [-0.36,0.36]:
                for z in [-0.28,0.28]:
                    _box(self,Vector3(0.07,0.55,0.07),Color(0.07,0.08,0.1),c+Vector3(dx,0.28,z))

func _make_customer(p: Vector3):
    var g := Node3D.new()
    g.position = p
    add_child(g)
    _cylinder(g,0.28,0.75,Color(0.16,0.23,0.34),Vector3(0,0.85,0))
    _cylinder(g,0.24,0.45,Color(0.75,0.48,0.34),Vector3(0,1.45,0))
    var head := SphereMesh.new()
    head.radius = 0.25
    head.height = 0.5
    _mesh(g,head,_mat(Color(0.76,0.53,0.4)),Vector3(0,1.95,0))

func _add_label_3d(txt: String, pos: Vector3, size: float, color: Color):
    var label := Label3D.new()
    label.text = txt
    label.position = pos
    label.font_size = int(size*100)
    label.modulate = color
    label.outline_size = 8
    label.outline_modulate = Color.BLACK
    add_child(label)

func _build_player():
    player = CharacterBody3D.new()
    player.name = "PlayerChef"
    player.position = Vector3(0,0,4.2)
    add_child(player)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    player.add_child(collision)

    _mesh(player,CapsuleMesh.new(),_mat(Color(0.09,0.1,0.13)),Vector3(0,1.1,0),Vector3(0.75,0.8,0.55))
    _box(player,Vector3(0.56,0.82,0.08),Color(0.92,0.9,0.85),Vector3(0,1.05,0.24))
    _cylinder(player,0.22,0.12,Color(0.92,0.9,0.85),Vector3(0,1.72,0))
    var head := SphereMesh.new()
    head.radius = 0.31
    head.height = 0.62
    _mesh(player,head,_mat(Color(0.72,0.48,0.36)),Vector3(0,2.0,0))
    # Face photo texture, shown as the player's face on the chef character.
    var face := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(0.42,0.5)
    face.mesh = plane
    var face_mat := StandardMaterial3D.new()
    face_mat.albedo_texture = PORTRAIT
    face_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    face_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    face.material_override = face_mat
    face.position = Vector3(0,2.0,0.292)
    player.add_child(face)
    # Chef hat
    _cylinder(player,0.27,0.16,Color(0.94,0.94,0.9),Vector3(0,2.38,0))
    _mesh(player,SphereMesh.new(),_mat(Color(0.96,0.96,0.93)),Vector3(0,2.48,0),Vector3(0.34,0.18,0.3))

func _build_camera():
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 65
    add_child(camera)
    camera.position = Vector3(0,5.5,11.5)
    camera.look_at(Vector3(0,1.2,0),Vector3.UP)

func _build_hud():
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := Panel.new()
    panel.position = Vector2(16,16)
    panel.size = Vector2(360,76)
    panel.add_theme_stylebox_override("panel",_panel_style(Color(0.025,0.03,0.045,0.88),Color(0.75,0.05,0.09)))
    hud.add_child(panel)
    var brand := Label.new()
    brand.text = "🔥  SIZZLING BITES"
    brand.position = Vector2(14,7)
    brand.add_theme_font_size_override("font_size",22)
    brand.add_theme_color_override("font_color",Color(1,0.28,0.3))
    panel.add_child(brand)
    money_label = Label.new()
    money_label.text = "Cash: $%d" % money
    money_label.position = Vector2(15,42)
    money_label.add_theme_font_size_override("font_size",16)
    panel.add_child(money_label)
    star_label = Label.new()
    star_label.text = "Stars: 0"
    star_label.position = Vector2(170,42)
    star_label.add_theme_font_size_override("font_size",16)
    panel.add_child(star_label)

    message_label = Label.new()
    message_label.text = ""
    message_label.position = Vector2(0,104)
    message_label.size = Vector2(1280,40)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size",18)
    message_label.add_theme_color_override("font_color",Color.WHITE)
    hud.add_child(message_label)

    _make_touch_button("▲",Vector2(86,590),Vector2(70,64),"forward")
    _make_touch_button("▼",Vector2(86,662),Vector2(70,52),"back")
    _make_touch_button("◀",Vector2(14,650),Vector2(64,64),"left")
    _make_touch_button("▶",Vector2(164,650),Vector2(64,64),"right")
    interact_button = Button.new()
    interact_button.text = "INTERACT"
    interact_button.position = Vector2(1050,620)
    interact_button.size = Vector2(190,72)
    interact_button.add_theme_font_size_override("font_size",22)
    interact_button.add_theme_color_override("font_color",Color.WHITE)
    interact_button.add_theme_stylebox_override("normal",_panel_style(Color(0.78,0.04,0.09),Color(1,0.35,0.35)))
    interact_button.pressed.connect(_interact)
    hud.add_child(interact_button)

    var music := Button.new()
    music.text = "♫ MUSIC ON"
    music.position = Vector2(1050,16)
    music.size = Vector2(190,52)
    music.pressed.connect(func():
        music_enabled = not music_enabled
        music.text = "♫ MUSIC ON" if music_enabled else "♫ MUSIC OFF"
        _show_message("Music toggle: " + ("ON" if music_enabled else "OFF"))
    )
    hud.add_child(music)

func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(2)
    s.set_corner_radius_all(14)
    s.content_margin_left = 10
    s.content_margin_right = 10
    return s

func _make_touch_button(txt: String, pos: Vector2, size: Vector2, dir: String):
    var b := Button.new()
    b.text = txt
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size",24)
    b.button_down.connect(func(): hold_dirs[dir] = true)
    b.button_up.connect(func(): hold_dirs[dir] = false)
    hud.add_child(b)

func _show_message(t: String):
    if message_label:
        message_label.text = t

func _nearest_station():
    var best = null
    var best_d := 999.0
    for s in stations:
        var d: float = player.global_position.distance_to(s.pos)
        if d < best_d:
            best_d = d
            best = s
    if best_d < 3.2:
        return best
    return null

func _interact():
    var s = _nearest_station()
    if s == null:
        _show_message("Move closer to the grill, fryer, rice cooker or serving counter.")
        return
    if s.name == "SERVING COUNTER":
        if inventory.is_empty():
            _show_message("Your tray is empty! Cook food first.")
            return
        var order := " + ".join(inventory)
        inventory.clear()
        money += int(s.reward)
        stars += 1
        _update_hud()
        _show_message("ORDER SERVED: %s  |  You earned $%d!" % [order, s.reward])
    else:
        inventory.append(s.food)
        _show_message("Cooking complete: %s. Take it to the serving counter!" % s.food)

func _update_hud():
    money_label.text = "Cash: $%d" % money
    star_label.text = "Stars: %d" % stars

func _physics_process(delta):
    var input_dir := Vector2.ZERO
    input_dir.y -= float(Input.is_action_pressed("move_forward") or hold_dirs.get("forward",false))
    input_dir.y += float(Input.is_action_pressed("move_back") or hold_dirs.get("back",false))
    input_dir.x -= float(Input.is_action_pressed("move_left") or hold_dirs.get("left",false))
    input_dir.x += float(Input.is_action_pressed("move_right") or hold_dirs.get("right",false))
    if input_dir.length() > 1:
        input_dir = input_dir.normalized()
    var direction := Vector3(input_dir.x,0,input_dir.y)
    player.velocity.x = direction.x * 4.0
    player.velocity.z = direction.z * 4.0
    player.velocity.y -= 18.0 * delta
    if player.is_on_floor():
        player.velocity.y = 0
    player.move_and_slide()
    if direction.length() > 0.1:
        player.rotation.y = atan2(direction.x,direction.z)
    var cam_target := player.global_position + Vector3(0,1.2,0)
    var desired := player.global_position + Vector3(0,5.0,8.0)
    camera.global_position = camera.global_position.lerp(desired,0.08)
    camera.look_at(cam_target,Vector3.UP)
    var near = _nearest_station()
    if near:
        _show_message("Nearby: %s — tap INTERACT" % near.name)
    if Input.is_action_just_pressed("interact"):
        _interact()
