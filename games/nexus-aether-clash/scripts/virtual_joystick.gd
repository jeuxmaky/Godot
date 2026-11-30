extends Control

signal vector_changed(value: Vector2)

var value: Vector2 = Vector2.ZERO
var _active_touch: int = -1
var _mouse_down: bool = false

func _ready() -> void:
    custom_minimum_size = Vector2(178, 178)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _active_touch == -1:
            _active_touch = event.index
            _update_value(event.position)
            accept_event()
        elif not event.pressed and event.index == _active_touch:
            _active_touch = -1
            _set_value(Vector2.ZERO)
            accept_event()
    elif event is InputEventScreenDrag and event.index == _active_touch:
        _update_value(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        _mouse_down = event.pressed
        if _mouse_down:
            _update_value(event.position)
        else:
            _set_value(Vector2.ZERO)
        accept_event()
    elif event is InputEventMouseMotion and _mouse_down:
        _update_value(event.position)
        accept_event()

func _update_value(local_position: Vector2) -> void:
    var center := size * 0.5
    var radius := minf(size.x, size.y) * 0.36
    var delta := (local_position - center) / maxf(radius, 1.0)
    if delta.length() > 1.0:
        delta = delta.normalized()
    if delta.length() < 0.12:
        delta = Vector2.ZERO
    _set_value(delta)

func _set_value(next_value: Vector2) -> void:
    value = next_value
    vector_changed.emit(value)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    var radius := minf(size.x, size.y) * 0.36
    draw_circle(center, radius + 8.0, Color(0.04, 0.05, 0.12, 0.56))
    draw_arc(center, radius, 0.0, TAU, 64, Color(0.72, 0.62, 1.0, 0.72), 3.0, true)
    draw_circle(center + value * radius, radius * 0.43, Color(0.66, 0.46, 1.0, 0.85))
