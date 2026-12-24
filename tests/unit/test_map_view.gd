extends GdUnitTestSuite
## The maps' view: zooming keeps what's under the mouse still, turning goes round the screen's middle,
## and a click that didn't drag is left for picking.

const MapView = preload("res://scripts/system/map_view.gd")
const CENTRE := Vector2(800, 450)


func test_zooming_keeps_the_point_under_the_mouse_still() -> void:
	var view := MapView.new()
	var mouse := Vector2(1000, 300)
	var spot := mouse - CENTRE  # (the map point under the mouse, unzoomed)
	view.zoom_at(2.0, mouse, CENTRE)
	assert_float(view.zoom).is_equal(2.0)
	assert_vector(view.apply(CENTRE, spot)).is_equal_approx(mouse, Vector2.ONE * 0.01)


func test_zoom_stays_within_its_limits() -> void:
	var view := MapView.new()
	view.zoom_at(1000.0, CENTRE, CENTRE)
	assert_float(view.zoom).is_equal(MapView.ZOOM_MAX)
	view.zoom_at(0.0001, CENTRE, CENTRE)
	assert_float(view.zoom).is_equal(MapView.ZOOM_MIN)


func test_turning_goes_round_the_middle_of_the_screen() -> void:
	var view := MapView.new()
	view.turn_by(PI / 2.0)
	assert_vector(view.apply(CENTRE, Vector2(100, 0))).is_equal_approx(CENTRE + Vector2(0, 100), Vector2.ONE * 0.01)
	assert_vector(view.apply(CENTRE, Vector2.ZERO)).is_equal_approx(CENTRE, Vector2.ONE * 0.01)


func test_a_click_is_left_for_picking_but_a_drag_is_the_views() -> void:
	var view := MapView.new()
	assert_bool(view.handle(_button(MOUSE_BUTTON_LEFT, true), CENTRE)).is_false()
	assert_bool(view.handle(_button(MOUSE_BUTTON_LEFT, false), CENTRE)).is_false()  # (a click: the map picks)
	view.handle(_button(MOUSE_BUTTON_LEFT, true), CENTRE)
	var move := InputEventMouseMotion.new()
	move.relative = Vector2(40, 0)
	assert_bool(view.handle(move, CENTRE)).is_true()
	assert_vector(view.pan).is_equal(Vector2(40, 0))
	assert_bool(view.handle(_button(MOUSE_BUTTON_LEFT, false), CENTRE)).is_true()  # (a drag's end: no pick)


func _button(index: MouseButton, down: bool) -> InputEventMouseButton:
	var press := InputEventMouseButton.new()
	press.button_index = index
	press.pressed = down
	press.position = CENTRE
	return press
