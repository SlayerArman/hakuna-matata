@tool
extends Control

signal direction_changed(direction: Vector2)

@export_group("Input Map Actions")
@export var action_left: StringName = &"move_left"
@export var action_right: StringName = &"move_right"
@export var action_up: StringName = &"look up"
@export var action_down: StringName = &"crouch"

@export_group("Textures")
@export var base_texture: Texture2D:
	set(value):
		base_texture = value
		queue_redraw()
@export var knob_texture: Texture2D:
	set(value):
		knob_texture = value
		queue_redraw()
@export var idle_tint: Color = Color(1, 1, 1, 0.7)
@export var active_tint: Color = Color(1, 1, 1, 1.0)

@export var knob_scale: float = 1.0:
	set(value):
		knob_scale = value
		queue_redraw()
@export_group("Joystick Feel")
@export var max_radius: float = 70.0:
	set(value):
		max_radius = value
		queue_redraw()
@export var knob_radius: float = 28.0:
	set(value):
		knob_radius = value
		queue_redraw()
@export var deadzone: float = 0.2
@export_range(0.1, 0.9, 0.01) var horizontal_threshold: float = 0.38
@export_range(0.1, 0.9, 0.01) var vertical_threshold: float = 0.42
@export var base_color: Color = Color(1, 1, 1, 0.22)
@export var knob_color: Color = Color(1, 1, 1, 0.65)

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO
var _active_states: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if Engine.is_editor_hint():
		return
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_EXIT_TREE:
		_reset_joystick()


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			var center := global_position + size * 0.5
			if event.position.distance_to(center) <= max_radius * 1.4:
				_touch_index = event.index
				_update_stick(event.position)
				get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _touch_index:
			_reset_joystick()
			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(event.position)
		get_viewport().set_input_as_handled()


func _update_stick(touch_pos: Vector2) -> void:
	var center := global_position + size * 0.5
	var delta: Vector2 = touch_pos - center
	_knob_offset = delta.limit_length(max_radius)

	var raw_output: Vector2 = _knob_offset / max_radius
	if raw_output.length() < deadzone:
		output = Vector2.ZERO
	else:
		output = raw_output

	_sync_input_actions()
	direction_changed.emit(output)
	queue_redraw()


func _reset_joystick() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	output = Vector2.ZERO
	_sync_input_actions()
	direction_changed.emit(output)
	queue_redraw()


func _sync_input_actions() -> void:
	if output == Vector2.ZERO:
		_set_action_pressed(action_left, false)
		_set_action_pressed(action_right, false)
		_set_action_pressed(action_up, false)
		_set_action_pressed(action_down, false)
		return

	var dir: Vector2 = output.normalized()

	var press_left: bool = dir.x <= -horizontal_threshold
	var press_right: bool = dir.x >= horizontal_threshold
	var press_up: bool = dir.y <= -vertical_threshold
	var press_down: bool = dir.y >= vertical_threshold

	_set_action_pressed(action_left, press_left)
	_set_action_pressed(action_right, press_right)
	_set_action_pressed(action_up, press_up)
	_set_action_pressed(action_down, press_down)


func _set_action_pressed(action: StringName, pressed: bool) -> void:
	if action.is_empty() or not InputMap.has_action(action):
		return

	var was_pressed: bool = _active_states.get(action, false)
	if pressed == was_pressed:
		return

	_active_states[action] = pressed
	if pressed:
		Input.action_press(action, 1.0)
	else:
		Input.action_release(action)


func _draw() -> void:
	var center := size * 0.5
	var tint := active_tint if (_touch_index != -1 or Engine.is_editor_hint()) else idle_tint

	if base_texture:
		var base_size := Vector2.ONE * (max_radius * 2.0)
		var base_rect := Rect2(center - base_size * 0.5, base_size)
		draw_texture_rect(base_texture, base_rect, false, tint)
	else:
		draw_circle(center, max_radius, base_color)
		draw_arc(center, max_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.45), 2.5, true)

	var knob_pos := center + _knob_offset
	if knob_texture:
		var knob_size := Vector2.ONE * (knob_radius * 2.0 * knob_scale)
		var knob_rect := Rect2(knob_pos - knob_size * 0.5, knob_size)
		draw_texture_rect(knob_texture, knob_rect, false, tint)
	else:
		draw_circle(knob_pos, knob_radius, knob_color)
