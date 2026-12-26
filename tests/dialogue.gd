extends SceneTree

# Run from the project root with godot --headless --script tests/dialogue.gd.
func _initialize():
	validate.call_deferred()

func validate():
	var preview = load("res://game/dialogue/dialogue_preview.tscn").instantiate()
	root.add_child(preview)
	var books := 0
	var entries := 0
	for i in preview.GROUPS.size():
		preview.select_group(i)
		for j in preview.source.item_count:
			preview.select_book(j)
			books += 1
			var book = preview.book
			assert(preview.cues.item_count > 0, book.resource_path)
			var id: String = book.resource_path.get_file().get_basename()
			var scene := ""
			match preview.category_id:
				"enemies", "bosses": scene = "res://game/enemies/%s.tscn" % id
				"merchants": scene = "res://game/encounters/%s_merchant.tscn" % id
			if not scene.is_empty():
				var actor = load(scene).instantiate()
				assert(actor.dialogue_book.resource_path == book.resource_path, scene)
				if preview.category_id != "merchants":
					for wounded in [true,false]:
						actor.was_attacked = wounded
						for index in 3:
							actor.talk_reply(index,true)
							actor.talk_reply(index,false)
				actor.free()
			for k in preview.cues.item_count:
				preview.select_cue(k)
				for option in preview.pool.size():
					preview.select_variant(option)
					for page in preview.pages.size():
						preview.show_page(page)
						entries += 1
						if "{" in preview.label.text:
							push_warning("Check placeholders in %s / %s" % [book.resource_path,preview.field])
			await process_frame
	print("PASS ",books," dialogue resources and ",entries," preview entries")
	preview.queue_free()
	await process_frame
	quit()
