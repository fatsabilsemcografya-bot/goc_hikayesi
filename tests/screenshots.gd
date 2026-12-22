extends Node
## Görsel kontrol: her sahnenin ve ana ekranların görüntüsünü user://ekran/ altına kaydeder.
## Pencereli çalıştırılmalıdır (--headless ile görüntü alınamaz):
##   Godot_v4.7.2-stable_win64_console.exe --path <proje> res://tests/screenshots.tscn

var main: Node


func _ready() -> void:
	GameState.save_path = "user://test_ekran/kayit.json"
	GameState.backup_path = "user://test_ekran/kayit_yedek.json"
	DirAccess.make_dir_recursive_absolute("user://ekran")
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait(10)
	await _shot("00_ana_menu")
	main.show_character_select()
	await _wait(4)
	await _shot("01_karakter_secimi")
	GameState.new_game("kiz")
	Settings.instant_text = true
	for id in GameState.SCENES:
		if id == "S06":
			GameState.day = 2
		main.enter_scene(id)
		await _wait(6)
		await _shot("sahne_%s_giris" % id)
		main.runner.finished = true
		main._end_dialogue()
		await _wait(3)
		await _shot("sahne_%s" % id)
		for area in StoryDB.areas_of(id):
			main.enter_area(area)
			await _wait(6)
			await _shot("mekan_%s_giris" % area)
			main.runner.finished = true
			main._end_dialogue()
			await _wait(3)
			await _shot("mekan_%s" % area)
	# Seçili nesne adı ve konuşma kutusu portresi
	GameState.new_game("kiz")
	main.enter_scene("S02")
	await _wait(3)
	main.runner.finished = true
	main._end_dialogue()
	main.room.player.position = Vector2(175, 185)
	main.room.player.facing = Vector2.LEFT
	await _wait(8)
	await _shot("sahne_S02_secili_nesne")
	main.start_dialogue("deniz_first")
	await _wait(4)
	await _shot("konusma_portre")
	main._end_dialogue()
	GameState.new_game("erkek")
	main.enter_scene("S02")
	await _wait(4)
	main._end_dialogue()
	main.packing_ui.open()
	await _wait(4)
	await _shot("panel_valiz")
	main.packing_ui.hide()
	main.card_ui.open("S06_moves")
	await _wait(4)
	await _shot("panel_kart")
	main.card_ui.hide()
	GameState.add_note("x1", "dusundum", "Belki herkes aynı saatte geldi.", "ogretim_etkinligi")
	main._open_notebook()
	await _wait(4)
	await _shot("panel_defter")
	main._close_notebook()
	main.show_end_panel()
	await _wait(4)
	await _shot("bolum_sonu")
	main.show_activity(false)
	await _wait(4)
	await _shot("etkinlik_1")
	var act: Control = main.screen_holder.get_child(main.screen_holder.get_child_count() - 1)
	act._next()
	await _wait(4)
	await _shot("etkinlik_2")
	act._next()
	await _wait(4)
	await _shot("etkinlik_3")
	main.show_assessment("")
	await _wait(4)
	await _shot("olcme")
	main.show_settings(main.show_title)
	await _wait(4)
	await _shot("ayarlar")
	print("EKRAN: ", ProjectSettings.globalize_path("user://ekran"))
	get_tree().quit()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://ekran/%s.png" % name)
