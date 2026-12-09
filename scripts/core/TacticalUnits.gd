class_name TacticalUnits
extends RefCounted

## Option 2 Tactical Scale Standard (Symbolic Ship Readability vs Real Space Scale):
## - 1 pixel = 2.00 km (0.50 px/km)
## - Test Map: 9,600 x 9,600 px (extent +/-4800 px) = 19,200 x 19,200 km (~1 min Destroyer transit)
## - Full Sector: 48,000 x 48,000 px (extent +/-24000 px) = 96,000 x 96,000 km (~5 min Destroyer transit)
## - Grid square: 250 px = 500 km (2 squares = 1,000 km)
## - Ship pixel speeds (160 / 120 / 88 px/s) map to 320 / 240 / 176 km/s max speed.

const KM_PER_PIXEL: float = 2.0
const PIXELS_PER_KM: float = 0.5
const TEST_MAP_EXTENT_PX: float = 4800.0
const FULL_MAP_EXTENT_PX: float = 24000.0
const DEFAULT_GRID_SPACING_PX: float = 250.0


static func px_to_km(px: float) -> float:
	return px * KM_PER_PIXEL


static func km_to_px(km: float) -> float:
	return km * PIXELS_PER_KM


static func px_per_sec_to_km_per_sec(px_s: float) -> float:
	return px_s * KM_PER_PIXEL


static func km_per_sec_to_px_per_sec(km_s: float) -> float:
	return km_s * PIXELS_PER_KM


static func format_speed_km_s(px_s: float) -> String:
	var kms: float = px_per_sec_to_km_per_sec(px_s)
	if kms < 1.0:
		kms = 0.0
	return "%.1f km/s" % kms
