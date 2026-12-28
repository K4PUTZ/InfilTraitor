## CoverQuery: which cover an actor has on each side of the GU he is in (MOVEMENT §11.10 B). Read off what STANDS there now, voxel by voxel, never off the map's word: a wall a blast has holed
## covers no more, a wall under a window covers up to the sill, a crate and a wall of the same height are the same cover.
## Pure: `solid` is `func(x, y, level) -> bool`, the voxel of the lattice and its level above the floor that would stop a body or a round (`Room.cover_at` hands it the store and the props).
## No `class_name`: preload it.
extends RefCounted

enum Kind { NONE, HALF, FULL }

const N: int = GeometryCoords.VOXELS_PER_UNIT_AXIS
const HALF_LEVELS: int = 4   ## a table, a bed, a sill: he is behind it on one knee
const FULL_LEVELS: int = 8   ## a storey, a crate: he is behind it standing (the catalogue's `gameplay.cover`)
const SIDEWAYS: float = 0.2   ## a side less than this toward the target (a cosine) is not between them
const SEES_ROUND: float = 0.2 ## what an end is worth against a side that is more between them
const STRAIGHT: float = 0.05  ## the target less than this to one side (a sine) is straight ahead
const ACROSS: int = 4        ## of the N columns of a side, how many must be that high: a post covers nobody


## What covers him in `cell` from the side `step`: the voxels of the GU beyond, and the last ones of his own (a wall has a skin in each).
static func side(solid: Callable, cell: Vector2i, step: Vector2i) -> Kind:
	return _kind(_tops(solid, cell, step))


static func _tops(solid: Callable, cell: Vector2i, step: Vector2i) -> PackedInt32Array:
	var tops := PackedInt32Array()
	for column in range(N):
		tops.append(_top(solid, cell, step, column))
	return tops


static func _kind(tops: PackedInt32Array) -> Kind:
	var half: int = 0
	var full: int = 0
	for top: int in tops:
		half += 1 if top >= HALF_LEVELS else 0
		full += 1 if top >= FULL_LEVELS else 0
	return Kind.FULL if full >= ACROSS else (Kind.HALF if half >= ACROSS else Kind.NONE)


## How high what stands in one column of that side goes, unbroken from its lowest voxel; 0 when that one is too high to be behind (a lintel, a roof).
static func _top(solid: Callable, cell: Vector2i, step: Vector2i, column: int) -> int:
	var top: int = 0
	for level in range(FULL_LEVELS):
		var stands: bool = false
		for deep in range(-1, N - 1):   ## not the last ones over there: they are the near skin of the wall beyond
			var at: Vector2i = cell * N + Vector2i(column, column)
			if step.x != 0:
				at.x = cell.x * N + (N + deep if step.x > 0 else -1 - deep)
			else:
				at.y = cell.y * N + (N + deep if step.y > 0 else -1 - deep)
			if solid.call(at.x, at.y, level):
				stands = true
				break
		if stands:
			top = level + 1
		elif top > 0 or level >= HALF_LEVELS:
			break
	return top


## How far from the middle of `cell` the near face of what covers him on that side is, in GU: 0.375 for a wall (its skin is in his own GU), 0.5 for what fills the next one, more for less.
static func face(solid: Callable, cell: Vector2i, step: Vector2i, kind: Kind) -> float:
	for deep in range(-1, N - 1):
		for column in range(N):
			var at: Vector2i = cell * N + Vector2i(column, column)
			if step.x != 0:
				at.x = cell.x * N + (N + deep if step.x > 0 else -1 - deep)
			else:
				at.y = cell.y * N + (N + deep if step.y > 0 else -1 - deep)
			for level in range(HALF_LEVELS if kind == Kind.HALF else FULL_LEVELS):
				if solid.call(at.x, at.y, level):
					return 0.5 + float(deep) / N
	return 0.5


## How far past the edge of `cell` toward `along` what covers him on the side `step` goes on, in GU: a wall ends in a column of its own in the next GU (0.125), a crate at the edge (0). What is
## no higher there than a low cover does not count.
static func past(solid: Callable, cell: Vector2i, step: Vector2i, along: Vector2i) -> float:
	var tops: PackedInt32Array = _tops(solid, cell + along, step)
	if along.x + along.y < 0:
		tops.reverse()
	var goes: int = 0
	while goes < N and tops[goes] > HALF_LEVELS:
		goes += 1
	return float(goes) / N


## Every side of `cell` that covers him: {step: {"kind", "ends", "past", "face", "top"}} ("past": of each end, `past()`; `face()`; how high it goes, in GU, a storey at the most). "ends": the ways along that cover where it ends beside him, so that from the GU there he sees round it: a corner. `open` is
## `func(from, to) -> bool`, whether he could step from one GU to the next; what he can walk through covers nobody.
static func around(solid: Callable, open: Callable, cell: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	for step: Vector2i in ActorPose.STEPS:
		var tops := PackedInt32Array() if open.call(cell, cell + step) else _tops(solid, cell, step)
		var kind: Kind = _kind(tops)
		if kind == Kind.NONE:
			continue
		var ends: Array[Vector2i] = []
		for along: Vector2i in [Vector2i(-step.y, step.x), Vector2i(step.y, -step.x)]:
			if open.call(cell, cell + along) and (open.call(cell + along, cell + along + step) or side(solid, cell + along, step) < kind):
				ends.append(along)
		var goes: Dictionary = {}
		for along: Vector2i in ends:
			goes[along] = past(solid, cell, step, along)
		out[step] = {"kind": kind, "ends": ends, "past": goes, "face": face(solid, cell, step, kind), "top": float(Array(tops).max()) / N}
	return out


## Which of the sides of `cover` (`around`) he puts himself behind and which way he looks round it, for a target `to` cells away (Director, 2026-12-26: *"Idealmente depende da direção do
## alvo"*): the side most between the two of them, in a corner of two the one that lets him look round it when they are about as much so; then of its ends the one on the target's side, and
## with the target straight ahead the one on his right, the weapon's hand (*"Sim pode ser pela direita"*). {"step", "end"}, end ZERO when it ends on neither; {} when nothing stands between them.
static func toward(cover: Dictionary, to: Vector2) -> Dictionary:
	var best := Vector2i.ZERO
	var score: float = 0.0
	for step: Vector2i in cover:
		var between: float = to.normalized().dot(Vector2(step))
		if between <= SIDEWAYS:
			continue
		between += 0.0 if (cover[step]["ends"] as Array).is_empty() and cover[step]["kind"] != Kind.HALF else SEES_ROUND   ## over a low one he sees
		if between > score:
			score = between
			best = step
	if best == Vector2i.ZERO:
		return {}
	var right := Vector2i(-best.y, best.x)
	var ends: Array = cover[best]["ends"]
	var end := Vector2i.ZERO
	if ends.size() == 1:
		end = ends[0]
	elif ends.size() == 2:
		end = -right if to.normalized().dot(Vector2(-right)) > STRAIGHT else right
	return {"step": best, "end": end}
