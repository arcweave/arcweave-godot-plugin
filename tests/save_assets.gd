## Saves and loads ArcweaveAssets with and without an API key saved by an older version of the plugin. api_key_tests.gd
## runs it in a new Godot process and checks that its output has no errors, since Godot prints some errors only once per
## process, eg. that _get_property_list() should return Array[Dictionary], so the other tests could hide them.
extends SceneTree

const TEST_DIR = "user://arcweave_tests"

func _initialize():
	ArcweaveAsset.user_settings_path = TEST_DIR + "/settings.cfg"
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var saved := 0
	for key in ["", "legacy-key"]:
		for extension in ["tres", "res"]:
			var asset = ArcweaveAsset.new()
			asset.project_hash = "hash"
			asset.project_settings = {"name": "Project"}
			asset.set("api_key", key)
			var path = TEST_DIR + "/saved_" + ("with" if key else "without") + "_key." + extension
			if ResourceSaver.save(asset, path) != OK:
				printerr("Could not save ", path)
				continue
			var loaded = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			DirAccess.remove_absolute(path)
			if loaded == null or loaded.get_legacy_api_key() != key:
				printerr("The key of ", path, " is not loaded")
				continue
			saved += 1
	print("Saved " + str(saved) + " assets")
	quit(0 if saved == 4 else 1)
