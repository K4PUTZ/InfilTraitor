## mapfile_roundtrip_selftest.gd — Comprehensive round-trip and migration testing
##
## Tests:
## 1. Basic round-trip: save spec -> load -> verify structural equality
## 2. Tolerant round-trip: unknown section preservation (M3)
## 3. Migration RED (missing migration fails loudly) + GREEN (migration present succeeds)

extends SceneTree

var MapSectionRegistryClass = preload("res://godot/scripts/world/maps/persistence/map_section_registry.gd")
var MapSectionsV1Class = preload("res://godot/scripts/world/maps/persistence/map_sections_v1.gd")
var MapFileServiceClass = preload("res://godot/scripts/world/maps/persistence/map_file_service.gd")

func _init() -> void:
	print("\n" + "=".repeat(70))
	print("MAPFILE ROUNDTRIP TEST")
	print("=".repeat(70) + "\n")

	var all_pass = true

	if not _test_basic_roundtrip():
		all_pass = false
	if not _test_tolerant_unknown_section():
		all_pass = false
	if not _test_migration_red_then_green():
		all_pass = false
	if not _test_nested_directory_save():
		all_pass = false
	if not _test_roofs_section():
		all_pass = false
	if not _test_actors_officers():
		all_pass = false
	if not _test_actors_bodies():
		all_pass = false

	print("\n" + "=".repeat(70))
	if all_pass:
		print("MAPFILE ROUNDTRIP: ALL TESTS PASS")
	else:
		print("MAPFILE ROUNDTRIP: SOME TESTS FAILED")
	print("=".repeat(70) + "\n")
	quit(0 if all_pass else 1)

## Test 6 (2026-11-08): `actors.officers` (the indices into `guards` of the field officers) survives a save and a load, and a map that never names one does NOT
## gain the key (it round-trips byte for byte). JSON numbers come back as floats: the compiler compares as ints (`MapCompiler._build_enemy_defs`).
func _test_actors_officers() -> bool:
	print("[TEST 6] actors.officers: kept when present, absent when not\n")
	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var service = MapFileServiceClass.new(registry)
	var path: String = "user://test_officers.map.json"
	var base = {"id": "OFFICERS_MAP", "meta": {"title": "Officers"}, "sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"actors": {"v": 1, "agent_start": [1, 1], "guards": [[[3, 3], [4, 3]], [[6, 6], [7, 6]]], "officers": [1]},
	}}
	var saved = service.save_file(path, base)
	if not saved["ok"]:
		print("  ✗ save failed: %s" % saved["errors"])
		return false
	var loaded = service.load_file(path)
	if not loaded["ok"]:
		print("  ✗ load failed: %s" % loaded["errors"])
		return false
	var actors: Dictionary = loaded["spec"]["sections"]["actors"]
	var officers: Array = actors.get("officers", [])
	if officers.size() != 1 or int(officers[0]) != 1:
		print("  ✗ officers did not survive: %s" % [actors])
		return false
	print("  ✓ officers [1] survived the save and the load")
	var plain = {"id": "NO_OFFICERS_MAP", "meta": {"title": "Plain"}, "sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"actors": {"v": 1, "agent_start": [1, 1], "guards": [[[3, 3], [4, 3]]]},
	}}
	service.save_file(path, plain)
	var reloaded = service.load_file(path)
	DirAccess.remove_absolute(path)
	if not reloaded["ok"] or (reloaded["spec"]["sections"]["actors"] as Dictionary).has("officers"):
		print("  ✗ a map with no officers gained the key: %s" % [reloaded["spec"]["sections"]["actors"]])
		return false
	print("  ✓ a map with no officers gains no key")
	print("  PASS: actors_officers\n")
	return true


## Test 7 (2026-12-02): `actors.bodies` (an index into `guards`, as a string -> the body that guard wears, ENEMIES §12.15) survives a
## save and a load, a map that never names one does NOT gain the key, and the compiler hands each guard its body (the others none).
func _test_actors_bodies() -> bool:
	print("[TEST 7] actors.bodies: kept when present, absent when not, on the guard's def\n")
	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var service = MapFileServiceClass.new(registry)
	var path: String = "user://test_bodies.map.json"
	var base = {"id": "BODIES_MAP", "meta": {"title": "Bodies"}, "sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"actors": {"v": 1, "agent_start": [1, 1], "guards": [[[3, 3], [4, 3]], [[6, 6], [7, 6]]], "bodies": {"1": "biker_female"}},
	}}
	var saved = service.save_file(path, base)
	if not saved["ok"]:
		print("  ✗ save failed: %s" % saved["errors"])
		return false
	var loaded = service.load_file(path)
	if not loaded["ok"]:
		print("  ✗ load failed: %s" % loaded["errors"])
		return false
	var bodies: Dictionary = (loaded["spec"]["sections"]["actors"] as Dictionary).get("bodies", {})
	if bodies.size() != 1 or String(bodies.get("1", "")) != "biker_female":
		print("  ✗ bodies did not survive: %s" % [loaded["spec"]["sections"]["actors"]])
		return false
	print("  ✓ bodies {1: biker_female} survived the save and the load")
	var defs: Array[Dictionary] = MapCompiler._build_enemy_defs([[Vector2i(3, 3), Vector2i(4, 3)], [Vector2i(6, 6), Vector2i(7, 6)]],
			Vector2i.ZERO, Vector2i(1, 1), {}, Vector2i(20, 15), [], bodies)
	if defs.size() != 2 or String(defs[0]["body"]) != "" or String(defs[1]["body"]) != "biker_female":
		print("  ✗ the compiler's defs carry the wrong bodies: %s" % [defs.map(func(d: Dictionary) -> String: return String(d["body"]))])
		return false
	print("  ✓ the compiler gives guard 2 the biker_female and guard 1 none")
	var plain = {"id": "NO_BODIES_MAP", "meta": {"title": "Plain"}, "sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"actors": {"v": 1, "agent_start": [1, 1], "guards": [[[3, 3], [4, 3]]]},
	}}
	service.save_file(path, plain)
	var reloaded = service.load_file(path)
	DirAccess.remove_absolute(path)
	if not reloaded["ok"] or (reloaded["spec"]["sections"]["actors"] as Dictionary).has("bodies"):
		print("  ✗ a map with no bodies gained the key: %s" % [reloaded["spec"]["sections"]["actors"]])
		return false
	print("  ✓ a map with no bodies gains no key")
	print("  PASS: actors_bodies\n")
	return true


## Test 5 (R3D-7): the `roofs` section is REGISTERED, not merely tolerated. An unregistered section round-trips
## verbatim too, so a plain round-trip cannot tell the two apart: what only a registered owner does is give the section
## a version and a default when the file has none, and hand back the items it saved.
func _test_roofs_section() -> bool:
	print("[TEST 5] roofs: registered owner (version, default, items round-trip)\n")
	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var owner = registry.get_owner("roofs")
	if owner == null:
		print("  ✗ no owner is registered for 'roofs'")
		return false
	if owner.current_version != 1 or (owner.default_value.call() as Dictionary).get("items", null) != []:
		print("  ✗ 'roofs' owner has version %s / default %s" % [owner.current_version, owner.default_value.call()])
		return false
	var service = MapFileServiceClass.new(registry)
	var spec = {
		"id": "ROOFS_MAP", "meta": {"title": "Roofs"},
		"sections": {
			"board": {"inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
			"roofs": {"v": 1, "items": [{"gu": [3, 4], "size": [3, 2], "storeys": 3, "material": "concrete", "kind": "flat"}]},
			"actors": {"agent_start": [1, 1], "guards": []},
		},
		"procedural": null, "patches": [],
	}
	var path = "user://test_roofs_roundtrip.map.json"
	var saved = service.save_file(path, spec)
	if not saved["ok"]:
		print("  ✗ save failed: %s" % saved["errors"])
		return false
	var loaded = service.load_file(path)
	DirAccess.remove_absolute(path)
	if not loaded["ok"]:
		print("  ✗ load failed: %s" % loaded["errors"])
		return false
	var items: Array = loaded["spec"]["sections"]["roofs"]["items"]
	if items.size() != 1 or int(items[0]["storeys"]) != 3 or String(items[0]["kind"]) != "flat" \
			or int(items[0]["size"][0]) != 3 or int(items[0]["gu"][1]) != 4:
		print("  ✗ the roof did not survive the round-trip: %s" % str(items))
		return false
	print("  PASS: roofs_section\n")
	return true


## Test 1: Basic round-trip
func _test_basic_roundtrip() -> bool:
	print("[TEST 1] Basic round-trip: save → load → structural equality\n")

	var spec = {
		"id": "TEST_MAP",
		"meta": {"title": "Test", "author": "Test"},
		"sections": {
			"board": {"inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
			"walls": {"edges": [{"a": [5, 5], "b": [10, 10], "material": "stone"}]},
			"blocks": {"items": []},
			"props": {"items": []},
			"actors": {"agent_start": [1, 1], "guards": []}
		},
		"procedural": null,
		"patches": []
	}

	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var service = MapFileServiceClass.new(registry)

	var temp_path = "user://test_roundtrip.map.json"
	var save_result = service.save_file(temp_path, spec)
	if not save_result["ok"]:
		print("  ✗ Save failed: %s" % save_result["errors"])
		return false
	print("  ✓ Saved to %s" % temp_path)

	var load_result = service.load_file(temp_path)
	if not load_result["ok"]:
		print("  ✗ Load failed: %s" % load_result["errors"])
		return false
	print("  ✓ Loaded from disk")

	var loaded_spec = load_result["spec"]
	
	# Verify structural equality (field-by-field, not JSON text)
	if loaded_spec["id"] != spec["id"]:
		print("  ✗ ID mismatch: %s != %s" % [loaded_spec["id"], spec["id"]])
		return false
	
	# Note: JSON parse converts all numbers to float, so we compare numerically
	var loaded_board_size = loaded_spec["sections"]["board"]["inner_size"]
	var orig_board_size = spec["sections"]["board"]["inner_size"]
	if loaded_board_size.size() != orig_board_size.size():
		print("  ✗ Board inner_size array length mismatch")
		return false
	for i in range(orig_board_size.size()):
		if int(loaded_board_size[i]) != orig_board_size[i]:
			print("  ✗ Board inner_size[%d] mismatch: %s != %s" % [i, loaded_board_size[i], orig_board_size[i]])
			return false
	
	if loaded_spec["sections"]["walls"]["edges"].size() != spec["sections"]["walls"]["edges"].size():
		print("  ✗ Walls edges count mismatch")
		return false

	# Clean up
	DirAccess.remove_absolute(temp_path)
	print("  ✓ Structural equality verified")
	print("  PASS: basic_roundtrip\n")
	return true

## Test 2: Tolerant round-trip (unknown section preservation)
func _test_tolerant_unknown_section() -> bool:
	print("[TEST 2] Tolerant round-trip: unknown section preservation (M3)\n")

	# Hand-craft JSON with unknown section
	var json_text = """{
	"format": "infiltraitor-map",
	"schema_version": 3,
	"id": "TEST_UNKNOWN",
	"meta": {},
	"sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"walls": {"v": 2, "edges": []},
		"blocks": {"v": 1, "items": []},
		"props": {"v": 1, "items": []},
		"actors": {"v": 1, "agent_start": [0, 0], "guards": []},
		"future_section": {"v": 1, "mystery_field": true, "some_data": [1, 2, 3]}
	}
}"""

	var temp_path = "user://test_unknown_section.map.json"
	var file = FileAccess.open(temp_path, FileAccess.WRITE)
	file.store_string(json_text)
	file.close()
	print("  ✓ Written test file with unknown section")

	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var service = MapFileServiceClass.new(registry)

	var load_result = service.load_file(temp_path)
	if not load_result["ok"]:
		print("  ✗ Load failed: %s" % load_result["errors"])
		return false
	print("  ✓ Loaded file with unknown section")

	var loaded_spec = load_result["spec"]
	if not loaded_spec["sections"].has("future_section"):
		print("  ✗ Unknown section was stripped!")
		return false
	var unknown = loaded_spec["sections"]["future_section"]
	# JSON converts all numbers to float
	var some_data_int = []
	for val in unknown.get("some_data", []):
		some_data_int.append(int(val))
	if unknown.get("mystery_field") != true or some_data_int != [1, 2, 3]:
		print("  ✗ Unknown section data corrupted: mystery_field=%s, some_data=%s" % [unknown.get("mystery_field"), some_data_int])
		return false
	print("  ✓ Unknown section preserved verbatim")

	# Now save and reload to verify round-trip
	var save_result = service.save_file(temp_path, loaded_spec)
	if not save_result["ok"]:
		print("  ✗ Re-save failed: %s" % save_result["errors"])
		return false
	print("  ✓ Re-saved with unknown section intact")

	var reload_result = service.load_file(temp_path)
	if not reload_result["ok"]:
		print("  ✗ Re-load failed: %s" % reload_result["errors"])
		return false
	var reloaded_spec = reload_result["spec"]
	if not reloaded_spec["sections"].has("future_section"):
		print("  ✗ Unknown section lost on second round-trip")
		return false
	print("  ✓ Unknown section survived second round-trip")

	DirAccess.remove_absolute(temp_path)
	print("  PASS: tolerant_unknown_section\n")
	return true

## Test 3: Migration RED (missing migration fails) + GREEN (migration succeeds)
func _test_migration_red_then_green() -> bool:
	print("[TEST 3] Migration RED (missing) + GREEN (present)\n")

	# RED: Create a broken registry without the v1->v2 migration for walls
	print("  [RED] Testing broken migration chain (missing v1->v2)...")
	var red_registry = MapSectionRegistryClass.new()
	
	# Register everything except walls, which we'll register WITHOUT the v1->v2 migration
	MapSectionsV1Class.register_board(red_registry)
	MapSectionsV1Class.register_blocks(red_registry)
	MapSectionsV1Class.register_props(red_registry)
	MapSectionsV1Class.register_actors(red_registry)
	
	# Register walls at v2 but with NO migrations (broken chain)
	var SectionOwner = red_registry.SectionOwner
	red_registry.register(SectionOwner.new(
		"walls",
		2,
		func(fragment: Dictionary) -> Dictionary: return { "edges": fragment.get("edges", []) },
		func(raw: Dictionary) -> Dictionary: return { "edges": raw.get("edges", []) },
		{},  # EMPTY: no migrations!
		func() -> Dictionary: return { "edges": [] }
	))
	
	# Craft a v1 walls section
	var json_text = """{
	"format": "infiltraitor-map",
	"schema_version": 3,
	"id": "TEST_MIGRATION",
	"meta": {},
	"sections": {
		"board": {"v": 1, "inner_size": [20, 15], "buffer": 1, "floor_tile": "floor_SE"},
		"walls": {"v": 1, "edges": [{"a": [5, 5], "b": [10, 10], "material": "stone"}]},
		"blocks": {"v": 1, "items": []},
		"props": {"v": 1, "items": []},
		"actors": {"v": 1, "agent_start": [0, 0], "guards": []}
	}
}"""

	var temp_path = "user://test_migration.map.json"
	var file = FileAccess.open(temp_path, FileAccess.WRITE)
	file.store_string(json_text)
	file.close()

	var red_service = MapFileServiceClass.new(red_registry)
	var red_result = red_service.load_file(temp_path)
	
	if red_result["ok"]:
		print("  ✗ RED case should have failed but didn't!")
		DirAccess.remove_absolute(temp_path)
		return false
	if red_result["errors"].size() == 0:
		print("  ✗ RED case returned errors but they're empty!")
		DirAccess.remove_absolute(temp_path)
		return false
	
	# The error should indicate migration failure (the push_error is logged separately)
	var error_text = red_result["errors"][0]
	if "migration" not in error_text:
		print("  ✗ RED case wrong error: %s" % error_text)
		DirAccess.remove_absolute(temp_path)
		return false
	print("  ✓ RED correctly failed with: '%s'" % error_text)

	# GREEN: Now use the proper registry WITH the v1->v2 migration
	print("  [GREEN] Testing correct migration chain (with v1->v2)...")
	var green_registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(green_registry)  # This HAS the migration
	
	var green_service = MapFileServiceClass.new(green_registry)
	var green_result = green_service.load_file(temp_path)
	
	if not green_result["ok"]:
		print("  ✗ GREEN case failed: %s" % green_result["errors"])
		DirAccess.remove_absolute(temp_path)
		return false
	print("  ✓ GREEN correctly loaded")

	# Verify the migration actually ran: edge should have storeys=1 and section should be v2
	var loaded_spec = green_result["spec"]
	var walls_section = loaded_spec["sections"]["walls"]
	if walls_section["edges"].size() > 0:
		var first_edge = walls_section["edges"][0]
		if not first_edge.has("storeys"):
			print("  ✗ Migration didn't backfill storeys field")
			DirAccess.remove_absolute(temp_path)
			return false
		if first_edge["storeys"] != 1:
			print("  ✗ Migration set storeys=%s instead of 1" % first_edge["storeys"])
			DirAccess.remove_absolute(temp_path)
			return false
	print("  ✓ Migration correctly backfilled storeys=1")

	DirAccess.remove_absolute(temp_path)
	print("  PASS: migration_red_then_green\n")
	return true

## Test 4: Nested directory save (regression for directory creation fix in Item 5.2)
func _test_nested_directory_save() -> bool:
	print("[TEST 4] Nested directory save: user://maps/subtest/nested.map.json\n")

	var registry = MapSectionRegistryClass.new()
	MapSectionsV1Class.register_all(registry)
	var service = MapFileServiceClass.new(registry)

	# Create a simple spec
	var spec = {
		"id": "TEST_NESTED",
		"meta": {},
		"sections": {
			"board": {"inner_size": [10, 10], "buffer": 1, "floor_tile": "floor_SE"},
			"walls": {"edges": []},
			"blocks": {"items": []},
			"props": {"items": []},
			"actors": {"agent_start": [0, 0], "guards": []}
		}
	}

	# Save to nested path where parent directories don't exist yet
	var nested_path = "user://maps/subtest/nested.map.json"
	var save_result = service.save_file(nested_path, spec)
	
	if not save_result["ok"]:
		print("  ✗ Failed to save to nested path: %s" % save_result["errors"])
		return false
	print("  ✓ Saved to nested path: %s" % nested_path)

	# Verify file exists and is readable
	if not FileAccess.file_exists(nested_path):
		print("  ✗ File was not actually created at %s" % nested_path)
		return false
	print("  ✓ File exists at nested location")

	# Round-trip load to verify it's valid
	var load_result = service.load_file(nested_path)
	if not load_result["ok"]:
		print("  ✗ Failed to reload from nested path: %s" % load_result["errors"])
		DirAccess.remove_absolute(nested_path)
		return false
	print("  ✓ Successfully reloaded from nested path")

	# Cleanup
	DirAccess.remove_absolute(nested_path)
	# Clean up empty directory if possible
	var parent_dir = nested_path.get_base_dir()
	DirAccess.remove_absolute(parent_dir)
	
	print("  PASS: nested_directory_save\n")
	return true

