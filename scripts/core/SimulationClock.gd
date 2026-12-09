extends Node

## Centralized Simulation Clock shared across Tactical Map and future Strategy Map.
## Keeps Engine.time_scale at 1.0 so CameraRig, HUD, selection, and order previews
## remain fully responsive while simulation time is paused (0.0x) or accelerated (3.0x).
##
## Co-op Host Authority + Unanimous Override (Minecraft Server Baseline):
## - Host (host_peer_id) or singleplayer requests apply immediately and clear votes.
## - Non-host peers record votes; if ALL connected_non_host_peers vote for the exact
##   same target speed, unanimous override applies automatically (AFK Host / Dedicated Server).

const SPEED_PAUSE: float = 0.0
const SPEED_NORMAL: float = 1.0
const SPEED_FAST: float = 3.0

signal time_scale_changed(new_scale: float)
signal vote_state_changed(votes: Dictionary)

var current_time_scale: float = SPEED_NORMAL
var last_active_time_scale: float = SPEED_NORMAL

var host_peer_id: int = 1
var connected_non_host_peers: Array[int] = []
var player_speed_votes: Dictionary = {} # int peer_id -> float requested_scale


func get_sim_delta(raw_delta: float) -> float:
	if current_time_scale <= 0.0001:
		return 0.0
	return raw_delta * current_time_scale


func is_paused() -> bool:
	return current_time_scale <= 0.0001


func set_time_scale(scale: float) -> void:
	var clamped: float = maxf(scale, 0.0)
	if clamped > 0.0001:
		last_active_time_scale = clamped
	if not is_equal_approx(current_time_scale, clamped):
		current_time_scale = clamped
		time_scale_changed.emit(current_time_scale)


func toggle_pause() -> void:
	if is_paused():
		var resume_scale: float = (
			last_active_time_scale
			if last_active_time_scale > 0.0001
			else SPEED_NORMAL
		)
		set_time_scale(resume_scale)
	else:
		last_active_time_scale = current_time_scale
		set_time_scale(SPEED_PAUSE)


func request_time_scale(peer_id: int, requested_scale: float) -> void:
	var clean_scale: float = maxf(requested_scale, 0.0)
	if peer_id == host_peer_id or connected_non_host_peers.is_empty():
		if not player_speed_votes.is_empty():
			player_speed_votes.clear()
			vote_state_changed.emit(player_speed_votes.duplicate())
		set_time_scale(clean_scale)
		return

	if not connected_non_host_peers.has(peer_id):
		return

	player_speed_votes[peer_id] = clean_scale
	vote_state_changed.emit(player_speed_votes.duplicate())

	# Unanimous non-host override (AFK Host / Dedicated Server safety).
	if get_vote_count(clean_scale) >= connected_non_host_peers.size():
		player_speed_votes.clear()
		vote_state_changed.emit(player_speed_votes.duplicate())
		set_time_scale(clean_scale)


func get_vote_count(target_scale: float) -> int:
	var count: int = 0
	for peer_id: int in connected_non_host_peers:
		if player_speed_votes.has(peer_id):
			var voted: float = float(player_speed_votes[peer_id])
			if is_equal_approx(voted, target_scale):
				count += 1
	return count


func reset_coop_state() -> void:
	host_peer_id = 1
	connected_non_host_peers.clear()
	player_speed_votes.clear()
	vote_state_changed.emit({})
