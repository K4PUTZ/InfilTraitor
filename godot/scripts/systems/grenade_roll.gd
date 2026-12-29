## GrenadeRoll: the way of a grenade bowled low (MOVEMENT §11.6 step 7; Director, 2026-11-12: *"Lance baixo e rola"*): out of a low hand, down short of the target, and rolling the rest.
## What it runs over sends it a little aside, on or back, now barely and now a lot (Director, 2026-12-29: *"como um 'morrinho artilheiro' do futebol, que pode afastar, repelir, ou mesmo aproximar
## mais a granada do alvo, com intensidades variantes"*), and a wall gives it back. Without `rng` it is the throw as it was meant, which ends on the target: what the aim shows.
## Pure, on the floor in GU with the middle of a cell at its whole numbers, heights in GU. Worked out whole as it leaves the hand, so where it goes off is known before it is there.
## No `class_name`: preload it.
extends RefCounted

const STEP_S: float = 1.0 / 120.0
const GRAVITY: float = 9.0                          ## GU/s²
const UP: float = 0.25                              ## GU/s it leaves the hand rising at
const FRICTION: float = 5.0                         ## GU/s² it loses, in its hops too: so that how hard to throw it has one answer
const TOUCH_KEEPS: float = 0.85                     ## of its speed, as it comes down
const HOP_KEEPS: float = 0.35                       ## of its fall, each time it comes down
const HOP_LEAST: float = 0.12                       ## GU/s up, under which it stays down
const WALL_KEEPS: float = 0.45                      ## of its speed into a wall
const BUMP_EVERY := Vector2(0.45, 1.2)              ## GU between two bumps
const BUMP_TURN_DEG := Vector2(1.0, 13.0)           ## the weakest and the strongest, to either side
const BUMP_SPEED: float = 0.16                      ## the strongest, on or back
const TURN_MOST_DEG: float = 15.0                   ## all of them together, off the way it was thrown
const SPEED_MOST: float = 0.12                      ## and off how hard
const BUMP_HOP := Vector2(0.008, 0.09)              ## GU up
const MOST_S: float = 6.0
const CORNER: float = 0.06                          ## GU from a corner, at the most, that it still slips by it


## From `from`, `height` over the floor, to `target`. `gap` is `func(from_cell, to_cell) -> float`: INF where it can go from one GU to the next, else how far short of the edge between them what
## stops it stands. {"at": where it is every STEP_S (x and z on the floor, y its height), "gone": how far it has run by then, "down": the index it first touches the floor at, "bumps": [how strong, 0..1],
## "walls": how many it met, "rest": where it ends, "cell": and in which GU}.
static func plan(from: Vector2, height: float, target: Vector2, gap: Callable, rng: RandomNumberGenerator = null) -> Dictionary:
	var at := PackedVector3Array([Vector3(from.x, height, from.y)])
	var gone := PackedFloat32Array([0.0])
	var out: Dictionary = {"at": at, "gone": gone, "down": -1, "bumps": [], "walls": 0}
	var way: Vector2 = target - from
	var speed: float = speed_for(way.length(), height)
	var dir: Vector2 = way.normalized() if way.length() > 1e-4 else Vector2.ZERO
	var place: Vector2 = from
	var up: float = height
	var rise: float = UP
	var run: float = 0.0
	var next: float = INF
	var turned: float = 0.0
	var pushed: float = 1.0
	for _i in range(roundi(MOST_S / STEP_S)):
		var landed: bool = int(out["down"]) >= 0
		var last_speed: float = speed
		if landed:
			speed = maxf(0.0, speed - FRICTION * STEP_S)
		var move: Vector2 = dir * _covered(last_speed, STEP_S, landed)
		var met: Array = _moved(place, move, gap)
		place = met[0]
		run += move.length()
		if met[1] != Vector2.ONE:   ## back off a wall
			var velocity: Vector2 = dir * speed * (met[1] as Vector2)
			speed = velocity.length()
			dir = velocity.normalized() if speed > 1e-4 else dir
			out["walls"] += 1
		if up > 0.0 or rise > 0.0:
			up += rise * STEP_S - 0.5 * GRAVITY * STEP_S * STEP_S
			rise -= GRAVITY * STEP_S
			if up <= 0.0:
				up = 0.0
				rise = -rise * HOP_KEEPS if -rise * HOP_KEEPS > HOP_LEAST else 0.0
				if not landed:
					out["down"] = at.size()
					speed *= TOUCH_KEEPS
					next = run if rng != null else INF   ## the first of them is where it comes down
		if run >= next and speed > 0.0:
			var strong: float = rng.randf() * rng.randf()   ## mostly weak
			var turn: float = clampf(turned + lerpf(BUMP_TURN_DEG.x, BUMP_TURN_DEG.y, strong) * (1.0 if rng.randf() < 0.5 else -1.0), -TURN_MOST_DEG, TURN_MOST_DEG)
			var push: float = clampf(pushed * (1.0 + BUMP_SPEED * strong * (1.0 if rng.randf() < 0.5 else -1.0)), 1.0 - SPEED_MOST, 1.0 + SPEED_MOST)
			dir = dir.rotated(deg_to_rad(turn - turned))
			speed *= push / pushed
			turned = turn
			pushed = push
			rise = maxf(rise, sqrt(2.0 * GRAVITY * lerpf(BUMP_HOP.x, BUMP_HOP.y, strong)))
			next = run + rng.randf_range(BUMP_EVERY.x, BUMP_EVERY.y)
			(out["bumps"] as Array).append(strong)
		at.append(Vector3(place.x, up, place.y))
		gone.append(run)
		if int(out["down"]) >= 0 and speed <= 0.0 and up <= 0.0 and rise <= 0.0:
			break
	out["at"] = at   ## packed arrays are handed over by value
	out["gone"] = gone
	out["rest"] = place
	out["cell"] = Vector2i(roundi(place.x), roundi(place.y))
	return out


## How fast it leaves the hand to end `far` from it: what it flies before it is down, and what it rolls after.
static func speed_for(far: float, height: float) -> float:
	var falls: float = falls_in(height)
	var rolls: float = TOUCH_KEEPS * TOUCH_KEEPS / (2.0 * FRICTION)
	return (sqrt(falls * falls + 4.0 * rolls * far) - falls) / (2.0 * rolls)


## Seconds from the hand to the floor.
static func falls_in(height: float) -> float:
	return (UP + sqrt(UP * UP + 2.0 * GRAVITY * height)) / GRAVITY


## Where it is `seconds` after it left the hand, and how far it has run: [Vector3, float].
static func when(roll: Dictionary, seconds: float) -> Array:
	var at: PackedVector3Array = roll["at"]
	var gone: PackedFloat32Array = roll["gone"]
	var f: float = clampf(seconds / STEP_S, 0.0, float(at.size() - 1))
	var i: int = mini(int(f), at.size() - 2)
	return [at[i].lerp(at[i + 1], f - i), lerpf(gone[i], gone[i + 1], f - i)]


static func seconds(roll: Dictionary) -> float:
	return float((roll["at"] as PackedVector3Array).size() - 1) * STEP_S


static func _covered(speed: float, dt: float, slows: bool) -> float:
	if not slows:
		return speed * dt
	var t: float = minf(dt, speed / FRICTION)
	return speed * t - 0.5 * FRICTION * t * t


## Whether, stopped along `axis`, it goes by the very corner of what stops it: the way the aim's line takes between two GUs that only touch at one.
static func _slips_by(place: Vector2, move: Vector2, axis: int, cell: Vector2i, step: Vector2i, gap: Callable) -> bool:
	var other: int = 1 - axis
	if move[other] == 0.0 or (place[other] + move[other] - cell[other]) * signf(move[other]) < 0.5 - CORNER:
		return false
	var beside := Vector2i.ZERO
	beside[other] = 1 if move[other] > 0.0 else -1
	return gap.call(cell, cell + beside) == INF and gap.call(cell + beside, cell + beside + step) == INF


## `place` moved by `move`, an axis at a time: [where it is, what is left of its speed along each axis].
static func _moved(place: Vector2, move: Vector2, gap: Callable) -> Array:
	var keeps := Vector2.ONE
	for axis in range(2):
		if move[axis] == 0.0:
			continue
		var cell := Vector2i(roundi(place.x), roundi(place.y))
		var step := Vector2i.ZERO
		step[axis] = 1 if move[axis] > 0.0 else -1
		var to: float = place[axis] + move[axis]
		var short: float = INF
		if absf(to - cell[axis]) > 0.2 and (to - cell[axis]) * step[axis] > 0.0:
			short = gap.call(cell, cell + step)
			if short != INF and _slips_by(place, move, axis, cell, step, gap):
				var other: int = 1 - axis
				place[other] = cell[other] + signf(move[other]) * 0.5001
				short = INF
		if short != INF:
			var most: float = 0.5 - short
			if (to - cell[axis]) * step[axis] > most:
				to = maxf(most, 0.0) * step[axis] + cell[axis] if (place[axis] - cell[axis]) * step[axis] <= most else place[axis]
				keeps[axis] = -WALL_KEEPS
		place[axis] = to
	return [place, keeps]
