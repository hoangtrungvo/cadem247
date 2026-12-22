extends Node3D
## Ca Dem 24/7 - goc nhin thu nhat sau quay, ca dem 22:00 -> 06:00.
## WASD: di chuyen   Chuot: nhin   Space: ban   R: duoi   E: lau san / dong-mo cua
## L: den   C: cui   N: muoi   U: rut day   P: tat bom   M: guong   T: chi nhan the   Tab: so tay

const SPRITE_DIR := "res://assets/sprites/"
const HEIGHTS := {
	"clerk": 1.75, "trucker": 1.85, "shopper": 1.62, "turkey": 1.6, "kid": 1.15, "dog": 0.62,
	"mask": 1.75, "grin": 1.9, "queue": 1.8, "mute": 1.78, "siren": 3.0, "pump": 1.7,
	"shadow": 1.9, "operator": 1.75, "owner": 1.8, "hiker": 1.75, "courier": 1.78,
	"worker": 1.8, "plaid": 1.8, "student": 1.7, "woman": 1.65, "dogwalker": 1.7, "cop": 1.85,
	"capman": 1.78, "jerry": 1.8, "raincoat": 1.75, "trench": 1.95, "deer": 2.1, "zombie": 1.8,
	"longneck": 2.4, "porcelain": 1.8, "blankcap": 1.78, "skeleton": 1.7, "eyecoat": 1.85,
}
const FACES_LEFT := ["dog"]
const SPEED := {"dog": 2.2, "siren": 1.5, "longneck": 1.0, "zombie": 0.9}

static var resume_night := 1
static var total_score := 0

# ------------------------------------------------------------------ khach thuong
const NORMAL := ["trucker", "shopper", "turkey", "kid", "hiker", "courier", "worker", "plaid",
	"student", "woman", "dogwalker", "cop", "capman", "jerry"]
const NORMAL_INFO := {
	"trucker": ["Bác tài râu", "Cho tôi ly cà phê nóng."],
	"shopper": ["Cô y tá", "Ca trực dài quá. Lấy giúp tôi ít mì."],
	"turkey": ["Ông lão và con gà tây", "Nó đói. Còn hạt gì không?"],
	"kid": ["Cậu bé mặc pyjama", "Mẹ bảo mua sữa."],
	"hiker": ["Dân phượt", "Cho tôi chai nước."],
	"courier": ["Shipper", "Một cà phê, nhanh nhé."],
	"worker": ["Thợ công trường", "Ca đêm hả? Tôi cũng vậy."],
	"plaid": ["Gã áo caro", "Một lon nước ngọt."],
	"student": ["Cậu sinh viên", "Nước tăng lực. Thi sáng mai."],
	"woman": ["Cô áo jean", "Có túi giấy không?"],
	"dogwalker": ["Người dắt chó", "Trời mưa thế này mà."],
	"cop": ["Cảnh sát", "Cà phê đen. Yên ắng nhỉ?"],
	"capman": ["Gã đếm tiền", "Đủ tiền đây, bơm số 2."],
	"jerry": ["Người mua xăng can", "Đổ đầy can này giúp tôi."],
}

# ------------------------------------------------------------------ hanh dong / dieu kien
const ACT_NAME := {
	"serve": "phục vụ (Space)", "refuse": "đuổi (R)", "salt": "rắc muối (N)",
	"unplug": "rút dây điện thoại (U)", "pump_off": "tắt máy bơm (P)",
	"mirror": "giơ gương (M)", "card": "chỉ nhận thẻ (T)", "endure": "giữ yên, không bấm gì",
}
const COND_NAME := {
	"look_away": "quay mặt đi (xoay chuột sang bên)", "lights_off": "tắt đèn quầy (L)",
	"look_down": "cúi nhìn xuống bàn (chuột xuống)", "no_look_down": "nhìn thẳng, đừng nhìn xuống",
	"ducked": "cúi núp sau quầy (C)",
}
const ENDURE_T := 8.0

# act: hanh dong dung. cond: dieu kien phai thoa. count: so lan. after: viec phai lam sau do.
const MONSTERS := {
	"grin": {"n": "Khách cười quá rộng", "say": "Cho tôi... một gói muối.", "act": "salt", "cond": [], "night": 1,
		"text": "Cười quá rộng, không chớp mắt, xin muối. Đừng đưa: rắc muối lên quầy (N) cho hắn rút lui."},
	"mask": {"n": "Mặt Nạ", "say": "...", "act": "serve", "cond": ["look_away"], "night": 1,
		"text": "Khẩu trang kéo kín, không nói. Bán (Space) nhưng QUAY MẶT ĐI khi bán, đừng nhìn vào mắt hắn."},
	"operator": {"n": "Kẻ Mượn Giọng", "say": "Alo? Alo...? Ai đó?", "act": "unplug", "cond": [], "night": 1,
		"text": "Cầm điện thoại, nói giọng người quen. Đừng trả lời: rút dây điện thoại quầy (U)."},
	"mute": {"n": "Khách câm", "say": "[giơ ba ngón tay]", "act": "serve", "cond": [], "count": 3, "night": 1,
		"text": "Không nói, chỉ giơ tay. Phục vụ đúng ba lần (Space x3) rồi để họ đi."},
	"queue": {"n": "Gã Xếp Hàng", "say": "Cho tôi mười cái. Giống nhau.", "act": "refuse", "cond": [], "night": 1,
		"text": "Người thật chỉ mua một thứ. Kẻ mua mười món giống hệt: đuổi (R)."},
	"owner": {"n": "Chủ tiệm", "say": "Giờ này còn thức hả, nhóc?", "act": "refuse", "cond": [], "night": 1,
		"text": "Chủ tiệm không bao giờ ghé ca đêm. Đừng mở két: đuổi (R)."},
	"dog": {"n": "Con chó lạc", "say": "Gâu!", "act": "refuse", "cond": [], "after": "lock", "night": 1,
		"text": "Chó không vào tiệm. Đuổi (R) rồi ra cửa khóa lại (E) trong 10 giây, không thì nó quay lại."},
	"pump": {"n": "Ông Bơm", "say": "...", "act": "pump_off", "cond": [], "night": 2,
		"text": "Thân xám, dây vòi quấn quanh người, không mua gì. Tắt máy bơm tổng (P)."},
	"siren": {"n": "Cao Loa", "say": "*rè rè rè*", "act": "endure", "cond": ["lights_off", "look_down"], "night": 2,
		"text": "Đầu loa cao hơn khung cửa. Tắt đèn quầy (L), cúi nhìn xuống bàn, giữ yên 8 giây."},
	"deer": {"n": "Đầu Nai", "say": "...", "act": "endure", "cond": [], "night": 2,
		"text": "Nghiêng đầu, bắt chước mọi thứ. Đứng yên 8 giây, không bấm phím nào."},
	"zombie": {"n": "Kẻ Cười Gục", "say": "Hê hê... cho tôi... một ly.", "act": "refuse", "cond": [], "after": "lock", "night": 2,
		"text": "Người ốm, cười méo, nói ngắc ngứ. Đuổi (R) rồi khóa cửa (E) trong 10 giây."},
	"raincoat": {"n": "Áo Mưa Vàng", "say": "Mưa lớn quá nhỉ...", "act": "refuse", "cond": [], "night": 2,
		"text": "Áo mưa khô cong giữa trời mưa, không có mặt trong mũ trùm: đuổi (R)."},
	"porcelain": {"n": "Mặt Sứ", "say": "Tôi chỉ xem thôi.", "act": "refuse", "cond": [], "night": 2,
		"text": "Mặt trắng như sứ, không chớp. Không bán, đuổi (R)."},
	"longneck": {"n": "Cổ Dài", "say": "Giá bao nhiêu thế?", "act": "endure", "cond": ["ducked"], "night": 3,
		"text": "Cổ dài vươn qua quầy. Cúi núp sau quầy (C) cho đến khi hắn đi (8 giây)."},
	"trench": {"n": "Áo Khoác Xương", "say": "Cho tôi gói to nhất.", "act": "refuse", "cond": [], "night": 3,
		"text": "Giấu xương dưới áo choàng, cổ tay thừa ra: đuổi (R)."},
	"blankcap": {"n": "Không Mặt", "say": "...", "act": "mirror", "cond": [], "night": 3,
		"text": "Mũ lưỡi trai, mặt trơn không mắt mũi. Giơ gương (M) cho hắn thấy mặt mình, hắn sẽ bỏ đi."},
	"skeleton": {"n": "Ông Xương", "say": "Trả bằng đồng này nhé?", "act": "card", "cond": [], "night": 3,
		"text": "Trả bằng đồng xu cổ. Nhận là ký hợp đồng: chỉ nhận thẻ (T)."},
	"eyecoat": {"n": "Áo Khoác Mắt", "say": "Mọi thứ ổn chứ?", "act": "endure", "cond": ["no_look_down"], "night": 3,
		"text": "Cả vạt áo toàn mắt. Nhìn thẳng mặt, đừng nhìn xuống ngực, đừng bấm gì (8 giây)."},
	"shadow": {"n": "Bóng Cuối Hàng", "say": "", "act": "refuse", "cond": [], "night": 3,
		"text": "Bóng đen không đổ bóng. Đếm khách: nếu thừa một người, đuổi bóng (R)."},
}

# 10 quy tac ca dem (mo dan theo dem)
const NIGHT_RULES := [
	[1, "Sau 03:00 không bán xăng can (Người mua xăng can giờ đó là giả: đuổi)."],
	[1, "Sàn ướt: lau vũng nước bằng E (giữ). Ba vũng chưa lau = bị khiển trách."],
	[1, "Đuổi chó hoặc Kẻ Cười Gục xong phải ra cửa khóa lại (E) trong 10 giây."],
	[2, "Cảnh sát ghé lần hai trong cùng một đêm là giả: đuổi."],
	[2, "Sau 02:00 cậu bé mặc pyjama là giả: đuổi."],
	[2, "Mất điện: ngồi im, không bấm gì, không bật đèn cho đến khi đèn sáng lại."],
	[2, "Chuông cửa reo mà không ai vào: khóa cửa (E) trong 7 giây."],
	[2, "Lúc 06:00 cửa phải khóa. Cửa còn mở lúc bình minh bị trừ 2 điểm."],
	[1, "BÓNG ĐEN trong tiệm (không phải khách): nó chỉ nhích lại khi bạn không nhìn nó, hoặc khi đèn tắt. Nhìn thẳng vào nó lúc đèn sáng thì nó đứng yên và lùi dần. Cách bạn 1,5 m là một lỗi. Mỗi đêm nó nhanh hơn."],
	[3, "Sau 05:00 khách không chờ quá 6 giây (bình minh vội vã)."],
]

const COUNTER_SPOT := Vector3(0.3, 0.0, 0.35)
const SPAWN_Z := 11.0
const DOOR_Z := 6.0
const NIGHT_MINS := 480.0
const CLOCK_RATE := 1.6        # phut game moi giay that

var t := 0.0
var yaw := 0.0
var pitch := -0.04
var head: Node3D
var cam: Camera3D
var lights: Array[OmniLight3D] = []
var tube_mats: Array[StandardMaterial3D] = []
var light_k := 1.0
var lights_on := true
var ducked := false
var duck_k := 0.0
var name_label: Label
var clock_label: Label
var status_label: Label
var mop_label: Label
var cust: Sprite3D
var bubble: Label
var cust_name := ""
var cust_state := "none"   # none | enter | wait | leave
var cust_timer := 1.5
var cust_wait_total := 12.0
var serve_count := 0
var endure_t := 0.0
var endure_bad := 0.0
var locked_out_t := 0.0
var score := 0
var mistakes := 0
var dead := false
var dawn := false
var night := 1
var mins := 0.0
var cop_visits := 0
var book: Control
var book_rt: RichTextLabel
var overlay: ColorRect
var overlay_label: Label
var score_label: Label
var sprite_cache := {}
var car: Node3D
var car_timer := 6.0
var chime: AudioStreamPlayer
var hum_player: AudioStreamPlayer
var sfx := {}
var step_t := 0.0
var mop_sfx_t := 0.0
var ppos := Vector3(0.3, 0.0, -2.1)
var moving := false
# cua
var door_l: MeshInstance3D
var door_r: MeshInstance3D
var door_locked := false
var door_k := 0.0
var door_lock_t := 0.0
var door_sign: Label3D
var lock_deadline := 0.0
var ghost_deadline := 0.0
var ghost_t := 45.0
var blackout_t := 0.0
var blackout_t_next := 60.0
var blackout_hit := false
# san nha
var puddles: Array = []
var puddle_t := 18.0
var puddle_warned := false
var mop_progress := 0.0
var stalker: Sprite3D
var stalker_home := Vector3(-4.3, 0.0, 5.0)
var reg_light: OmniLight3D
var shadow_info := ""
var stun_t := 0.0
var hit_a := 0.0
var shake := 0.0
var hit_rect: ColorRect
var hint_label: Label
var hint_t := 0.0
var clock_rate := CLOCK_RATE
var bot := false
var bot_tasks: Array = []
var bot_yaw_t := 0.0
var bot_pitch_t := -0.04
var bot_react := 0.0
var bot_cust := 0
var bot_hold_e := false
var bot_book := 0
var shadow_warned := false


func _ready() -> void:
	night = resume_night
	bot = OS.get_environment("CADEM_BOT") != ""
	if OS.get_environment("CADEM_CLOCK") != "":
		clock_rate = float(OS.get_environment("CADEM_CLOCK"))
	_environment()
	_store()
	_outside()
	_fixed_sprites()
	_hud()
	_audio()
	_refresh_score()
	_announce_night()
	var shot := OS.get_environment("CADEM_SHOT")
	if shot != "":
		_auto_shot(shot)


func _announce_night() -> void:
	name_label.text = "Ca đêm %d bắt đầu. Nhấn Tab xem sổ quy tắc." % night


func _auto_shot(path: String) -> void:
	var n := OS.get_environment("CADEM_NIGHT")
	if n != "":
		night = int(n)
	var m := OS.get_environment("CADEM_MINS")
	if m != "":
		mins = float(m)
	var y := OS.get_environment("CADEM_YAW")
	if y != "":
		yaw = float(y)
	var p := OS.get_environment("CADEM_PITCH")
	if p != "":
		pitch = float(p)
	var pos := OS.get_environment("CADEM_POS")
	if pos != "":
		var pp := pos.split(",")
		ppos.x = float(pp[0])
		ppos.z = float(pp[1])
	if OS.get_environment("CADEM_PUDDLE") != "":
		for i in 3:
			_spawn_puddle()
	if OS.get_environment("CADEM_LOCK") != "":
		door_locked = true
		door_k = 1.0
	var who := OS.get_environment("CADEM_WHO")
	if who != "":
		_spawn_customer(who, true)
	if OS.get_environment("CADEM_BOOK") != "":
		book.visible = true
	if OS.get_environment("CADEM_OVERLAY") != "":
		_show_overlay("TEST\nNgày 2")
	await get_tree().create_timer(float(OS.get_environment("CADEM_WAIT")) if OS.get_environment("CADEM_WAIT") != "" else 1.5).timeout
	get_viewport().get_texture().get_image().save_png(path)
	get_tree().quit()


# ------------------------------------------------------------------ moi truong
func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#04060d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#27324f")
	env.ambient_light_energy = 0.5
	env.fog_enabled = true
	env.fog_light_color = Color("#0b1124")
	env.fog_density = 0.02
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	head = Node3D.new()
	head.position = Vector3(0.3, 1.58, -2.1)
	add_child(head)
	var sub := SubViewport.new()
	sub.world_3d = get_viewport().world_3d
	sub.handle_input_locally = false
	var cont := SubViewportContainer.new()
	cont.set_anchors_preset(Control.PRESET_FULL_RECT)
	cont.stretch = true
	cont.stretch_shrink = maxi(1, int(round(float(DisplayServer.window_get_size().y) / 360.0)))
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cont.add_child(sub)
	var bl := CanvasLayer.new()
	bl.layer = -1
	bl.add_child(cont)
	add_child(bl)
	cam = Camera3D.new()
	cam.fov = 70
	cam.near = 0.05
	sub.add_child(cam)


# ------------------------------------------------------------------ vat lieu
func _mat(col: Color, emit := 0.0, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit
	return m


func box(pos: Vector3, size: Vector3, col: Color, emit := 0.0, rough := 0.9) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = _mat(col, emit, rough)
	mi.position = pos
	add_child(mi)
	return mi


func _checker(a: String, b: String) -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGB8)
	for y in 16:
		for x in 16:
			img.set_pixel(x, y, Color(a) if ((x >> 3) + (y >> 3)) % 2 == 0 else Color(b))
	return ImageTexture.create_from_image(img)


func _prop(n: String, pos: Vector3) -> void:
	var sp := make_sprite(n, pos, Vector3(0, 0, -1), 0.011)
	if sp:
		sp.shaded = false
		sp.modulate = Color(0.86, 0.9, 0.95)
		sp.set_meta("views", [])


func _counter_front_tex() -> ImageTexture:
	var img := Image.create(32, 16, false, Image.FORMAT_RGB8)
	for y in 16:
		for x in 32:
			var c := Color("#4b5563")
			if x % 16 == 0 or x % 16 == 15:
				c = Color("#2f3742")
			elif (x + y) % 9 == 0:
				c = Color("#525d6b")
			if y == 0:
				c = Color("#7b8794")
			elif y >= 14:
				c = Color("#20252c")
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _counter_top_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for y in 32:
		for x in 32:
			var k := rng.randf()
			var c := Color("#5f6872")
			if k > 0.93:
				c = Color("#7c8794")
			elif k < 0.12:
				c = Color("#48505a")
			img.set_pixel(x, y, c)
	for i in 5:
		var sx := rng.randi_range(0, 28)
		var sy := rng.randi_range(0, 30)
		for j in 4:
			img.set_pixel(sx + j, sy, Color("#8a95a2"))
	return ImageTexture.create_from_image(img)


func _glassbox(pos: Vector3, size: Vector3) -> MeshInstance3D:
	var g := box(pos, size, Color(0.55, 0.75, 0.95, 0.10), 0.0, 0.1)
	(g.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g


# ------------------------------------------------------------------ trong tiem
func _store() -> void:
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12, 10)
	floor_mi.mesh = pm
	var fm := _mat(Color.WHITE, 0.0, 0.35)
	fm.albedo_texture = _checker("#8b9692", "#5d6865")
	fm.uv1_scale = Vector3(6, 5, 1)
	floor_mi.material_override = fm
	floor_mi.position = Vector3(0, 0, 1)
	add_child(floor_mi)

	box(Vector3(0, 1.6, -4.0), Vector3(12.4, 3.2, 0.2), Color("#3b4a58"))
	box(Vector3(-6.1, 1.6, 1.0), Vector3(0.2, 3.2, 10), Color("#33404d"))
	box(Vector3(6.1, 1.6, 1.0), Vector3(0.2, 3.2, 10), Color("#33404d"))
	box(Vector3(0, 3.25, 1.0), Vector3(12.4, 0.2, 10), Color("#1a2028"))
	box(Vector3(0, 3.0, 6.0), Vector3(12.4, 0.5, 0.2), Color("#2b3541"))
	box(Vector3(0, 0.15, 6.0), Vector3(12.4, 0.3, 0.2), Color("#2b3541"))
	for x in [-6.0, -1.1, 1.1, 6.0]:
		box(Vector3(x, 1.5, 6.0), Vector3(0.2, 3.0, 0.25), Color("#222a34"))
	for x in [-3.55, 3.55]:
		_glassbox(Vector3(x, 1.6, 6.0), Vector3(4.7, 2.6, 0.08))
	box(Vector3(0, 0.02, 5.7), Vector3(2.0, 0.04, 0.9), Color("#1d2128"))
	# Cua truot (hai canh kinh)
	door_l = _glassbox(Vector3(-0.55, 1.4, 6.05), Vector3(1.1, 2.4, 0.06))
	door_r = _glassbox(Vector3(0.55, 1.4, 6.05), Vector3(1.1, 2.4, 0.06))
	for d in [door_l, door_r]:
		var fr := box(Vector3(0, 1.2, 0), Vector3(1.1, 0.06, 0.07), Color("#8e9aa8"))
		remove_child(fr)
		d.add_child(fr)
		fr.position = Vector3(0, 1.2, 0)
	door_sign = Label3D.new()
	door_sign.text = "ĐÃ KHÓA"
	door_sign.font_size = 80
	door_sign.pixel_size = 0.004
	door_sign.modulate = Color("#ff3b3b")
	door_sign.shaded = false
	door_sign.rotation.y = PI
	door_sign.position = Vector3(0, 1.7, 5.95)
	door_sign.visible = false
	add_child(door_sign)

	# Quay (co hoa tiet + do dung tren quay)
	var cb := box(Vector3(0, 0.5, -1.0), Vector3(4.6, 1.0, 0.9), Color.WHITE)
	var cmat := cb.material_override as StandardMaterial3D
	cmat.albedo_texture = _counter_front_tex()
	cmat.uv1_scale = Vector3(3, 1, 1)
	var tb := box(Vector3(0, 1.03, -1.0), Vector3(4.7, 0.07, 1.05), Color.WHITE, 0.0, 0.35)
	var tmat := tb.material_override as StandardMaterial3D
	tmat.albedo_texture = _counter_top_tex()
	tmat.uv1_scale = Vector3(4, 1, 1)
	box(Vector3(0, 1.0, -0.47), Vector3(4.72, 0.05, 0.05), Color("#c9d1d9"), 0.0, 0.3)    # vien inox mep quay
	box(Vector3(0, 0.07, -0.52), Vector3(4.6, 0.14, 0.08), Color("#15181d"))               # chan quay toi
	for x in [-1.5, 0.0, 1.5]:
		box(Vector3(x, 0.52, -0.54), Vector3(0.04, 0.8, 0.02), Color("#2c333c"))           # khe ngan tu
	var rs := make_sprite("register", Vector3(-0.9, 1.065, -1.1), Vector3(0, 0, -1), 0.011)
	if rs:
		rs.shaded = false
		rs.set_meta("views", [])
	reg_light = OmniLight3D.new()
	reg_light.position = Vector3(-0.9, 1.35, -1.25)
	reg_light.light_color = Color("#7dff9a")
	reg_light.light_energy = 0.7
	reg_light.omni_range = 1.8
	add_child(reg_light)
	box(Vector3(0.9, 1.09, -1.05), Vector3(0.18, 0.1, 0.18), Color("#e8e0d0"))             # coc ca phe
	box(Vector3(0.1, 1.12, -1.2), Vector3(0.32, 0.04, 0.2), Color("#2b2f36"))               # dien thoai quay
	box(Vector3(0.1, 1.15, -1.2), Vector3(0.18, 0.04, 0.08), Color("#6b7380"))
	box(Vector3(-2.05, 1.5, -0.75), Vector3(0.05, 0.9, 0.5), Color("#272d36"))
	# do dung tren quay (sprite pixel)
	_prop("prop_coffee", Vector3(1.75, 1.065, -1.15))
	_prop("prop_monitor", Vector3(0.55, 1.065, -1.28))
	_prop("prop_candy", Vector3(-1.6, 1.065, -0.7))
	_prop("prop_jar", Vector3(-0.3, 1.065, -0.7))
	for i in 4:
		box(Vector3(1.28, 1.12 + i * 0.07, -1.1), Vector3(0.14, 0.06, 0.14), Color("#e8e0d0"))
	var bell := MeshInstance3D.new()
	var cmesh := CylinderMesh.new()
	cmesh.top_radius = 0.001
	cmesh.bottom_radius = 0.07
	cmesh.height = 0.06
	bell.mesh = cmesh
	bell.material_override = _mat(Color("#d9b44a"), 0.0, 0.2)
	bell.position = Vector3(0.55, 1.1, -0.72)
	add_child(bell)
	# guong cau loi goc tuong
	var mir := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.3
	mir.mesh = sm
	mir.material_override = _mat(Color("#c8d4e0"), 0.0, 0.05)
	(mir.material_override as StandardMaterial3D).metallic = 0.9
	mir.position = Vector3(-3.2, 2.7, -3.8)
	add_child(mir)
	# ke thuoc la sau lung nhan vien
	box(Vector3(1.6, 1.9, -3.85), Vector3(2.2, 1.3, 0.2), Color("#262c35"))
	for row in 4:
		for k in 8:
			box(Vector3(0.7 + k * 0.25, 1.45 + row * 0.28, -3.72), Vector3(0.2, 0.2, 0.05), Color.from_hsv(randf(), 0.4, 0.85))

	for z in [1.5, 3.0, 4.5]:
		box(Vector3(-5.4, 0.85, z), Vector3(0.8, 1.7, 1.1), Color("#5a4636"))
		for row in 3:
			for k in 4:
				var c := Color.from_hsv(randf(), 0.55, 0.9)
				box(Vector3(-4.98, 0.4 + row * 0.5, z - 0.42 + k * 0.28), Vector3(0.12, 0.3, 0.2), c)
	box(Vector3(5.7, 1.1, 2.6), Vector3(0.4, 2.2, 3.2), Color("#7fd6ff"), 0.2)
	var fridge_light := OmniLight3D.new()
	fridge_light.position = Vector3(5.0, 1.4, 2.6)
	fridge_light.light_color = Color("#7fd6ff")
	fridge_light.light_energy = 2.0
	fridge_light.omni_range = 5.5
	add_child(fridge_light)

	var sign := Label3D.new()
	sign.text = "24/7  OPEN"
	sign.font_size = 96
	sign.pixel_size = 0.0055
	sign.modulate = Color("#ff4f6d")
	sign.shaded = false
	sign.rotation.y = PI
	sign.position = Vector3(3.6, 2.45, 5.9)
	add_child(sign)

	var tube_pos := [Vector3(-2.2, 3.1, 1.0), Vector3(2.2, 3.1, 1.0), Vector3(-2.2, 3.1, 4.0), Vector3(2.2, 3.1, 4.0)]
	for i in tube_pos.size():
		var p: Vector3 = tube_pos[i]
		var tube := box(p, Vector3(0.3, 0.08, 2.0), Color("#e6fff0"), 2.0)
		tube_mats.append(tube.material_override as StandardMaterial3D)
		var l := OmniLight3D.new()
		l.position = p + Vector3(0, -0.25, 0)
		l.light_color = Color("#d9ffe8")
		l.light_energy = 2.4
		l.omni_range = 7.5
		l.shadow_enabled = i < 2
		add_child(l)
		lights.append(l)


# ------------------------------------------------------------------ ben ngoai
func _outside() -> void:
	box(Vector3(0, -0.06, 16), Vector3(40, 0.1, 22), Color("#12161e"), 0.0, 0.25)
	box(Vector3(0, -0.04, 6.8), Vector3(12.4, 0.1, 1.4), Color("#2a303a"))
	box(Vector3(0, 4.2, 10.5), Vector3(14, 0.3, 7), Color("#262d3a"))
	for x in [-4.0, 4.0]:
		box(Vector3(x, 0.9, 10.0), Vector3(0.7, 1.8, 0.7), Color("#b3392b"))
		box(Vector3(x, 1.35, 9.62), Vector3(0.45, 0.35, 0.05), Color("#9dffb0"), 1.4)
		box(Vector3(x, 2.0, 10.0), Vector3(0.9, 0.12, 0.9), Color("#d8d8d8"))
		var cl := OmniLight3D.new()
		cl.position = Vector3(x, 3.8, 10.0)
		cl.light_color = Color("#ffe6a0")
		cl.light_energy = 4.0
		cl.omni_range = 9.0
		add_child(cl)
	var rain := CPUParticles3D.new()
	rain.position = Vector3(0, 7.0, 12)
	rain.amount = 500
	rain.lifetime = 0.6
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(10, 0.1, 6)
	rain.direction = Vector3(0, -1, 0)
	rain.spread = 2.0
	rain.initial_velocity_min = 16.0
	rain.initial_velocity_max = 20.0
	rain.gravity = Vector3(0, -4, 0)
	var rm := BoxMesh.new()
	rm.size = Vector3(0.012, 0.45, 0.012)
	rain.mesh = rm
	var rmat := _mat(Color("#9fc4ff"), 1.0)
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain.material_override = rmat
	add_child(rain)
	car = Node3D.new()
	car.position = Vector3(-26, 0, 15)
	add_child(car)
	car.add_child(_car_box(Vector3(0, 0.65, 0), Vector3(4.3, 0.9, 1.8), Color("#6b1d24")))
	car.add_child(_car_box(Vector3(-0.2, 1.3, 0), Vector3(2.3, 0.7, 1.6), Color("#2a2f3a")))
	for z in [-0.6, 0.6]:
		car.add_child(_car_box(Vector3(2.16, 0.7, z), Vector3(0.1, 0.2, 0.3), Color("#fff4c0"), 3.0))
	var spot := SpotLight3D.new()
	spot.position = Vector3(2.3, 0.8, 0)
	spot.rotation = Vector3(-0.12, -1.0, 0)
	spot.spot_range = 30.0
	spot.spot_angle = 32.0
	spot.light_energy = 14.0
	spot.light_color = Color("#fff1c9")
	car.add_child(spot)
	car.visible = false


func _car_box(pos: Vector3, size: Vector3, col: Color, emit := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = _mat(col, emit)
	mi.position = pos
	return mi


# ------------------------------------------------------------------ sprite
func _views(n: String) -> Array:
	if sprite_cache.has(n):
		return sprite_cache[n]
	var arr: Array = []
	for i in 5:
		var path := ProjectSettings.globalize_path(SPRITE_DIR + "%s_%d.png" % [n, i])
		if not FileAccess.file_exists(path):
			path = ProjectSettings.globalize_path(SPRITE_DIR + "%s.png" % n) if i == 0 else ""
			if path == "" or not FileAccess.file_exists(path):
				break
		arr.append(ImageTexture.create_from_image(Image.load_from_file(path)))
	if arr.is_empty():
		push_error("Khong co sprite " + n)
	sprite_cache[n] = arr
	return arr


func make_sprite(n: String, pos: Vector3, facing := Vector3(0, 0, -1), pixel := 0.0) -> Sprite3D:
	var v := _views(n)
	if v.is_empty():
		return null
	var s := Sprite3D.new()
	s.texture = v[0]
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.double_sided = true
	var h: float = (v[0] as Texture2D).get_height()
	s.pixel_size = pixel if pixel > 0.0 else float(HEIGHTS.get(n, 1.75)) / h
	s.centered = true
	s.offset = Vector2(0, h / 2.0)
	s.position = pos
	s.set_meta("views", v)
	s.set_meta("facing", facing)
	s.set_meta("left", n in FACES_LEFT)
	s.set_meta("h", h)
	s.set_meta("sway", 0.0)
	add_child(s)
	_update_view(s)
	return s


func _update_view(s: Sprite3D) -> void:
	var v: Array = s.get_meta("views")
	if v.size() < 5:
		return
	var f: Vector3 = s.get_meta("facing")
	var tc := cam.global_position - s.global_position
	var f2 := Vector2(f.x, f.z).normalized()
	var c2 := Vector2(tc.x, tc.z).normalized()
	var ang := rad_to_deg(acos(clampf(f2.dot(c2), -1.0, 1.0)))
	var side := f2.x * c2.y - f2.y * c2.x
	var idx := 0
	if ang > 157.0:
		idx = 4
	elif ang > 112.0:
		idx = 3
	elif ang > 67.0:
		idx = 2
	elif ang > 22.0:
		idx = 1
	var tex: Texture2D = v[idx]
	if s.texture != tex:
		s.texture = tex
	var h: float = float(tex.get_height())
	s.offset = Vector2(float(s.get_meta("sway")), h / 2.0)
	s.flip_h = (side > 0.0) != bool(s.get_meta("left"))


func _fixed_sprites() -> void:
	make_sprite("pump", Vector3(3.2, 0.0, 9.0), Vector3(0, 0, -1))
	stalker = make_sprite("shadow", stalker_home, Vector3(1, 0, -0.4))
	var far := make_sprite("shadow", Vector3(-7.5, 0.0, 15.0), Vector3(0.3, 0, -1))
	far.modulate = Color(0.7, 0.75, 0.9)


# ------------------------------------------------------------------ luat / khach
func _rule(n: String) -> Dictionary:
	if MONSTERS.has(n):
		var m: Dictionary = MONSTERS[n]
		return {"act": m["act"], "cond": m["cond"], "count": m.get("count", 1), "after": m.get("after", ""), "normal": false}
	var base := {"act": "serve", "cond": [], "count": 1, "after": "", "normal": true}
	if n == "jerry" and mins >= 300.0:
		base["act"] = "refuse"
		base["normal"] = false
	elif n == "kid" and night >= 2 and mins >= 240.0:
		base["act"] = "refuse"
		base["normal"] = false
	elif n == "cop" and night >= 2 and cop_visits >= 2:
		base["act"] = "refuse"
		base["normal"] = false
	return base


func _info(n: String) -> Array:
	if MONSTERS.has(n):
		return [MONSTERS[n]["n"], MONSTERS[n]["say"]]
	return NORMAL_INFO.get(n, [n, ""])


func _pool() -> Array:
	var out: Array = []
	for k in MONSTERS.keys():
		if int(MONSTERS[k]["night"]) <= night:
			out.append(k)
	return out


func _next_customer() -> void:
	var pick: String
	var p_monster := minf(0.35 + 0.08 * (night - 1), 0.65)
	if randf() >= p_monster:
		pick = NORMAL[randi() % NORMAL.size()]
	else:
		var pool := _pool()
		pick = pool[randi() % pool.size()]
	if pick == cust_name:
		pick = NORMAL[(NORMAL.find(pick) + 1) % NORMAL.size()] if pick in NORMAL else "grin"
	_spawn_customer(pick, false)


func _patience() -> float:
	var p := maxf(6.0, 12.0 - float(night - 1))
	if night >= 3 and mins >= 420.0:
		p = minf(p, 6.0)
	return p


func _spawn_customer(n: String, instant: bool) -> void:
	if cust:
		cust.queue_free()
	cust_name = n
	if n == "cop":
		cop_visits += 1
	serve_count = 0
	endure_t = 0.0
	endure_bad = 0.0
	locked_out_t = 0.0
	cust = make_sprite(n, COUNTER_SPOT if instant else Vector3(randf_range(-0.5, 0.5), 0.0, SPAWN_Z), Vector3(0, 0, -1))
	bubble.text = ""
	cust_state = "wait" if instant else "enter"
	cust_wait_total = _patience()
	cust_timer = cust_wait_total
	if instant:
		_arrive()


func _arrive() -> void:
	cust_state = "wait"
	cust.position.y = 0.0
	bubble.text = _info(cust_name)[1]
	name_label.text = "Khách: %s" % _info(cust_name)[0]


func _at_counter() -> bool:
	return ppos.z < -1.6 and absf(ppos.x) < 2.8


func _cond_ok(c: String) -> bool:
	match c:
		"look_away":
			return absf(yaw) > 0.6
		"lights_off":
			return not lights_on or blackout_t > 0.0
		"look_down":
			return pitch < -0.22
		"no_look_down":
			return pitch > -0.12
		"ducked":
			return ducked
	return true


func _animate_walk(s: Sprite3D, dt: float, speed_k: float) -> void:
	# buoc di binh thuong: nhip cham, nhun nhe, lac nhe
	var ph := t * 5.5 * speed_k
	s.position.y = absf(sin(ph)) * 0.025
	s.scale = Vector3.ONE
	s.set_meta("sway", sin(ph) * float(s.get_meta("h")) * 0.006)


func _animate_idle(s: Sprite3D) -> void:
	s.position.y = 0.0
	s.scale = Vector3(1.0, 1.0 + 0.008 * sin(t * 2.2), 1.0)
	s.set_meta("sway", 0.0)


func _update_customer(dt: float) -> void:
	if dead or dawn:
		return
	if cust_state == "none":
		if door_locked or blackout_t > 0.0:
			return
		cust_timer -= dt
		if cust_timer <= 0.0:
			_next_customer()
		return
	var spd: float = float(SPEED.get(cust_name, 1.35))
	if cust_state == "enter":
		var d := COUNTER_SPOT - cust.position
		d.y = 0
		var prev_z := cust.position.z
		# Cua khoa: dung ngoai go cua mot luc roi bo di
		if door_locked and cust.position.z > DOOR_Z + 0.2 and cust.position.z < DOOR_Z + 1.2:
			locked_out_t += dt
			_animate_idle(cust)
			if locked_out_t > 5.0:
				cust_state = "leave"
				name_label.text = "Khách gõ cửa không được, bỏ đi."
			return
		if d.length() < 0.06:
			_arrive()
		else:
			cust.position += d.normalized() * spd * dt
			var py := cust.position.y
			_animate_walk(cust, dt, spd / 1.35)
			cust.position.x += 0.0 * py
		if prev_z > DOOR_Z and cust.position.z <= DOOR_Z:
			_chime()
	if cust_state in ["enter", "wait"] and not _rule(cust_name)["normal"]:
		if Vector2(cust.position.x - ppos.x, cust.position.z - ppos.z).length() < 1.25:
			ppos = Vector3(0.3, 0.0, -2.1)
			_resolve(false, "Bị %s tóm! Bạn bị kéo về quầy." % _info(cust_name)[0])
			return
	if cust_state == "wait":
		_animate_idle(cust)
		if blackout_t > 0.0:
			return
		var r := _rule(cust_name)
		if r["act"] == "endure":
			if not _at_counter():
				pass
			endure_t += dt
			var viol := false
			for c in r["cond"]:
				if not _cond_ok(c):
					viol = true
			endure_bad = endure_bad + dt if viol else 0.0
			if endure_bad > 1.4:
				var hint := ""
				for c in r["cond"]:
					hint += COND_NAME[c] + "; "
				_resolve(false, "Hỏng! Cần: %s" % (hint if hint != "" else "giữ yên"))
				return
			name_label.text = "%s — giữ yên... %d" % [_info(cust_name)[0], int(ceil(ENDURE_T - endure_t))]
			if endure_t >= ENDURE_T:
				_resolve(true, "Hắn bỏ đi.")
			return
		cust_timer -= dt
		if cust_timer <= 0.0:
			_judge("timeout")
	elif cust_state == "leave":
		cust.set_meta("facing", Vector3(0, 0, 1))
		cust.position.z += spd * 1.4 * dt
		cust.position.x = lerpf(cust.position.x, 0.0, dt)
		_animate_walk(cust, dt, spd * 1.4 / 1.35)
		if cust.position.z > SPAWN_Z:
			cust.queue_free()
			cust = null
			cust_state = "none"
			cust_timer = maxf(1.0, randf_range(2.0, 4.0) - 0.4 * float(night - 1))


# action: serve | refuse | salt | unplug | pump_off | mirror | card | timeout
func _judge(action: String) -> void:
	if cust_state != "wait" or dead or dawn:
		return
	var r := _rule(cust_name)
	if action == "timeout":
		if r["act"] == "endure":
			return
		_resolve(false, "Hết giờ! Lẽ ra phải %s." % ACT_NAME[r["act"]])
		return
	if r["act"] == "endure":
		_resolve(false, "Đừng bấm gì! Chỉ cần giữ yên đúng quy tắc.")
		return
	if action != r["act"]:
		_resolve(false, "Sai! Lẽ ra phải %s." % ACT_NAME[r["act"]])
		return
	for c in r["cond"]:
		if not _cond_ok(c):
			_resolve(false, "Chưa đúng cách: phải %s." % COND_NAME[c])
			return
	var need: int = int(r["count"])
	if need > 1:
		serve_count += 1
		if serve_count < need:
			bubble.text = "%s  (%d/%d)" % [_info(cust_name)[1], serve_count, need]
			_play("ding")
			return
	_resolve(true, "Đúng quy tắc.")
	if r["after"] == "lock":
		lock_deadline = 10.0
		name_label.text = "Đúng. Ra cửa khóa lại (E) trong 10 giây!"


func _why(n: String) -> String:
	if MONSTERS.has(n):
		return MONSTERS[n]["text"]
	if n == "jerry":
		return "Sau 03:00 không bán xăng can: người mua giờ đó là giả, đuổi (R)."
	if n == "kid":
		return "Sau 02:00 cậu bé pyjama là giả, đuổi (R)."
	if n == "cop":
		return "Cảnh sát ghé lần hai trong đêm là giả, đuổi (R)."
	return "Khách thường: phục vụ (Space)."


func _resolve(ok: bool, note: String) -> void:
	if not ok:
		note = "%s: %s" % [_info(cust_name)[0], note]
		hint_label.text = "Quy tắc — " + _why(cust_name)
		hint_t = 9.0
	if ok:
		score += 1
		total_score += 1
		_play("ding")
	else:
		mistakes += 1
		_play("buzz")
		_hit_fx(not _rule(cust_name)["normal"])
	bubble.text = ""
	cust_state = "leave"
	name_label.text = note
	_refresh_score()
	_check_dead()


func _place_bubble() -> void:
	if cust == null or bubble.text == "":
		bubble.visible = false
		return
	var wp := cust.global_position + Vector3(0, float(HEIGHTS.get(cust_name, 1.75)) + 0.25, 0)
	if cam.is_position_behind(wp):
		bubble.visible = false
		return
	var sp := cam.unproject_position(wp) * (640.0 / cam.get_viewport().get_visible_rect().size.x)
	bubble.size = Vector2(240, 0)
	bubble.position = Vector2(clampf(sp.x - 120.0, 4.0, 396.0), maxf(46.0, sp.y - bubble.size.y - 4.0))
	bubble.visible = true


func _hit_fx(strong: bool) -> void:
	hit_a = 0.6 if strong else 0.22
	if strong:
		shake = 0.12
		stun_t = 1.4


func _penalty(msg: String, strong := true) -> void:
	mistakes += 1
	_play("buzz")
	_hit_fx(strong)
	name_label.text = msg
	_refresh_score()
	_check_dead()


func _check_dead() -> void:
	if mistakes >= 3 and not dead:
		dead = true
		_show_overlay("BẠN BỊ SA THẢI\n\n3 lỗi trong đêm %d.\nĐiểm đêm này: %d\n\nNhấn Enter để làm lại đêm này." % [night, score])


func _refresh_score() -> void:
	score_label.text = "Điểm: %d    Lỗi: %d/3" % [score, mistakes]


# ------------------------------------------------------------------ hanh dong cua nguoi choi
func _do_action(a: String) -> void:
	if dead or dawn or stun_t > 0.0:
		return
	if blackout_t > 0.0:
		if not blackout_hit:
			blackout_hit = true
			_penalty("Mất điện! Đáng lẽ phải ngồi im.")
		return
	if not _at_counter():
		name_label.text = "Quay lại sau quầy!"
		return
	if cust_state != "wait":
		name_label.text = "Chưa có khách ở quầy."
		return
	_judge(a)


func _toggle_lights() -> void:
	if dead or dawn:
		return
	if blackout_t > 0.0:
		if not blackout_hit:
			blackout_hit = true
			_penalty("Mất điện! Đừng bật đèn.")
		return
	lights_on = not lights_on
	_play("click")


func _interact() -> void:
	if dead or dawn:
		return
	# cua
	if ppos.z > 4.2 and absf(ppos.x) < 2.4:
		door_locked = not door_locked
		door_lock_t = 0.0
		_play("click")
		if door_locked:
			name_label.text = "Đã khóa cửa."
			if lock_deadline > 0.0:
				lock_deadline = 0.0
				score += 1
				total_score += 1
				name_label.text = "Khóa cửa kịp lúc. +1"
				_refresh_score()
			if ghost_deadline > 0.0:
				ghost_deadline = 0.0
				score += 1
				total_score += 1
				name_label.text = "Khóa cửa kịp. Thứ ngoài kia bỏ đi. +1"
				_refresh_score()
		else:
			name_label.text = "Đã mở cửa."


func _nearest_puddle() -> int:
	var best := -1
	var bd := 1.35
	for i in puddles.size():
		var p: Node3D = puddles[i]
		var d := Vector2(p.position.x - ppos.x, p.position.z - ppos.z).length()
		if d < bd:
			bd = d
			best = i
	return best


func _spawn_puddle() -> void:
	var tries := 0
	while tries < 20:
		tries += 1
		var x := randf_range(-4.0, 4.5)
		var z := randf_range(0.8, 4.8)
		if Vector2(x - ppos.x, z - ppos.z).length() < 1.0:
			continue
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(randf_range(0.8, 1.2), 0.012, randf_range(0.6, 0.9))
		mi.mesh = b
		var m := _mat(Color(0.12, 0.22, 0.38, 0.8), 0.12, 0.03)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = m
		mi.position = Vector3(x, 0.012, z)
		add_child(mi)
		puddles.append(mi)
		return


func _mop(dt: float) -> void:
	var holding := (Input.is_key_pressed(KEY_E) or bot_hold_e) and not dead and not dawn
	var i := _nearest_puddle()
	if holding and i >= 0:
		mop_progress += dt / 1.3
		mop_label.text = "Đang lau sàn... %d%%" % int(mop_progress * 100.0)
		mop_sfx_t -= dt
		if mop_sfx_t <= 0.0:
			_play("mop")
			mop_sfx_t = 0.35
		if mop_progress >= 1.0:
			var p: Node3D = puddles[i]
			puddles.remove_at(i)
			p.queue_free()
			mop_progress = 0.0
			score += 1
			total_score += 1
			_refresh_score()
			name_label.text = "Đã lau sạch một vũng. +1"
			if puddles.size() < 3:
				puddle_warned = false
	else:
		mop_progress = 0.0
		mop_label.text = ""
		if i >= 0 and not holding:
			mop_label.text = "Giữ E để lau"


# ------------------------------------------------------------------ nguoi choi di chuyen
# ------------------------------------------------------------------ bot tu choi (quay clip)
func _bot_route(to: Vector3, from := Vector3(999, 0, 999)) -> void:
	if from.x > 900.0:
		from = ppos
	var fb := from.z < -1.6
	var tb := to.z < -1.6
	if fb and not tb:
		bot_tasks.append({"type": "goto", "p": Vector3(3.0, 0, from.z)})
		bot_tasks.append({"type": "goto", "p": Vector3(3.0, 0, to.z)})
	elif tb and not fb:
		bot_tasks.append({"type": "goto", "p": Vector3(3.0, 0, from.z)})
		bot_tasks.append({"type": "goto", "p": Vector3(3.0, 0, to.z)})
	bot_tasks.append({"type": "goto", "p": to})


func _bot(dt: float) -> void:
	if dead or dawn:
		return
	bot_yaw_t = 0.0
	bot_pitch_t = -0.04
	if t > 1.5 and bot_book == 0:
		bot_book = 1
		book.visible = true
	if bot_book == 1 and t > 5.5:
		bot_book = 2
		book.visible = false
	if not bot_tasks.is_empty():
		var task: Dictionary = bot_tasks[0]
		var ty: String = task["type"]
		if ty == "goto":
			var tgt: Vector3 = task["p"]
			var d := Vector2(tgt.x - ppos.x, tgt.z - ppos.z)
			if d.length() < 0.1:
				bot_tasks.pop_front()
			else:
				var stp := d.normalized() * 2.6 * dt
				ppos += Vector3(stp.x, 0, stp.y)
				moving = true
				bot_yaw_t = atan2(d.x, d.y)
				step_t -= dt
				if step_t <= 0.0:
					_play("step")
					step_t = 0.4
		elif ty == "press_e":
			_interact()
			bot_tasks.pop_front()
		elif ty == "hold_e":
			bot_hold_e = true
			bot_pitch_t = -0.5
			task["t"] = float(task["t"]) - dt
			if float(task["t"]) <= 0.0:
				bot_hold_e = false
				bot_tasks.pop_front()
		elif ty == "wait":
			task["t"] = float(task["t"]) - dt
			if float(task["t"]) <= 0.0:
				bot_tasks.pop_front()
	else:
		_bot_decide(dt)
	if bot_tasks.is_empty() and stalker != null:
		var sd := Vector3(stalker.position.x - ppos.x, 0, stalker.position.z - ppos.z)
		if sd.length() < 4.2:
			bot_yaw_t = atan2(sd.x, sd.z)
			bot_pitch_t = -0.1
	yaw = lerp_angle(yaw, bot_yaw_t, minf(1.0, 5.0 * dt))
	pitch = lerpf(pitch, bot_pitch_t, minf(1.0, 5.0 * dt))


func _bot_decide(dt: float) -> void:
	var home := Vector3(0.3, 0.0, -2.1)
	if (lock_deadline > 0.0 or ghost_deadline > 0.0) and not door_locked and cust_state != "wait":
		var dp := Vector3(1.4, 0.0, 4.7)
		_bot_route(dp)
		bot_tasks.append({"type": "press_e"})
		bot_tasks.append({"type": "wait", "t": 3.5})
		bot_tasks.append({"type": "press_e"})
		_bot_route(home, dp)
		return
	if cust_state == "wait":
		if not _at_counter():
			_bot_route(home)
			return
		var cid := cust.get_instance_id()
		if bot_cust != cid:
			bot_cust = cid
			bot_react = 1.4
		bot_react -= dt
		var r := _rule(cust_name)
		var conds: Array = r["cond"]
		if r["act"] == "endure":
			if "lights_off" in conds and lights_on:
				_toggle_lights()
			if "ducked" in conds and not ducked:
				ducked = true
			if "look_down" in conds:
				bot_pitch_t = -0.45
			return
		if "look_away" in conds:
			bot_yaw_t = 0.95
			if bot_react <= 0.0 and absf(yaw) > 0.75:
				_do_action(r["act"])
				bot_react = 0.7
			return
		if bot_react <= 0.0:
			_do_action(r["act"])
			bot_react = 0.8
		return
	# khong co khach o quay
	if not lights_on:
		_toggle_lights()
	ducked = false
	var free := cust_state == "none" or (cust_state == "enter" and cust != null and cust.position.z > 7.5)
	if puddles.size() > 0 and free and not door_locked:
		var pp: Node3D = puddles[0]
		var mp := Vector3(pp.position.x, 0.0, pp.position.z)
		_bot_route(mp)
		bot_tasks.append({"type": "hold_e", "t": 1.6})
		_bot_route(home, mp)
		return
	if not _at_counter() and cust_state != "none":
		_bot_route(home)
	elif not _at_counter():
		_bot_route(home)



func _blocked(p: Vector3) -> bool:
	if p.x < -4.6 or p.x > 5.2 or p.z < -3.6 or p.z > 5.3:
		return true
	if absf(p.x) < 2.55 and p.z > -1.75 and p.z < -0.25:
		return true
	return false


func _move_player(dt: float) -> void:
	var f := Vector2(sin(yaw), cos(yaw))
	var r := Vector2(-cos(yaw), sin(yaw))
	var dirv := Vector2.ZERO
	if not dead and not dawn and not ducked and stun_t <= 0.0:
		if Input.is_key_pressed(KEY_W):
			dirv += f
		if Input.is_key_pressed(KEY_S):
			dirv -= f
		if Input.is_key_pressed(KEY_D):
			dirv += r
		if Input.is_key_pressed(KEY_A):
			dirv -= r
	moving = dirv.length() > 0.01
	if moving:
		dirv = dirv.normalized() * 1.7 * dt
		var np := ppos + Vector3(dirv.x, 0, 0)
		if not _blocked(np):
			ppos = np
		np = ppos + Vector3(0, 0, dirv.y)
		if not _blocked(np):
			ppos = np
		step_t -= dt
		if step_t <= 0.0:
			_play("step")
			step_t = 0.55


# ------------------------------------------------------------------ su kien ca dem
func _update_events(dt: float) -> void:
	if dead or dawn:
		return
	mins += dt * clock_rate
	if mins >= NIGHT_MINS:
		_dawn()
		return
	# dong ho / trang thai
	var tot := (22 * 60 + int(mins)) % 1440
	clock_label.text = "Ngày %d   %02d:%02d" % [night, tot / 60, tot % 60]
	status_label.text = "Đèn: %s   Cửa: %s   Vũng nước: %d" % ["bật" if lights_on else "tắt", "khóa" if door_locked else "mở", puddles.size()] + shadow_info
	# cua tu mo lai
	if door_locked:
		door_lock_t += dt
		if door_lock_t > 18.0:
			door_locked = false
			name_label.text = "Cửa tự mở lại (hết giờ khóa)."
	# viec phai khoa cua sau khi duoi
	if lock_deadline > 0.0:
		lock_deadline -= dt
		if lock_deadline <= 0.0:
			_penalty("Hắn quay lại! Bạn quên khóa cửa.")
	# chuong ma
	if ghost_deadline > 0.0:
		ghost_deadline -= dt
		if ghost_deadline <= 0.0:
			_penalty("Thứ gì đó đã bước vào cùng tiếng chuông.")
	elif night >= 2 and cust_state == "none" and not door_locked and blackout_t <= 0.0:
		ghost_t -= dt
		if ghost_t <= 0.0:
			ghost_t = randf_range(50.0, 80.0)
			ghost_deadline = 7.0
			_chime()
			name_label.text = "Chuông cửa reo. Không có ai vào... Khóa cửa (E)!"
	# mat dien
	if blackout_t > 0.0:
		blackout_t -= dt
		if blackout_t <= 0.0:
			name_label.text = "Điện có lại." if not blackout_hit else name_label.text
	elif night >= 2:
		blackout_t_next -= dt
		if blackout_t_next <= 0.0 and cust_state != "enter":
			blackout_t_next = randf_range(70.0, 110.0)
			blackout_t = 7.0
			blackout_hit = false
			name_label.text = "MẤT ĐIỆN! Ngồi im, đừng bấm gì."
	# vung nuoc
	puddle_t -= dt
	if puddle_t <= 0.0:
		puddle_t = randf_range(28.0, 45.0)
		if puddles.size() < 5:
			_spawn_puddle()
	if puddles.size() >= 3 and not puddle_warned:
		puddle_warned = true
		_penalty("Sàn ướt quá nhiều. Bị khiển trách!", false)
	# bong
	_update_stalker(dt)


func _update_stalker(dt: float) -> void:
	if stalker == null:
		return
	var fwd := -cam.global_transform.basis.z
	var to := stalker.global_position + Vector3(0, 1.0, 0) - cam.global_position
	var looking: bool = fwd.dot(to.normalized()) > 0.82 and lights_on and blackout_t <= 0.0
	var dirs := Vector3(ppos.x - stalker.position.x, 0, ppos.z - stalker.position.z)
	var dist := dirs.length()
	if not looking:
		stalker.position += dirs.normalized() * (0.18 + 0.09 * float(night - 1)) * dt
		stalker.set_meta("facing", dirs.normalized())
	else:
		var back := stalker_home - stalker.position
		back.y = 0
		if back.length() > 0.1:
			stalker.position += back.normalized() * 0.12 * dt
	shadow_info = ""
	if dist < 4.5:
		shadow_info = "   Bóng: %.1f m%s" % [dist, "" if looking else "  (đang nhích!)"]
		if dist < 3.2 and not shadow_warned:
			shadow_warned = true
			name_label.text = "Bóng đen đang lại gần! Nhìn thẳng vào nó (đèn sáng)."
	elif dist > 6.0:
		shadow_warned = false
	if dist < 1.5:
		stalker.position = stalker_home
		shadow_warned = false
		_penalty("Bóng chạm vào bạn.")


func _dawn() -> void:
	dawn = true
	if bot:
		get_tree().create_timer(5.0).timeout.connect(get_tree().quit)
	if cust:
		cust.queue_free()
		cust = null
	cust_state = "none"
	var pen := ""
	if not door_locked:
		score = maxi(0, score - 2)
		pen += "\nCửa còn mở lúc bình minh: -2 điểm."
	if puddles.size() > 0:
		score = maxi(0, score - puddles.size())
		pen += "\n%d vũng nước chưa lau: -%d điểm." % [puddles.size(), puddles.size()]
	_refresh_score()
	var nxt := night + 1
	var txt := "06:00 — HẾT CA ĐÊM %d\n\nĐiểm: %d    Lỗi: %d/3%s\n\n" % [night, score, mistakes, pen]
	txt += "NGÀY %d\n" % nxt
	var newr: Array = []
	for r in NIGHT_RULES:
		if int(r[0]) == nxt:
			newr.append(r[1])
	var newm: Array = []
	for k in MONSTERS.keys():
		if int(MONSTERS[k]["night"]) == nxt:
			newm.append(MONSTERS[k]["n"])
	if newm.size() > 0:
		txt += "\nXuất hiện thêm: " + ", ".join(newm) + "\n"
	if newr.size() > 0:
		txt += "\nQuy tắc mới:\n"
		for r in newr:
			txt += "• " + r + "\n"
	txt += "\nNhấn Enter để sang ngày %d (ca đêm khó hơn)." % nxt
	_show_overlay(txt)


func _show_overlay(txt: String) -> void:
	overlay.visible = true
	overlay_label.text = txt


# ------------------------------------------------------------------ HUD, hau ky
func _lbl(pos: Vector2, size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	return l


func _book_text() -> String:
	var txt := "[b][color=#e8d9a0]SỔ QUY TẮC CA ĐÊM[/color][/b]   (Tab đóng · cuộn: chuột / ↑ ↓)\n"
	txt += "\n[b][color=#9fd0a0]KHÁCH THƯỜNG[/color][/b] — người thật, PHỤC VỤ (Space) rồi để đi:\n"
	var names: Array = []
	for k in NORMAL:
		names.append(NORMAL_INFO[k][0])
	txt += ", ".join(names) + ".\n"
	txt += "Nhưng nếu quy tắc ca đêm bên dưới nói khác thì làm theo quy tắc.\n"
	txt += "\n[b][color=#e07070]QUÁI VẬT[/color][/b] — mỗi con một cách xử lý, làm sai là 1 lỗi:\n"
	for k in MONSTERS.keys():
		var m: Dictionary = MONSTERS[k]
		txt += "[b]%s[/b] [color=#888](từ đêm %d)[/color]: %s\n" % [m["n"], m["night"], m["text"]]
	txt += "\n[b][color=#e8d9a0]10 CÁCH NÉ[/color][/b]\n"
	txt += "1 Rắc muối (N) · 2 Rút dây điện thoại (U) · 3 Tắt máy bơm (P) · 4 Giơ gương (M) · 5 Chỉ nhận thẻ (T)\n"
	txt += "6 Tắt đèn (L) · 7 Cúi núp (C) · 8 Quay mặt đi (chuột) · 9 Giữ yên, không bấm gì · 10 Khóa cửa (E ở cửa)\n"
	txt += "\n[b][color=#e07070]KHI ĐỤNG QUÁI[/color][/b]\n"
	txt += "• Đi vòng ra trước quầy mà lại gần quái dưới 1,2 m: nó tóm bạn, bị kéo về quầy, +1 lỗi, choáng 1,4 giây (không đi, không bấm được).\n"
	txt += "• Làm sai cách với quái: nó vồ, màn hình đỏ rung, +1 lỗi, choáng 1,4 giây. Sai với khách thường chỉ +1 lỗi, không choáng.\n"
	txt += "• Bóng đen chạm vào bạn: +1 lỗi, choáng, bóng quay về chỗ cũ. Đủ 3 lỗi là bị sa thải.\n"
	txt += "\n[b][color=#e8d9a0]QUY TẮC CA ĐÊM[/color][/b]\n"
	for r in NIGHT_RULES:
		txt += "[color=#888]Đêm %d+[/color] %s\n" % [r[0], r[1]]
	txt += "\n[b][color=#9fb0d0]VIỆC VẶT[/color][/b]: lau sàn (giữ E gần vũng nước), khóa/mở cửa (E ở cửa). Khách chờ ở quầy, đừng đi lâu!\n"
	return txt


func _hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var fx := ColorRect.new()
	fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	float v = smoothstep(0.95, 0.2, distance(uv, vec2(0.5)));
	float g = fract(sin(dot(uv * vec2(640.0, 360.0) + TIME * 31.0, vec2(12.9898, 78.233))) * 43758.5453);
	float scan = 0.04 * sin(uv.y * 360.0 * 3.14159);
	COLOR = vec4(0.0, 0.01, 0.03, clamp((1.0 - v) * 0.6 + g * 0.05 + scan, 0.0, 0.85));
}
"""
	var smat := ShaderMaterial.new()
	smat.shader = sh
	fx.material = smat
	layer.add_child(fx)
	hit_rect = ColorRect.new()
	hit_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hit_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hit_rect.color = Color(0.8, 0.02, 0.02, 0.0)
	layer.add_child(hit_rect)

	bubble = _lbl(Vector2(0, 0), 13)
	bubble.custom_minimum_size = Vector2(240, 0)
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble.add_theme_color_override("font_color", Color("#fff3b0"))
	bubble.visible = false
	layer.add_child(bubble)
	name_label = _lbl(Vector2(8, 5), 12)
	layer.add_child(name_label)
	score_label = _lbl(Vector2(500, 5), 12)
	layer.add_child(score_label)
	clock_label = _lbl(Vector2(500, 22), 12)
	layer.add_child(clock_label)
	status_label = _lbl(Vector2(8, 24), 9)
	status_label.position = Vector2(8, 22)
	layer.add_child(status_label)
	hint_label = _lbl(Vector2(8, 40), 9)
	hint_label.size = Vector2(620, 40)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_color_override("font_color", Color("#ffd98a"))
	layer.add_child(hint_label)
	mop_label = _lbl(Vector2(250, 250), 12)
	layer.add_child(mop_label)
	var help := _lbl(Vector2(8, 326), 8)
	help.text = "WASD đi · Chuột nhìn · Space bán · R đuổi · E lau/cửa · L đèn · C cúi · Tab sổ tay\nN muối · U rút dây · P tắt bơm · M gương · T chỉ nhận thẻ · Q thoát"
	layer.add_child(help)

	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.size = Vector2(600, 324)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.04, 0.94)
	sb.set_border_width_all(2)
	sb.border_color = Color("#8a7a4a")
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	book_rt = RichTextLabel.new()
	book_rt.bbcode_enabled = true
	book_rt.fit_content = false
	book_rt.custom_minimum_size = Vector2(580, 306)
	book_rt.scroll_active = true
	book_rt.add_theme_font_size_override("normal_font_size", 9)
	book_rt.add_theme_font_size_override("bold_font_size", 9)
	book_rt.text = _book_text()
	panel.add_child(book_rt)
	panel.visible = false
	layer.add_child(panel)
	book = panel

	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.82)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay_label = Label.new()
	overlay_label.position = Vector2(40, 30)
	overlay_label.size = Vector2(560, 300)
	overlay_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_label.add_theme_font_size_override("font_size", 12)
	overlay.add_child(overlay_label)
	layer.add_child(overlay)

	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.35)
	dot.size = Vector2(2, 2)
	dot.position = Vector2(319, 179)
	layer.add_child(dot)


# ------------------------------------------------------------------ am thanh
func _wav(data: PackedByteArray, rate: int, loop: bool) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size() / 2
	return w


func _make_sfx(key: String, data: PackedByteArray, rate: int, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = _wav(data, rate, false)
	p.volume_db = db
	add_child(p)
	sfx[key] = p


func _tone(freq: float, dur: float, vol: float, rate: int, saw := false) -> PackedByteArray:
	var n := int(rate * dur)
	var b := PackedByteArray()
	b.resize(n * 2)
	for i in n:
		var ph := float(i) / rate
		var env := exp(-ph * 6.0 / dur)
		var v := fmod(ph * freq, 1.0) * 2.0 - 1.0 if saw else sin(TAU * freq * ph)
		b.encode_s16(i * 2, int(clampf(v * env * vol, -1.0, 1.0) * 32000.0))
	return b


func _noise_burst(dur: float, vol: float, lp: float, rate: int) -> PackedByteArray:
	var n := int(rate * dur)
	var b := PackedByteArray()
	b.resize(n * 2)
	var last := 0.0
	for i in n:
		var env := 1.0 - float(i) / n
		last = last * lp + randf_range(-1.0, 1.0) * (1.0 - lp)
		b.encode_s16(i * 2, int(clampf(last * env * vol, -1.0, 1.0) * 32000.0))
	return b


func _play(key: String) -> void:
	if sfx.has(key):
		(sfx[key] as AudioStreamPlayer).play()


func _audio() -> void:
	var rate := 22050
	var n := rate
	var hum := PackedByteArray()
	hum.resize(n * 2)
	for i in n:
		var ph := float(i) / rate
		var v := 0.10 * sin(TAU * 100.0 * ph) + 0.05 * sin(TAU * 200.0 * ph) + 0.015 * sin(TAU * 300.0 * ph) + randf_range(-0.01, 0.01)
		hum.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	hum_player = AudioStreamPlayer.new()
	hum_player.stream = _wav(hum, rate, true)
	hum_player.volume_db = -12.0
	hum_player.autoplay = true
	add_child(hum_player)
	var m := rate * 2
	var noise := PackedByteArray()
	noise.resize(m * 2)
	var last := 0.0
	for i in m:
		last = last * 0.55 + randf_range(-1.0, 1.0) * 0.45
		noise.encode_s16(i * 2, int(last * 9000.0))
	var rain_player := AudioStreamPlayer.new()
	rain_player.stream = _wav(noise, rate, true)
	rain_player.volume_db = -16.0
	rain_player.autoplay = true
	add_child(rain_player)
	var c := int(rate * 0.8)
	var ch := PackedByteArray()
	ch.resize(c * 2)
	for i in c:
		var ph := float(i) / rate
		var env := exp(-ph * 4.0)
		var v := env * (0.5 * sin(TAU * 880.0 * ph) + 0.35 * sin(TAU * 1320.0 * ph))
		ch.encode_s16(i * 2, int(v * 14000.0))
	chime = AudioStreamPlayer.new()
	chime.stream = _wav(ch, rate, false)
	chime.volume_db = -6.0
	add_child(chime)
	_make_sfx("step", _noise_burst(0.09, 0.5, 0.85, rate), rate, -14.0)
	_make_sfx("mop", _noise_burst(0.3, 0.5, 0.6, rate), rate, -12.0)
	_make_sfx("ding", _tone(1180.0, 0.25, 0.6, rate), rate, -8.0)
	_make_sfx("buzz", _tone(110.0, 0.35, 0.7, rate, true), rate, -8.0)
	_make_sfx("click", _noise_burst(0.04, 0.8, 0.2, rate), rate, -8.0)


func _chime() -> void:
	chime.play()


# ------------------------------------------------------------------ vong lap
func _process(dt: float) -> void:
	t += dt
	moving = false
	if bot:
		_bot(dt)
	else:
		_move_player(dt)
	# duck
	duck_k = move_toward(duck_k, 1.0 if ducked else 0.0, dt * 4.0)
	ppos.y = 0.0
	var bob := sin(t * 7.0) * 0.012 if moving else 0.0
	head.position = Vector3(ppos.x, lerpf(1.58, 0.95, duck_k) + sin(t * 1.3) * 0.006 + bob, ppos.z)
	_place_bubble()
	var sh := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * shake * 0.1
	head.position += sh
	head.rotation = Vector3(pitch + sin(t * 1.3) * 0.004, PI + yaw, sin(t * 3.5) * 0.006 if moving else 0.0)
	stun_t = maxf(0.0, stun_t - dt)
	hint_t -= dt
	if hint_t <= 0.0:
		hint_label.text = ""
	shake = move_toward(shake, 0.0, dt * 0.35)
	hit_a = move_toward(hit_a, 0.0, dt * 0.7)
	hit_rect.color = Color(0.8, 0.02, 0.02, hit_a)
	cam.global_transform = head.global_transform
	# den
	var target := 1.0 if (lights_on and blackout_t <= 0.0) else 0.06
	light_k = move_toward(light_k, target, dt * 6.0)
	for i in lights.size():
		var f := 1.0
		if i == 1:
			f = 0.2 if (sin(t * 23.0) + sin(t * 7.3) + sin(t * 2.1)) > 1.7 else 1.0
		else:
			f = 0.95 + 0.05 * sin(t * 60.0 + i)
		lights[i].light_energy = 2.4 * f * light_k
		tube_mats[i].emission_energy_multiplier = 2.0 * f * light_k
	# cua
	door_k = move_toward(door_k, 1.0 if door_locked else 0.0, dt * 3.0)
	door_l.position.x = lerpf(-1.75, -0.55, door_k)
	door_r.position.x = lerpf(1.75, 0.55, door_k)
	door_sign.visible = door_locked
	_update_events(dt)
	_update_customer(dt)
	_mop(dt)
	for c in get_children():
		if c is Sprite3D and c.has_meta("views") and (c.get_meta("views") as Array).size() > 0:
			_update_view(c)
	if car.visible:
		car.position.x += dt * 9.0
		if car.position.x > 26.0:
			car.visible = false
			car_timer = randf_range(14.0, 28.0)
	else:
		car_timer -= dt
		if car_timer <= 0.0:
			car.position.x = -26.0
			car.visible = true


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if book.visible and (e.button_index == MOUSE_BUTTON_WHEEL_DOWN or e.button_index == MOUSE_BUTTON_WHEEL_UP):
			book_rt.get_v_scroll_bar().value += 40.0 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -40.0
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw = clampf(yaw - e.relative.x * 0.0025, -1.4, 1.4) if false else yaw - e.relative.x * 0.0025
		pitch = clampf(pitch - e.relative.y * 0.0025, -0.5, 0.45)
		yaw = fposmod(yaw + PI, TAU) - PI
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: _do_action("serve")
			KEY_R: _do_action("refuse")
			KEY_N: _do_action("salt")
			KEY_U: _do_action("unplug")
			KEY_P: _do_action("pump_off")
			KEY_M: _do_action("mirror")
			KEY_T: _do_action("card")
			KEY_L: _toggle_lights()
			KEY_C:
				if not dead and not dawn:
					ducked = not ducked
			KEY_E: _interact()
			KEY_TAB: book.visible = not book.visible
			KEY_DOWN:
				if book.visible: book_rt.get_v_scroll_bar().value += 40.0
			KEY_UP:
				if book.visible: book_rt.get_v_scroll_bar().value -= 40.0
			KEY_ENTER:
				if dead:
					resume_night = night
					get_tree().reload_current_scene()
				elif dawn:
					resume_night = night + 1
					get_tree().reload_current_scene()
			KEY_Q: get_tree().quit()
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
