## WeaponDef — weapon definition resource. WEAPON_MASTER_PLAN Part 1 (D1/D2/D7).
##
## Mirrors BombDef's shape exactly (plain object + from_json() factory, not a
## Godot Resource), which itself mirrors PropDef — the fourth use of one proven
## pattern, not a new one.
##
## D1: a weapon that touches the scenario declares a DELIVERY SHAPE plus a STEP
## FALLOFF TABLE. `step_multipliers` is the generalisation of
## BombDef.ring_multipliers: index 0 is the weapon's own GU (full effect), each
## further index one step outward along whatever "outward" means for that shape,
## and the table's LENGTH is the weapon's range. What varies between a grenade,
## a shotgun and a rifle is only what one step means:
##   RADIAL — a wall-aware BFS ring (BlastCalculator.flood_gu_rings)
##   CONE   — the same BFS, gated to a wedge around a facing (flood_gu_cone)
##   LINE   — penetration depth along a ray (not built yet)
##   NONE   — no voxel damage at all; the effect belongs to perception/noise/AI
##
## Deliberately carries only fields something actually consumes today. Rarity,
## firerate, ammo and AP cost are NOT here — WEAPON_MASTER_PLAN D9 defers them,
## and a speculative field that nothing reads is a field that rots. (The burst of
## an automatic, `burst_*`, is the one rate here: the shot plays and lands by it,
## its numbers provisional until GAMEPLAY-01.)
class_name WeaponDef

const JsonFileRef = preload("res://godot/scripts/systems/json_file.gd")

## D1's four delivery shapes. Stored as a String in JSON (authoring stays
## readable) and validated on load — an unknown value loud-fails rather than
## silently defaulting to something destructive.
const DELIVERY_RADIAL := "RADIAL"
const DELIVERY_CONE := "CONE"
const DELIVERY_LINE := "LINE"
const DELIVERY_NONE := "NONE"
const VALID_DELIVERIES: Array[String] = [
	DELIVERY_RADIAL, DELIVERY_CONE, DELIVERY_LINE, DELIVERY_NONE,
]

var id: String
var delivery: String = DELIVERY_NONE
## Index 0 = the weapon's own GU, each further index one step outward; the
## table's size IS the weapon's range in GU. Same contract as
## BombDef.ring_multipliers, which is what makes bombs/*.json migratable.
var step_multipliers: Array[float] = []
## CONE only — half-angle of the wedge, measured in GU space around the facing.
## D2: this IS the weapon's accuracy. Tighter = more accurate = narrower cone.
var cone_half_angle_deg: float = 0.0
## D2's calibre/punch knob: multiplies MaterialResistanceTable.destroy_factor,
## so a heavier round beats concrete where a lighter one only scratches it.
## 1.0 = exactly as destructive as a grenade against the same material.
var destroy_multiplier: float = 1.0
## D30: the weapon's base term in the ShotPunchTable coefficient — what ONE
## projectile of this weapon is worth before skill, distance, luck and material
## resistance apply. Deliberately SEPARATE from destroy_multiplier because the
## two answer different questions: destroy_multiplier scales a GROUP fraction
## (how much of a ring group converts), punch scales a SINGLE point impact.
## The shotgun is what forces the split — 0.6 is right as a group scalar, but
## each of its 24 pellets is individually feeble (*"cada tiro da shotgun tem seu
## próprio dado, mas individualmente tem menos potência do que outros tiros
## singulares"*). Falls back to destroy_multiplier when the JSON omits it, so a
## definition written before this field keeps its old relative strength instead
## of silently reading as 0.
var punch: float = 1.0
## D14/D27: how many independent projectiles one shot fires — sniper 1,
## shotgun ~8, pistol 1. Each rolls its own hit, its own impact point
## (BlastCalculator.select_cone_pellet_impacts()), its own damage tier
## (apply_point_impact()). Default 1 covers every single-projectile weapon
## without needing the field in every JSON.
var projectile_count: int = 1
## W-TUNE-02 (Director, 2026-08-20): how much of the neighbouring wall goes with
## this round's hole, as a share of ShotPunchTable's punch-driven ramp. 1.0 is a
## round that fragments what it breaches (a rifle); 0.0 is one that punches a
## clean single-voxel hole (a pistol — and each individual shotgun pellet, whose
## character is 24 separate marks, not one crater).
##
## It is a WEAPON axis rather than a function of punch because punch cannot
## express it: a pistol in wood and a rifle in concrete land in overlapping punch
## bands, and the Director wants one voxel from the first and five from the
## second. Default 1.0 keeps every definition written before this field exactly
## as destructive as it was.
var blowout: float = 1.0
## SOOT-VARY 3 (Director, 2026-09-22 plan): how far this weapon's scorch reaches
## from each voxel it touched, in voxel steps (L1). Falls back to Room's old flat
## default (3) so a definition written before this field keeps its old spread.
var soot_radius: int = 3
var gameplay: Dictionary = {}
var tags: Array[String] = []

## HERITAGE T2 W1 (2026-11-11) — what the weapon LOOKS like, in one row for every copy of it: in the Agent's hand, on
## the floor, on a table, as a pickup (`"model"` in `weapons/<id>.json`). Ruling (Director, 2026-11-11): a weapon is
## ALWAYS the size it was given in the Agent's hands. `size_certified` is the day that size was set by hand with the
## figure holding it (MOVEMENT_MASTER_PLAN §9 item 7); "" = not yet, and such a weapon WARNS when its row loads.
var model_path: String = ""
var surface_materials: Dictionary = {}
## Where the Tripo figure holds it: the bone, the offset in the bone's frame (figure units) and the scale (1.0 once the
## size is certified, the proportion being baked into the model).
var hand_bone: String = "RightHand"
var hand_pos: Vector3 = Vector3.ZERO
var hand_scale: float = 1.0
var size_certified: String = ""
## HERITAGE T2 W4 — the muzzle: where a round leaves, a point of the MODEL (its own units, the barrel along +X), measured
## once off the mesh (the front face of the barrel / slide). A shot starts at this point carried by the gun's real
## placement in the hand, never at a world coordinate. Vector3.INF = not measured (the shot falls back to the old anchor).
var muzzle: Vector3 = Vector3.INF
## The grip the old r3d_live rig holds this weapon with ("shotgun" / "pistol"); "" = it has none, and the figure keeps
## what it holds (`ActorPose.set_weapon`).
var held_as: String = "shotgun"
## MOVEMENT §11.6 step 2 (Director, 2026-11-17): a model of a hold FAMILY is held like the family's reference weapon. `held_like`
## names it ("" = this row is held by its own placement). Its grip is EXPLICIT PER FIGURE (Director, 2026-11-17: "explícitos"):
## `held_like.figures.<figure>` = {scale, pos, quat}, this model's own frame in the reference model's frame, read off that
## figure's lab file by `family_lab.py readback`, so the reference's placement at every stop of the family's timeline places this
## model by one product. No figure inherits another's: a figure the row does not name is said at load (not certified on that body).
var held_like: String = ""
## A long gun with a draw of its OWN (Director, 2026-11-26): `model.draw` names its timeline (`ASSETS/ANIMATIONS/sequences/<figure>/<draw>.json`),
## its model placed by that timeline itself; a figure with no such file draws it on the family's timeline at its `held_like` place. "" = the family's.
var draw: String = ""
## A melee row's IDLE (MOVEMENT 2026-12-04, the clubs): `model.idle` names a looping clip (`ASSETS/ANIMATIONS/sequences/<figure>/<idle>.json`,
## `TripoFigure.loop_clip`) whose first frame is the draw's last stop: held at its grip the body plays it instead of standing still. "" = none.
var idle: String = ""
## A melee row's SWING (2026-12-13): `model.swing`, a one-shot clip of the game set (`ActorPose.play_one_shot`); "" = the row strikes nothing yet.
var swing: String = ""
var held_rel_figures: Dictionary = {}   ## figure -> Transform3D

## MOVEMENT §11.6 step 5 (Director, 2026-11-17): how the shot LOOKS, per row (`fx`): what flashes at the muzzle (`powder` the
## pistol's fire and smoke, `energy` a flash of `fx_color`, `none`), whether a spent case is thrown, and what leaves the muzzle:
## `tracer` (the round's streak, D21's first amendment), `bolt` (an energy streak of `fx_color`), or a body of its own that flies
## the whole way and BITES (D21's second amendment): `dart` and `probes` stay on the map and in the save, `hook` winds back on its
## line, `flare` falls burning. `fx_part` names the piece of the MODEL that flies (a node, or a surface by its material's name),
## hidden on the gun from the shot until the weapon is put away; `fx_string` the bow string that snaps forward; `fx_spin` the
## surface that turns while a line winds back. Decoration only: none of it decides where a shot lands.
const FX_FLASHES: Array[String] = ["powder", "energy", "none"]
const FX_PROJECTILES: Array[String] = ["tracer", "bolt", "dart", "probes", "hook", "flare"]
var fx_flash: String = "powder"
var fx_case: bool = true
var fx_projectile: String = "tracer"
var fx_color: Color = Color(1.0, 0.93, 0.72)
var fx_part: String = ""
var fx_string: String = ""
var fx_spin: String = ""

## MOVEMENT §11.6 step 5 (Director, 2026-12-03: *"3 tiros, 0,08 s"*, *"Um buraco por tiro"*, the submachine guns and the assault rifles): an automatic's
## trigger fires a BURST (`burst` in the row): `burst_count` rounds `burst_interval_s` apart, each a round of its own (its own punch, its own hole, landing
## when its tracer does), each one after the first `burst_climb_deg` higher than the one before it (the muzzle's climb: rows on the wall at its distance).
## PROVISIONAL: the count, the rate and the climb are GAMEPLAY-01's (WEAPON D9). A count of 1 is a single shot, every row without the section.
var burst_count: int = 1
var burst_interval_s: float = 0.0
var burst_climb_deg: float = 0.0
## Each round's kick as a share of the hold's recoil profile (`ActorRecoil3D`; a burst's kicks add up). Director, 2026-12-03: today's is the
## MAXIMUM; better weapons, or the agent's strength / dexterity (GAMEPLAY-01), will soften it. 1.0 = a single shot's kick.
var burst_kick: float = 1.0


## Factory: parse WeaponDef from a JSON dict — same contract as
## BombDef.from_json()/PropDef.from_json().
static func from_json(data: Dictionary) -> WeaponDef:
	var def := WeaponDef.new()
	def.id = String(data.get("id", ""))

	def.delivery = String(data.get("delivery", DELIVERY_NONE))
	if not VALID_DELIVERIES.has(def.delivery):
		push_error("[WeaponDef] '%s': unknown delivery '%s' — expected one of %s" %
			[def.id, def.delivery, VALID_DELIVERIES])
		return def

	def.step_multipliers = []
	for m in data.get("step_multipliers", []):
		def.step_multipliers.append(float(m))

	def.cone_half_angle_deg = float(data.get("cone_half_angle_deg", 0.0))
	def.destroy_multiplier = float(data.get("destroy_multiplier", 1.0))
	def.punch = float(data.get("punch", def.destroy_multiplier))
	def.projectile_count = int(data.get("projectile_count", 1))
	def.blowout = float(data.get("blowout", 1.0))
	def.soot_radius = int(data.get("soot_radius", 3))
	def.gameplay = data.get("gameplay", {})

	def.tags = []
	for tag in data.get("tags", []):
		def.tags.append(String(tag))

	def.held_as = String(data.get("held_as", "shotgun"))
	var fx: Variant = data.get("fx", {})
	if fx is Dictionary:
		var f: Dictionary = fx
		def.fx_flash = String(f.get("flash", "powder"))
		def.fx_case = bool(f.get("case", true))
		def.fx_projectile = String(f.get("projectile", "tracer"))
		def.fx_part = String(f.get("part", ""))
		def.fx_string = String(f.get("string", ""))
		def.fx_spin = String(f.get("spin", ""))
		var c: Array = f.get("color", [])
		if c.size() == 3:
			def.fx_color = Color(float(c[0]), float(c[1]), float(c[2]))
		elif not c.is_empty():
			push_error("[WeaponDef] '%s': fx.color wants three numbers (r, g, b), got %s: the default is kept" % [def.id, str(c)])
		if not FX_FLASHES.has(def.fx_flash):
			push_error("[WeaponDef] '%s': fx.flash '%s' is not one of %s: 'powder' is used" % [def.id, def.fx_flash, FX_FLASHES])
			def.fx_flash = "powder"
		if not FX_PROJECTILES.has(def.fx_projectile):
			push_error("[WeaponDef] '%s': fx.projectile '%s' is not one of %s: 'tracer' is used" % [def.id, def.fx_projectile, FX_PROJECTILES])
			def.fx_projectile = "tracer"
	else:
		push_error("[WeaponDef] '%s': fx must be an object, got %s: the defaults are used" % [def.id, str(fx)])
	var burst: Variant = data.get("burst", {})
	if burst is Dictionary:
		var b: Dictionary = burst
		if not b.is_empty():
			var count: int = int(b.get("count", 1))
			var interval: float = float(b.get("interval_s", 0.0))
			var climb: float = float(b.get("climb_deg", 0.0))
			var kick: float = float(b.get("kick", 1.0))
			if count < 1 or (count > 1 and interval <= 0.0) or climb < 0.0 or kick < 0.0:
				push_error("[WeaponDef] '%s': burst wants count >= 1, interval_s > 0, climb_deg >= 0 and kick >= 0, got %s: it fires single shots" % [def.id, str(b)])
			elif count > 1 and def.delivery != DELIVERY_LINE:
				push_error("[WeaponDef] '%s': a burst is a LINE weapon's rounds, this one is %s: it fires single shots" % [def.id, def.delivery])
			else:
				def.burst_count = count
				def.burst_interval_s = interval
				def.burst_climb_deg = climb
				def.burst_kick = kick
	else:
		push_error("[WeaponDef] '%s': burst must be an object, got %s: it fires single shots" % [def.id, str(burst)])
	var model: Variant = data.get("model", null)
	if model is Dictionary:
		var m: Dictionary = model
		def.model_path = String(m.get("path", ""))
		def.surface_materials = m.get("surface_materials", {})
		def.size_certified = String(m.get("size_certified", ""))
		def.draw = String(m.get("draw", ""))
		def.idle = String(m.get("idle", ""))
		def.swing = String(m.get("swing", ""))
		if m.has("muzzle"):
			def.muzzle = JsonFileRef.vector3(m.get("muzzle"), Vector3.INF, "weapon '%s' muzzle" % def.id, [])
		var hand: Variant = m.get("hand", {})
		if hand is Dictionary:
			var h: Dictionary = hand
			def.hand_bone = String(h.get("bone", "RightHand"))
			def.hand_pos = JsonFileRef.vector3(h.get("pos", [0.0, 0.0, 0.0]), Vector3.ZERO, "weapon '%s' hand pos" % def.id, [])
			def.hand_scale = float(h.get("scale", 1.0))
		var like: Variant = m.get("held_like", null)
		if like is Dictionary:
			var l: Dictionary = like
			def.held_like = String(l.get("weapon", ""))
			var figs: Variant = l.get("figures", {})
			if figs is Dictionary:
				for fig: String in (figs as Dictionary):
					def.held_rel_figures[fig] = _rel_of((figs as Dictionary)[fig], def.id)
			for fig: String in TripoFigure.FIGURES:
				if not def.held_rel_figures.has(fig):
					push_warning("[WeaponDef] '%s': no grip on the %s (model.held_like.figures.%s): not certified on that body, it is drawn at the reference's place" % [def.id, fig, fig])
		if def.model_path != "" and def.size_certified == "":
			push_warning("[WeaponDef] '%s': its size in the Agent's hands is not certified yet (MOVEMENT_MASTER_PLAN §9 item 7): it is drawn at its model's own size" % def.id)

	return def


## A grenade launcher (MV-6, 2026-11-27): its row's `gameplay.class` is "launcher". It is drawn like a long gun to the hip only, and fires the
## hand grenade's bomb along the hand grenade's arc (`GrenadeController`), from the muzzle.
func is_launcher() -> bool:
	return String(gameplay.get("class", "")) == "launcher"


## A melee weapon (MV-6, 2026-12-03: the clubs, M2): its row's `gameplay.class` is "melee". It is drawn on its own timeline to its grip (the
## timeline's end) and held there; it fires nothing (`delivery` NONE): its attacks, the swings on an adjacent GU and the throw (`WEAPON` D45),
## are their own animations, not built yet.
func is_melee() -> bool:
	return String(gameplay.get("class", "")) == "melee"


## Whether a trigger fires a burst of several rounds (`burst_count` > 1).
func is_burst() -> bool:
	return burst_count > 1


## A long gun fired from the HIP alone (Director, 2026-12-01, the lightning gun: *"a gente vai fazer só o tiro do HIP por padrão"*; `WEAPON` D43):
## its row's `gameplay.stances` is ["hip"]. No hip / aim choice; the draw stops at the hip, which is its timeline's end.
func hip_only() -> bool:
	var s: Variant = gameplay.get("stances", [])
	return s is Array and (s as Array).size() == 1 and String((s as Array)[0]) == "hip"


## The model's frame in its family reference's frame, on the figure `figure` (its own when the row has one, else the shared one).
## IDENTITY (the reference's own place) when the row names no grip for that figure, which its load already said.
func held_rel_for(figure: String) -> Transform3D:
	return held_rel_figures.get(figure, Transform3D.IDENTITY)


static func _rel_of(l: Dictionary, id: String) -> Transform3D:
	var q: Array = l.get("quat", [0.0, 0.0, 0.0, 1.0])
	if q.size() != 4:
		push_error("[WeaponDef] '%s': model.held_like.quat wants four numbers (x, y, z, w), got %s" % [id, str(q)])
		return Transform3D.IDENTITY
	var quat := Quaternion(float(q[0]), float(q[1]), float(q[2]), float(q[3])).normalized()
	var pos: Vector3 = JsonFileRef.vector3(l.get("pos", [0.0, 0.0, 0.0]), Vector3.ZERO, "weapon '%s' held_like pos" % id, [])
	return Transform3D(Basis(quat).scaled(Vector3.ONE * float(l.get("scale", 1.0))), pos)


## World units per model unit, everywhere this weapon is drawn: the Tripo figure's own scale (the model is held in the
## figure's units) times the hand scale. The one size of the ruling: the hand, the floor, the table and the pickup.
func world_scale() -> float:
	return TripoFigure.WORLD_SCALE * hand_scale


## The weapon's box in world units when its model is turned by `rotation_deg` (a table copy lies flat): the size it has in
## the Agent's hands, measured off the model. Vector3.ZERO when it has no model or the model does not load.
func world_size(rotation_deg: Vector3 = Vector3.ZERO) -> Vector3:
	if model_path == "":
		return Vector3.ZERO
	return PropModelFit.native_size(model_path, rotation_deg) * world_scale()

