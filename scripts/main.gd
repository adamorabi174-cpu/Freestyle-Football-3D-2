extends Node3D

const SPEED := 7.0
const KICK_FORCE := 10.0
var player: CharacterBody3D
var player_visual: Node3D
var ball: RigidBody3D
var camera: Camera3D
var kick_wait := 0.0

func mat(c: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = rough
    m.metallic = metal
    return m

func box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = material
    parent.add_child(n)
    return n

func capsule(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material, rot := Vector3.ZERO) -> void:
    var n := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    n.mesh = mesh
    n.position = pos
    n.rotation_degrees = rot
    n.material_override = material
    parent.add_child(n)

func sphere(parent: Node3D, radius: float, pos: Vector3, material: Material) -> void:
    var n := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    n.mesh = mesh
    n.position = pos
    n.material_override = material
    parent.add_child(n)

func _ready() -> void:
    build_world()
    build_pitch()
    build_stands()
    build_goal()
    build_player()
    build_ball()
    build_camera()
    build_hud()

func build_world() -> void:
    var we := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sm := ProceduralSkyMaterial.new()
    sm.sky_top_color = Color(0.035, 0.09, 0.2)
    sm.sky_horizon_color = Color(0.42, 0.56, 0.72)
    sm.ground_bottom_color = Color(0.06, 0.08, 0.1)
    sm.ground_horizon_color = Color(0.3, 0.36, 0.4)
    sky.sky_material = sm
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.65, 0.72, 0.86)
    e.ambient_light_energy = 0.75
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    we.environment = e
    add_child(we)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)
    for x in [-13.0, 13.0]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 10, -8)
        lamp.light_color = Color(0.72, 0.84, 1.0)
        lamp.light_energy = 2.0
        lamp.omni_range = 25.0
        add_child(lamp)

func build_pitch() -> void:
    var turf := StaticBody3D.new()
    turf.name = "Pitch"
    add_child(turf)
    box(turf, Vector3(38, 0.3, 38), Vector3(0, -0.18, 0), mat(Color(0.035, 0.25, 0.09)))
    var cs := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = Vector3(38, 0.3, 38)
    cs.shape = bs
    cs.position.y = -0.18
    turf.add_child(cs)

    for i in range(8):
        var shade := Color(0.055, 0.34, 0.12) if i % 2 == 0 else Color(0.045, 0.29, 0.10)
        box(self, Vector3(38, 0.012, 4.7), Vector3(0, -0.015, -16.45 + i * 4.7), mat(shade))
    var white := mat(Color(0.92, 0.96, 0.88), 0.6)
    box(self, Vector3(0.1, 0.025, 32), Vector3(0, 0.012, 0), white)
    box(self, Vector3(30, 0.025, 0.1), Vector3(0, 0.012, -16), white)
    box(self, Vector3(30, 0.025, 0.1), Vector3(0, 0.012, 16), white)
    box(self, Vector3(0.1, 0.025, 32), Vector3(-15, 0.012, 0), white)
    box(self, Vector3(0.1, 0.025, 32), Vector3(15, 0.012, 0), white)
    box(self, Vector3(12, 0.025, 0.1), Vector3(0, 0.013, -9), white)
    box(self, Vector3(12, 0.025, 0.1), Vector3(0, 0.013, 9), white)
    box(self, Vector3(0.1, 0.025, 18), Vector3(-6, 0.013, 0), white)
    box(self, Vector3(0.1, 0.025, 18), Vector3(6, 0.013, 0), white)

func build_stands() -> void:
    var dark := mat(Color(0.025, 0.045, 0.08))
    var a := mat(Color(0.1, 0.2, 0.34))
    var b := mat(Color(0.17, 0.29, 0.44))
    for side in [-1.0, 1.0]:
        box(self, Vector3(42, 3.2, 5.5), Vector3(0, 1.2, side * 21), dark)
        for r in range(5):
            box(self, Vector3(39, 0.48, 0.62), Vector3(0, 2.1 + r * 0.62, side * (18.7 + r * 0.72)), a if r % 2 == 0 else b)
        box(self, Vector3(5.5, 3.0, 39), Vector3(side * 21, 1.1, 0), dark)
        for r in range(5):
            box(self, Vector3(0.62, 0.48, 36), Vector3(side * (18.7 + r * 0.72), 2.0 + r * 0.6, 0), b if r % 2 == 0 else a)
    var roof := mat(Color(0.025, 0.04, 0.07), 0.55, 0.3)
    box(self, Vector3(44, 0.55, 0.7), Vector3(0, 6.2, -23.5), roof)
    box(self, Vector3(44, 0.55, 0.7), Vector3(0, 6.2, 23.5), roof)
    box(self, Vector3(0.7, 0.55, 44), Vector3(-23.5, 6.2, 0), roof)
    box(self, Vector3(0.7, 0.55, 44), Vector3(23.5, 6.2, 0), roof)

func build_goal() -> void:
    var g := Node3D.new()
    g.position = Vector3(0, 0, -17.2)
    add_child(g)
    var white := mat(Color(0.95, 0.97, 1.0), 0.35, 0.1)
    box(g, Vector3(0.18, 2.5, 0.18), Vector3(-3.7, 1.25, 0), white)
    box(g, Vector3(0.18, 2.5, 0.18), Vector3(3.7, 1.25, 0), white)
    box(g, Vector3(7.55, 0.18, 0.18), Vector3(0, 2.5, 0), white)
    var net := mat(Color(0.62, 0.76, 0.88, 0.5))
    for x in range(-3, 4):
        box(g, Vector3(0.025, 2.3, 0.025), Vector3(x * 1.05, 1.2, 1.7), net)
    for y in range(1, 5):
        box(g, Vector3(7.3, 0.025, 0.025), Vector3(0, y * 0.48, 1.7), net)

func build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 0.95, 5)
    add_child(player)
    player_visual = Node3D.new()
    player.add_child(player_visual)
    var blue := mat(Color(0.035, 0.2, 0.85), 0.5)
    var skin := mat(Color(0.72, 0.47, 0.3))
    var shorts := mat(Color(0.025, 0.035, 0.08))
    var socks := mat(Color(0.92, 0.92, 0.95))
    capsule(player_visual, 0.36, 0.82, Vector3(0, 0.05, 0), blue)
    sphere(player_visual, 0.23, Vector3(0, 0.68, 0), skin)
    box(player_visual, Vector3(0.52, 0.32, 0.32), Vector3(0, -0.48, 0), shorts)
    capsule(player_visual, 0.105, 0.72, Vector3(-0.43, 0.02, 0), skin, Vector3(0, 0, -18))
    capsule(player_visual, 0.105, 0.72, Vector3(0.43, 0.02, 0), skin, Vector3(0, 0, 18))
    capsule(player_visual, 0.12, 0.72, Vector3(-0.18, -0.92, 0), socks)
    capsule(player_visual, 0.12, 0.72, Vector3(0.18, -0.92, 0), socks)
    box(player_visual, Vector3(0.24, 0.12, 0.38), Vector3(-0.18, -1.28, -0.08), mat(Color(0.03, 0.03, 0.04)))
    box(player_visual, Vector3(0.24, 0.12, 0.38), Vector3(0.18, -1.28, -0.08), mat(Color(0.03, 0.03, 0.04)))
    var col := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.9
    col.shape = shape
    player.add_child(col)

func build_ball() -> void:
    ball = RigidBody3D.new()
    ball.position = Vector3(0, 0.48, 2.2)
    ball.mass = 0.45
    ball.linear_damp = 0.45
    ball.angular_damp = 0.25
    add_child(ball)
    sphere(ball, 0.36, Vector3.ZERO, mat(Color(0.96, 0.96, 0.9), 0.32))
    var col := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.36
    col.shape = shape
    ball.add_child(col)

func build_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 68
    camera.position = Vector3(0, 5.3, 12)
    add_child(camera)

func build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.015, 0.035, 0.07, 0.85)
    style.border_color = Color(0.18, 0.55, 0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(9)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    panel.add_theme_stylebox_override("panel", style)
    layer.add_child(panel)
    var label := Label.new()
    label.text = "FREESTYLE FOOTBALL 3D     WASD / ARROWS: MOVE     SPACE: KICK     ESC: QUIT"
    label.add_theme_font_size_override("font_size", 17)
    label.add_theme_color_override("font_color", Color(0.94, 0.97, 1))
    panel.add_child(label)

func _physics_process(delta: float) -> void:
    kick_wait = maxf(0.0, kick_wait - delta)
    if Input.is_key_pressed(KEY_ESCAPE):
        get_tree().quit()
    var d := Vector3.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): d.z -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): d.z += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): d.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): d.x += 1
    d = d.normalized()
    player.velocity.x = d.x * SPEED
    player.velocity.z = d.z * SPEED
    if not player.is_on_floor():
        player.velocity.y -= 22.0 * delta
    else:
        player.velocity.y = -0.1
    player.move_and_slide()
    if d.length() > 0.1:
        player_visual.rotation.y = lerp_angle(player_visual.rotation.y, atan2(d.x, d.z), 8.0 * delta)
    var cam_target := player.global_position + Vector3(0, 5.0, 9.5)
    camera.global_position = camera.global_position.lerp(cam_target, 4.0 * delta)
    camera.look_at(player.global_position + Vector3(0, 0.7, -1.5), Vector3.UP)
    if Input.is_key_pressed(KEY_SPACE) and kick_wait <= 0.0:
        kick_ball()

func kick_ball() -> void:
    var offset := ball.global_position - player.global_position
    if offset.length() < 2.5:
        var forward := -player.global_transform.basis.z
        var kick_dir := (forward * 0.8 + Vector3.UP * 0.22 + offset.normalized() * 0.35).normalized()
        ball.apply_central_impulse(kick_dir * KICK_FORCE)
        kick_wait = 0.45
