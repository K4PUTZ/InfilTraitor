## Texture Resolver — Fallback chain for baked facade sources
## Part of BAKING_MASTER_PLAN: §4.2 TextureResolver
## The texture contract: ASSETS/ART_SPECIFICATIONS.md (the baking era's: docs/history/TEXTURE_CATALOG.md)

class_name TextureResolver

enum Tier { USER, DEFAULT, NONE }

class ResolvedTexture:
	var image: Image
	var tier: Tier
	
	func _init(p_image: Image, p_tier: Tier) -> void:
		image = p_image
		tier = p_tier


const MAX_FILE_SIZE_BYTES: int = 10 * 1024 * 1024  # 10 MB

## ASSET_TREE_REFORM (Director, 2026-08-21): one folder per material. Both tiers
## nest the same way, so a downloadable material pack is a DIRECTORY on either
## side rather than files scattered through a flat folder shared with every other
## material — which is the seam the procedural per-playthrough vision runs on.
##
## ⚠️ The user tier stays under `user://textures/` and is NOT renamed to
## `user://materials/`: that path is already taken by
## MaterialResistanceTable.USER_MATERIALS_DIR, which reads the JSON rows. Two
## different things under one name is the `ground_concrete`/`concrete`
## duplicate-row bug waiting to happen again.
var tex_user_dir: String = "user://textures/"
var tex_default_dir: String = "res://ASSETS/materials/"
var log_lines: PackedStringArray = []

## Constructor with optional path overrides (for testing)
func _init(p_user_dir: String = "", p_default_dir: String = "") -> void:
	if p_user_dir:
		tex_user_dir = p_user_dir
	if p_default_dir:
		tex_default_dir = p_default_dir


## Single entry point: resolve a texture by ID.
## Returns ResolvedTexture with image (or null) and tier.
## Logs evidence at every step.
##
## ASSET_TREE_REFORM: `material_folder` is the subdirectory the art lives in —
## `resolve("facade_concrete", "concrete")` reads
## `res://ASSETS/materials/concrete/facade_concrete.png`.
##
## ⚠️ IT IS A PARAMETER RATHER THAN SOMETHING DERIVED FROM `texture_id`, and the
## reason is measurable rather than stylistic: the id and the folder look
## redundant (`facade_concrete` in `concrete/`) but they are not the same string
## in every case this function serves. `texture_resolver_selftest.gd` resolves
## `facade_stone_base`, `facade_rgb_bad`, `facade_wrong_dims` out of flat temp
## directories, and splitting the id would send those looking in `stone_base/`.
## Defaulting to "" keeps every such caller — and any future non-material texture
## — on the flat lookup they already have.
##
## The production caller is `Board3DLive`'s facade load, which has the material in hand.
## A site that forgets to pass it gets Tier.NONE, which renders silently wrong — the
## reform's acceptance gate was the 2D bake's 363-atom export diff, not a screenshot.
func resolve(texture_id: String, material_folder: String = "") -> ResolvedTexture:
	_log("")  # blank line for readability
	_log("Attempting to resolve: %s (folder %s)" % [texture_id, material_folder if material_folder != "" else "<flat>"])
	
	# Attempt user:// tier (try PNG first, then WebP)
	for ext in [".png", ".webp"]:
		var user_path := _tier_path(tex_user_dir, material_folder, texture_id + ext)
		var img := _try_load_and_validate(user_path, "USER")
		if img:
			_log("[RESOLVER] %s resolved from USER%s (dims %dx%d)" % [texture_id, ext, img.get_width(), img.get_height()])
			return ResolvedTexture.new(img, Tier.USER)
	
	# Attempt res://ASSETS/materials/ tier (try PNG first, then WebP)
	for ext in [".png", ".webp"]:
		var default_path := _tier_path(tex_default_dir, material_folder, texture_id + ext)
		var img := _try_load_and_validate(default_path, "DEFAULT")
		if img:
			_log("[RESOLVER] %s resolved from DEFAULT%s (dims %dx%d)" % [texture_id, ext, img.get_width(), img.get_height()])
			return ResolvedTexture.new(img, Tier.DEFAULT)
	
	# Fallback: material-only
	_log("[RESOLVER] %s UNRESOLVED; wall will use MATERIAL-ONLY rendering" % texture_id)
	return ResolvedTexture.new(null, Tier.NONE)


## <tier dir>/<material folder>/<file>, or <tier dir>/<file> when no folder was
## given. One helper so the two tiers cannot drift apart — the whole point of the
## reform is that they nest identically.
func _tier_path(tier_dir: String, material_folder: String, file_name: String) -> String:
	if material_folder == "":
		return tier_dir.path_join(file_name)
	return tier_dir.path_join(material_folder).path_join(file_name)


## Try to load and validate an image from the given path.
## Returns the Image if valid, null otherwise.
## Logs each step (skip reason or success).
func _try_load_and_validate(path: String, tier_name: String) -> Image:
	# Convert path for file checking (handle both res:// and user:// paths)
	var check_path: String = path
	if path.begins_with("res://"):
		# For res:// paths, use ResourceLoader
		if not ResourceLoader.exists(check_path):
			_log("  [%s] File not found: %s" % [tier_name, path])
			return null
	elif path.begins_with("user://"):
		# For user:// paths, use FileAccess
		if not FileAccess.file_exists(check_path):
			_log("  [%s] File not found: %s" % [tier_name, path])
			return null
	else:
		# Unknown path scheme
		_log("  [%s] Unknown path scheme: %s" % [tier_name, path])
		return null
	
	# Try to load the image
	var load_err: Array = []
	var img: Image = ImageSource.load_image(path, load_err)
	if img == null:
		_log("  [%s] Decode failed (%s): %s" % [tier_name, error_string(load_err[0]), path])
		return null
	
	# Check file size (use a heuristic: image memory footprint)
	var file_size_estimate := img.get_width() * img.get_height() * 4  # RGBA estimate
	if file_size_estimate > MAX_FILE_SIZE_BYTES:
		_log("  [%s] Exceeds size cap (~%d MB): %s" % [tier_name, int(float(file_size_estimate) / (1024.0 * 1024.0)), path])
		return null
	
	# Validate grayscale (all pixels: R == G == B) — B2 scopes this to wall/ceiling
	# facades; "slab_" sources (D20, renamed from "ground_") are the floor-bake
	# full-color exception (see BAKE_SYSTEM_REFERENCE.md B2) and skip this
	# check on purpose. "macro_" (R3D-SURFACES) is colour by design too — its
	# whole job is a hue/brightness drift, which a grayscale check would reject
	# outright.
	var filename := path.get_file()
	var is_colour_source: bool = filename.begins_with("slab_") or filename.begins_with("macro_") or filename.begins_with("emblem_")   # ACTOR D95: a coat's emblem is full colour
	if not is_colour_source and not _is_grayscale(img):
		_log("  [%s] Not grayscale (colored facades violate D9); rejected: %s" % [tier_name, path])
		return null
	
	# Validate dimensions (category inferred from filename)
	if not _validate_dimensions(path, img):
		_log("  [%s] Dimension contract violation: %s" % [tier_name, path])
		return null
	
	# All checks passed
	_log("  [%s] Validation PASS: %s" % [tier_name, path])
	return img


## Check if image is purely grayscale (all pixels have R == G == B)
func _is_grayscale(img: Image) -> bool:
	# Sample every Nth pixel for speed (not every pixel)
	var step := maxi(1, int(float(img.get_width() * img.get_height()) / 1000.0))  # ~1000 samples
	var y := 0
	while y < img.get_height():
		var x := 0
		while x < img.get_width():
			var pixel := img.get_pixel(x, y)
			# Allow small tolerance for JPEG artifacts (±1/255 ≈ 0.004)
			var tolerance := 0.01
			if abs(pixel.r - pixel.g) > tolerance or abs(pixel.g - pixel.b) > tolerance:
				return false
			x += step
		y += step
	return true


## Validate image dimensions match the contract for its category.
## Category is inferred from filename prefix.
func _validate_dimensions(path: String, img: Image) -> bool:
	var filename := path.get_file()
	var expected_w: int
	var expected_h: int
	
	# Infer category from filename
	if filename.begins_with("facade_"):
		expected_w = 64 * GeometryCoords.TEX_AUTHORING_N
		expected_h = 32 * GeometryCoords.TEX_AUTHORING_N
	elif filename.begins_with("slice_"):
		expected_w = 8 * GeometryCoords.TEX_AUTHORING_N
		expected_h = 8 * GeometryCoords.TEX_AUTHORING_N
	elif filename.begins_with("fracture_"):
		# ⚠️ A FRACTURE SHEET IS FREE-SIZE, AND THIS BRANCH EXISTS ONLY TO SAY SO.
		#
		# It used to enforce the facade page (64x32 voxels = 1024x512) because
		# G-D21 had the sheet riding the facade compositing path, re-anchored by
		# offsetting (column_in_run, level). CRACK-02 / G-D27 took the crack out
		# of the atlas entirely: it is a SPRITE over the pane, scaled by
		# GlassCrack.SHEET_SPAN_*, so its pixel dimensions carry no contract at all
		# — only its aspect matters, and that is the artist's business.
		#
		# The branch has to stay: an unrecognised prefix returns FALSE, which
		# rejects the file into Tier.NONE and the generic atlas with nothing above
		# a WARN — the exact silent failure GLASS_MASTER_PLAN §13.3 names. The
		# grayscale check above still applies (a sheet is a pattern source, B2) and
		# check_decal.py owns the art gate.
		return true
	elif filename.begins_with("slab_"):
		# Isotropic floor plane: the 2D bake's `resolve_flat()` folded both axes at
		# 64 columns, so 64 * TEX_AUTHORING_N is the addressable domain
		# on BOTH axes (unlike the wall facade's anisotropic 64x32).
		expected_w = 64 * GeometryCoords.TEX_AUTHORING_N
		expected_h = 64 * GeometryCoords.TEX_AUTHORING_N
	elif filename.begins_with("macro_"):
		# R3D-SURFACES — the small, shared, large-period modulation map. Fixed size, not
		# TEX_AUTHORING_N-derived: it carries no per-voxel texel contract (it is sampled at a
		# ~61 GU period, not 1:1 with the board's texel density), only a resolution that keeps
		# it small and its own low-frequency content legible.
		expected_w = 256
		expected_h = 256
	elif filename.begins_with("emblem_"):
		# ACTOR D95 — a garment's emblem (the logo alone, resolved from `emblems/`): free size within bounds, but it MUST carry transparency: an opaque
		# emblem is a new patch of cloth, not a mark, and the shader's alpha is the only thing that lets the coat show around it.
		return _validate_emblem(img)
	else:
		_log("    WARN: unrecognized category prefix in filename: %s" % filename)
		return false
	
	var actual_w := img.get_width()
	var actual_h := img.get_height()
	
	if actual_w != expected_w or actual_h != expected_h:
		_log("    Expected %dx%d, got %dx%d" % [expected_w, expected_h, actual_w, actual_h])
		return false
	
	return true


## ACTOR D95: an emblem is RGBA with some transparent pixel, its long side between EMBLEM_MIN_SIDE and EMBLEM_MAX_SIDE (the 10 MB cap above also applies).
const EMBLEM_MIN_SIDE: int = 16
const EMBLEM_MAX_SIDE: int = 1024

func _validate_emblem(img: Image) -> bool:
	var long_side: int = maxi(img.get_width(), img.get_height())
	if long_side > EMBLEM_MAX_SIDE or mini(img.get_width(), img.get_height()) < EMBLEM_MIN_SIDE:
		_log("    Emblem %dx%d outside %d..%d px" % [img.get_width(), img.get_height(), EMBLEM_MIN_SIDE, EMBLEM_MAX_SIDE])
		return false
	if img.detect_alpha() == Image.ALPHA_NONE:
		_log("    Emblem has no transparency (an opaque logo is a patch, not a mark)")
		return false
	return true


## Log a message to console and append to log_lines.
func _log(msg: String) -> void:
	print(msg)
	log_lines.append(msg)


## Return the full log transcript.
func get_log() -> PackedStringArray:
	return log_lines.duplicate()


## Return the log as a single string (for easier inspection).
func get_log_string() -> String:
	return "\n".join(log_lines)
