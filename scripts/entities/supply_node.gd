extends StaticBody3D
class_name SupplyNode

@export var capacity := 5000
var remaining := 5000

@onready var mesh: MeshInstance3D = $Mesh
@onready var label: Label3D = $Label

func _ready() -> void:
	remaining = capacity
	add_to_group("supplies")
	_update_visual()

func extract(requested: int) -> int:
	var delivered := mini(requested, remaining)
	remaining -= delivered
	_update_visual()
	if remaining <= 0:
		collision_layer = 0
	return delivered

func _update_visual() -> void:
	if not is_instance_valid(mesh):
		return
	var ratio := float(remaining) / float(maxi(capacity, 1))
	mesh.scale.y = maxf(0.08, ratio)
	label.text = "SUPPLY\n%d" % remaining
	label.visible = remaining > 0
	if remaining <= 0:
		mesh.visible = false
