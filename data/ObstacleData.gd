@tool
class_name ObstacleData
extends Resource

## Data-driven modifier profile for SectorObstacles (passability, transit speed cap,
## underpass penalty bypass rule, and future Milestone 2/3 environmental hooks).

## Display name of this terrain/obstacle type shown in Target Lock HUD and Object Designer.
@export var obstacle_name: String = "Obstacle"
## If true, ships with Pass-Through enabled may transit through this obstacle instead of detouring.
@export var is_passable: bool = true
## Maximum speed ratio allowed while inside this obstacle (e.g., 0.20 = capped to 20% of ship max_speed).
@export_range(0.05, 1.0, 0.01) var pass_speed_cap_ratio: float = 0.20
## If true, fully submerged underpassing ships bypass pass_speed_cap_ratio (100% speed).
## If false (environmental/field hazards like nebulae, jamming, asteroid fields), submerged
## ships still obey pass_speed_cap_ratio * max_speed while inside the obstacle.
@export var underpass_bypasses_penalty: bool = false
## If true, Carrier Fighter/Bomber Wings detour around this massive physical obstacle (e.g., dense asteroids/debris).
## If false (e.g., Ion Shoals / sensor nebulae), Strike Wings fly freely over it.
@export var wings_must_detour: bool = false
## Passive reactor heat generation/dissipation modifier inside this field (Milestone 2 hook).
@export_range(-1.0, 1.0, 0.05) var heat_modifier: float = 0.0
## Sensor range / detection modifier inside this field (negative = obscures radar; Milestone 3 hook).
@export_range(-1.0, 1.0, 0.05) var sensor_modifier: float = 0.0
