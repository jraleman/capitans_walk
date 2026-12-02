extends Node3D

## Capitan's white wiry coat, floppy black ears, tan points and curled tail.

const Meshes = preload("res://games/capitans_walk/world/mesh_builder.gd")
const Detail = preload("res://scripts/miniature_detail.gd")
const Walk = preload("res://games/capitans_walk/walk/walk_state.gd")
const Body = preload("res://games/capitans_walk/walk/walker_body.gd")
const PathWalk = preload("res://games/capitans_walk/walk/path_walk.gd")
const COAT := Color("faf6ef")
const INK := Color("23252b")
const TAN := Color("a8683a")
const RED := Color("e2553d")

static var _tail_mold: ArrayMesh
var _material: Material
var _head := Node3D.new()
var _tail := Node3D.new()
var _legs: Array[Node3D] = []
var _ears: Array[Node3D] = []
var _jaw := Node3D.new()


func _init(surface: Material = null) -> void:
	_material = surface if surface != null else Meshes.figure_material()
	var body := Meshes.new()
	body.ellipsoid(Vector3(0, 0.39, 0.04), Vector3(0.38, 0.37, 0.66), COAT)
	body.ellipsoid(Vector3(0, 0.43, -0.22), Vector3(0.39, 0.4, 0.28), COAT)
	for side: float in [-1.0, 1.0]:
		for tuft in 3:
			var base := Vector3(side * 0.145, 0.35, -0.12 + tuft * 0.11)
			body.triangle(base + Vector3.FORWARD * 0.078, base + Vector3.BACK * 0.084,
				base + Vector3(side * 0.043, -0.109, 0.05), COAT)
	body.cylinder(Vector3(0, 0.48, -0.27), 0.17, 0.065, RED, 12, 1.0,
		Vector3(PI / 2.0, 0, 0))
	_attach(self, body, "CoatAndCollar")
	_head.position = Vector3(0, 0.53, -0.33)
	_head.scale = Vector3(1.13, 1.10, 1.12)
	_head.name = "Head"
	add_child(_head)
	var face := Meshes.new()
	face.ellipsoid(Vector3.ZERO, Vector3(0.38, 0.34, 0.32), INK)
	face.ellipsoid(Vector3(0, 0.035, -0.035), Vector3(0.13, 0.34, 0.32), COAT)
	for side: float in [-1.0, 1.0]:
		face.ellipsoid(Vector3(side * 0.12, -0.06, -0.11), Vector3(0.14, 0.13, 0.12), TAN)
		face.ellipsoid(Vector3(side * 0.075, -0.075, -0.17),
			Vector3(0.19, 0.15, 0.18), COAT)
		face.ellipsoid(Vector3(side * 0.11, 0.035, -0.137),
			Vector3(0.125, 0.138, 0.069), COAT)
		face.ellipsoid(Vector3(side * 0.11, 0.031, -0.167),
			Vector3(0.083, 0.107, 0.042), INK)
		face.ellipsoid(Vector3(side * 0.101, 0.05, -0.186),
			Vector3(0.022, 0.026, 0.012), Color.WHITE, 8)
		face.ellipsoid(Vector3(side * 0.112, 0.106, -0.125),
			Vector3(0.105, 0.042, 0.045), TAN)
		for whisker in 3:
			face.ellipsoid(Vector3(side * (0.069 + whisker * 0.026),
				-0.069 - 0.013 * (whisker % 2), -0.258 + whisker * 0.009),
				Vector3.ONE * 0.013, Color("76645c"), 8)
		for tuft in 2:
			var a := Vector3(side * 0.101, -0.044 - 0.037 * tuft, -0.181)
			var b := a + Vector3(side * 0.088, 0.016, 0.047)
			var tip := a + Vector3(side * (0.145 - tuft * 0.025), -0.041 - tuft * 0.012, 0.052)
			face.triangle(a, b, tip, COAT)
	face.ellipsoid(Vector3(0, -0.04, -0.263), Vector3(0.105, 0.075, 0.065), INK)
	_jaw.position = Vector3(0, -0.10, -0.105)
	_head.add_child(_jaw)
	var jaw := Meshes.new()
	jaw.ellipsoid(Vector3(0, -0.036, -0.075), Vector3(0.152, 0.075, 0.153), INK)
	jaw.ellipsoid(Vector3(0.014, -0.061, -0.125), Vector3(0.092, 0.073, 0.094), Color("e88f9c"))
	_attach(_jaw, jaw, "PantingMuzzle")
	_attach(_head, face, "BlazeEyesAndBeard")
	for side: float in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(side * 0.16, 0.06, 0.01)
		_head.add_child(ear)
		_ears.append(ear)
		var shape := Meshes.new()
		shape.ellipsoid(Vector3(side * 0.035, -0.105, 0.0),
			Vector3(0.13, 0.28, 0.15), INK)
		shape.ellipsoid(Vector3(side * 0.088, -0.11, -0.014),
			Vector3(0.028, 0.17, 0.085), Color("624747"), 8)
		_attach(ear, shape, "FloppyEar")
	for index in 4:
		var leg := Node3D.new()
		leg.position = Vector3(-0.13 if index % 2 == 0 else 0.13, 0.28,
			-0.20 if index < 2 else 0.25)
		add_child(leg)
		_legs.append(leg)
		var shape := Meshes.new()
		shape.ellipsoid(Vector3(0, -0.045, 0.006), Vector3(0.143, 0.293, 0.159), COAT)
		shape.ellipsoid(Vector3(0, -0.144, -0.004), Vector3(0.111, 0.191, 0.121), COAT)
		shape.ellipsoid(Vector3(0, -0.22, -0.035), Vector3(0.145, 0.10, 0.19), COAT)
		for toe in [-1, 0, 1]:
			shape.ellipsoid(Vector3(toe * 0.041, -0.223, -0.10),
				Vector3(0.045, 0.064, 0.09), COAT.darkened(0.08), 8)
		_attach(leg, shape, "LegAndPaw")
	_tail.position = Vector3(0, 0.48, 0.28)
	add_child(_tail)
	if _tail_mold == null:
		_tail_mold = Detail.curled_tail(Vector3.UP * 0.136, Vector3.BACK, 0.145,
			Vector2(-2.16, 2.56), Vector2(0.22, 0.091), COAT, COAT)
	var plume := MeshInstance3D.new()
	plume.name = "CurledPlume"
	plume.mesh = _tail_mold
	plume.material_override = _material
	_tail.add_child(plume)


## The rig cannot advance physics; even its decorative phase comes from model ticks.
func present(walk: Walk, reduced_motion: bool) -> void:
	var dog := walk.dog
	rotation.y = -atan2(dog.velocity.y, maxf(0.5, dog.velocity.x)) * 0.55
	position = Vector3(dog.position.y, walk.body.ground_height(dog.position.x), -dog.position.x) \
		- basis * Vector3(0, 0, -0.27)
	var phase := walk.path.ticks * Body.STEP * 11.0
	var moving := minf(1.0, dog.velocity.length() / 1.4)
	for index in _legs.size():
		_legs[index].rotation.x = 0.0 if reduced_motion else sin(
			phase + (PI if index in [0, 3] else 0.0)) * 0.45 * moving
	_tail.rotation.z = 0.0 if reduced_motion else sin(phase * 0.55) * 0.25
	var watching := walk.path.phase != PathWalk.Phase.QUIET
	_head.rotation.y = -walk.path.interest_side * 0.45 if watching else 0.0
	if dog.response_ticks > 0:
		_head.rotation.y = PI * 0.8
	_head.rotation.z = -0.23 * walk.path.interest_side if watching else (0.13 if dog.response_ticks > 0 else 0.0)
	_jaw.rotation.x = 0.30 if watching else -0.36 * moving
	for index in _ears.size():
		var side := -1.0 if index == 0 else 1.0
		_ears[index].rotation.z = -side * (0.56 if side == walk.path.interest_side else 0.20) if watching else 0.0
		_ears[index].rotation.x = 0.0 if reduced_motion else 0.18 * moving * sin(phase + side * 0.4)


func _attach(parent: Node3D, builder: Meshes, title: String) -> void:
	var instance := MeshInstance3D.new()
	instance.name = title
	instance.mesh = builder.finish()
	instance.material_override = _material
	parent.add_child(instance)
