## AsHeIs: a gesture of the Agent's made in the pose he is in, without getting up for it (MOVEMENT §11.6 step 8; Director, 2027-01-01): on his knee he stays on it, at a cover he kneels at he stays at it, and what wants
## his knee at a tall wall he goes down for where he is. What lies or stands another way than that cover he comes off it for, still on his knee. What is too high for his knee he gets up for, and goes back down.
## It holds his cover still meanwhile (`ActorPose.gesturing`); the gesture's own scene is worked out from `pose()`. No `class_name`: preload it.
extends RefCounted

const SETTLES_S: float = 3.0
const UPRIGHT := "crouch"          ## the clip whose first frame is how he stands, and the last how he kneels

var _tree: SceneTree
var _agent: Node
var _figure: ActorMesh3D
var _rises: bool = false           ## he was on his feet, and is again at the end
var _was_low: bool = false         ## he was kneeling at a cover as he began
var _off: bool = false             ## he is off it
var _kneels: bool = false          ## he was on his knee, and is again at the end


func _init(room: Node) -> void:
	_tree = room.get_tree()
	_agent = room.agent
	_figure = _agent.pose.figure()
	_was_low = _agent.pose.kneels_at_cover()


## He is on his knee, in the open or at a cover.
static func on_his_knee(agent: Node) -> bool:
	return agent.pose.is_crouched() or agent.pose.kneels_at_cover()


## On his feet or on his knee, and still: he may begin.
static func may(agent: Node) -> bool:
	return agent.pose.figure() != null and (agent.pose.is_standing() or agent.pose.is_crouched()) and not agent.is_moving


static func upright(figure: ActorMesh3D) -> Animation:
	return figure.clips().get_animation(UPRIGHT)


## On his knee toward `step`, at the cover he is at when that is the way to it, and still; false when he does not get there.
func down(step: Vector2i) -> bool:
	var pose_: ActorPose = _agent.pose
	if pose_.cover_step != Vector2i.ZERO and not pose_.kneels_at_cover():
		_take(Agent.Posture.CROUCHING)
		if not await _until(func() -> bool: return pose_.kneels_at_cover() and _figure.cover_settled()):
			return false
	pose_.gesturing = true
	if pose_.cover_step != Vector2i.ZERO and pose_.cover_step != step:
		return await off(step)
	if pose_.cover_step == Vector2i.ZERO:
		await _agent.turn_to(step)
	return await still()


## Off his cover, on his knee in the open and facing `step`.
func off(step: Vector2i) -> bool:
	_agent.pose.gesturing = true
	if not _agent.pose.is_crouched():
		_take(Agent.Posture.CROUCHING)
	_off = true
	_agent.pose.stays_low = _was_low
	_agent.leave_cover()
	await _agent.turn_to(step)
	var there: bool = await still()
	_agent.pose.stays_low = false
	return there


func still() -> bool:
	return await _until(func() -> bool: return _figure.cover_settled() if _agent.pose.cover_step != Vector2i.ZERO else _figure.faces_his_way() and _figure.cover_settled() and (_agent.pose.is_standing() or _figure.fully_crouched()))


## How he is, as the cover and everything else has him: an animation of one moment.
func pose() -> Animation:
	var layer: SkeletonModifier3D = _figure.gesture()
	layer.read()
	while layer.pose() == null:
		await _tree.process_frame
	return layer.pose()


## Plays it over him, his hips and his legs with it; where he is in it, INF once it is over.
func plays(clip: Animation) -> Callable:
	var layer: SkeletonModifier3D = _figure.gesture()
	layer.play(_figure.skeleton(), clip, true)
	return func() -> float: return layer.t if layer.playing() else INF


## Up on his feet, off his cover, for what he does not reach from his knee.
func up() -> void:
	_agent.pose.gesturing = false
	if _rises:
		_take(Agent.Posture.STANDING)
	elif _agent.pose.is_crouched():
		_take(Agent.Posture.STANDING)
		_kneels = true
	_agent.pose.gesturing = true
	_agent.leave_cover()
	await _until(func() -> bool: return _figure.cover_settled() and _figure.on_his_feet())
	_agent.pose.gesturing = false


## As he was before it: back at his cover first, and only then up, so that he does not rise to kneel again.
func back() -> void:
	_agent.pose.gesturing = false
	if _kneels:
		_take(Agent.Posture.CROUCHING)
		_kneels = false
	if _off and _was_low:
		_agent.pose.stays_low = true
		await _tree.process_frame
		await _tree.process_frame   ## his cover is asked again in the first of them
		await _until(func() -> bool: return _figure.cover_settled())
		_agent.pose.stays_low = false
	if _rises:
		_rises = false
		_agent.set_posture(Agent.Posture.STANDING)


func _take(posture: int) -> void:
	if posture == Agent.Posture.CROUCHING and _agent.pose.is_standing() and not _kneels:
		_rises = true
	elif posture == Agent.Posture.STANDING:
		_rises = false
	_agent.set_posture(posture)


func _until(there: Callable) -> bool:
	var waited: float = 0.0
	await _tree.process_frame
	await _tree.process_frame   ## what was just asked of him is drawn: the figure may have had its turn already in the frame it was asked in
	while not there.call():
		if waited > SETTLES_S:
			push_error("[AsHeIs] the agent at %s was not still after %.1f s" % [_agent.cell, waited])
			return false
		await _tree.process_frame
		waited += _agent.frame_seconds()
	return true
