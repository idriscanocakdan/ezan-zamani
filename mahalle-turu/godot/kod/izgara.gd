class_name Izgara
# Çizgileri hücrelere dağıtır: "yakınımda ne var" sorusu hızlı yanıtlansın diye.
var h := {}
var b: float
func _init(boy := 24.0) -> void: b = boy
func ekle(o: Variant, p: Vector2, q: Vector2) -> void:
	for i in range(floori(minf(p.x, q.x) / b), floori(maxf(p.x, q.x) / b) + 1):
		for j in range(floori(minf(p.y, q.y) / b), floori(maxf(p.y, q.y) / b) + 1):
			var k := Vector2i(i, j)
			if not h.has(k): h[k] = []
			h[k].append(o)
func yakin(p: Vector2, r: float) -> Array:
	var o := []
	var g := {}
	for i in range(floori((p.x - r) / b), floori((p.x + r) / b) + 1):
		for j in range(floori((p.y - r) / b), floori((p.y + r) / b) + 1):
			for e: Variant in h.get(Vector2i(i, j), []):
				var k: int = e.no
				if not g.has(k): g[k] = true; o.append(e)
	return o
