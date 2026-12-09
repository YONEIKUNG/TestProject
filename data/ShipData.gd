@tool
class_name ShipData
extends Resource

## Data-driven ship performance profile for naval kinematic steering, RCS translation,
## 3-phase Space Underpass altitude mechanics, class tiering (Flagship priority),
## and Composition/Reverse doctrines.
##
## Tactical Scale Reference (Option 2 — TacticalUnits):
##   1 px = 2.0 km  |  160 px/s = 320.0 km/s  |  120 px/s = 240.0 km/s  |  88 px/s = 176.0 km/s

## Display name of this ship class shown in Fleet Setup Popup, Unit Profile, and Squadron summaries.
@export var ship_class_name: String = "Destroyer"
## Hull size tier used for Flagship priority and Underpass hierarchy (1 = Destroyer, 2 = Cruiser, 3 = Battleship).
@export_range(1, 5, 1) var ship_size_tier: int = 1
## Metadata flag marking canonical built-in default ships (Destroyer, Cruiser, Battleship).
@export var is_default_ship: bool = false
## Live read-only preview of tactical speeds converted to Option 2 real space units (1 px = 2.0 km).
@export var speed_preview_kms: String = "Max: 320.0 km/s | Cruise: 256.0 km/s | Reverse: 160.0 km/s"

@export_group("Kinematics")
## Maximum forward tactical combat speed in pixels/sec (1 px/s = 2.0 km/s; e.g., 160 px/s = 320 km/s).
@export_range(20.0, 500.0, 1.0) var max_speed: float = 160.0:
	set(value):
		max_speed = maxf(value, 1.0)
		refresh_speed_preview()
## Forward thrust acceleration in pixels/sec^2 (higher = reaches top speed faster).
@export_range(5.0, 300.0, 1.0) var acceleration: float = 82.0
## Maximum rotational turn rate in degrees/sec (higher = tighter turning circle).
@export_range(5.0, 180.0, 1.0) var turn_rate_deg: float = 60.0
## Rotational startup and braking acceleration in degrees/sec^2 (controls naval turn inertia).
@export_range(5.0, 360.0, 1.0) var angular_accel_deg: float = 100.0
## Sideways velocity damping coefficient during turns (lower = more naval drift, higher = crisper rails).
@export_range(0.2, 10.0, 0.1) var lateral_drag: float = 2.6
## Braking distance in pixels before arriving at a formation slot or destination (1 px = 2.0 km).
@export_range(40.0, 500.0, 5.0) var arrival_radius: float = 140.0

@export_group("Radii & 3-Phase Underpass")
## Physical hull hitbox radius in pixels closely matching the ship's visual polygon/sprite.
@export_range(8.0, 120.0, 1.0) var hull_radius: float = 20.0
## Soft tactical avoidance & underpass trigger radius in pixels (must be larger than hull_radius).
@export_range(16.0, 220.0, 1.0) var avoidance_radius: float = 54.0
## Visual scale multiplier while fully submerged in Space Underpass (0.50 = 50% of normal hull scale).
@export_range(0.30, 0.95, 0.05) var underpass_scale: float = 0.50
## Seconds required to dive down into submerged altitude (Phase 1) and to climb back up (Phase 3).
@export_range(0.2, 3.0, 0.1) var underpass_dive_duration: float = 1.0
## Speed cap ratio enforced during DIVING and CLIMBING transition phases (0.75 = 75% of max_speed).
## Architecture hook: future speed-control/engine-overdrive modifier can scale down
## transition and obstacle penalties without altering base ShipData resources.
@export_range(0.20, 1.0, 0.05) var underpass_transition_speed_ratio: float = 0.75
## Speed cap ratio when moving astern under Lock Facing / Reverse orders (0.50 = 50% of max_speed).
@export_range(0.10, 1.0, 0.05) var reverse_speed_ratio: float = 0.50:
	set(value):
		reverse_speed_ratio = clampf(value, 0.05, 1.0)
		refresh_speed_preview()

## Backward-compatible alias for older tests/resources reading underpass_speed_ratio (hidden from Inspector).
var underpass_speed_ratio: float:
	get:
		return underpass_transition_speed_ratio
	set(value):
		underpass_transition_speed_ratio = clampf(value, 0.10, 1.0)

@export_group("RCS Planar Translation")
## Omni-directional thruster slide speed as a fraction of max_speed (0.25 = 25% of max_speed).
@export_range(0.10, 0.60, 0.01) var rcs_speed_ratio: float = 0.25
## Max estimated slide time (seconds) to use RCS planar translation before turning nose for Main Engines.
@export_range(0.5, 6.0, 0.1) var rcs_max_slide_time_sec: float = 2.0
## Hysteresis threshold (seconds) to re-enter RCS translation from Main-Engine mode without jitter.
@export_range(0.4, 5.5, 0.1) var rcs_reenter_slide_time_sec: float = 1.6
## Extended RCS slide window (seconds) used during Arrow Pad fine-control holds/nudges.
@export_range(1.0, 10.0, 0.2) var arrow_pad_max_slide_time_sec: float = 5.0
## Hysteresis re-entry threshold (seconds) for the extended Arrow Pad RCS slide window.
@export_range(0.8, 9.5, 0.2) var arrow_pad_reenter_slide_time_sec: float = 4.2

@export_group("Doctrine Properties")
## Marks frontline combat ships for Balanced / Citadel composition placement (false = support/carrier).
@export var is_combat_ship: bool = true
## Armor mitigation rating used by Bulwark composition ordering and future Milestone 2 Damage Pipeline.
@export_range(10.0, 1000.0, 5.0) var armor_rating: float = 100.0

@export_group("Strategy & Evasion Hooks")
## Strategy Map traverse speed kept separate from Tactical Combat max_speed (used in Milestone 3).
@export_range(50.0, 1000.0, 10.0) var base_traverse_speed: float = 380.0:
	set(value):
		base_traverse_speed = maxf(value, 1.0)
		refresh_speed_preview()
## Base probability (0.0-1.0) of consuming an Evasion Token to dodge incoming fire (Milestone 2).
@export_range(0.0, 1.0, 0.05) var base_evasion_chance: float = 0.85
## Maximum Evasion Token charges stored by this hull class (Milestone 2).
@export_range(0, 10, 1) var evasion_max_charges: int = 2
## Seconds required to regenerate one Evasion Token charge (Milestone 2).
@export_range(0.5, 30.0, 0.5) var evasion_cooldown_sec: float = 5.0

@export_group("Carrier & Air Wings")
## Marks this hull as a Carrier capable of launching independent Fighter & Bomber Wings.
@export var is_carrier: bool = false
## Number of Fighter Wings carried in this Carrier's hangar bay (0-6).
@export_range(0, 6, 1) var fighter_wing_capacity: int = 0
## Number of Bomber Wings carried in this Carrier's hangar bay (0-6).
@export_range(0, 6, 1) var bomber_wing_capacity: int = 0
## Number of individual strike craft rendered per launched Wing cluster (1-8).
@export_range(1, 8, 1) var craft_per_wing: int = 4

@export_group("Visuals")
## Optional 2D hull texture (+X bow facing right). When assigned, SpriteHitboxGenerator auto-builds the hull polygon.
@export var hull_sprite: Texture2D = null
## Polygon simplification tolerance in pixels for SpriteHitboxGenerator (higher = fewer vertices).
@export_range(0.5, 10.0, 0.5) var hitbox_epsilon: float = 2.0
## Visual scale multiplier applied to the procedural hull silhouette or HullSprite (1.0 = Destroyer, 1.9 = Battleship).
@export_range(0.4, 4.0, 0.05) var visual_scale: float = 1.0
## Base tint color for the ship's procedural polygon silhouette (or sprite modulation fallback).
@export var hull_color: Color = Color(0.75, 0.85, 0.95, 1.0)


func _init() -> void:
	refresh_speed_preview()


func refresh_speed_preview() -> void:
	var max_kms: float = max_speed * TacticalUnits.KM_PER_PIXEL
	var cruise_kms: float = max_speed * 0.80 * TacticalUnits.KM_PER_PIXEL
	var rev_kms: float = max_speed * reverse_speed_ratio * TacticalUnits.KM_PER_PIXEL
	speed_preview_kms = "Max: %.1f km/s | Cruise: %.1f km/s | Reverse: %.1f km/s" % [
		max_kms,
		cruise_kms,
		rev_kms,
	]
