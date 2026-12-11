@tool
extends RefCounted

static func joint(parent: Node2D, at: Vector2) -> Node2D:
	var node := Node2D.new()
	node.position = at
	parent.add_child(node)
	return node

static func sprite(parent: Node2D, texture: Texture2D, root: Vector2, size_factor: float, tint: Color) -> Sprite2D:
	var art := Sprite2D.new()
	art.texture = texture
	art.centered = false
	art.scale = Vector2.ONE * size_factor
	art.position = -root * texture.get_size() * size_factor
	art.modulate = tint
	parent.add_child(art)
	return art

# Map the drawn endpoints onto an unscaled rigid segment along its local X axis.
static func segment(parent: Node2D, texture: Texture2D, root: Vector2, end: Vector2,
		length: float, tint: Color) -> Sprite2D:
	var painted_axis := (end - root) * texture.get_size()
	var part := sprite(parent, texture, root, length / painted_axis.length(), tint)
	part.rotation = -painted_axis.angle()
	part.position = part.position.rotated(part.rotation)
	return part
