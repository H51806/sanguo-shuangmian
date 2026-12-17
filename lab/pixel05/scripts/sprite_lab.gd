extends Node2D

const FRAME_W := 48
const FRAME_H := 64
const FOOT_ANCHOR := Vector2(24, 62)
const FRAME_CENTER := Vector2(24, 32)
const GROUND_Y := 420.0
const MOVE_SPEED := 120.0
const SCALES := [1.0, 2.0, 4.0]

@onready var player: Node2D = $Player
@onready var sprite: AnimatedSprite2D = $Player/AnimatedSprite2D
@onready var debug_label: Label = $DebugHUD/Label

var attacking := false
var facing := 1
var scale_index := 0
var player_x := 480.0

func _ready() -> void:
	sprite.sprite_frames = _build_sprite_frames()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.offset = FRAME_CENTER - FOOT_ANCHOR
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.animation = "idle"
	sprite.frame = 0
	sprite.play("idle")
	player.position.y = GROUND_Y
	player_x = player.position.x

func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	_add_sheet_animation(frames, "idle", "res://assets/pixel05/p4_01_idle_96x64.png", 2, 2.0, true)
	_add_sheet_animation(frames, "walk", "res://assets/pixel05/p4_02_walk_288x64.png", 6, 10.0, true)
	_add_sheet_animation(frames, "attack", "res://assets/pixel05/p4_03_attack_192x64.png", 4, 12.5, false)
	return frames

func _add_sheet_animation(frames: SpriteFrames, anim_name: String, texture_path: String, frame_count: int, fps: float, loop: bool) -> void:
	var tex: Texture2D = load(texture_path) as Texture2D
	if tex == null:
		push_error("Missing texture: %s" % texture_path)
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	for i in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * FRAME_W, 0, FRAME_W, FRAME_H)
		frames.add_frame(anim_name, atlas, 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo:
			if key.keycode == KEY_J:
				_start_attack()
			elif key.keycode == KEY_SPACE:
				_cycle_scale()
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			_start_attack()

func _start_attack() -> void:
	if attacking:
		return
	attacking = true
	sprite.play("attack")

func _on_animation_finished() -> void:
	if sprite.animation == "attack":
		attacking = false
		_update_idle_or_walk(true)

func _cycle_scale() -> void:
	scale_index = (scale_index + 1) % SCALES.size()
	var s := float(SCALES[scale_index])
	player.scale = Vector2(s, s)

func _process(delta: float) -> void:
	var dir := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir += 1.0
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		sprite.flip_h = facing < 0
	if not attacking:
		var vp := get_viewport_rect().size
		var half_w := (FRAME_W * 0.5) * player.scale.x
		player_x = clamp(player_x + dir * MOVE_SPEED * delta, half_w, vp.x - half_w)
		player.position.x = round(player_x)
		_update_idle_or_walk(false)
	_update_debug_label()

func _update_idle_or_walk(force: bool) -> void:
	if attacking:
		return
	var dir := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir += 1.0
	var target := "walk" if dir != 0.0 else "idle"
	if force or sprite.animation != target:
		sprite.play(target)

func _update_debug_label() -> void:
	var anim := String(sprite.animation)
	var frame_count := sprite.sprite_frames.get_frame_count(anim)
	var anim_speed := sprite.sprite_frames.get_animation_speed(anim)
	var frame_duration := 0.0
	if frame_count > 0 and anim_speed > 0.0:
		frame_duration = sprite.sprite_frames.get_frame_duration(anim, sprite.frame) / anim_speed
	var state := "ATTACK" if attacking else ("WALK" if anim == "walk" else "IDLE")
	debug_label.text = "State: %s | Anim: %s | Frame: %d/%d | FrameDur: %.0f ms | Scale: %dx | FPS: %.0f\nControls: A/D or Left/Right = walk | J or Left Click = attack | Space = scale 1x/2x/4x\nGround line y=420 | Anchor (24,62) -> offset %s | Nearest + pixel snap ON\n[Experiment only: not final art style]" % [state, anim, sprite.frame + 1, frame_count, frame_duration * 1000.0, int(SCALES[scale_index]), Engine.get_frames_per_second(), str(sprite.offset)]
