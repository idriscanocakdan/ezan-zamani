extends Node
# Deneme: açılışın belirli anlarını resme alır. --klasor=YOL --anlar=1.5,3.4
func _ready() -> void:
	var d := {}
	for s in OS.get_cmdline_user_args(): d[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var k := CanvasLayer.new(); add_child(k); var a := Acilis.new(); a.elle = true; a.kadin = d.has("--kadin"); k.add_child(a)
	if d.has("--film"): # 30 kare/sn, ses sonradan eklenir
		for i in int(Acilis.SURE * 30):
			a.an = i / 30.0; a.queue_redraw(); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(d["--klasor"] + "/f_%04d.jpg" % i, 0.92)
		print("resim film"); get_tree().quit(); return
	for z: String in d["--anlar"].split(","):
		a.an = z.to_float(); a.queue_redraw(); await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(d["--klasor"] + "/ac_" + z + ".png")
	print("resim acilis"); get_tree().quit()
