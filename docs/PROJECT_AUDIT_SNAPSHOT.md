# Project Audit Snapshot - Space Fleet RTT (Godot 4)

- Generated: 2026-12-09 22:04:10 +07:00
- Project Root: C:\GodotProject\TestProject
- Total Files Bundled: 59

## Table of Contents
- `project.godot`
- `docs/ARCHITECTURE_AND_RULES.md`
- `docs/CODEBASE_GUIDE.md`
- `docs/GDD.md`
- `data/battleship.tres`
- `data/carrier.tres`
- `data/cruiser.tres`
- `data/custom_ships/FrigateV1.tres`
- `data/destroyer.tres`
- `data/obstacle_circle.tres`
- `data/obstacle_square.tres`
- `data/obstacle_triangle.tres`
- `assets/themes/tactical_ui_theme.tres`
- `addons/fleet_object_designer/designer_category_spec.gd`
- `addons/fleet_object_designer/object_designer_dock.gd`
- `addons/fleet_object_designer/plugin.gd`
- `data/ObstacleData.gd`
- `data/ShipData.gd`
- `data/ShipGroupEntry.gd`
- `data/SquadronSetupConfig.gd`
- `scenes/sector/BattleSector.gd`
- `scenes/sector/CameraRig.gd`
- `scenes/sector/DummyTarget.gd`
- `scenes/sector/SectorObstacle.gd`
- `scenes/ui/FleetSetupPopup.gd`
- `scenes/ui/MainMenu.gd`
- `scenes/ui/TacticalHUD.gd`
- `scenes/ui/TacticalMinimap.gd`
- `scenes/units/GroupAnchor.gd`
- `scenes/units/ShipUnit.gd`
- `scenes/units/SquadronAnchor.gd`
- `scenes/units/StrikeWingUnit.gd`
- `scripts/core/CommandBus.gd`
- `scripts/core/ShipDataRegistry.gd`
- `scripts/core/SimulationClock.gd`
- `scripts/core/SpatialHashGrid.gd`
- `scripts/core/SpriteHitboxGenerator.gd`
- `scripts/core/StatModifierPipeline.gd`
- `scripts/core/TacticalUnits.gd`
- `tests/verify_m1_7a.gd`
- `tests/verify_m1_7b.gd`
- `tests/verify_m1_7c.gd`
- `tests/verify_m1_7d.gd`
- `tests/verify_m1_7e.gd`
- `tests/verify_m1_7e_hotfix.gd`
- `tests/verify_m1_8.gd`
- `tests/verify_m1_9.gd`
- `scenes/sector/BattleSector.tscn`
- `scenes/sector/CameraRig.tscn`
- `scenes/sector/DummyTarget.tscn`
- `scenes/sector/SectorObstacle.tscn`
- `scenes/ui/FleetSetupPopup.tscn`
- `scenes/ui/MainMenu.tscn`
- `scenes/ui/TacticalHUD.tscn`
- `scenes/units/ShipUnit.tscn`
- `scenes/units/SquadronAnchor.tscn`
- `scenes/units/StrikeWingUnit.tscn`
- `addons/fleet_object_designer/object_designer_dock.tscn`
- `addons/fleet_object_designer/plugin.cfg`

---

## `project.godot`

```ini
; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section] ; section goes between []
;   param=value ; assign values to parameters

config_version=5

[application]

config/name="Millennial Sin: Battlefleet"
run/main_scene="res://scenes/sector/BattleSector.tscn"
config/features=PackedStringArray("4.7", "Forward Plus")

[autoload]

CommandBus="*res://scripts/core/CommandBus.gd"
SimulationClock="*res://scripts/core/SimulationClock.gd"

[display]

window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[editor_plugins]

enabled=PackedStringArray("res://addons/fleet_object_designer/plugin.cfg")

[input]

cam_up={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":87,"key_label":0,"unicode":119,"location":0,"echo":false,"script":null)
]
}
cam_down={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":83,"key_label":0,"unicode":115,"location":0,"echo":false,"script":null)
]
}
cam_left={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":65,"key_label":0,"unicode":97,"location":0,"echo":false,"script":null)
]
}
cam_right={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":68,"key_label":0,"unicode":100,"location":0,"echo":false,"script":null)
]
}
zoom_in={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":0,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":4,"canceled":false,"pressed":false,"double_click":false,"script":null)
]
}
zoom_out={
"deadzone": 0.2,
"events": [Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"button_mask":0,"position":Vector2(0, 0),"global_position":Vector2(0, 0),"factor":1.0,"button_index":5,"canceled":false,"pressed":false,"double_click":false,"script":null)
]
}
formation_rank_inc={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":61,"key_label":0,"unicode":61,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194437,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
formation_rank_dec={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":45,"key_label":0,"unicode":45,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":4194435,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
tactical_overlay_hold={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":32,"physical_keycode":32,"key_label":0,"unicode":32,"location":0,"echo":false,"script":null)
]
}
toggle_pause={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":80,"physical_keycode":80,"key_label":0,"unicode":112,"location":0,"echo":false,"script":null)
]
}
stop_selected={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194308,"physical_keycode":4194308,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
toggle_main_menu={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194305,"physical_keycode":4194305,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
]
}
focus_selected={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":70,"physical_keycode":70,"key_label":0,"unicode":102,"location":0,"echo":false,"script":null)
]
}
toggle_lock_facing={
"deadzone": 0.2,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":82,"physical_keycode":82,"key_label":0,"unicode":114,"location":0,"echo":false,"script":null)
]
}

[rendering]

environment/defaults/default_clear_color=Color(0.03, 0.05, 0.09, 1)
```

---

## `docs/ARCHITECTURE_AND_RULES.md`

```markdown
# Architecture & Engineering Rules (Godot 4 — Millennial Sin: Battlefleet)

## 1. Engine & Language Conventions
- **Engine:** Godot 4.7+ (Standard Edition, Forward+ Renderer).
- **Language:** GDScript with **strict static typing** (`var x: float = 0.0`, `-> void`, typed arrays `Array[ShipUnit]`).
- **2D Orientation Standard:** `0 radians` (`+X` axis, pointing RIGHT) is ALWAYS the ship's **Bow (Forward)**.
  - **Port (Left)** = `-Y` (screen-up when facing `+X`).
  - **Starboard (Right)** = `+Y` (screen-down when facing `+X`).
  - Never design sprites, polygons, or math assuming `-Y` (Up) is forward.
- **Godot 4.7 GDScript Guardrails:**
  - **NEVER** use `const` with `Packed*Array(...)` constructors — use `static var`.
  - **NEVER** declare `const` for any `Resource` (e.g., `ShipData`) whose properties may be mutated at runtime — use `static var` or `var`.
  - Set `focus_mode = Control.FOCUS_NONE` on ALL tactical HUD buttons (Navigation Bar, Sub-Menus, Arrow Pad, Speed Panel, Time Controls) so holding `Spacebar` never activates UI buttons.
  - Use `mouse_filter = Control.MOUSE_FILTER_STOP` on all interactive HUD panels/buttons so UI clicks never leak into `_unhandled_input()`.
  - When authoring `@tool` scripts (e.g., `BattleSector.gd`, `SquadronSetupConfig.gd`, `ShipGroupEntry.gd`), guard all runtime physics, Autoload calls (`CommandBus`, `SimulationClock`), and input handlers with `Engine.is_editor_hint()`.

---

## 2. Folder Structure
```text
res://
├── docs/                   # GDD.md (v1.4), ARCHITECTURE_AND_RULES.md, PROJECT_AUDIT_SNAPSHOT.md
├── data/                   # Custom Resource scripts (.gd) and data instances (.tres)
│   ├── ShipData.gd         # Destroyer / Cruiser / Battleship stats + sprite & hitbox params
│   ├── ObstacleData.gd     # Passability, pass_speed_cap_ratio, underpass_bypasses_penalty, M2/M3 hooks
│   ├── ShipGroupEntry.gd   # @tool Pre-F5 & future In-Game Dev Tool ship group entry (class + qty)
│   └── SquadronSetupConfig.gd # @tool Pre-F5 squadron roster & formation config
├── scenes/
│   ├── sector/             # BattleSector.tscn, CameraRig.tscn, SectorObstacle.tscn, DummyTarget.tscn
│   ├── units/              # SquadronAnchor.tscn, GroupAnchor.gd, ShipUnit.tscn
│   ├── systems/            # (Future M2/M3) ProjectileManager, SensorManager, AIDirector
│   └── ui/                 # TacticalHUD.tscn, MainMenu.tscn
├── scripts/
│   ├── core/               # CommandBus.gd (Autoload), SimulationClock.gd (Autoload),
│   │                       # SpatialHashGrid.gd (per-sector instance), TacticalUnits.gd,
│   │                       # StatModifierPipeline.gd, SpriteHitboxGenerator.gd
│   └── components/         # (Future M2) ReactorComponent, WeaponComponent, ShieldComponent
├── assets/
│   └── themes/             # tactical_ui_theme.tres (+ future Sprites, Normal Maps, Audio, Shaders)
├── tests/                  # Automated Godot headless verification suites (verify_m1_7*.tscn/.gd)
└── tools/                  # export_audit_snapshot.ps1
```

---

## 3. Core Architectural Mandates

### 3.1 Command Pattern (`CommandBus` Autoload)
- Player inputs and UI controls must **NEVER** mutate `ShipUnit`, `SquadronAnchor`, or `GroupAnchor` simulation state directly.
- All tactical orders flow through `CommandBus` (`res://scripts/core/CommandBus.gd`), keeping simulation strictly decoupled from UI/input and ready for Host-Authoritative Co-op RPC forwarding.

### 3.2 Centralized Time Control (`SimulationClock` Autoload)
- `res://scripts/core/SimulationClock.gd` manages shared simulation time across `Tactical Map` and future `Strategy Map`: `SPEED_PAUSE (0.0)`, `SPEED_NORMAL (1.0)`, `SPEED_FAST (3.0)`.
- **NEVER** set `Engine.time_scale = 0.0` or pause the SceneTree for tactical pause; camera pan/zoom, selection, HUD, and order previewing must remain 100% responsive while `sim_delta == 0.0`.
- All simulation entities (`ShipUnit`, `SquadronAnchor`, `GroupAnchor`, `DummyTarget`, and timers) must step exclusively using `SimulationClock.get_sim_delta(delta)`.
- Includes Co-op host authority and unanimous non-host speed vote override hooks (`request_time_scale`, `player_speed_votes`, `vote_state_changed`).

### 3.3 Tactical Scale Standard (`TacticalUnits` — Option 2)
- `res://scripts/core/TacticalUnits.gd` defines the canonical Option 2 scale:
  - `KM_PER_PIXEL = 2.0` (`1 px = 2.0 km`), `PIXELS_PER_KM = 0.5`.
  - `TEST_MAP_EXTENT_PX = 4800.0` (`9,600 × 9,600 px` = `19,200 × 19,200 km`).
  - `FULL_MAP_EXTENT_PX = 24000.0` (`48,000 × 48,000 px` = `96,000 × 96,000 km`).
  - Tactical grid spacing = `250.0 px` (`500 km` per square).
- Keep internal kinematics in pixels/second for tuned steering stability and convert at display/UI/tooltip boundaries via `TacticalUnits`.

### 3.4 Stat Evaluation (`StatModifierPipeline` — HOI4 Pattern)
- `res://scripts/core/StatModifierPipeline.gd` evaluates labeled stat modifiers deterministically:
  `Effective = clampf((base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult, min_val, max_val)`
- Supports `FLAT`, `ADD_PCT`, and `MULT` modifier entries with `source_id` and `label` so M2/M3 combat, heat, speed, and sensor tooltips can display full modifier breakdowns.

### 3.5 Auto Sprite Polygon Hitboxes (`SpriteHitboxGenerator`)
- `res://scripts/core/SpriteHitboxGenerator.gd` converts sprite alpha masks into simplified, centered `PackedVector2Array` hull polygons via `BitMap.create_from_image_alpha` and `opaque_to_polygons(rect, epsilon)`.
- Results are cached once per texture/epsilon/threshold in `static var _cache` so 100+ ships sharing a sprite never repeat pixel-scanning work.
- `ShipUnit` uses `HullSprite` (`Sprite2D`) when `ShipData.hull_sprite != null` and falls back cleanly to its procedural `Polygon2D` hull silhouette when `hull_sprite == null`.

### 3.6 Minecraft Server Co-op Baseline (Host = Absolute Truth)
- **Per-Instance `SpatialHashGrid`:** `SpatialHashGrid` (`res://scripts/core/SpatialHashGrid.gd`) MUST be owned as a per-instance member of `BattleSector` (NEVER a global singleton/Autoload) so multiple sectors or headless host instances stay cleanly isolated.
- **Simulation / Presentation Separation:** Simulation state (`SquadronAnchor`, `GroupAnchor`, `ShipUnit`, `SimulationClock`) must never depend on viewport size, camera zoom, or UI widgets.
- **Multi-Instance Co-op Hooks (M1.9):** `CommandBus.active_battle_id` and per-Squadron `battle_id`, `owner_peer_id`, `controller_peer_id` on `SquadronAnchor` prepare multi-battle host routing and Squadron Lending without refactoring kinematics.
- **Host Authority:** In M4 Co-op, the Host runs the authoritative simulation tick; Clients submit commands through `CommandBus` and render replicated state.

### 3.7 Fleet → Group → Squadron → Ship Hierarchy & Performance Guardrails
- **Terminology:** `Squadron` = 1 controllable fleet unit (max 10, keys `1–0`); `Group` = 2+ selected Squadrons controlled together via `GroupAnchor`.
- **Lightweight Kinematics (100–300+ Ships):** Do NOT use `CharacterBody2D` or `RigidBody2D` for ships; use lightweight `Node2D` kinematic steering with `SpatialHashGrid` neighbor queries.
- **Strict Radii Separation:** `avoidance_radius` is a soft tactical avoidance/underpass trigger zone; physical hull push-out happens ONLY at `hull_radius` and ONLY between ships on the same altitude layer.
- *(Milestone 2+)* Never instantiate individual Nodes per projectile; use a centralized `ProjectileManager` with `MultiMeshInstance2D` or `_draw()`.
- *(Milestone 2+)* Use staggered AI/targeting ticks (`0.20s–0.25s`) instead of per-frame O(N^2) scans.

---

## 4. UI & UX Architecture
- **Shared Theme (`res://assets/themes/tactical_ui_theme.tres`):** Assigned to `TacticalHUD` and `MainMenu` root controls so base panel/button styles come from one editable `.tres` theme resource, leaving GDScript to apply only dynamic state highlights (selected, active toggle, warning).
- **Navigation Bar:** Anchored bottom-center with elevated bottom margin (`-56.0`) and default scale `0.85`.
- **Main Menu (`ESC`):** Layer `20` overlay (`MainMenu.tscn`), pauses `SimulationClock` on open, restores prior speed (`1x`/`3x`) on close (unless already paused), and provides session-only in-memory Keybinding rebind + Default reset.
- **Pre-F5 Inspector Setup (`SquadronSetupConfig` + `ShipGroupEntry`):** Authoring 1–10 Squadrons with typed Ship Groups & Quantities directly on `BattleSector` before pressing F5; structured as pure `Resource`s so the future M1.9 In-Game Dev Tool can reuse them directly.

---

## 5. Mandatory Ongoing GitHub Sync Rule
- **Canonical Remote Repository:** `https://github.com/YONEIKUNG/TestProject.git` (branch: `main`).
- **Rule:** Upon completing **every** milestone or verified patch:
  1. Run automated headless verification (`res://tests/verify_*.tscn` and `BattleSector.tscn --quit-after 10`) and confirm `EXIT 0` with zero parser/runtime errors or orphan nodes.
  2. Keep `.gitignore` excluding generated engine cache/temp files (`.godot/`, `*.tmp`, `*.log`, `.DS_Store`, `Thumbs.db`) while tracking all source files (`.gd`, `.tscn`, `.tres`, `.import`, `project.godot`, `docs/`, `tools/`, `assets/`, `tests/`).
  3. Regenerate `docs/PROJECT_AUDIT_SNAPSHOT.md` via `tools/export_audit_snapshot.ps1`.
  4. Commit all tracked changes with a clear milestone message and push safely to `https://github.com/YONEIKUNG/TestProject.git` (never force-push blindly; integrate remote commits cleanly first).
```

---

## `docs/CODEBASE_GUIDE.md`

```markdown
# Millennial Sin: Battlefleet — Codebase Maintenance Guide

A plain-language map of the Godot 4 project so you can quickly find, tune, and extend any system before and during Milestone 2+.

---

## 1. Folder Map (What Lives Where)

| Folder | Purpose | Key Files |
| :--- | :--- | :--- |
| `data/` | Ship & Obstacle stat profiles (`.tres`) and `@tool` setup resources | `ShipData.gd`, `destroyer.tres`, `cruiser.tres`, `battleship.tres`, `carrier.tres`, `ObstacleData.gd`, `obstacle_*.tres`, `custom_ships/FrigateV1.tres` |
| `scripts/core/` | Core engine systems & Autoloads | `CommandBus.gd` (Autoload), `SimulationClock.gd` (Autoload), `SpatialHashGrid.gd`, `TacticalUnits.gd`, `StatModifierPipeline.gd`, `SpriteHitboxGenerator.gd`, `ShipDataRegistry.gd` |
| `scenes/sector/` | Main playable sector, camera, terrain & test target | `BattleSector.tscn/.gd`, `CameraRig.tscn/.gd`, `SectorObstacle.tscn/.gd`, `DummyTarget.tscn/.gd` |
| `scenes/units/` | Fleet simulation entities | `SquadronAnchor.tscn/.gd`, `GroupAnchor.gd`, `ShipUnit.tscn/.gd`, `StrikeWingUnit.tscn/.gd` |
| `scenes/ui/` | All UI overlays, Navigation Bar, Minimap & Menus | `TacticalHUD.tscn/.gd`, `TacticalMinimap.gd`, `MainMenu.tscn/.gd`, `FleetSetupPopup.tscn/.gd` |
| `assets/themes/` | Shared UI visual theme | `tactical_ui_theme.tres` |
| `addons/fleet_object_designer/` | Godot Editor Plugin Dock for designing Ships & Obstacles | `plugin.gd`, `designer_category_spec.gd`, `object_designer_dock.tscn/.gd` |
| `tests/` | Automated Godot headless verification suites | `verify_m1_7*.tscn/.gd`, `verify_m1_8.tscn/.gd`, `verify_m1_9.tscn/.gd` |
| `docs/` | Design & Architecture documentation | `GDD.md` (v1.7), `ARCHITECTURE_AND_RULES.md`, `CODEBASE_GUIDE.md`, `PROJECT_AUDIT_SNAPSHOT.md` |
| `tools/` | Developer utilities | `export_audit_snapshot.ps1` |

---

## 2. Quick Tuning Cheat Sheet (Exact File + Property)

### A. Ship Speeds, Turn Rates, Radii & Carrier Hangars
- **Where:** Open any `.tres` in `data/` (`destroyer.tres`, `cruiser.tres`, `battleship.tres`, `carrier.tres`) or `data/custom_ships/` (`FrigateV1.tres`) — or click them in Godot's **Object Designer** dock!
- **Scale Formula (`TacticalUnits.gd`):** `1 px = 2.0 km` (`max_speed = 160 px/s` → `320.0 km/s`; `speed_preview_kms` updates live in the Inspector).
- **Key Properties (`data/ShipData.gd`):**
  - `max_speed`, `acceleration`, `turn_rate_deg`, `angular_accel_deg`, `lateral_drag`
  - `hull_radius` (physical hull collision) vs `avoidance_radius` (soft avoidance / underpass trigger)
  - `underpass_scale`, `underpass_dive_duration`, `underpass_transition_speed_ratio`
  - `armor_rating`, `base_evasion_chance`, `evasion_max_charges`, `evasion_cooldown_sec`
  - `is_carrier`, `fighter_wing_capacity`, `bomber_wing_capacity`, `craft_per_wing`
  - `hull_sprite` (assign a `+X` right-facing sprite to auto-generate simplified hitboxes via `SpriteHitboxGenerator`)

### B. Fighter Wings & Bomber Wings Speeds and Orbits
- **Where:** `scenes/units/StrikeWingUnit.gd`
- **Constants / Exports:**
  - `FIGHTER_MAX_SPEED = 260.0` (`520 km/s`), `FIGHTER_TURN_RATE_DEG = 150.0`
  - `BOMBER_MAX_SPEED = 210.0` (`420 km/s`), `BOMBER_TURN_RATE_DEG = 105.0`
  - `cap_orbit_radius = 140.0`, `intercept_orbit_radius = 78.0`, `dock_distance = 24.0`

### C. Obstacles & Wing Detour Behavior
- **Where:** `data/obstacle_square.tres` (Debris Reef), `data/obstacle_triangle.tres` (Ion Shoal), `data/obstacle_circle.tres` (Asteroid Cluster), schema in `data/ObstacleData.gd`.
- **Key Properties:**
  - `is_passable`, `pass_speed_cap_ratio` (`0.20` = 20% speed inside hazard), `underpass_bypasses_penalty`
  - `wings_must_detour` (`true` = Carrier Wings fly around massive solid obstacles; `false` = Wings fly over fields)
  - `heat_modifier`, `sensor_modifier` (hooks for M2/M3)

### D. UI Colors, Fonts & Panels
- **Where:** `assets/themes/tactical_ui_theme.tres` (shared by `TacticalHUD`, `MainMenu`, and `FleetSetupPopup`).
- **Dynamic Accent Highlights:** `TacticalHUD.gd` (`_build_styles()` for cyan active / amber warning / red stop highlights).
- **Minimap Size:** `scenes/ui/TacticalMinimap.gd` (`BASE_SIZE = 220.0`, `MAGNIFIED_SIZE = 330.0`).

### E. Hotkeys & Keybinding Menu
- **Default Bindings:** `project.godot` under `[input]` (`WASD`, `Spacebar`, `P`, `Backspace`, `ESC`, `F`, `R`, `+/-`, `1–0`).
- **Session Rebinding Menu:** `scenes/ui/MainMenu.gd` (`REBINDABLE_ACTIONS` array — add any new action there to expose it in the `ESC → Keybinding` panel).

### F. Group Formations & Movement Rules
- **Independent Group Move (Default):** Selecting 2+ Squadrons and Right-Clicking moves each Squadron independently at its own speed to its Port/Starboard destination (`BattleSector.gd` → `handle_right_click_order`).
- **3 Cohesive Exceptions (`GroupAnchor.gd`):**
  1. Bound Group (`Ctrl+1..0`) with an active **`(GROUP)` Unified Formation** (`Line/Column/Wedge/Dispersed (GROUP)`).
  2. **Arrow Pad** holds/nudges (`BattleSector.gd` → `step_arrow_pad_hold`).
  3. **`Alt + Left-Drag`** and **`Alt + Ctrl + Left-Drag`** (translation + rotation in `BattleSector.gd` → `commit_formation_drag`).

### G. Where Future Milestone 2 Combat Plugs In
- **6-Step Layered Damage Pipeline & Modifiers:** Build on `scripts/core/StatModifierPipeline.gd` (`FLAT`, `ADD_PCT`, `MULT` labeled modifiers).
- **Projectiles & Weapons:** Add centralized `ProjectileManager` under `scenes/systems/` (never 1 Node per bullet) and `WeaponData` tab inside `addons/fleet_object_designer/designer_category_spec.gd`.
- **Co-op Multi-Battle Routing (M4):** Use `CommandBus.active_battle_id` and `SquadronAnchor` fields (`battle_id`, `owner_peer_id`, `controller_peer_id`).

---

## 3. Running Headless Tests & Exporting Audit Snapshots
- **Run a Verification Suite (PowerShell):**
  ```powershell
  C:\GodotProject\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path C:\GodotProject\TestProject res://tests/verify_m1_9.tscn
  ```
- **Regenerate Audit Snapshot:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File "C:\GodotProject\TestProject\tools\export_audit_snapshot.ps1"
  ```
```

---

## `docs/GDD.md`

```markdown
# Game Design Document (GDD v1.7) — Millennial Sin: Battlefleet (Godot 4)

## 1. ข้อมูลพื้นฐานและแนวคิดหลัก (Core Concept & Scope)
* **แนวเกม (Genre):** Real-Time Tactics (RTT) — PvE รองรับการต่อยอดเป็น **Host-Authoritative Co-op Multiplayer (Minecraft Server Baseline)**
* **มิติและงานภาพ (Visual Style):** Pure Top-Down 2D + Fake Depth (ใช้ระบบ 3-Phase Space Underpass scale/z-index/dim, Normal Map, `DirectionalLight2D`, เงาแยกเลเยอร์, Parallax Background และโหมด Strategic Zoom Icons) ตัดการบังคับแกนสูง-ต่ำอิสระ (Full 3D Z-Axis) ออกทั้งหมด
* **ระบบเวลา (`SimulationClock`):** Real-Time ต่อเนื่องที่รองรับความเร็ว **`Pause (0x)` / `Normal (1x)` / `Fast (3x)`** (ปุ่มลัด `P` และปุ่มบน Navigation Bar) โดยไม่หยุดการเลื่อนกล้องหรือสั่งการขณะ Pause — และในโหมด Co-op ใช้สิทธิ์ Host เป็นหลักพร้อมระบบ **Unanimous Non-Host Vote Override** (รองรับกรณี Host AFK หรือ Dedicated Server)
* **สเกลการรบ (Battle Scale):** เน้นการสั่งการระดับกองยาน / ฝูงยาน (**Squadron** สูงสุด 10 ฝูง `1–0` และ **Group** สำหรับ 2+ ฝูงที่เลือกพร้อมกัน) คล้าย *Total War* ผสมกองเรือนาวี สเกลปกติ 20–100 ลำ และรองรับ 100–250+ ลำผ่าน `SpatialHashGrid`
* **ความยาวต่อรอบ (Session Length):** เวอร์ชันเต็มประมาณ 2–3 ชั่วโมง (เวอร์ชันทดสอบ Sandbox / Skirmish เร่งจังหวะให้จบใน 15–20 นาที)
* **เอนจินและเทคโนโลยี:** Godot 4.7+ (Forward+, GDScript Strict Static Typing), ออกแบบโค้ดแยกชั้น Simulation ด้วย `CommandBus` + `SimulationClock` + `StatModifierPipeline` (HOI4 Pattern)

---

## 2. มาตรฐานสเกลยุทธวิธี (Tactical Scale Standard — Option 2: `km / km/s`)
ใช้แนวคิด **Symbolic Visual Scale vs Real Space Units** — ขนาดรูปยานบนหน้าจอปรับให้มองเห็นและสั่งการได้ชัดเจน ในขณะที่ระยะทางและอัตราเร็วบนแผนที่คำนวณในหน่วยอวกาศจริง (`km` และ `km/s`) ผ่าน `res://scripts/core/TacticalUnits.gd`:

| พารามิเตอร์ | ค่ามาตรฐาน (Option 2) | ความหมายเชิงเกมเพลย์ |
| :--- | :--- | :--- |
| **Scale Conversion** | **`1 px = 2.0 km`** (`0.5 px/km`) | แปลงระยะและความเร็วทั้งหมดเป็นหน่วย `km` / `km/s` |
| **Test Sector Map** | `9,600 × 9,600 px` (`±4,800 px`) | **`19,200 × 19,200 km`** (~1 นาทีสำหรับ Destroyer บินข้ามฉาก) |
| **Full Sector Map (Planned)** | `48,000 × 48,000 px` (`±24,000 px`) | **`96,000 × 96,000 km`** (~5 นาทีสำหรับ Destroyer บินข้ามฉาก) |
| **Tactical Grid** | `250 px` ต่อช่อง | **1 ช่อง = `500 km`**, 2 ช่อง = `1,000 km` |

---

## 3. คลาสยานรบ (Ship Classes & Carrier/Wings Roadmap)

### 3.1 คลาสยานหลัก 3 ระดับ (Implemented in Data & Kinematics)
| คลาสยาน | Size Tier | Max Speed (`px/s` → `km/s`) | Cruise 80% (`km/s`) | บทบาททางยุทธวิธี |
| :--- | :---: | :---: | :---: | :--- |
| **Destroyer (DD)** | `1` | `160 px/s` → **`320 km/s`** | `256.0 km/s` | ยานพิฆาตความเร็วสูง ลาดตระเวน คุ้มกันปีก/แนวหน้า (`DESTROYER_SCREEN`) หลบหลีกและโอบล้อมรวดเร็ว |
| **Cruiser (CA)** | `2` | `120 px/s` → **`240 km/s`** | `192.0 km/s` | ยานลาดตระเวนอเนกประสงค์ สมดุลระหว่างความเร็ว เกราะ และอำนาจการยิง (`CRUISER_LEAD`) |
| **Battleship (BB)** | `3` | `88 px/s` → **`176 km/s`** | `140.8 km/s` | ยานประจัญบานหนัก แรงเฉื่อยสูง วงเลี้ยวกว้าง รับความเสียหายและเปิดแนวรบหลัก (`CAPITAL_LEAD`, `BULWARK`) |

### 3.2 แผนคลาสเสริม (Planned — Carrier & Strike Wings)
* **Carrier (CV) & Strike Wings (M2/M3):** ยานบรรทุกยานขับไล่/ทิ้งระเบิดที่มีความเร็วต่ำและเกราะกลาง-เบา (จัดอยู่ในตำแหน่งคุ้มกันหลังแนวหลักผ่าน `CITADEL` / `is_combat_ship`) ปล่อยฝูง **Strike Wings** (Interceptor / Bomber) เป็นหน่วยย่อยความเร็วสูงที่มีระยะปฏิบัติการและระบบเติมกระสุน/ซ่อมแซมกลับยานแม่

---

## 4. ระบบการเคลื่อนที่ รูปขบวน และสายบังคับบัญชาระดับฝูง (Squadron & Group Kinematics)
* **Kinematic Ghost Anchor & Curved Pathing:** ฝูงยานเคลื่อนที่ตาม Cubic Bezier พร้อมจำกัดความเร็ว Cruise (`80%` ของยานช้าที่สุด / `≤ 85%` ของ Flagship), Outer-Arc Wheeling Cap, และ Wide-Arc Obstacle Detour เมื่อปิด `Pass-Through`
* **3-Phase Space Underpass (`DIVING 1.0s → SUBMERGED → CLIMBING 1.0s`):**
  * ใช้ Relative-Velocity Lookahead สำหรับยานในฝูงเดียวกัน และ Absolute-Velocity Lookahead สำหรับยานต่างฝูง/อุปสรรค
  * ขณะ `DIVING` และ `CLIMBING` จำกัดความเร็ว `≤ 75%` ของ `max_speed`; ขณะ `SUBMERGED` ผ่านใต้ยานฝ่ายเดียวกันได้เต็มความเร็ว (`100%`) แต่หากผ่านอุปสรรคสิ่งแวดล้อม (`underpass_bypasses_penalty == false`) จะถูกจำกัดความเร็วตาม `obstacle_data.pass_speed_cap_ratio` (ค่าทดสอบปัจจุบัน `20%`)
* **2-Second RCS Planar Translation & 5-Second Arrow Pad Window:** ยานสไลด์เข้าสล็อตโดยคงทิศหัวเรือตาม Flagship เมื่อระยะสไลด์ไม่เกิน `2.0s` (หรือ `5.0s` เมื่อบังคับด้วย Arrow Pad แบบกดค้างต่อเนื่อง)
* **Group Movement (Option A — Strict Port/Starboard ID Rule):** เมื่อสั่งการ 2+ ฝูงพร้อมกัน จัดเรียงฝูงที่มี `squadron_id` สูงกว่าไว้ทาง **Port (ซ้าย)** และ ID ต่ำกว่าไว้ทาง **Starboard (ขวา)** สมมาตรรอบ `0.0` โดยเริ่มจากจุดศูนย์ถ่วงจริงแบบ Zero-Jump
* **Formations, Intervals, Compositions & Flagship Doctrines:**
  * **Formations:** `LINE`, `COLUMN`, `WEDGE`, `DISPERSED` + ปรับ `RANKS` (`+/-`)
  * **Intervals:** `CLOSE < COMPACT < STANDARD (Default) < LOOSE < INDEPENDENT` โดย `CLOSE` คำนวณฐานแบบ Dynamic ตามขนาดยานในฝูง + Step-and-Wait Anti-Crowding
  * **Compositions:** `CAPITAL_LEAD`, `CRUISER_LEAD`, `DESTROYER_SCREEN`, `BALANCED`, `CITADEL`, `BULWARK`
  * **Flagship:** เลือกจากคลาสใหญ่ที่สุดอัตโนมัติ (สุ่มเมื่อคลาสเท่ากัน), รองรับ `FRONT / CENTER / REAR` พร้อม Lock Facing ระหว่างสลับตำแหน่ง, Strict Settle Gate, Auto-Failover และสถานะ Straggler ("รั้งท้าย")
* **RTS Controls & Lock Facing:** `Right-Click + Drag` (Move + Facing), `Shift + Right-Click` (Waypoint Queue พร้อมคง snapshot ของ `Pass-Through`), `Alt + Left-Drag` (Pure Translation Formation Drag), `Backspace` (Immediate Stop), `Spacebar` (Tactical Overlay), `Lock Facing` (รองรับ Target Tracking บน `DummyTarget` / อุปสรรค / ฝูงอื่น), `ESC` (Main Menu + Pause + Session Keybinding)
* **Pre-Battle Fleet Setup & Modular Object Designer (M1.7e-hotfix):**
  * **F5 Pre-Battle Fleet Setup Popup (`FleetSetupPopup`):** ป๊อปอัปจัดกองยานชั่วคราวก่อนเริ่มทดสอบ (1–10 ฝูง, เริ่มต้น 1 ฝูง, หยุด `SimulationClock` อัตโนมัติ, มีปุ่ม `Load Default (3 SQ)`, `Refresh Ships`, `+ Add Type` ผสมคลาสในฝูง, `Total: X Ships` ท้ายการ์ด และปุ่ม `Reset Default (3 SQ)` ใน `Config [v]`) โดยดึงรายชื่อยานทั้ง 3 คลาสพื้นฐานและ Custom Ship อัตโนมัติผ่าน `ShipDataRegistry`
  * **Modular `Object Designer` Editor Plugin (`addons/fleet_object_designer/`):** Dock ใน Godot Editor ที่สร้างจากเทมเพลต `DesignerCategorySpec` รองรับแท็บ `Ships` และ `Obstacles` (สร้างใหม่, ทำซ้ำ, บันทึก, ลบ Custom, Reset Default และเปิดแก้ใน Godot Inspector โดยตรงพร้อม `##` tooltips + `speed_preview_kms`) พร้อมโครงสร้างแท็บเทมเพลตสำหรับ `Weapons`, `Wings`, และ `Traits` ใน Milestone ถัดไป

---

## 5. ระบบการรบและ 6-Step Layered Damage Pipeline (Combat Doctrine — Milestone 2)
การรบผสมผสานระหว่าง **เรือประจัญบานยุค 1940 + เรือรบสมัยใหม่ (Long-Range Attrition)** กับ **สงครามยุค Ship of the Line (Decisive Broadside / Point-Blank)**

### 5.1 ระบบอาวุธและเกราะสองชั้น
| ระบบ | บทบาทและลักษณะการทำงาน | วิธีป้องกัน / เงื่อนไข |
| :--- | :--- | :--- |
| **Energy Weapons (ระยะไกล)** | เดินทางความเร็วแสง ใช้ยิงกดดันและทำสงครามบั่นทอน | ป้องกันด้วย **Deflector Shield** |
| **Deflector Shield** | ทำงานอัตโนมัติตลอดเวลา ยิงสวนทะลุเกราะได้ | Overheat / แตกเมื่อรับกำลังยิงเกินพิกัดหรือเตาปฏิกรณ์ร้อนจัด |
| **Kinetic & Missile (ระยะประชิด / ชี้ขาด)** | มีเวลาเดินทาง กระสุนจำกัด **ทะลุ Deflector Shield 100%** | หลบหลีก (Evasion) หรือกาง **Phase Shield** |
| **Phase Shield** | เกราะเฉพาะทิศทาง ป้องกันการโจมตีเกือบ 100% | **ยิงสวนทะลุไม่ได้**, สะสมความร้อนสูงมาก สั่งการผ่าน Auto-Stance หรือ *Brace for Impact* |

### 5.2 6-Step Layered Damage Pipeline (HOI4-Style Deterministic Resolution)
ทุกนัดที่โจมตีจะไหลผ่าน 6 ขั้นตอนอย่างชัดเจนและตรวจสอบได้ผ่าน `StatModifierPipeline`:
1. **Range / Hit & Evasion Check:** ตรวจสอบระยะยิง มุมป้อมปืน ความเร็วสัมพัทธ์ และค่าหลบหลีก (Evasion / Maneuver) ของเป้าหมาย
2. **Phase Shield Directional Block:** หากเป้าหมายกาง Phase Shield หันรับทิศทางกระสุน ดูดซับความเสียหายเกือบทั้งหมดและเพิ่ม Heat ให้เตาปฏิกรณ์เป้าหมาย
3. **Deflector Shield Resolution:** หากเป็น Energy Weapon ให้ Deflector Shield รับความเสียหายและเพิ่ม Heat; หากเป็น Kinetic / Missile ให้ **ทะลุผ่าน Deflector Shield 100%**
4. **Armor Rating Mitigation:** คำนวณการลดทอนความเสียหายด้วย `armor_rating` เทียบกับค่าเจาะเกราะ (Armor Penetration) ของอาวุธ
5. **Hull Damage & Subsystem / Heat Feedback:** หักค่า Hull Integrity ที่เหลือ พร้อมส่งผลกระทบต่อความร้อน (Heat Spike) หรือความเสียหายของระบบย่อย
6. **Destruction & Flagship Failover:** เมื่อ Hull ≤ 0 ทำลายยาน ลบออกจากฝูง และหากเป็น Flagship ให้ระบบ **Flagship Failover** แต่งตั้งยานลำถัดไปทันที (รองรับ `flagship_transfer_delay` command lockout)

### 5.3 ระบบพลังงานร่วม (Shared Reactor & Heat Economy)
* เตาปฏิกรณ์ใช้ทรัพยากรความร้อนร่วมกัน (`Heat: 0–100`) ระหว่างเครื่องยนต์, อาวุธ Energy, Deflector Shield และ Phase Shield
* **ภาวะ Overheat (`Heat == 100%`):** เข้าสู่ Emergency Venting ชั่วคราว ทำให้เกราะดับ เครื่องยนต์ลดกำลัง และยิงอาวุธ Energy ไม่ได้

---

## 6. โครงสร้างแผนที่: Tactical Map vs Strategy Map & Co-op Architecture
* **Tactical Map vs Strategy Map:**
  * **Tactical Map (`BattleSector`):** การรบและการจัดรูปขบวนแบบเรียลไทม์ ใช้ `max_speed` เชิงยุทธวิธี (`320 / 240 / 176 km/s`) ผ่าน `TacticalUnits`
  * **Strategy Map (Planned M3):** แผนที่ระดับเซกเตอร์/แคมเปญสำหรับการลาดตระเวน คุ้มกันขบวนลำเลียง และเคลื่อนพลระยะไกล ใช้ `base_traverse_speed` แยกจากความเร็วในฉากรบ แต่ใช้ **`SimulationClock` ตัวเดียวกัน** (`Pause / 1x / 3x`) เพื่อให้จังหวะเวลาต่อเนื่องเป็นระบบเดียว
* **Terrain & Obstacles:** เน้น Soft Terrain / Field Hazards ที่ส่งผลต่อความเร็ว ความร้อน และเซ็นเซอร์ (`ObstacleData`: `pass_speed_cap_ratio`, `underpass_bypasses_penalty`, `heat_modifier`, `sensor_modifier`) ได้แก่ *Ion/Sensor Nebula*, *Debris/Micro-Asteroid Field*, และ *Radiation Belt*
* **3-Tier Sensor, AI Director & HQ Chain of Command (M3):** `Unknown` → `Blip` → `Verified Intel`, Budget-Based AI Director พร้อม Leash Radius และ Early Warning, ภารกิจคุ้มกันขบวนลำเลียงเพื่อยึดดาว (Occupy 100%) และระบบ Requisition / Rank
* **Minecraft-Style Host-Authoritative Co-op (M4):**
  * **Host = Absolute Truth:** เครื่อง Host รัน Simulation หลักทั้งหมด (รวม `SpatialHashGrid` ต่อฉาก) และรับคำสั่งจากผู้เล่นทุกคนผ่าน `CommandBus`
  * **Co-op Time Control:** Host สั่งเปลี่ยนความเร็ว (`0x / 1x / 3x`) ได้ทันที; ผู้เล่น Non-Host สามารถโหวตเปลี่ยนความเร็วได้ และหาก Non-Host ทุกคนโหวตตรงกัน (**Unanimous Override**) ระบบจะเปลี่ยนความเร็วให้อัตโนมัติ

---

## 7. แผนการพัฒนา 12 ขั้นตอน (12-Step Development Roadmap — GDD v1.5)
| Step | Milestone | ขอบเขตหลัก | สถานะ |
| :---: | :--- | :--- | :---: |
| **1** | **M1.0–1.7d** | Core Formation & Movement Sandbox: `CommandBus`, Kinematic Ghost Anchor, 3 Ship Classes (DD/CA/BB), `SpatialHashGrid`, 3-Phase Underpass, Port/Starboard Group Engine, 2-Row NavBar, Doctrines, Lock Facing + `DummyTarget`, 5s Arrow Pad, `SimulationClock` + Co-op Votes, RTS Controls (`Alt+Drag`, `Shift+Queue`, `Backspace`), `Unit Profile` + `StatModifierPipeline` | เสร็จสมบูรณ์ |
| **2** | **M1.7e + Hotfix** | `TacticalUnits` (`1 px = 2 km`, `km/s`), Audit Polish (EMA/Deadband Speed, Rel-Vel Lookahead, Wide-Arc Detour, Group Queue-Tail), `MainMenu` (`ESC` + Temporary Keybinding), `tactical_ui_theme.tres`, `SpriteHitboxGenerator`, **F5 Pre-Battle Fleet Setup Popup + Default/Custom Reset**, **Modular `Object Designer` Plugin Template** (`Ships` / `Obstacles` + `Weapons`/`Wings`/`Traits` templates) & GitHub Sync | **เสร็จสมบูรณ์** |
| **3** | **M1.8** | **Carrier Class & Hybrid `Fighter Wings` / `Bomber Wings` Control:** Independent Strike Craft Layer (`z_index = 15`), `CAP` / `INTERCEPT` / `STRIKE` / `RECALL` orders, Group `WAIT MIX` fix & `AirWingPanel` Sub-Menu above Navigation Bar | **เสร็จสมบูรณ์** |
| **4** | **M1.9** | **Tactical Minimap, Bound-Group Formations, Control Polish & Golden Freeze:** Top-Right `TacticalMinimap` (`1.5x` Magnifier), Bound Custom Group `(GROUP)` Unified Mega-Formations (`Line/Column/Wedge/Dispersed (GROUP)`), Independent Group Move (with 3 Cohesive Exceptions), `Alt+Ctrl+Drag` Rotation, `F` / Double-Tap Camera Focus, `R` Lock Facing, Direct Wing Click + `wings_must_detour`, `Unit Profile` `MAX CAP`, `FrigateV1` Balance, `CODEBASE_GUIDE.md`, Co-op Instance Hooks & **Golden Freeze (`Millennial Sin: Battlefleet`)** | **เสร็จสมบูรณ์** |
| **5** | **M2.1** | **Tactical Combat Foundation:** Reactor & Heat/Overheat Economy, Coaxial vs Turret Firing Arcs, Centralized `ProjectileManager`, Energy Weapons & Deflector Shield | ถัดไป |
| **6** | **M2.2** | **Decisive Weapons & Active Defense:** Kinetic & Missile Ballistics (100% Deflector Bypass), Point-Defense (PD) Priority, Auto + 4-Directional Manual Phase Shield (*Brace for Impact*) | แผนงาน |
| **7** | **M2.3** | **Evasion, Underpass Combat & Wings Combat:** Evasion Token + Pass-Through Chain, 0.0–0.5s Dive Reset rules, 6-Step Layered Damage Pipeline completion & `Fighter`/`Bomber Wings` Combat Loop | แผนงาน |
| **8** | **M3.1** | **Strategy Map Dual-Space Foundation:** 64-bit Dual-Space Sector Map, `Task Force` traversal (`traverse_speed`), Engagement Bubble, Reinforcement Countdown & Pursuit Stack | แผนงาน |
| **9** | **M3.2** | **Recon, Convoy & Logistics Loop:** 3-Tier Sensor System (`Unknown` → `Blip` → `Verified Intel`), Convoy Escort, Visible `Detached` Mini Task Force, Resupply / 75% Repair Cap | แผนงาน |
| **10** | **M3.3** | **AI Director & Campaign Loop:** Budget-Based AI Director (Composition & Vector selection, Leash Radius, Early Warning), HQ Chain of Command, Requisition & Rank Progression | แผนงาน |
| **11** | **M4.1** | **Top-Down 2D + Fake Depth Visual Polish:** Production Ship Sprites + Normal Maps, `DirectionalLight2D`, Engine Trails, Parallax Sector Backdrop & Strategic Zoom Icons | แผนงาน |
| **12** | **M4.2** | **Minecraft-Style Host-Authoritative Co-op:** RPC `CommandBus`, Unanimous Vote Time Control UI, Tactical Squadron Lending, Client AOI Replication & Dedicated Server (`--headless`) | แผนงาน |
```

---

## `data/battleship.tres`

```ini
[gd_resource type="Resource" script_class="ShipData" format=3 uid="uid://b7vbr3e2w6koq"]

[ext_resource type="Script" uid="uid://bfivqo8hua2up" path="res://data/ShipData.gd" id="1_ship_data"]

[resource]
script = ExtResource("1_ship_data")
ship_class_name = "Battleship"
ship_size_tier = 3
is_default_ship = true
speed_preview_kms = "Max: 176.0 km/s | Cruise: 140.8 km/s | Reverse: 88.0 km/s"
max_speed = 88.0
acceleration = 32.0
turn_rate_deg = 22.0
angular_accel_deg = 36.0
lateral_drag = 1.6
arrival_radius = 220.0
hull_radius = 38.0
avoidance_radius = 102.0
armor_rating = 300.0
base_traverse_speed = 220.0
base_evasion_chance = 0.15
evasion_max_charges = 1
visual_scale = 1.9
hull_color = Color(0.46, 0.58, 0.74, 1)
```

---

## `data/carrier.tres`

```ini
[gd_resource type="Resource" script_class="ShipData" format=3]

[ext_resource type="Script" uid="uid://bfivqo8hua2up" path="res://data/ShipData.gd" id="1_ship_data"]

[resource]
script = ExtResource("1_ship_data")
ship_class_name = "Carrier"
ship_size_tier = 4
is_default_ship = true
speed_preview_kms = "Max: 144.0 km/s | Cruise: 115.2 km/s | Reverse: 72.0 km/s"
max_speed = 72.0
acceleration = 26.0
turn_rate_deg = 18.0
angular_accel_deg = 30.0
lateral_drag = 1.4
arrival_radius = 240.0
hull_radius = 46.0
avoidance_radius = 120.0
underpass_scale = 0.5
underpass_dive_duration = 1.0
underpass_transition_speed_ratio = 0.75
reverse_speed_ratio = 0.5
rcs_speed_ratio = 0.25
rcs_max_slide_time_sec = 2.0
rcs_reenter_slide_time_sec = 1.6
arrow_pad_max_slide_time_sec = 5.0
arrow_pad_reenter_slide_time_sec = 4.2
is_combat_ship = false
armor_rating = 220.0
base_traverse_speed = 200.0
base_evasion_chance = 0.1
evasion_max_charges = 1
evasion_cooldown_sec = 6.0
is_carrier = true
fighter_wing_capacity = 2
bomber_wing_capacity = 1
craft_per_wing = 4
hitbox_epsilon = 2.0
visual_scale = 2.2
hull_color = Color(0.42, 0.66, 0.64, 1)
```

---

## `data/cruiser.tres`

```ini
[gd_resource type="Resource" script_class="ShipData" format=3]

[ext_resource type="Script" uid="uid://bfivqo8hua2up" path="res://data/ShipData.gd" id="1_ship_data"]

[resource]
script = ExtResource("1_ship_data")
ship_class_name = "Cruiser"
ship_size_tier = 2
is_default_ship = true
speed_preview_kms = "Max: 240.0 km/s | Cruise: 192.0 km/s | Reverse: 120.0 km/s"
max_speed = 120.0
acceleration = 52.0
turn_rate_deg = 38.0
angular_accel_deg = 62.0
lateral_drag = 2.1
arrival_radius = 175.0
hull_radius = 28.0
avoidance_radius = 74.0
underpass_scale = 0.5
underpass_dive_duration = 1.0
underpass_transition_speed_ratio = 0.75
reverse_speed_ratio = 0.5
rcs_speed_ratio = 0.25
rcs_max_slide_time_sec = 2.0
rcs_reenter_slide_time_sec = 1.6
arrow_pad_max_slide_time_sec = 5.0
arrow_pad_reenter_slide_time_sec = 4.2
is_combat_ship = true
armor_rating = 140.0
base_traverse_speed = 300.0
base_evasion_chance = 0.45
evasion_max_charges = 1
evasion_cooldown_sec = 5.0
hitbox_epsilon = 2.0
visual_scale = 1.4
hull_color = Color(0.56, 0.72, 0.9, 1)
```

---

## `data/custom_ships/FrigateV1.tres`

```ini
[gd_resource type="Resource" script_class="ShipData" format=3 uid="uid://dpatrvo8wksfe"]

[ext_resource type="Script" uid="uid://bfivqo8hua2up" path="res://data/ShipData.gd" id="1_urm4u"]

[resource]
script = ExtResource("1_urm4u")
ship_class_name = "Frigate"
ship_size_tier = 1
is_default_ship = false
speed_preview_kms = "Max: 440.0 km/s | Cruise: 352.0 km/s | Reverse: 220.0 km/s"
max_speed = 220.0
acceleration = 92.0
turn_rate_deg = 68.0
angular_accel_deg = 110.0
lateral_drag = 2.8
arrival_radius = 125.0
hull_radius = 15.0
avoidance_radius = 40.0
underpass_scale = 0.65
underpass_dive_duration = 0.7
underpass_transition_speed_ratio = 0.75
reverse_speed_ratio = 0.5
rcs_speed_ratio = 0.25
rcs_max_slide_time_sec = 2.0
rcs_reenter_slide_time_sec = 1.6
arrow_pad_max_slide_time_sec = 5.0
arrow_pad_reenter_slide_time_sec = 4.2
is_combat_ship = true
armor_rating = 40.0
base_traverse_speed = 440.0
base_evasion_chance = 0.9
evasion_max_charges = 2
evasion_cooldown_sec = 5.0
is_carrier = false
fighter_wing_capacity = 0
bomber_wing_capacity = 0
craft_per_wing = 4
hitbox_epsilon = 2.0
visual_scale = 0.8
hull_color = Color(0, 1, 0.56078434, 1)
metadata/_custom_type_script = "uid://bfivqo8hua2up"
```

---

## `data/destroyer.tres`

```ini
[gd_resource type="Resource" script_class="ShipData" format=3 uid="uid://dxpatwo72w00o"]

[ext_resource type="Script" uid="uid://bfivqo8hua2up" path="res://data/ShipData.gd" id="1_ship_data"]

[resource]
script = ExtResource("1_ship_data")
ship_class_name = "Destroyer"
ship_size_tier = 1
is_default_ship = true
speed_preview_kms = "Max: 320.0 km/s | Cruise: 256.0 km/s | Reverse: 160.0 km/s"
max_speed = 160.0
acceleration = 82.0
turn_rate_deg = 60.0
angular_accel_deg = 100.0
lateral_drag = 2.6
arrival_radius = 140.0
hull_radius = 20.0
avoidance_radius = 54.0
underpass_scale = 0.5
underpass_dive_duration = 1.0
underpass_transition_speed_ratio = 0.75
reverse_speed_ratio = 0.5
rcs_speed_ratio = 0.25
rcs_max_slide_time_sec = 2.0
rcs_reenter_slide_time_sec = 1.6
arrow_pad_max_slide_time_sec = 5.0
arrow_pad_reenter_slide_time_sec = 4.2
is_combat_ship = true
armor_rating = 60.0
base_traverse_speed = 380.0
base_evasion_chance = 0.85
evasion_max_charges = 2
evasion_cooldown_sec = 5.0
hitbox_epsilon = 2.0
visual_scale = 1.0
hull_color = Color(0.72, 0.82, 0.92, 1)
```

---

## `data/obstacle_circle.tres`

```ini
[gd_resource type="Resource" script_class="ObstacleData" load_steps=2 format=3]

[ext_resource type="Script" path="res://data/ObstacleData.gd" id="1_obstacle_data"]

[resource]
script = ExtResource("1_obstacle_data")
obstacle_name = "Asteroid Cluster"
is_passable = true
pass_speed_cap_ratio = 0.2
underpass_bypasses_penalty = false
wings_must_detour = true
heat_modifier = 0.15
sensor_modifier = -0.15
```

---

## `data/obstacle_square.tres`

```ini
[gd_resource type="Resource" script_class="ObstacleData" load_steps=2 format=3]

[ext_resource type="Script" path="res://data/ObstacleData.gd" id="1_obstacle_data"]

[resource]
script = ExtResource("1_obstacle_data")
obstacle_name = "Debris Reef"
is_passable = true
pass_speed_cap_ratio = 0.2
underpass_bypasses_penalty = false
wings_must_detour = true
heat_modifier = 0.1
sensor_modifier = 0.0
```

---

## `data/obstacle_triangle.tres`

```ini
[gd_resource type="Resource" script_class="ObstacleData" load_steps=2 format=3]

[ext_resource type="Script" path="res://data/ObstacleData.gd" id="1_obstacle_data"]

[resource]
script = ExtResource("1_obstacle_data")
obstacle_name = "Ion Shoal"
is_passable = true
pass_speed_cap_ratio = 0.2
underpass_bypasses_penalty = false
wings_must_detour = false
heat_modifier = 0.0
sensor_modifier = -0.35
```

---

## `assets/themes/tactical_ui_theme.tres`

```ini
[gd_resource type="Theme" format=3 uid="uid://cdci1kbmnjtsw"]

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_disabled"]
content_margin_left = 8.0
content_margin_top = 4.0
content_margin_right = 8.0
content_margin_bottom = 4.0
bg_color = Color(0.06, 0.09, 0.14, 0.65)
border_width_left = 1
border_width_top = 1
border_width_right = 1
border_width_bottom = 1
border_color = Color(0.2, 0.28, 0.36, 0.5)
corner_radius_top_left = 4
corner_radius_top_right = 4
corner_radius_bottom_right = 4
corner_radius_bottom_left = 4

[sub_resource type="StyleBoxEmpty" id="StyleBoxEmpty_focus"]

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_hover"]
content_margin_left = 8.0
content_margin_top = 4.0
content_margin_right = 8.0
content_margin_bottom = 4.0
bg_color = Color(0.14, 0.24, 0.36, 0.98)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0, 0.9, 1, 1)
corner_radius_top_left = 4
corner_radius_top_right = 4
corner_radius_bottom_right = 4
corner_radius_bottom_left = 4

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_normal"]
content_margin_left = 8.0
content_margin_top = 4.0
content_margin_right = 8.0
content_margin_bottom = 4.0
bg_color = Color(0.1, 0.15, 0.23, 0.95)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.32, 0.48, 0.64, 0.9)
corner_radius_top_left = 4
corner_radius_top_right = 4
corner_radius_bottom_right = 4
corner_radius_bottom_left = 4

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_pressed"]
content_margin_left = 8.0
content_margin_top = 4.0
content_margin_right = 8.0
content_margin_bottom = 4.0
bg_color = Color(0.06, 0.24, 0.32, 0.96)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0, 0.92, 1, 1)
corner_radius_top_left = 4
corner_radius_top_right = 4
corner_radius_bottom_right = 4
corner_radius_bottom_left = 4

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_slider_fill"]
bg_color = Color(0, 0.78, 0.92, 0.9)
corner_radius_top_left = 3
corner_radius_top_right = 3
corner_radius_bottom_right = 3
corner_radius_bottom_left = 3

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_slider_bg"]
bg_color = Color(0.08, 0.13, 0.2, 0.95)
border_width_left = 1
border_width_top = 1
border_width_right = 1
border_width_bottom = 1
border_color = Color(0.24, 0.4, 0.54, 0.8)
corner_radius_top_left = 3
corner_radius_top_right = 3
corner_radius_bottom_right = 3
corner_radius_bottom_left = 3

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_input"]
content_margin_left = 6.0
content_margin_top = 3.0
content_margin_right = 6.0
content_margin_bottom = 3.0
bg_color = Color(0.06, 0.1, 0.16, 0.95)
border_width_left = 1
border_width_top = 1
border_width_right = 1
border_width_bottom = 1
border_color = Color(0.26, 0.42, 0.58, 0.85)
corner_radius_top_left = 3
corner_radius_top_right = 3
corner_radius_bottom_right = 3
corner_radius_bottom_left = 3

[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_panel"]
bg_color = Color(0.04, 0.07, 0.12, 0.92)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.18, 0.34, 0.48, 0.92)
corner_radius_top_left = 6
corner_radius_top_right = 6
corner_radius_bottom_right = 6
corner_radius_bottom_left = 6

[resource]
Button/colors/font_color = Color(0.88, 0.96, 1, 1)
Button/colors/font_disabled_color = Color(0.45, 0.54, 0.62, 0.7)
Button/colors/font_hover_color = Color(0.94, 0.99, 1, 1)
Button/colors/font_pressed_color = Color(0.8, 0.98, 1, 1)
Button/styles/disabled = SubResource("StyleBoxFlat_btn_disabled")
Button/styles/focus = SubResource("StyleBoxEmpty_focus")
Button/styles/hover = SubResource("StyleBoxFlat_btn_hover")
Button/styles/normal = SubResource("StyleBoxFlat_btn_normal")
Button/styles/pressed = SubResource("StyleBoxFlat_btn_pressed")
HSlider/styles/grabber_area = SubResource("StyleBoxFlat_slider_fill")
HSlider/styles/grabber_area_highlight = SubResource("StyleBoxFlat_slider_fill")
HSlider/styles/slider = SubResource("StyleBoxFlat_slider_bg")
Label/colors/font_color = Color(0.86, 0.93, 0.98, 1)
LineEdit/colors/font_color = Color(0.9, 0.96, 1, 1)
LineEdit/styles/normal = SubResource("StyleBoxFlat_input")
OptionButton/colors/font_color = Color(0.88, 0.96, 1, 1)
OptionButton/styles/focus = SubResource("StyleBoxEmpty_focus")
OptionButton/styles/hover = SubResource("StyleBoxFlat_btn_hover")
OptionButton/styles/normal = SubResource("StyleBoxFlat_btn_normal")
OptionButton/styles/pressed = SubResource("StyleBoxFlat_btn_pressed")
PanelContainer/styles/panel = SubResource("StyleBoxFlat_panel")
```

---

## `addons/fleet_object_designer/designer_category_spec.gd`

```gdscript
@tool
class_name DesignerCategorySpec
extends RefCounted

## Reusable Data-Driven Category Template for the Fleet Object Designer Editor Plugin.
##
## HOW TO ADD A NEW DESIGNER TAB (e.g., Weapons, Wings, Traits):
##   1. Create your Resource script (e.g., res://data/WeaponData.gd) with ## Inspector tooltips.
##   2. Register a DesignerCategorySpec in build_default_categories() with:
##        - is_implemented = true
##        - default_paths, custom_dir, file_prefix, resource_class_label
##        - create_new_factory, reset_default_factory, item_label_getter
##   3. The ObjectDesignerDock automatically renders the full list + New/Duplicate/Save/Delete/Reset
##      toolbar and opens any selected Resource directly in Godot's native Inspector.

var category_id: String = ""
var display_name: String = ""
var is_implemented: bool = false
var planned_milestone: String = ""
var description: String = ""
var default_paths: Array[String] = []
var custom_dir: String = ""
var file_prefix: String = "custom_item"
var resource_class_label: String = "Resource"
var create_new_factory: Callable = Callable()
var reset_default_factory: Callable = Callable()
var item_label_getter: Callable = Callable()


func is_default_path(res_path: String) -> bool:
	return default_paths.has(res_path)


func list_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if not is_implemented:
		return items

	var seen: Dictionary = {}
	for def_path: String in default_paths:
		seen[def_path] = true
		if ResourceLoader.exists(def_path):
			var res: Resource = ResourceLoader.load(def_path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res != null:
				items.append({
					"path": def_path,
					"label": _resolve_label(res, def_path),
					"is_default": true,
					"resource": res,
				})

	var custom_items: Array[Dictionary] = []
	if not custom_dir.is_empty():
		var dir: DirAccess = DirAccess.open(custom_dir)
		if dir != null:
			dir.list_dir_begin()
			var entry: String = dir.get_next()
			while not entry.is_empty():
				if not dir.current_is_dir() and entry.ends_with(".tres"):
					var full_path: String = custom_dir.path_join(entry)
					if not seen.has(full_path):
						seen[full_path] = true
						var res: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
						if res != null:
							custom_items.append({
								"path": full_path,
								"label": _resolve_label(res, full_path),
								"is_default": false,
								"resource": res,
							})
				entry = dir.get_next()
			dir.list_dir_end()

	custom_items.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return str(a["label"]).to_lower() < str(b["label"]).to_lower()
	)
	for c_item: Dictionary in custom_items:
		items.append(c_item)
	return items


func create_new_custom_resource() -> Dictionary:
	if not is_implemented or not create_new_factory.is_valid():
		return {"ok": false, "path": "", "resource": null, "message": "Category is not active yet."}

	_ensure_custom_dir_exists()
	var save_path: String = _allocate_unique_custom_path(file_prefix)
	var new_res: Resource = create_new_factory.call() as Resource
	if new_res == null:
		return {"ok": false, "path": "", "resource": null, "message": "Factory returned null resource."}

	var err: Error = ResourceSaver.save(new_res, save_path)
	if err != OK:
		return {"ok": false, "path": save_path, "resource": null, "message": "Save failed (err=%d)" % err}

	var loaded: Resource = ResourceLoader.load(save_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"path": save_path,
		"resource": loaded if loaded != null else new_res,
		"message": "Created %s" % save_path.get_file(),
	}


func duplicate_resource(source_path: String) -> Dictionary:
	if not is_implemented or source_path.is_empty() or not ResourceLoader.exists(source_path):
		return {"ok": false, "path": "", "resource": null, "message": "Select a valid item to duplicate."}

	var src: Resource = ResourceLoader.load(source_path, "", ResourceLoader.CACHE_MODE_REUSE)
	if src == null:
		return {"ok": false, "path": "", "resource": null, "message": "Failed to load source resource."}

	_ensure_custom_dir_exists()
	var base_slug: String = source_path.get_file().get_basename() + "_copy"
	var save_path: String = _allocate_unique_custom_path(base_slug)
	var copy_res: Resource = src.duplicate(true)
	if copy_res is ShipData:
		var sd: ShipData = copy_res as ShipData
		sd.is_default_ship = false
		sd.ship_class_name = "%s MkII" % sd.ship_class_name
		sd.refresh_speed_preview()
	elif copy_res is ObstacleData:
		var od: ObstacleData = copy_res as ObstacleData
		od.obstacle_name = "%s Copy" % od.obstacle_name

	var err: Error = ResourceSaver.save(copy_res, save_path)
	if err != OK:
		return {"ok": false, "path": save_path, "resource": null, "message": "Duplicate save failed (err=%d)" % err}

	var loaded: Resource = ResourceLoader.load(save_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"path": save_path,
		"resource": loaded if loaded != null else copy_res,
		"message": "Duplicated to %s" % save_path.get_file(),
	}


func save_resource(res: Resource, target_path: String) -> Dictionary:
	if res == null or target_path.is_empty():
		return {"ok": false, "message": "No resource selected to save."}
	if res is ShipData:
		(res as ShipData).refresh_speed_preview()
	var err: Error = ResourceSaver.save(res, target_path)
	if err != OK:
		return {"ok": false, "message": "Save failed (err=%d)" % err}
	return {"ok": true, "message": "Saved %s" % target_path.get_file()}


func delete_custom_resource(res_path: String) -> Dictionary:
	if res_path.is_empty():
		return {"ok": false, "message": "No item selected."}
	if is_default_path(res_path):
		return {"ok": false, "message": "Default resources cannot be deleted."}
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	var err: Error = DirAccess.remove_absolute(abs_path)
	if err != OK:
		return {"ok": false, "message": "Delete failed (err=%d)" % err}
	return {"ok": true, "message": "Deleted %s" % res_path.get_file()}


func reset_default_resource(res_path: String) -> Dictionary:
	if not is_default_path(res_path) or not reset_default_factory.is_valid():
		return {"ok": false, "resource": null, "message": "Select a [DEFAULT] item to reset."}
	var fresh: Resource = reset_default_factory.call(res_path) as Resource
	if fresh == null:
		return {"ok": false, "resource": null, "message": "No canonical preset for %s" % res_path}
	var err: Error = ResourceSaver.save(fresh, res_path)
	if err != OK:
		return {"ok": false, "resource": null, "message": "Reset save failed (err=%d)" % err}
	var loaded: Resource = ResourceLoader.load(res_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"resource": loaded if loaded != null else fresh,
		"message": "Reset %s to factory defaults" % res_path.get_file(),
	}


func _resolve_label(res: Resource, path: String) -> String:
	if item_label_getter.is_valid():
		var txt: String = str(item_label_getter.call(res)).strip_edges()
		if not txt.is_empty():
			return txt
	return path.get_file().get_basename()


func _ensure_custom_dir_exists() -> void:
	if custom_dir.is_empty():
		return
	var abs_dir: String = ProjectSettings.globalize_path(custom_dir)
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)


func _allocate_unique_custom_path(prefix: String) -> String:
	var idx: int = 1
	while true:
		var candidate: String = custom_dir.path_join("%s_%02d.tres" % [prefix, idx])
		if not FileAccess.file_exists(candidate):
			return candidate
		idx += 1
	return custom_dir.path_join("%s.tres" % prefix)


static func build_default_categories() -> Array[DesignerCategorySpec]:
	var categories: Array[DesignerCategorySpec] = []

	# Tab 1: Ships (Fully Active)
	var ships_spec: DesignerCategorySpec = DesignerCategorySpec.new()
	ships_spec.category_id = "ships"
	ships_spec.display_name = "Ships"
	ships_spec.is_implemented = true
	ships_spec.planned_milestone = "Active"
	ships_spec.description = "Built-in Default Ships (Destroyer, Cruiser, Battleship, Carrier) & Custom ShipData (.tres) profiles."
	ships_spec.default_paths = [
		"res://data/destroyer.tres",
		"res://data/cruiser.tres",
		"res://data/battleship.tres",
		"res://data/carrier.tres",
	]
	ships_spec.custom_dir = "res://data/custom_ships"
	ships_spec.file_prefix = "custom_ship"
	ships_spec.resource_class_label = "Ship"
	ships_spec.create_new_factory = Callable(DesignerCategorySpec, "_create_new_custom_ship")
	ships_spec.reset_default_factory = Callable(DesignerCategorySpec, "_create_canonical_default_ship")
	ships_spec.item_label_getter = func(res: Resource) -> String:
		return (res as ShipData).ship_class_name if res is ShipData else ""
	categories.append(ships_spec)

	# Tab 2: Obstacles (Fully Active — proves reusable template)
	var obs_spec: DesignerCategorySpec = DesignerCategorySpec.new()
	obs_spec.category_id = "obstacles"
	obs_spec.display_name = "Obstacles"
	obs_spec.is_implemented = true
	obs_spec.planned_milestone = "Active"
	obs_spec.description = "SectorObstacle terrain modifiers (passability, speed cap, heat & sensor hooks)."
	obs_spec.default_paths = [
		"res://data/obstacle_square.tres",
		"res://data/obstacle_triangle.tres",
		"res://data/obstacle_circle.tres",
	]
	obs_spec.custom_dir = "res://data/custom_obstacles"
	obs_spec.file_prefix = "custom_obstacle"
	obs_spec.resource_class_label = "Obstacle"
	obs_spec.create_new_factory = Callable(DesignerCategorySpec, "_create_new_custom_obstacle")
	obs_spec.reset_default_factory = Callable(DesignerCategorySpec, "_create_canonical_default_obstacle")
	obs_spec.item_label_getter = func(res: Resource) -> String:
		return (res as ObstacleData).obstacle_name if res is ObstacleData else ""
	categories.append(obs_spec)

	# Tabs 3-5: Modular Template Placeholders
	categories.append(_make_placeholder_spec(
		"weapons",
		"Weapons",
		"Milestone 2.0",
		"Template Ready — Planned for Milestone 2.0 (Energy, Kinetic, Missile & Point-Defense WeaponData resources)."
	))
	categories.append(_make_placeholder_spec(
		"wings",
		"Wings",
		"Milestone 1.8",
		"Template Ready — Planned for Milestone 1.8 (Carrier Strike Craft: Fighter Wings & Bomber Wings)."
	))
	categories.append(_make_placeholder_spec(
		"traits",
		"Traits",
		"Milestone 3.0",
		"Template Ready — Planned for Milestone 3.0 (Admiral, Hull & Sector Traits feeding StatModifierPipeline)."
	))

	return categories


static func _make_placeholder_spec(
	id_str: String,
	title: String,
	milestone: String,
	desc: String
) -> DesignerCategorySpec:
	var spec: DesignerCategorySpec = DesignerCategorySpec.new()
	spec.category_id = id_str
	spec.display_name = title
	spec.is_implemented = false
	spec.planned_milestone = milestone
	spec.description = desc
	return spec


static func _create_new_custom_ship() -> ShipData:
	var sd: ShipData = ShipData.new()
	sd.ship_class_name = "Custom Frigate"
	sd.ship_size_tier = 1
	sd.is_default_ship = false
	sd.max_speed = 145.0
	sd.acceleration = 74.0
	sd.turn_rate_deg = 52.0
	sd.angular_accel_deg = 88.0
	sd.lateral_drag = 2.4
	sd.arrival_radius = 150.0
	sd.hull_radius = 22.0
	sd.avoidance_radius = 58.0
	sd.underpass_scale = 0.50
	sd.underpass_dive_duration = 1.0
	sd.underpass_transition_speed_ratio = 0.75
	sd.reverse_speed_ratio = 0.50
	sd.armor_rating = 85.0
	sd.base_traverse_speed = 350.0
	sd.base_evasion_chance = 0.70
	sd.evasion_max_charges = 2
	sd.visual_scale = 1.1
	sd.hull_color = Color(0.54, 0.88, 0.78, 1.0)
	sd.refresh_speed_preview()
	return sd


static func _create_canonical_default_ship(res_path: String) -> ShipData:
	var sd: ShipData = ShipData.new()
	sd.is_default_ship = true
	match res_path:
		"res://data/destroyer.tres":
			sd.ship_class_name = "Destroyer"
			sd.ship_size_tier = 1
			sd.max_speed = 160.0
			sd.acceleration = 82.0
			sd.turn_rate_deg = 60.0
			sd.angular_accel_deg = 100.0
			sd.lateral_drag = 2.6
			sd.arrival_radius = 140.0
			sd.hull_radius = 20.0
			sd.avoidance_radius = 54.0
			sd.armor_rating = 60.0
			sd.base_traverse_speed = 380.0
			sd.base_evasion_chance = 0.85
			sd.evasion_max_charges = 2
			sd.visual_scale = 1.0
			sd.hull_color = Color(0.72, 0.82, 0.92, 1.0)
		"res://data/cruiser.tres":
			sd.ship_class_name = "Cruiser"
			sd.ship_size_tier = 2
			sd.max_speed = 120.0
			sd.acceleration = 52.0
			sd.turn_rate_deg = 38.0
			sd.angular_accel_deg = 62.0
			sd.lateral_drag = 2.1
			sd.arrival_radius = 175.0
			sd.hull_radius = 28.0
			sd.avoidance_radius = 74.0
			sd.armor_rating = 140.0
			sd.base_traverse_speed = 300.0
			sd.base_evasion_chance = 0.45
			sd.evasion_max_charges = 1
			sd.visual_scale = 1.4
			sd.hull_color = Color(0.56, 0.72, 0.90, 1.0)
		"res://data/battleship.tres":
			sd.ship_class_name = "Battleship"
			sd.ship_size_tier = 3
			sd.max_speed = 88.0
			sd.acceleration = 32.0
			sd.turn_rate_deg = 22.0
			sd.angular_accel_deg = 36.0
			sd.lateral_drag = 1.6
			sd.arrival_radius = 220.0
			sd.hull_radius = 38.0
			sd.avoidance_radius = 102.0
			sd.armor_rating = 300.0
			sd.base_traverse_speed = 220.0
			sd.base_evasion_chance = 0.15
			sd.evasion_max_charges = 1
			sd.visual_scale = 1.9
			sd.hull_color = Color(0.46, 0.58, 0.74, 1.0)
		"res://data/carrier.tres":
			sd.ship_class_name = "Carrier"
			sd.ship_size_tier = 4
			sd.is_combat_ship = false
			sd.max_speed = 72.0
			sd.acceleration = 26.0
			sd.turn_rate_deg = 18.0
			sd.angular_accel_deg = 30.0
			sd.lateral_drag = 1.4
			sd.arrival_radius = 240.0
			sd.hull_radius = 46.0
			sd.avoidance_radius = 120.0
			sd.armor_rating = 220.0
			sd.base_traverse_speed = 200.0
			sd.base_evasion_chance = 0.10
			sd.evasion_max_charges = 1
			sd.evasion_cooldown_sec = 6.0
			sd.is_carrier = true
			sd.fighter_wing_capacity = 2
			sd.bomber_wing_capacity = 1
			sd.craft_per_wing = 4
			sd.visual_scale = 2.2
			sd.hull_color = Color(0.42, 0.66, 0.64, 1.0)
		_:
			return null
	sd.refresh_speed_preview()
	return sd


static func _create_new_custom_obstacle() -> ObstacleData:
	var od: ObstacleData = ObstacleData.new()
	od.obstacle_name = "Custom Nebula"
	od.is_passable = true
	od.pass_speed_cap_ratio = 0.35
	od.underpass_bypasses_penalty = false
	od.heat_modifier = 0.0
	od.sensor_modifier = -0.40
	return od


static func _create_canonical_default_obstacle(res_path: String) -> ObstacleData:
	var od: ObstacleData = ObstacleData.new()
	od.is_passable = true
	od.pass_speed_cap_ratio = 0.20
	od.underpass_bypasses_penalty = false
	match res_path:
		"res://data/obstacle_square.tres":
			od.obstacle_name = "Debris Reef"
			od.wings_must_detour = true
			od.heat_modifier = 0.10
			od.sensor_modifier = 0.0
		"res://data/obstacle_triangle.tres":
			od.obstacle_name = "Ion Shoal"
			od.wings_must_detour = false
			od.heat_modifier = 0.0
			od.sensor_modifier = -0.35
		"res://data/obstacle_circle.tres":
			od.obstacle_name = "Asteroid Cluster"
			od.wings_must_detour = true
			od.heat_modifier = 0.15
			od.sensor_modifier = -0.15
		_:
			return null
	return od
```

---

## `addons/fleet_object_designer/object_designer_dock.gd`

```gdscript
@tool
class_name ObjectDesignerDock
extends Control

## Modular Editor Dock built directly from DesignerCategorySpec entries.
## Active tabs (Ships, Obstacles) list [DEFAULT] and [CUSTOM] resources and open any
## selected item straight in Godot's native Inspector so ## tooltips, sliders, color pickers,
## and sprite pickers work natively with zero custom form duplication.

@onready var category_tabs: TabContainer = $Margin/MainVBox/CategoryTabs
@onready var status_label: Label = $Margin/MainVBox/StatusLabel

var edit_resource_callback: Callable = Callable()
var filesystem_scan_callback: Callable = Callable()

var _categories: Array[DesignerCategorySpec] = []
var _tab_states: Dictionary = {} # String category_id -> Dictionary of UI controls & cached items


func _ready() -> void:
	rebuild_tabs()


func rebuild_tabs() -> void:
	if category_tabs == null:
		return
	for child: Node in category_tabs.get_children():
		child.queue_free()
	_tab_states.clear()

	_categories = DesignerCategorySpec.build_default_categories()
	for spec: DesignerCategorySpec in _categories:
		if spec.is_implemented:
			_build_active_category_tab(spec)
		else:
			_build_placeholder_category_tab(spec)


func refresh_all_categories() -> void:
	for spec: DesignerCategorySpec in _categories:
		if spec.is_implemented:
			refresh_category(spec.category_id)


func refresh_category(category_id: String, select_path: String = "") -> void:
	if not _tab_states.has(category_id):
		return
	var state: Dictionary = _tab_states[category_id]
	var spec: DesignerCategorySpec = state["spec"] as DesignerCategorySpec
	var list_ctrl: ItemList = state["item_list"] as ItemList
	var items: Array[Dictionary] = spec.list_items()
	state["items"] = items

	list_ctrl.clear()
	var idx_to_select: int = -1
	for i: int in range(items.size()):
		var item: Dictionary = items[i]
		var prefix: String = "[DEFAULT] " if bool(item["is_default"]) else "[CUSTOM]  "
		list_ctrl.add_item(prefix + str(item["label"]))
		list_ctrl.set_item_tooltip(i, str(item["path"]))
		if not select_path.is_empty() and str(item["path"]) == select_path:
			idx_to_select = i

	if idx_to_select >= 0:
		list_ctrl.select(idx_to_select)
		_on_item_selected(idx_to_select, category_id, false)
	elif items.size() > 0:
		list_ctrl.select(0)
		_update_button_states(category_id)
	else:
		_update_button_states(category_id)


func _build_active_category_tab(spec: DesignerCategorySpec) -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = spec.display_name
	root.add_theme_constant_override("separation", 6)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = spec.description
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(desc_lbl)

	var row1: HBoxContainer = HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	root.add_child(row1)

	var new_btn: Button = Button.new()
	new_btn.text = "+ New Custom %s" % spec.resource_class_label
	new_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_btn.pressed.connect(_on_new_pressed.bind(spec.category_id))
	row1.add_child(new_btn)

	var dup_btn: Button = Button.new()
	dup_btn.text = "Duplicate Selected"
	dup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dup_btn.pressed.connect(_on_duplicate_pressed.bind(spec.category_id))
	row1.add_child(dup_btn)

	var row2: HBoxContainer = HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	root.add_child(row2)

	var save_btn: Button = Button.new()
	save_btn.text = "Save Selected"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.pressed.connect(_on_save_pressed.bind(spec.category_id))
	row2.add_child(save_btn)

	var del_btn: Button = Button.new()
	del_btn.text = "Delete Custom"
	del_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del_btn.pressed.connect(_on_delete_pressed.bind(spec.category_id))
	row2.add_child(del_btn)

	var row3: HBoxContainer = HBoxContainer.new()
	row3.add_theme_constant_override("separation", 4)
	root.add_child(row3)

	var reset_btn: Button = Button.new()
	reset_btn.text = "Reset Default %s" % spec.resource_class_label
	reset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_btn.pressed.connect(_on_reset_default_pressed.bind(spec.category_id))
	row3.add_child(reset_btn)

	var refresh_btn: Button = Button.new()
	refresh_btn.text = "Refresh"
	refresh_btn.pressed.connect(refresh_category.bind(spec.category_id, ""))
	row3.add_child(refresh_btn)

	var item_list: ItemList = ItemList.new()
	item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_list.custom_minimum_size = Vector2(0.0, 160.0)
	item_list.item_selected.connect(
		func(idx: int) -> void:
			_on_item_selected(idx, spec.category_id, true)
	)
	root.add_child(item_list)

	category_tabs.add_child(root)
	_tab_states[spec.category_id] = {
		"spec": spec,
		"item_list": item_list,
		"dup_btn": dup_btn,
		"save_btn": save_btn,
		"del_btn": del_btn,
		"reset_btn": reset_btn,
		"items": [],
	}
	refresh_category(spec.category_id)


func _build_placeholder_category_tab(spec: DesignerCategorySpec) -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = spec.display_name
	root.add_theme_constant_override("separation", 10)

	var title_lbl: Label = Label.new()
	title_lbl.text = "Template Ready — Planned for %s" % spec.planned_milestone
	root.add_child(title_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = spec.description
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(desc_lbl)

	var hint_lbl: Label = Label.new()
	hint_lbl.text = "Extension pattern: register an active DesignerCategorySpec in addons/fleet_object_designer/designer_category_spec.gd."
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint_lbl)

	category_tabs.add_child(root)


func _get_selected_item(category_id: String) -> Dictionary:
	if not _tab_states.has(category_id):
		return {}
	var state: Dictionary = _tab_states[category_id]
	var list_ctrl: ItemList = state["item_list"] as ItemList
	var items: Array = state["items"] as Array
	var sel: PackedInt32Array = list_ctrl.get_selected_items()
	if sel.is_empty():
		return {}
	var idx: int = sel[0]
	if idx < 0 or idx >= items.size():
		return {}
	return items[idx] as Dictionary


func _update_button_states(category_id: String) -> void:
	if not _tab_states.has(category_id):
		return
	var state: Dictionary = _tab_states[category_id]
	var item: Dictionary = _get_selected_item(category_id)
	var has_item: bool = not item.is_empty()
	var is_def: bool = bool(item.get("is_default", false))

	(state["dup_btn"] as Button).disabled = not has_item
	(state["save_btn"] as Button).disabled = not has_item
	(state["del_btn"] as Button).disabled = (not has_item) or is_def
	(state["reset_btn"] as Button).disabled = (not has_item) or (not is_def)


func _on_item_selected(_idx: int, category_id: String, open_in_inspector: bool) -> void:
	_update_button_states(category_id)
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var res: Resource = item["resource"] as Resource
	if open_in_inspector and res != null and edit_resource_callback.is_valid():
		edit_resource_callback.call(res)
		_set_status("Inspecting %s" % str(item["path"]))


func _on_new_pressed(category_id: String) -> void:
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.create_new_custom_resource()
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(result["path"]))
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _on_duplicate_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.duplicate_resource(str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(result["path"]))
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _on_save_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.save_resource(item["resource"] as Resource, str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(item["path"]))


func _on_delete_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.delete_custom_resource(str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id)


func _on_reset_default_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var path: String = str(item["path"])
	var result: Dictionary = spec.reset_default_resource(path)
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, path)
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _trigger_filesystem_scan() -> void:
	if filesystem_scan_callback.is_valid():
		filesystem_scan_callback.call()


func _set_status(msg: String) -> void:
	if status_label != null:
		status_label.text = msg
```

---

## `addons/fleet_object_designer/plugin.gd`

```gdscript
@tool
extends EditorPlugin

## Fleet Object Designer EditorPlugin:
## Mounts the modular ObjectDesignerDock into Godot's left dock area so users can create,
## duplicate, save, delete, and factory-reset ShipData & ObstacleData resources directly
## using Godot's native Inspector (with full ## tooltips and live km/s previews).

const DOCK_SCENE: PackedScene = preload("res://addons/fleet_object_designer/object_designer_dock.tscn")

var _dock: ObjectDesignerDock = null


func _enter_tree() -> void:
	_dock = DOCK_SCENE.instantiate() as ObjectDesignerDock
	if _dock == null:
		return
	_dock.edit_resource_callback = _edit_resource_in_inspector
	_dock.filesystem_scan_callback = _scan_filesystem
	add_control_to_dock(DOCK_SLOT_LEFT_BR, _dock)


func _exit_tree() -> void:
	if _dock != null and is_instance_valid(_dock):
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null


func _edit_resource_in_inspector(res: Resource) -> void:
	if res != null:
		EditorInterface.edit_resource(res)


func _scan_filesystem() -> void:
	var fs: EditorFileSystem = EditorInterface.get_resource_filesystem()
	if fs != null:
		fs.scan()
```

---

## `data/ObstacleData.gd`

```gdscript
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
```

---

## `data/ShipData.gd`

```gdscript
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
```

---

## `data/ShipGroupEntry.gd`

```gdscript
@tool
class_name ShipGroupEntry
extends Resource

## Pre-F5 Inspector & Dev-Tool Squadron Ship Group Entry:
## Step 1: pick Ship Class Preset (or CUSTOM ShipData).
## Step 2: set Quantity (1..30).

enum ShipClassPreset {
	DESTROYER,
	CRUISER,
	BATTLESHIP,
	CUSTOM,
	CARRIER,
}

static var DESTROYER_RES: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_RES: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_RES: ShipData = preload("res://data/battleship.tres")
static var CARRIER_RES: ShipData = preload("res://data/carrier.tres")

@export var ship_class: ShipClassPreset = ShipClassPreset.DESTROYER:
	set(value):
		ship_class = value
		emit_changed()

@export var custom_ship_data: ShipData = null:
	set(value):
		custom_ship_data = value
		emit_changed()

@export_range(1, 30, 1) var quantity: int = 4:
	set(value):
		quantity = clampi(value, 1, 30)
		emit_changed()


func resolve_ship_data() -> ShipData:
	match ship_class:
		ShipClassPreset.DESTROYER:
			return DESTROYER_RES
		ShipClassPreset.CRUISER:
			return CRUISER_RES
		ShipClassPreset.BATTLESHIP:
			return BATTLESHIP_RES
		ShipClassPreset.CARRIER:
			return CARRIER_RES
		ShipClassPreset.CUSTOM:
			return custom_ship_data if custom_ship_data != null else DESTROYER_RES
	return DESTROYER_RES


func get_display_class_name() -> String:
	var data: ShipData = resolve_ship_data()
	if data != null and not data.ship_class_name.is_empty():
		return data.ship_class_name
	match ship_class:
		ShipClassPreset.DESTROYER:
			return "Destroyer"
		ShipClassPreset.CRUISER:
			return "Cruiser"
		ShipClassPreset.BATTLESHIP:
			return "Battleship"
		ShipClassPreset.CARRIER:
			return "Carrier"
	return "Custom"
```

---

## `data/SquadronSetupConfig.gd`

```gdscript
@tool
class_name SquadronSetupConfig
extends Resource

## Pre-F5 Godot Inspector & Future Dev-Tool Squadron Setup Resource.
## Replaces repetitive per-ship Array[ShipData] clicking with ShipGroupEntry (Class + Quantity)
## and computes a live read-only roster_summary directly inside the Inspector.

const CommandBusScript := preload("res://scripts/core/CommandBus.gd")

@export var squadron_name: String = "SQ-1":
	set(value):
		squadron_name = value
		emit_changed()

@export var spawn_position: Vector2 = Vector2.ZERO:
	set(value):
		spawn_position = value
		emit_changed()

@export var default_formation: CommandBusScript.FormationType = CommandBusScript.FormationType.LINE:
	set(value):
		default_formation = value
		emit_changed()

@export var default_interval: CommandBusScript.IntervalType = CommandBusScript.IntervalType.STANDARD:
	set(value):
		default_interval = value
		emit_changed()

@export var ship_groups: Array[ShipGroupEntry] = []:
	set(value):
		for old_entry: ShipGroupEntry in ship_groups:
			if old_entry != null and old_entry.changed.is_connected(_on_entry_changed):
				old_entry.changed.disconnect(_on_entry_changed)
		ship_groups = value
		for entry: ShipGroupEntry in ship_groups:
			if entry != null and not entry.changed.is_connected(_on_entry_changed):
				entry.changed.connect(_on_entry_changed)
		refresh_summary()
		emit_changed()

@export var roster_summary: String = ""


func _on_entry_changed() -> void:
	refresh_summary()
	emit_changed()


func get_total_ship_count() -> int:
	var total: int = 0
	for entry: ShipGroupEntry in ship_groups:
		if entry != null:
			total += maxi(entry.quantity, 0)
	return total


func build_ship_roster() -> Array[ShipData]:
	var roster: Array[ShipData] = []
	for entry: ShipGroupEntry in ship_groups:
		if entry == null:
			continue
		var data: ShipData = entry.resolve_ship_data()
		if data == null:
			continue
		for _i: int in range(maxi(entry.quantity, 0)):
			roster.append(data)
	if roster.is_empty():
		roster.append(ShipGroupEntry.DESTROYER_RES)
	return roster


func refresh_summary() -> void:
	var counts: Dictionary = {}
	var total: int = 0
	for entry: ShipGroupEntry in ship_groups:
		if entry == null:
			continue
		var qty: int = maxi(entry.quantity, 0)
		if qty <= 0:
			continue
		total += qty
		var cls_name: String = entry.get_display_class_name()
		counts[cls_name] = int(counts.get(cls_name, 0)) + qty

	if total <= 0:
		roster_summary = "Total: 0 Ships (Empty - defaults to 1 Destroyer)"
		return

	var ordered_keys: Array[String] = ["Carrier", "Battleship", "Cruiser", "Destroyer"]
	var parts: Array[String] = []
	for k: String in ordered_keys:
		if counts.has(k):
			parts.append("%d %s" % [int(counts[k]), k])
	for k_var: Variant in counts.keys():
		var k_str: String = str(k_var)
		if not ordered_keys.has(k_str):
			parts.append("%d %s" % [int(counts[k_var]), k_str])

	roster_summary = "Total: %d Ships (%s)" % [total, ", ".join(parts)]
```

---

## `scenes/sector/BattleSector.gd`

```gdscript
@tool
class_name BattleSector
extends Node2D

## Milestone 1.7b Tactical Sandbox Controller:
## - Owns SpatialHashGrid rebuilt once per physics tick (scales to 10 Squadrons / 250+ ships)
## - Orchestrates zero-jump GroupAnchor movement (Port/Starboard Option A) via CommandBus
## - Renders Total-War-style Spacebar Tactical Overlay (active paths, destination ghosts, badges)
## - Handles 1-9/0 Squadron hotkeys, Ctrl+1..0 custom Group bindings, Alt+1..0 unbind
## - Provides Sandbox Config API (1-10 Squadrons, templates, live Underpass Scale, tuning)

signal selection_changed(selected_ids: Array[int])
signal squadrons_changed()
signal hotkeys_changed()

const MIN_SQUADRONS: int = 1
const MAX_SQUADRONS: int = 10

const SQUADRON_SCENE: PackedScene = preload("res://scenes/units/SquadronAnchor.tscn")
static var DESTROYER_DATA: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_DATA: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_DATA: ShipData = preload("res://data/battleship.tres")
static var CARRIER_DATA: ShipData = preload("res://data/carrier.tres")

@export var min_facing_drag_distance: float = 16.0
@export var multi_squadron_padding: float = 135.0
@export var arrow_pad_nudge_distance: float = 55.0
@export var arrow_pad_rotate_deg: float = 15.0
@export var arrow_pad_hold_speed_ratio: float = 0.35
@export var arrow_pad_hold_rotate_deg_sec: float = 30.0
@export var show_sector_grid: bool = true
@export var grid_extent: float = TacticalUnits.TEST_MAP_EXTENT_PX
@export var grid_spacing: float = TacticalUnits.DEFAULT_GRID_SPACING_PX
@export var show_setup_popup_on_start: bool = true

@export_group("Pre-F5 Squadron Setup")
@export var use_inspector_setup: bool = true
@export_range(1, 10, 1) var initial_squadron_count: int = 3:
	set(value):
		initial_squadron_count = clampi(value, MIN_SQUADRONS, MAX_SQUADRONS)
		_sync_squadron_config_array_size()
@export var squadron_configs: Array[SquadronSetupConfig] = []:
	set(value):
		for old_cfg: SquadronSetupConfig in squadron_configs:
			if old_cfg != null and old_cfg.changed.is_connected(_on_inspector_config_changed):
				old_cfg.changed.disconnect(_on_inspector_config_changed)
		squadron_configs = value
		for cfg: SquadronSetupConfig in squadron_configs:
			if cfg != null and not cfg.changed.is_connected(_on_inspector_config_changed):
				cfg.changed.connect(_on_inspector_config_changed)
		if not squadron_configs.is_empty():
			var clamped_n: int = clampi(squadron_configs.size(), MIN_SQUADRONS, MAX_SQUADRONS)
			if initial_squadron_count != clamped_n:
				initial_squadron_count = clamped_n
		refresh_fleet_summary()
@export var total_fleet_summary: String = ""

@onready var camera_rig: CameraRig = $CameraRig
@onready var tactical_hud: TacticalHUD = $TacticalHUD
@onready var main_menu: MainMenu = get_node_or_null("MainMenu") as MainMenu
@onready var fleet_setup_popup: FleetSetupPopup = get_node_or_null("FleetSetupPopup") as FleetSetupPopup

var spatial_grid: SpatialHashGrid = SpatialHashGrid.new(160.0)
var squadrons: Array[SquadronAnchor] = []
var group_anchors: Array[GroupAnchor] = []
var selected_squadron_ids: Array[int] = [1]
var custom_group_bindings: Dictionary = {} # int slot (1..10) -> Array[int] squadron_ids

var global_straggler_timeout: float = 3.0
var global_allow_same_class_underpass: bool = true
var global_underpass_scale: float = 0.50

var squadron_anchor: SquadronAnchor:
	get:
		return squadrons[0] if not squadrons.is_empty() else null

var _all_ships_cache: Array[ShipUnit] = []
var _is_dragging_order: bool = false
var _drag_start_world: Vector2 = Vector2.ZERO
var _drag_current_world: Vector2 = Vector2.ZERO

var _is_left_dragging: bool = false
var _box_start_screen: Vector2 = Vector2.ZERO
var _box_start_world: Vector2 = Vector2.ZERO
var _box_current_world: Vector2 = Vector2.ZERO

var _is_formation_dragging: bool = false
var _formation_drag_origin_world: Vector2 = Vector2.ZERO
var _formation_drag_current_world: Vector2 = Vector2.ZERO
var _formation_drag_angle_delta: float = 0.0
var _formation_drag_last_mouse_x: float = 0.0
var _formation_drag_squadrons: Array[SquadronAnchor] = []
var _formation_drag_start_positions: Dictionary = {} # int sq_id -> Vector2
var _formation_drag_start_facings: Dictionary = {} # int sq_id -> float

var _last_hotkey_slot: int = -1
var _last_hotkey_time_ms: int = 0

var _tactical_overlay_forced: bool = false
var _tactical_overlay_active: bool = false

var _arrow_hold_active: bool = false
var _arrow_hold_local_dir: Vector2 = Vector2.ZERO
var _arrow_hold_rot_sign: float = 0.0
var _arrow_hold_elapsed: float = 0.0
var _arrow_hold_applied_dist: float = 0.0
var _arrow_hold_applied_rot_deg: float = 0.0


func _ready() -> void:
	refresh_fleet_summary()
	if Engine.is_editor_hint():
		return

	CommandBus.group_move_ordered.connect(_on_group_move_ordered)
	CommandBus.group_unified_formation_ordered.connect(_on_group_unified_formation_ordered)
	CommandBus.squadron_stop_ordered.connect(_on_squadron_stop_ordered)

	if use_inspector_setup and not squadron_configs.is_empty():
		apply_inspector_squadron_setup()

	_discover_squadrons()
	_sanitize_initial_selection()
	_apply_selection_visuals()
	rebuild_spatial_grid()

	if tactical_hud != null:
		tactical_hud.setup(self)
	if fleet_setup_popup != null:
		fleet_setup_popup.setup(self, tactical_hud)
	if main_menu != null:
		main_menu.setup(tactical_hud, fleet_setup_popup)

	# On F5 interactive launch, open Pre-Battle Fleet Setup Popup (paused) so the player
	# can pick 1-10 temporary Squadrons or Load Default (3 SQ). Skipped in --headless tests.
	if show_setup_popup_on_start and DisplayServer.get_name() != "headless" and fleet_setup_popup != null:
		fleet_setup_popup.open_popup(true)


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if CommandBus.group_move_ordered.is_connected(_on_group_move_ordered):
		CommandBus.group_move_ordered.disconnect(_on_group_move_ordered)
	if CommandBus.group_unified_formation_ordered.is_connected(_on_group_unified_formation_ordered):
		CommandBus.group_unified_formation_ordered.disconnect(_on_group_unified_formation_ordered)
	if CommandBus.squadron_stop_ordered.is_connected(_on_squadron_stop_ordered):
		CommandBus.squadron_stop_ordered.disconnect(_on_squadron_stop_ordered)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta > 0.0:
		step_arrow_pad_hold(sim_delta)
	rebuild_spatial_grid()
	_prune_finished_groups()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var overlay_now: bool = _tactical_overlay_forced or Input.is_action_pressed("tactical_overlay_hold")
	var needs_redraw: bool = false

	if overlay_now != _tactical_overlay_active:
		_tactical_overlay_active = overlay_now
		_sync_overlay_visibility_to_squadrons()
		needs_redraw = true
	elif _tactical_overlay_active:
		needs_redraw = true

	if _is_formation_dragging:
		_formation_drag_current_world = get_global_mouse_position()
		needs_redraw = true
	elif _is_dragging_order:
		_drag_current_world = get_global_mouse_position()
		needs_redraw = true
	elif _is_left_dragging:
		_box_current_world = get_global_mouse_position()
		needs_redraw = true

	if not needs_redraw:
		for sq: SquadronAnchor in get_selected_squadrons():
			if sq.has_active_order() or (sq.lock_facing and sq.lock_target != null and is_instance_valid(sq.lock_target)):
				needs_redraw = true
				break

	if needs_redraw:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if fleet_setup_popup != null and fleet_setup_popup.is_popup_open():
		return
	if main_menu != null and main_menu.is_menu_open():
		return
	if event.is_action_pressed("toggle_pause"):
		SimulationClock.toggle_pause()
		return
	if event.is_action_pressed("focus_selected"):
		focus_camera_on_selection()
		return
	if event.is_action_pressed("toggle_lock_facing"):
		toggle_lock_facing_on_selected()
		return
	if event.is_action_pressed("stop_selected"):
		_issue_stop_to_selected()
		return
	if event.is_action_pressed("formation_rank_inc"):
		_issue_rank_to_selected(1)
		return
	if event.is_action_pressed("formation_rank_dec"):
		_issue_rank_to_selected(-1)
		return

	# Number keys 1-9, 0 for Squadron Selection, Ctrl+1..0 custom Group bind, Alt+1..0 unbind.
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			var slot_num: int = _keycode_to_slot_number(key_ev.physical_keycode)
			if slot_num == -1:
				slot_num = _keycode_to_slot_number(key_ev.keycode)
			if slot_num != -1:
				handle_number_hotkey(slot_num, key_ev.ctrl_pressed, key_ev.alt_pressed, key_ev.shift_pressed)
				return

	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and tactical_hud != null:
			tactical_hud.close_all_submenus()

		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				if mouse_event.alt_pressed and not selected_squadron_ids.is_empty():
					begin_formation_drag_at(get_global_mouse_position())
				else:
					_begin_left_select(mouse_event.position)
			else:
				if _is_formation_dragging:
					commit_formation_drag(mouse_event.shift_pressed)
				elif _is_left_dragging:
					_commit_left_select(mouse_event.position, mouse_event.shift_pressed)
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			if mouse_event.pressed:
				if _is_formation_dragging:
					cancel_formation_drag()
				elif tactical_hud != null and tactical_hud.is_air_wing_panel_open() and not tactical_hud.get_selected_air_wings().is_empty():
					handle_wing_right_click_order(get_global_mouse_position())
				else:
					_begin_order_drag()
			elif _is_dragging_order:
				_commit_order_drag(mouse_event.shift_pressed)
	elif event is InputEventMouseMotion:
		if _is_formation_dragging:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			update_formation_drag_at(get_global_mouse_position(), mm.ctrl_pressed)
		elif _is_dragging_order:
			_drag_current_world = get_global_mouse_position()
			queue_redraw()
		elif _is_left_dragging:
			_box_current_world = get_global_mouse_position()
			queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		return
	if show_sector_grid:
		_draw_sector_grid()

	_draw_lock_target_indicators()

	if _tactical_overlay_active:
		_draw_tactical_overlay()
	else:
		_draw_selected_active_paths()

	if _is_left_dragging:
		_draw_selection_box()

	if _is_formation_dragging:
		_draw_formation_drag_preview()
	elif _is_dragging_order:
		_draw_order_preview()


func _sync_squadron_config_array_size() -> void:
	var target_count: int = clampi(initial_squadron_count, MIN_SQUADRONS, MAX_SQUADRONS)
	var resized: Array[SquadronSetupConfig] = squadron_configs.duplicate()
	while resized.size() < target_count:
		var idx: int = resized.size()
		var cfg: SquadronSetupConfig = SquadronSetupConfig.new()
		cfg.squadron_name = "SQ-%d" % (idx + 1)
		cfg.spawn_position = Vector2(-360.0 + float(idx % 5) * 280.0, 40.0 + float(floori(float(idx) / 5.0)) * 320.0)
		var grp_entry: ShipGroupEntry = ShipGroupEntry.new()
		grp_entry.ship_class = ShipGroupEntry.ShipClassPreset.DESTROYER
		grp_entry.quantity = 6
		var groups: Array[ShipGroupEntry] = [grp_entry]
		cfg.ship_groups = groups
		cfg.refresh_summary()
		resized.append(cfg)
	while resized.size() > target_count:
		resized.pop_back()
	squadron_configs = resized
	refresh_fleet_summary()


func _on_inspector_config_changed() -> void:
	refresh_fleet_summary()


func refresh_fleet_summary() -> void:
	var sq_total: int = 0
	var ship_total: int = 0
	for cfg: SquadronSetupConfig in squadron_configs:
		if cfg == null:
			continue
		cfg.refresh_summary()
		sq_total += 1
		ship_total += maxi(cfg.get_total_ship_count(), 1)
	total_fleet_summary = "Fleet: %d Squadrons | %d Ships" % [sq_total, ship_total]


func apply_inspector_squadron_setup() -> void:
	if squadron_configs.is_empty():
		return

	# Cleanly remove any pre-existing scene SquadronAnchor children so zero duplicates/orphans remain.
	var to_remove: Array[Node] = []
	for child: Node in get_children():
		if child is SquadronAnchor:
			to_remove.append(child)
	for node: Node in to_remove:
		remove_child(node)
		node.queue_free()

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()
			grp.queue_free()
	group_anchors.clear()
	squadrons.clear()

	var count: int = mini(squadron_configs.size(), MAX_SQUADRONS)
	for i: int in range(count):
		var cfg: SquadronSetupConfig = squadron_configs[i]
		if cfg == null:
			continue
		var roster: Array[ShipData] = cfg.build_ship_roster()
		var instance: Node = SQUADRON_SCENE.instantiate()
		var sq: SquadronAnchor = instance as SquadronAnchor
		if sq == null:
			instance.queue_free()
			continue
		var sq_id: int = i + 1
		sq.name = "Squadron_%d" % sq_id
		sq.squadron_id = sq_id
		sq.squadron_name = cfg.squadron_name if not cfg.squadron_name.is_empty() else ("SQ-%d" % sq_id)
		sq.position = cfg.spawn_position
		sq.current_formation = cfg.default_formation
		sq.current_interval = cfg.default_interval
		sq.ship_roster = roster
		sq.ship_count = roster.size()
		sq.default_ship_data = DESTROYER_DATA
		sq.flagship_straggler_timeout = global_straggler_timeout
		sq.allow_same_class_underpass = global_allow_same_class_underpass
		add_child(sq)


## Spawns 1..10 temporary test Squadrons from FleetSetupPopup or Default Reset specs
## without modifying BattleSector.tscn or saved resources.
func spawn_from_setup_specs(specs: Array[Dictionary]) -> void:
	if specs.is_empty():
		return

	# Cleanly remove all active Squadrons and GroupAnchors (zero stale nodes or orphans).
	var to_remove: Array[Node] = []
	for child: Node in get_children():
		if child is SquadronAnchor:
			to_remove.append(child)
	for node: Node in to_remove:
		remove_child(node)
		node.queue_free()

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()
			remove_child(grp)
			grp.queue_free()
	group_anchors.clear()
	squadrons.clear()
	custom_group_bindings.clear()

	var count: int = clampi(specs.size(), MIN_SQUADRONS, MAX_SQUADRONS)
	for i: int in range(count):
		var spec: Dictionary = specs[i]
		var roster: Array[ShipData] = []
		var entries: Array = spec.get("entries", []) as Array
		for e_item: Variant in entries:
			var entry: Dictionary = e_item as Dictionary
			var sd: ShipData = entry.get("ship_data", null) as ShipData
			var qty: int = clampi(int(entry.get("quantity", 0)), 0, 60)
			if sd != null and qty > 0:
				for _k: int in range(qty):
					roster.append(sd)

		if roster.is_empty():
			roster.append(DESTROYER_DATA)

		var instance: Node = SQUADRON_SCENE.instantiate()
		var sq: SquadronAnchor = instance as SquadronAnchor
		if sq == null:
			instance.queue_free()
			continue

		var sq_id: int = i + 1
		var raw_name: String = str(spec.get("name", "")).strip_edges()
		sq.name = "Squadron_%d" % sq_id
		sq.squadron_id = sq_id
		sq.squadron_name = raw_name if not raw_name.is_empty() else ("SQ-%d" % sq_id)
		sq.ship_roster = roster
		sq.ship_count = roster.size()
		sq.default_ship_data = DESTROYER_DATA
		sq.flagship_straggler_timeout = global_straggler_timeout
		sq.allow_same_class_underpass = global_allow_same_class_underpass

		var desired_pos: Vector2 = Vector2.INF
		if spec.has("spawn_pos") and (spec["spawn_pos"] as Vector2) != Vector2.INF:
			desired_pos = spec["spawn_pos"] as Vector2
		else:
			var col: int = i % 5
			var row: int = floori(float(i) / 5.0)
			var cols_in_row: int = mini(5, count - row * 5)
			# Wide >= 520 px default spawn spacing so 4-10 Squadrons never overlap on frame 0.
			var spacing_x: float = 540.0
			var spacing_y: float = 540.0
			var start_x: float = -float(cols_in_row - 1) * spacing_x * 0.5
			desired_pos = Vector2(start_x + float(col) * spacing_x, 40.0 + float(row) * spacing_y)

		sq.position = desired_pos
		add_child(sq)
		var safe_pos: Vector2 = sq.clamp_point_outside_obstacles(sq.global_position)
		if safe_pos.distance_squared_to(sq.global_position) > 1.0:
			sq.global_position = safe_pos
			sq.respawn_with_roster(roster)
		sq.set_spatial_grid(spatial_grid)
		sq.set_tactical_overlay_visible(_tactical_overlay_active)
		squadrons.append(sq)

	squadrons.sort_custom(func(a: SquadronAnchor, b: SquadronAnchor) -> bool: return a.squadron_id < b.squadron_id)
	selected_squadron_ids.clear()
	if not squadrons.is_empty():
		selected_squadron_ids.append(squadrons[0].squadron_id)

	_apply_selection_visuals()
	rebuild_spatial_grid()
	squadrons_changed.emit()
	selection_changed.emit(selected_squadron_ids.duplicate())
	hotkeys_changed.emit()
	queue_redraw()


## 1-click return to the canonical 3 Default Test Squadrons without touching scene files.
func reset_to_default_squadrons() -> void:
	spawn_from_setup_specs(ShipDataRegistry.build_default_3_squadron_specs())


## Re-opens the Pre-Battle Fleet Setup Popup mid-test (accessible from in-game Config panel).
func open_fleet_setup_popup(reset_to_single: bool = false) -> void:
	if fleet_setup_popup != null:
		fleet_setup_popup.open_popup(reset_to_single)


func set_tactical_overlay_forced(forced: bool) -> void:
	_tactical_overlay_forced = forced
	_tactical_overlay_active = forced or Input.is_action_pressed("tactical_overlay_hold")
	_sync_overlay_visibility_to_squadrons()
	queue_redraw()


func is_tactical_overlay_active() -> bool:
	return _tactical_overlay_active


func _sync_overlay_visibility_to_squadrons() -> void:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.set_tactical_overlay_visible(_tactical_overlay_active)


func is_squadron_decorations_visible(sq: SquadronAnchor) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	return selected_squadron_ids.has(sq.squadron_id) or _tactical_overlay_active


## Returns structured snapshot of active Tactical Overlay entries for verification.
func get_tactical_overlay_snapshot() -> Dictionary:
	var entries: Array[Dictionary] = []
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		var dest_pos: Vector2 = sq.get_final_order_pos()
		var dest_facing: float = sq.get_final_order_facing()
		entries.append({
			"squadron_id": sq.squadron_id,
			"selected": selected_squadron_ids.has(sq.squadron_id),
			"has_active_order": sq.has_active_order(),
			"path_points": sq.get_active_path_points(),
			"dest_pos": dest_pos,
			"dest_facing": dest_facing,
			"ghosts": sq.get_preview_ship_ghosts(dest_pos, dest_facing),
			"summary": sq.get_doctrine_summary(),
		})
	return {
		"active": _tactical_overlay_active,
		"entries": entries,
	}


func handle_number_hotkey(
	slot_num: int,
	ctrl_held: bool,
	alt_held: bool,
	shift_held: bool
) -> void:
	if slot_num < 1 or slot_num > MAX_SQUADRONS:
		return

	if ctrl_held:
		if not selected_squadron_ids.is_empty():
			custom_group_bindings[slot_num] = selected_squadron_ids.duplicate()
			hotkeys_changed.emit()
		return

	if alt_held:
		if custom_group_bindings.has(slot_num):
			custom_group_bindings.erase(slot_num)
			hotkeys_changed.emit()
		return

	# Default / Custom selection for keys 1-9, 0 (slot 10) with double-tap camera focus.
	var now_ms: int = Time.get_ticks_msec()
	var is_double_tap: bool = (not shift_held) and (_last_hotkey_slot == slot_num) and ((now_ms - _last_hotkey_time_ms) <= 350)
	_last_hotkey_slot = slot_num
	_last_hotkey_time_ms = now_ms

	if custom_group_bindings.has(slot_num):
		var raw_ids: Array = custom_group_bindings[slot_num]
		var valid_ids: Array[int] = []
		for item: Variant in raw_ids:
			var sq_id: int = int(item)
			if get_squadron_by_id(sq_id) != null:
				valid_ids.append(sq_id)
		if not valid_ids.is_empty():
			if shift_held:
				for sq_id: int in valid_ids:
					if not selected_squadron_ids.has(sq_id):
						selected_squadron_ids.append(sq_id)
			else:
				selected_squadron_ids = valid_ids
			_sort_selected_ids()
			_apply_selection_visuals()
			selection_changed.emit(selected_squadron_ids.duplicate())
			if is_double_tap:
				focus_camera_on_selection()
		return

	# Unbound number key selects Squadron with matching squadron_id (1..10).
	if get_squadron_by_id(slot_num) != null:
		select_squadron_by_click(slot_num, shift_held)
		if is_double_tap:
			focus_camera_on_selection()


func is_selection_bound_group(ids: Array[int] = []) -> bool:
	var target_ids: Array[int] = selected_squadron_ids if ids.is_empty() else ids
	if target_ids.size() < 2:
		return false
	var sorted_sel: Array[int] = target_ids.duplicate()
	sorted_sel.sort()
	for slot_key: Variant in custom_group_bindings.keys():
		var raw: Array = custom_group_bindings[slot_key] as Array
		if raw.size() != sorted_sel.size():
			continue
		var sorted_bound: Array[int] = []
		for item: Variant in raw:
			sorted_bound.append(int(item))
		sorted_bound.sort()
		if sorted_bound == sorted_sel:
			return true
	return false


func get_active_unified_group_for_selection(selected: Array[SquadronAnchor]) -> GroupAnchor:
	if selected.size() < 2:
		return null
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.matches_members(selected):
			return grp
	return null


func break_unified_group_for_squadron(sq: SquadronAnchor) -> void:
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.member_squadrons.has(sq):
			grp.clear_group()


func focus_camera_on_selection() -> Vector2:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return camera_rig._target_position if camera_rig != null else Vector2.ZERO

	var focus_pos: Vector2 = Vector2.ZERO
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		focus_pos = (
			sq.flagship.global_position
			if (sq.flagship != null and is_instance_valid(sq.flagship))
			else sq.global_position
		)
	else:
		for sq: SquadronAnchor in selected:
			focus_pos += sq.global_position
		focus_pos /= float(selected.size())

	if camera_rig != null:
		camera_rig.focus_world_position(focus_pos)
	return focus_pos


func toggle_lock_facing_on_selected() -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var next_lock: bool = not selected[0].lock_facing
	for sq: SquadronAnchor in selected:
		CommandBus.issue_lock_facing_order(sq.squadron_id, next_lock)


func get_custom_hotkey_badges_for_squadron(squadron_id: int) -> Array[int]:
	var badges: Array[int] = []
	for slot_key: Variant in custom_group_bindings.keys():
		var arr: Array = custom_group_bindings[slot_key]
		if arr.has(squadron_id):
			badges.append(int(slot_key))
	badges.sort()
	return badges


func issue_selected_nudge(local_dir: Vector2) -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var dir_norm: Vector2 = local_dir.normalized()
	if dir_norm.length_squared() < 0.01:
		return

	for sq: SquadronAnchor in selected:
		_detach_squadron_from_groups(sq)
		var ref_angle: float = (
			sq.flagship.rotation
			if (sq.flagship != null and is_instance_valid(sq.flagship))
			else sq.rotation
		)
		var world_delta: Vector2 = dir_norm.rotated(ref_angle) * arrow_pad_nudge_distance
		CommandBus.issue_nudge_order(sq.squadron_id, world_delta)


func issue_selected_rotate(angle_delta_deg: float) -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var delta_rad: float = deg_to_rad(angle_delta_deg)
	for sq: SquadronAnchor in selected:
		_detach_squadron_from_groups(sq)
		CommandBus.issue_rotate_order(sq.squadron_id, delta_rad)


func begin_arrow_pad_hold(local_dir: Vector2, rot_sign: float) -> void:
	_arrow_hold_active = true
	_arrow_hold_local_dir = local_dir.normalized() if local_dir.length_squared() > 0.01 else Vector2.ZERO
	_arrow_hold_rot_sign = rot_sign
	_arrow_hold_elapsed = 0.0
	_arrow_hold_applied_dist = 0.0
	_arrow_hold_applied_rot_deg = 0.0


func end_arrow_pad_hold(apply_tap_completion: bool = true) -> void:
	if not _arrow_hold_active:
		return

	var was_short_tap: bool = (_arrow_hold_elapsed < 0.16)
	var saved_dir: Vector2 = _arrow_hold_local_dir
	var saved_rot: float = _arrow_hold_rot_sign
	var applied_dist: float = _arrow_hold_applied_dist
	var applied_rot_deg: float = _arrow_hold_applied_rot_deg

	_arrow_hold_active = false
	_arrow_hold_local_dir = Vector2.ZERO
	_arrow_hold_rot_sign = 0.0
	_arrow_hold_elapsed = 0.0
	_arrow_hold_applied_dist = 0.0
	_arrow_hold_applied_rot_deg = 0.0

	if not apply_tap_completion or not was_short_tap:
		return

	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return

	if saved_dir.length_squared() > 0.01:
		var rem_dist: float = maxf(arrow_pad_nudge_distance - applied_dist, 0.0)
		if rem_dist > 1.0:
			for sq: SquadronAnchor in selected:
				_detach_squadron_from_groups(sq)
				var world_delta: Vector2 = saved_dir.rotated(sq.rotation) * rem_dist
				CommandBus.issue_nudge_order(sq.squadron_id, world_delta)
	elif absf(saved_rot) > 0.01:
		var rem_deg: float = maxf(arrow_pad_rotate_deg - applied_rot_deg, 0.0)
		if rem_deg > 0.5:
			var delta_rad: float = deg_to_rad(saved_rot * rem_deg)
			for sq: SquadronAnchor in selected:
				_detach_squadron_from_groups(sq)
				CommandBus.issue_rotate_order(sq.squadron_id, delta_rad)


func step_arrow_pad_hold(delta: float) -> void:
	if not _arrow_hold_active:
		return

	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		end_arrow_pad_hold(false)
		return

	_arrow_hold_elapsed += delta
	var unified_grp: GroupAnchor = get_active_unified_group_for_selection(selected)
	if unified_grp == null:
		for sq: SquadronAnchor in selected:
			_detach_squadron_from_groups(sq)

	if _arrow_hold_local_dir.length_squared() > 0.01:
		var min_max_speed: float = INF
		for sq: SquadronAnchor in selected:
			min_max_speed = minf(min_max_speed, sq.get_squadron_current_max_speed())
		if min_max_speed >= INF:
			min_max_speed = 120.0
		var hold_speed: float = min_max_speed * arrow_pad_hold_speed_ratio
		var step_dist: float = hold_speed * delta
		_arrow_hold_applied_dist += step_dist
		if unified_grp != null:
			unified_grp.nudge_unified_group(_arrow_hold_local_dir.rotated(unified_grp.rotation) * step_dist)
		elif selected.size() >= 2:
			# Exception 2: Arrow Pad moves entire Group cohesively along shared Group heading.
			var heading_sum: Vector2 = Vector2.ZERO
			for sq: SquadronAnchor in selected:
				heading_sum += Vector2.RIGHT.rotated(sq.rotation)
			var shared_rot: float = heading_sum.angle() if heading_sum.length_squared() > 0.01 else selected[0].rotation
			var world_step: Vector2 = _arrow_hold_local_dir.rotated(shared_rot) * step_dist
			for sq: SquadronAnchor in selected:
				CommandBus.issue_nudge_order(sq.squadron_id, world_step)
		else:
			var world_step: Vector2 = _arrow_hold_local_dir.rotated(selected[0].rotation) * step_dist
			CommandBus.issue_nudge_order(selected[0].squadron_id, world_step)
	elif absf(_arrow_hold_rot_sign) > 0.01:
		var step_deg: float = _arrow_hold_rot_sign * arrow_pad_hold_rotate_deg_sec * delta
		_arrow_hold_applied_rot_deg += absf(step_deg)
		var step_rad: float = deg_to_rad(step_deg)
		if unified_grp != null:
			unified_grp.rotate_unified_group(step_rad)
		elif selected.size() == 1:
			CommandBus.issue_rotate_order(selected[0].squadron_id, step_rad)
		else:
			var centroid: Vector2 = Vector2.ZERO
			for sq: SquadronAnchor in selected:
				centroid += sq.global_position
			centroid /= float(selected.size())
			for sq: SquadronAnchor in selected:
				var rel: Vector2 = sq.global_position - centroid
				var rotated_rel: Vector2 = rel.rotated(step_rad)
				CommandBus.issue_nudge_order(sq.squadron_id, rotated_rel - rel)
				CommandBus.issue_rotate_order(sq.squadron_id, step_rad)


func _detach_squadron_from_groups(sq: SquadronAnchor) -> void:
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)


func get_dummy_targets() -> Array[DummyTarget]:
	var result: Array[DummyTarget] = []
	if not is_inside_tree():
		return result
	for node: Node in get_tree().get_nodes_in_group("lockable_targets"):
		var dt: DummyTarget = node as DummyTarget
		if dt != null and is_instance_valid(dt):
			result.append(dt)
	return result


func is_dummy_patrol_enabled() -> bool:
	for dt: DummyTarget in get_dummy_targets():
		if dt.patrol_enabled:
			return true
	return false


func set_dummy_patrol_enabled(enabled: bool) -> void:
	for dt: DummyTarget in get_dummy_targets():
		dt.set_patrol_enabled(enabled)


func is_selection_lock_facing_active(selected: Array[SquadronAnchor]) -> bool:
	if selected.is_empty():
		return false
	for sq: SquadronAnchor in selected:
		if not sq.lock_facing:
			return false
	return true


func pick_lockable_target_at_world_pos(
	world_pos: Vector2,
	excluded_squadron_ids: Array[int]
) -> Node2D:
	if not is_inside_tree():
		return null

	# 1. DummyTarget / lockable_targets group (highest priority).
	for node: Node in get_tree().get_nodes_in_group("lockable_targets"):
		var dt: DummyTarget = node as DummyTarget
		if dt != null and is_instance_valid(dt) and dt.is_point_inside(world_pos):
			return dt

	# 2. Other Squadrons NOT in current selection (strictly ignores self-targeting).
	var best_sq: SquadronAnchor = null
	var best_dist: float = INF
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or excluded_squadron_ids.has(sq.squadron_id):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var pick_r: float = (ship.ship_data.hull_radius if ship.ship_data != null else 20.0) + 18.0
			var d: float = ship.global_position.distance_to(world_pos)
			if d <= pick_r and d < best_dist:
				best_dist = d
				best_sq = sq
	if best_sq != null:
		return best_sq

	# 3. Any SectorObstacle.
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs != null and is_instance_valid(obs) and obs.is_point_inside(world_pos, 10.0):
			return obs

	return null


func is_formation_dragging() -> bool:
	return _is_formation_dragging


func begin_formation_drag_at(world_pos: Vector2) -> bool:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return false
	_is_left_dragging = false
	_is_dragging_order = false
	_is_formation_dragging = true
	_formation_drag_origin_world = world_pos
	_formation_drag_current_world = world_pos
	_formation_drag_angle_delta = 0.0
	_formation_drag_last_mouse_x = world_pos.x
	_formation_drag_squadrons = selected.duplicate()
	_formation_drag_start_positions.clear()
	_formation_drag_start_facings.clear()
	for sq: SquadronAnchor in _formation_drag_squadrons:
		_formation_drag_start_positions[sq.squadron_id] = sq.global_position
		_formation_drag_start_facings[sq.squadron_id] = sq.rotation
	queue_redraw()
	return true


func update_formation_drag_at(world_pos: Vector2, ctrl_held: bool = false) -> void:
	if not _is_formation_dragging:
		return
	if ctrl_held:
		var dx: float = world_pos.x - _formation_drag_last_mouse_x
		_formation_drag_angle_delta = wrapf(_formation_drag_angle_delta + dx * 0.008, -PI, PI)
	else:
		_formation_drag_current_world = world_pos
	_formation_drag_last_mouse_x = world_pos.x
	queue_redraw()


func cancel_formation_drag() -> void:
	if not _is_formation_dragging:
		return
	_is_formation_dragging = false
	_formation_drag_angle_delta = 0.0
	_formation_drag_squadrons.clear()
	_formation_drag_start_positions.clear()
	_formation_drag_start_facings.clear()
	queue_redraw()


func commit_formation_drag(queue_waypoint: bool = false) -> bool:
	if not _is_formation_dragging:
		return false

	var delta_world: Vector2 = _formation_drag_current_world - _formation_drag_origin_world
	var angle_delta: float = _formation_drag_angle_delta
	var active_members: Array[SquadronAnchor] = []
	for sq: SquadronAnchor in _formation_drag_squadrons:
		if is_instance_valid(sq):
			active_members.append(sq)

	var saved_positions: Dictionary = _formation_drag_start_positions.duplicate()
	var saved_facings: Dictionary = _formation_drag_start_facings.duplicate()
	cancel_formation_drag()

	if active_members.is_empty() or (delta_world.length() < 4.0 and absf(angle_delta) < 0.02):
		return false

	if active_members.size() == 1:
		var sq: SquadronAnchor = active_members[0]
		var start_p: Vector2 = saved_positions[sq.squadron_id] as Vector2
		var start_f: float = wrapf(float(saved_facings[sq.squadron_id]) + angle_delta, -PI, PI)
		var dest: Vector2 = sq.clamp_point_outside_obstacles(start_p + delta_world)
		CommandBus.issue_move_order(sq.squadron_id, dest, start_f, queue_waypoint)
		return true

	# Exception 3: Alt+Left-Drag (+ optional Ctrl rotation) moves Group cohesively preserving relative layout.
	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var ids: Array[int] = []
	for sq: SquadronAnchor in active_members:
		var start_p: Vector2 = saved_positions[sq.squadron_id] as Vector2
		var start_f: float = float(saved_facings[sq.squadron_id])
		centroid += start_p
		heading_sum += Vector2.RIGHT.rotated(start_f)
		ids.append(sq.squadron_id)
	centroid /= float(active_members.size())
	var base_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else float(saved_facings[active_members[0].squadron_id])
	)
	var group_facing: float = wrapf(base_facing + angle_delta, -PI, PI)
	CommandBus.issue_group_move_order(ids, centroid + delta_world, group_facing, queue_waypoint, true)
	return true


func get_selected_combat_summary() -> Dictionary:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return {
			"selected_count": 0,
			"header": "",
			"avg_speed": 0.0,
			"effective_max_speed": 0.0,
			"ship_counts": {},
			"total_ships": 0,
			"avg_heat": 0.0,
			"weapon_summary": {},
			"avg_evasion": 0.0,
			"traverse_speed": 0.0,
		}

	if selected.size() == 1:
		var single_sum: Dictionary = selected[0].get_combat_summary()
		single_sum["selected_count"] = 1
		single_sum["header"] = selected[0].squadron_name
		return single_sum

	var total_ships: int = 0
	var weighted_speed: float = 0.0
	var weighted_evasion: float = 0.0
	var min_eff_max: float = INF
	var min_traverse: float = INF
	var merged_counts: Dictionary = {}

	for sq: SquadronAnchor in selected:
		var s: Dictionary = sq.get_combat_summary()
		var cnt: int = int(s["total_ships"])
		total_ships += cnt
		weighted_speed += float(s["avg_speed"]) * float(cnt)
		weighted_evasion += float(s["avg_evasion"]) * float(cnt)
		if cnt > 0:
			min_eff_max = minf(min_eff_max, float(s["effective_max_speed"]))
			min_traverse = minf(min_traverse, float(s["traverse_speed"]))
		var counts: Dictionary = s["ship_counts"]
		for cls_key: Variant in counts.keys():
			var cls_name: String = str(cls_key)
			merged_counts[cls_name] = int(merged_counts.get(cls_name, 0)) + int(counts[cls_key])

	return {
		"selected_count": selected.size(),
		"header": "GROUP (%d SQs)" % selected.size(),
		"avg_speed": (weighted_speed / float(total_ships)) if total_ships > 0 else 0.0,
		"effective_max_speed": min_eff_max if min_eff_max < INF else 0.0,
		"ship_counts": merged_counts,
		"total_ships": total_ships,
		"avg_heat": 0.0,
		"weapon_summary": {},
		"avg_evasion": (weighted_evasion / float(total_ships)) if total_ships > 0 else 0.0,
		"traverse_speed": min_traverse if min_traverse < INF else 0.0,
	}


func handle_wing_right_click_order(world_pos: Vector2) -> bool:
	if tactical_hud == null or not tactical_hud.is_air_wing_panel_open():
		return false
	var sel_wings: Array[StrikeWingUnit] = tactical_hud.get_selected_air_wings()
	if sel_wings.is_empty():
		return false

	var hit_target: Node2D = _pick_wing_target_at_world_pos(world_pos)
	var armed: int = tactical_hud.get_armed_wing_order()
	if armed == int(StrikeWingUnit.WingOrder.INTERCEPT) or armed == int(StrikeWingUnit.WingOrder.STRIKE):
		var all_ids: Array[int] = []
		for w: StrikeWingUnit in sel_wings:
			all_ids.append(w.get_instance_id())
		CommandBus.issue_wing_order(all_ids, armed, world_pos, hit_target)
		tactical_hud.clear_armed_wing_order()
		return true

	# Default role-based Right-Click dispatch: Fighters -> INTERCEPT, Bombers -> STRIKE (does NOT move Ships).
	var fighter_ids: Array[int] = []
	var bomber_ids: Array[int] = []
	for w: StrikeWingUnit in sel_wings:
		if w.wing_type == StrikeWingUnit.WingType.FIGHTER:
			fighter_ids.append(w.get_instance_id())
		else:
			bomber_ids.append(w.get_instance_id())

	if not fighter_ids.is_empty():
		CommandBus.issue_wing_order(fighter_ids, StrikeWingUnit.WingOrder.INTERCEPT, world_pos, hit_target)
	if not bomber_ids.is_empty():
		CommandBus.issue_wing_order(bomber_ids, StrikeWingUnit.WingOrder.STRIKE, world_pos, hit_target)
	return true


func _pick_wing_target_at_world_pos(world_pos: Vector2) -> Node2D:
	# 1. Check airborne StrikeWingUnits first (for Fighter INTERCEPT).
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or selected_squadron_ids.has(sq.squadron_id):
			continue
		for w: StrikeWingUnit in sq.get_air_wings():
			if w.visible and w.global_position.distance_to(world_pos) <= 34.0:
				return w
	# 2. Check DummyTarget, other Squadrons, and SectorObstacles.
	return pick_lockable_target_at_world_pos(world_pos, selected_squadron_ids)


func handle_right_click_order(
	start_world: Vector2,
	end_world: Vector2,
	queue_order: bool = false
) -> String:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return "none"

	var drag_dist: float = start_world.distance_to(end_world)
	var lock_active: bool = is_selection_lock_facing_active(selected)

	# Short Right-Click (Tap) while Lock Facing == ON (and not Shift-queuing): lock onto target without moving.
	if lock_active and not queue_order and drag_dist < min_facing_drag_distance:
		var hit_target: Node2D = pick_lockable_target_at_world_pos(start_world, selected_squadron_ids)
		if hit_target != null:
			for sq: SquadronAnchor in selected:
				CommandBus.issue_lock_target_order(sq.squadron_id, hit_target)
			queue_redraw()
			return "lock_target"

	var target_facing: float = _resolve_order_facing(selected, start_world, end_world, queue_order)
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		_detach_squadron_from_groups(sq)
		var dest: Vector2 = sq.clamp_point_outside_obstacles(start_world)
		CommandBus.issue_move_order(sq.squadron_id, dest, target_facing, queue_order)
	else:
		var unified_grp: GroupAnchor = get_active_unified_group_for_selection(selected)
		if unified_grp != null:
			# Exception 1: Bound Group with active (GROUP) unified formation moves cohesively.
			var ids: Array[int] = []
			for sq: SquadronAnchor in selected:
				ids.append(sq.squadron_id)
			CommandBus.issue_group_move_order(ids, start_world, target_facing, queue_order, false)
		else:
			# Default Independent Group Move: each Squadron moves at its own speed to its Port/Starboard destination.
			var destinations: Dictionary = compute_multi_squadron_targets(start_world, target_facing, selected)
			for sq: SquadronAnchor in selected:
				if not queue_order:
					_detach_squadron_from_groups(sq)
				var dest: Vector2 = destinations[sq.squadron_id] as Vector2
				CommandBus.issue_move_order(sq.squadron_id, dest, target_facing, queue_order)

	queue_redraw()
	return "move"


func rebuild_spatial_grid() -> void:
	_all_ships_cache.clear()
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				_all_ships_cache.append(ship)
	spatial_grid.rebuild_from_ships(_all_ships_cache)


func get_total_ship_count() -> int:
	var total: int = 0
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			total += sq.get_alive_ship_count()
	return total


func get_squadron_by_id(squadron_id: int) -> SquadronAnchor:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq) and sq.squadron_id == squadron_id:
			return sq
	return null


func get_selected_squadrons() -> Array[SquadronAnchor]:
	var result: Array[SquadronAnchor] = []
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq) and selected_squadron_ids.has(sq.squadron_id):
			result.append(sq)
	return result


func select_squadron_by_click(squadron_id: int, shift_held: bool) -> void:
	if squadron_id == -1:
		if not shift_held:
			selected_squadron_ids.clear()
			_apply_selection_visuals()
			selection_changed.emit(selected_squadron_ids.duplicate())
		return

	if get_squadron_by_id(squadron_id) == null:
		return

	if shift_held:
		if selected_squadron_ids.has(squadron_id):
			selected_squadron_ids.erase(squadron_id)
		else:
			selected_squadron_ids.append(squadron_id)
	else:
		selected_squadron_ids = [squadron_id]

	_sort_selected_ids()
	_apply_selection_visuals()
	selection_changed.emit(selected_squadron_ids.duplicate())


func pick_squadron_at_world_pos(world_pos: Vector2) -> int:
	var best_id: int = -1
	var best_dist: float = INF

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var pick_r: float = (ship.ship_data.hull_radius if ship.ship_data != null else 20.0) + 18.0
			var d: float = ship.global_position.distance_to(world_pos)
			if d <= pick_r and d < best_dist:
				best_dist = d
				best_id = sq.squadron_id

	return best_id


func select_squadrons_in_world_rect(world_rect: Rect2, shift_held: bool) -> void:
	var clean_rect: Rect2 = world_rect.abs()
	var matched: Array[int] = []

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship) and clean_rect.has_point(ship.global_position):
				matched.append(sq.squadron_id)
				break

	if shift_held:
		for sq_id: int in matched:
			if not selected_squadron_ids.has(sq_id):
				selected_squadron_ids.append(sq_id)
	else:
		selected_squadron_ids = matched

	_sort_selected_ids()
	_apply_selection_visuals()
	selection_changed.emit(selected_squadron_ids.duplicate())


## Sandbox Config API: Add a new Squadron (up to MAX_SQUADRONS = 10).
func add_sandbox_squadron(
	destroyers: int = 6,
	cruisers: int = 0,
	battleships: int = 0,
	spawn_pos: Vector2 = Vector2.INF
) -> SquadronAnchor:
	if squadrons.size() >= MAX_SQUADRONS:
		return null

	var next_id: int = 1
	while get_squadron_by_id(next_id) != null:
		next_id += 1

	var roster: Array[ShipData] = _build_roster(destroyers, cruisers, battleships)
	var instance: Node = SQUADRON_SCENE.instantiate()
	var sq: SquadronAnchor = instance as SquadronAnchor
	if sq == null:
		instance.queue_free()
		return null

	sq.name = "Squadron_%d" % next_id
	sq.squadron_id = next_id
	sq.squadron_name = "SQ-%d" % next_id
	sq.ship_roster = roster
	sq.ship_count = roster.size()
	sq.default_ship_data = DESTROYER_DATA
	sq.flagship_straggler_timeout = global_straggler_timeout
	sq.allow_same_class_underpass = global_allow_same_class_underpass

	if spawn_pos == Vector2.INF:
		var idx: int = squadrons.size()
		var col: int = idx % 5
		var row: int = floori(float(idx) / 5.0)
		sq.position = Vector2(-500.0 + float(col) * 320.0, 460.0 + float(row) * 340.0)
	else:
		sq.position = spawn_pos

	add_child(sq)
	sq.set_spatial_grid(spatial_grid)
	sq.set_tactical_overlay_visible(_tactical_overlay_active)
	squadrons.append(sq)
	squadrons.sort_custom(func(a: SquadronAnchor, b: SquadronAnchor) -> bool: return a.squadron_id < b.squadron_id)
	rebuild_spatial_grid()
	squadrons_changed.emit()
	return sq


func remove_sandbox_squadron(squadron_id: int = -1) -> bool:
	if squadrons.size() <= MIN_SQUADRONS:
		return false

	var target: SquadronAnchor = (
		get_squadron_by_id(squadron_id)
		if squadron_id != -1
		else squadrons[squadrons.size() - 1]
	)
	if target == null:
		return false

	var removed_id: int = target.squadron_id
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(target)

	squadrons.erase(target)
	selected_squadron_ids.erase(removed_id)
	target.queue_free()

	if selected_squadron_ids.is_empty() and not squadrons.is_empty():
		selected_squadron_ids.append(squadrons[0].squadron_id)

	_apply_selection_visuals()
	rebuild_spatial_grid()
	squadrons_changed.emit()
	selection_changed.emit(selected_squadron_ids.duplicate())
	return true


func apply_squadron_roster(
	squadron_id: int,
	destroyers: int,
	cruisers: int,
	battleships: int,
	carriers: int = 0
) -> bool:
	var sq: SquadronAnchor = get_squadron_by_id(squadron_id)
	if sq == null:
		return false

	var roster: Array[ShipData] = _build_roster(destroyers, cruisers, battleships, carriers)
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)

	sq.respawn_with_roster(roster)
	sq.set_spatial_grid(spatial_grid)
	rebuild_spatial_grid()
	squadrons_changed.emit()
	return true


func set_global_straggler_timeout(timeout_sec: float) -> void:
	global_straggler_timeout = maxf(timeout_sec, 0.5)
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.flagship_straggler_timeout = global_straggler_timeout


func set_global_same_class_underpass(enabled: bool) -> void:
	global_allow_same_class_underpass = enabled
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.allow_same_class_underpass = enabled


func set_global_underpass_scale(scale_val: float) -> void:
	global_underpass_scale = clampf(scale_val, 0.30, 0.95)
	DESTROYER_DATA.underpass_scale = global_underpass_scale
	CRUISER_DATA.underpass_scale = global_underpass_scale
	BATTLESHIP_DATA.underpass_scale = global_underpass_scale
	CARRIER_DATA.underpass_scale = global_underpass_scale
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				if ship.ship_data != null:
					ship.ship_data.underpass_scale = global_underpass_scale
				ship.apply_ship_data_visuals()


func compute_multi_squadron_targets(
	anchor_center: Vector2,
	target_facing: float,
	selected: Array[SquadronAnchor]
) -> Dictionary:
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		return {sq.squadron_id: sq.clamp_point_outside_obstacles(anchor_center)}

	var layout: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		selected,
		anchor_center,
		target_facing,
		multi_squadron_padding
	)
	return layout["world_targets"]


func _on_group_unified_formation_ordered(
	squadron_ids: Array[int],
	formation: CommandBus.FormationType
) -> void:
	var members: Array[SquadronAnchor] = []
	for sq_id: int in squadron_ids:
		var sq: SquadronAnchor = get_squadron_by_id(sq_id)
		if sq != null and not sq.is_command_locked():
			members.append(sq)
	if members.size() < 2:
		return

	var target_grp: GroupAnchor = null
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.matches_members(members):
			target_grp = grp
			break
	if target_grp == null:
		for sq: SquadronAnchor in members:
			_detach_squadron_from_groups(sq)
		target_grp = GroupAnchor.new()
		target_grp.name = "GroupAnchor_%d" % (group_anchors.size() + 1)
		add_child(target_grp)
		group_anchors.append(target_grp)

	target_grp.start_unified_formation(members, formation)
	queue_redraw()


func _on_group_move_ordered(
	squadron_ids: Array[int],
	target_pos: Vector2,
	target_facing: float,
	queue_order: bool = false,
	preserve_layout: bool = false
) -> void:
	var members: Array[SquadronAnchor] = []
	for sq_id: int in squadron_ids:
		var sq: SquadronAnchor = get_squadron_by_id(sq_id)
		if sq != null and not sq.is_command_locked():
			members.append(sq)

	if members.is_empty():
		return

	if members.size() == 1:
		CommandBus.issue_move_order(members[0].squadron_id, target_pos, target_facing, queue_order)
		return

	if queue_order:
		for grp: GroupAnchor in group_anchors:
			if is_instance_valid(grp) and grp.is_active() and grp.matches_members(members):
				grp.enqueue_group_waypoint(target_pos, target_facing, multi_squadron_padding, preserve_layout)
				queue_redraw()
				return

	# Reuse existing unified (GROUP) GroupAnchor directly so unified mega-formation persists across moves!
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.matches_members(members):
			grp.start_group_move(members, target_pos, target_facing, multi_squadron_padding, preserve_layout)
			queue_redraw()
			return

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			for sq: SquadronAnchor in members:
				grp.detach_squadron(sq)
	_prune_finished_groups()

	var group: GroupAnchor = GroupAnchor.new()
	group.name = "GroupAnchor_%d" % Time.get_ticks_msec()
	add_child(group)
	group_anchors.append(group)
	group.start_group_move(members, target_pos, target_facing, multi_squadron_padding, preserve_layout)


func _on_squadron_stop_ordered(squadron_id: int) -> void:
	var sq: SquadronAnchor = get_squadron_by_id(squadron_id)
	if sq == null:
		return
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)
	_prune_finished_groups()


func _prune_finished_groups() -> void:
	for i: int in range(group_anchors.size() - 1, -1, -1):
		var grp: GroupAnchor = group_anchors[i]
		if not is_instance_valid(grp) or not grp.is_active():
			if is_instance_valid(grp):
				grp.queue_free()
			group_anchors.remove_at(i)


func _keycode_to_slot_number(code: int) -> int:
	if code >= KEY_1 and code <= KEY_9:
		return (code - KEY_1) + 1
	if code == KEY_0:
		return 10
	return -1


func _build_roster(
	destroyers: int,
	cruisers: int,
	battleships: int,
	carriers: int = 0
) -> Array[ShipData]:
	var roster: Array[ShipData] = []
	for _cv: int in range(maxi(carriers, 0)):
		roster.append(CARRIER_DATA)
	for _b: int in range(maxi(battleships, 0)):
		roster.append(BATTLESHIP_DATA)
	for _c: int in range(maxi(cruisers, 0)):
		roster.append(CRUISER_DATA)
	for _d: int in range(maxi(destroyers, 0)):
		roster.append(DESTROYER_DATA)
	if roster.is_empty():
		roster.append(DESTROYER_DATA)
	return roster


func _discover_squadrons() -> void:
	squadrons.clear()
	for child: Node in get_children():
		var sq: SquadronAnchor = child as SquadronAnchor
		if sq != null:
			sq.set_spatial_grid(spatial_grid)
			sq.set_tactical_overlay_visible(_tactical_overlay_active)
			sq.flagship_straggler_timeout = global_straggler_timeout
			sq.allow_same_class_underpass = global_allow_same_class_underpass
			squadrons.append(sq)

	squadrons.sort_custom(
		func(a: SquadronAnchor, b: SquadronAnchor) -> bool:
			return a.squadron_id < b.squadron_id
	)


func _sanitize_initial_selection() -> void:
	var valid_ids: Array[int] = []
	for sq_id: int in selected_squadron_ids:
		if get_squadron_by_id(sq_id) != null and not valid_ids.has(sq_id):
			valid_ids.append(sq_id)

	if valid_ids.is_empty() and not squadrons.is_empty():
		valid_ids.append(squadrons[0].squadron_id)

	selected_squadron_ids = valid_ids


func _sort_selected_ids() -> void:
	selected_squadron_ids.sort()


func _apply_selection_visuals() -> void:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.set_selected(selected_squadron_ids.has(sq.squadron_id))
	queue_redraw()


func _issue_rank_to_selected(rank_delta: int) -> void:
	for sq: SquadronAnchor in get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, rank_delta)
	queue_redraw()


func _issue_stop_to_selected() -> void:
	for sq: SquadronAnchor in get_selected_squadrons():
		CommandBus.issue_stop_order(sq.squadron_id)
	queue_redraw()


func _begin_left_select(screen_pos: Vector2) -> void:
	_is_left_dragging = true
	_box_start_screen = screen_pos
	_box_start_world = get_global_mouse_position()
	_box_current_world = _box_start_world
	queue_redraw()


func _commit_left_select(screen_pos: Vector2, shift_held: bool) -> void:
	_is_left_dragging = false
	_box_current_world = get_global_mouse_position()

	if _box_start_screen.distance_to(screen_pos) < 8.0:
		var hit_wing: StrikeWingUnit = pick_air_wing_at_world_pos(_box_current_world)
		if hit_wing != null:
			select_squadron_by_click(hit_wing.owner_squadron_id, false)
			if tactical_hud != null:
				tactical_hud.open_air_wing_panel()
				tactical_hud.click_wing_card(hit_wing.get_instance_id(), shift_held)
			queue_redraw()
			return
		var hit_id: int = pick_squadron_at_world_pos(_box_current_world)
		select_squadron_by_click(hit_id, shift_held)
	else:
		var world_rect: Rect2 = Rect2(_box_start_world, _box_current_world - _box_start_world).abs()
		select_squadrons_in_world_rect(world_rect, shift_held)

	queue_redraw()


func pick_air_wing_at_world_pos(world_pos: Vector2) -> StrikeWingUnit:
	var best_wing: StrikeWingUnit = null
	var best_dist: float = 28.0
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for w: StrikeWingUnit in sq.get_air_wings():
			if not w.visible:
				continue
			var d: float = w.global_position.distance_to(world_pos)
			if d <= best_dist:
				best_dist = d
				best_wing = w
	return best_wing


func _begin_order_drag() -> void:
	if selected_squadron_ids.is_empty():
		return
	_is_dragging_order = true
	_drag_start_world = get_global_mouse_position()
	_drag_current_world = _drag_start_world
	queue_redraw()


func _commit_order_drag(shift_held: bool = false) -> void:
	_is_dragging_order = false
	_drag_current_world = get_global_mouse_position()
	handle_right_click_order(_drag_start_world, _drag_current_world, shift_held)
	queue_redraw()


func _resolve_order_facing(
	selected: Array[SquadronAnchor],
	start_world: Vector2 = Vector2.INF,
	end_world: Vector2 = Vector2.INF,
	from_queue_tail: bool = false
) -> float:
	var resolved_start: Vector2 = _drag_start_world if start_world == Vector2.INF else start_world
	var resolved_end: Vector2 = _drag_current_world if end_world == Vector2.INF else end_world

	# When Lock Facing == ON, strictly IGNORE mouse drag angle for facing!
	if is_selection_lock_facing_active(selected):
		var lock_tgt: Node2D = null
		for sq: SquadronAnchor in selected:
			if sq.lock_target != null and is_instance_valid(sq.lock_target):
				lock_tgt = sq.lock_target
				break
		if lock_tgt != null:
			var to_tgt: Vector2 = lock_tgt.global_position - resolved_start
			if to_tgt.length_squared() > 1.0:
				return to_tgt.angle()
		return selected[0].locked_facing_angle

	var drag_vec: Vector2 = resolved_end - resolved_start
	if drag_vec.length() >= min_facing_drag_distance:
		return drag_vec.angle()

	if not selected.is_empty():
		var centroid: Vector2 = Vector2.ZERO
		for sq: SquadronAnchor in selected:
			centroid += sq.get_final_order_pos() if from_queue_tail else sq.global_position
		centroid /= float(selected.size())

		var to_dest: Vector2 = resolved_start - centroid
		if to_dest.length() >= min_facing_drag_distance:
			return to_dest.angle()
		return selected[0].get_final_order_facing() if from_queue_tail else selected[0].rotation

	return 0.0


func _draw_dashed_segment(p0: Vector2, p1: Vector2, col: Color, width: float, dash_len: float = 12.0, gap_len: float = 8.0) -> void:
	var diff: Vector2 = p1 - p0
	var total_len: float = diff.length()
	if total_len < 1.0:
		return
	var dir: Vector2 = diff / total_len
	var dist: float = 0.0
	while dist < total_len:
		var seg_end: float = minf(dist + dash_len, total_len)
		draw_line(p0 + dir * dist, p0 + dir * seg_end, col, width, true)
		dist += dash_len + gap_len


func _draw_lock_target_indicators() -> void:
	var drawn_reticles: Dictionary = {}
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or not sq.lock_facing:
			continue
		if sq.lock_target == null or not is_instance_valid(sq.lock_target):
			continue
		var is_sel: bool = selected_squadron_ids.has(sq.squadron_id)
		if not is_sel and not _tactical_overlay_active:
			continue

		var from_local: Vector2 = to_local(sq.global_position)
		var tgt_local: Vector2 = to_local(sq.lock_target.global_position)
		var line_col: Color = Color(1.0, 0.72, 0.24, 0.58) if is_sel else Color(1.0, 0.72, 0.24, 0.28)
		_draw_dashed_segment(from_local, tgt_local, line_col, 1.6 if is_sel else 1.2, 12.0, 8.0)

		var tgt_id: int = sq.lock_target.get_instance_id()
		if not drawn_reticles.has(tgt_id):
			drawn_reticles[tgt_id] = true
			var ret_col: Color = Color(1.0, 0.76, 0.24, 0.90) if is_sel else Color(1.0, 0.76, 0.24, 0.45)
			var ret_r: float = 42.0
			if sq.lock_target is DummyTarget:
				ret_r = (sq.lock_target as DummyTarget).radius + 10.0
			elif sq.lock_target is SectorObstacle:
				ret_r = (sq.lock_target as SectorObstacle).get_bounding_radius() + 12.0
			draw_arc(tgt_local, ret_r, 0.0, TAU, 36, ret_col, 1.8, true)
			# Subtle 4-corner tick marks.
			for k: int in range(4):
				var ang: float = float(k) * PI * 0.5 + PI * 0.25
				var d_vec: Vector2 = Vector2(cos(ang), sin(ang))
				draw_line(tgt_local + d_vec * (ret_r - 5.0), tgt_local + d_vec * (ret_r + 7.0), ret_col, 2.0, true)


func _draw_sector_grid() -> void:
	var grid_color: Color = Color(0.14, 0.22, 0.34, 0.26)
	var axis_color: Color = Color(0.20, 0.34, 0.50, 0.42)

	var coord: float = -grid_extent
	while coord <= grid_extent:
		var line_color: Color = axis_color if is_zero_approx(coord) else grid_color
		draw_line(Vector2(coord, -grid_extent), Vector2(coord, grid_extent), line_color, 1.0)
		draw_line(Vector2(-grid_extent, coord), Vector2(grid_extent, coord), line_color, 1.0)
		coord += grid_spacing


func _draw_selection_box() -> void:
	var p0: Vector2 = to_local(_box_start_world)
	var p1: Vector2 = to_local(_box_current_world)
	var rect: Rect2 = Rect2(p0, p1 - p0).abs()
	if rect.size.x < 3.0 and rect.size.y < 3.0:
		return

	draw_rect(rect, Color(0.0, 0.85, 1.0, 0.14), true)
	draw_rect(rect, Color(0.0, 0.92, 1.0, 0.85), false, 2.0)


func _draw_ship_ghost_list(
	ghosts: Array[Dictionary],
	fill_col: Color,
	line_col: Color,
	fs_fill_col: Color,
	fs_line_col: Color
) -> void:
	for g: Dictionary in ghosts:
		var g_pos: Vector2 = to_local(g["pos"] as Vector2)
		var g_facing: float = float(g["facing"])
		var g_scale: float = float(g["scale"])
		var g_flagship: bool = bool(g["is_flagship"])

		var poly: PackedVector2Array = PackedVector2Array()
		var outline: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in ShipUnit.BASE_HULL_POLYGON:
			var world_v: Vector2 = g_pos + (v * g_scale).rotated(g_facing)
			poly.append(world_v)
			outline.append(world_v)
		if not outline.is_empty():
			outline.append(outline[0])

		draw_colored_polygon(poly, fs_fill_col if g_flagship else fill_col)
		draw_polyline(outline, fs_line_col if g_flagship else line_col, 1.5, true)


func _draw_waypoint_chain_for_squadron(
	sq: SquadronAnchor,
	is_sel: bool,
	path_col: Color,
	ghost_fill: Color,
	ghost_line: Color,
	fs_fill: Color,
	fs_line: Color
) -> void:
	var font: Font = ThemeDB.fallback_font
	var pts: PackedVector2Array = sq.get_active_path_points()
	if pts.size() >= 2:
		var local_pts: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in pts:
			local_pts.append(to_local(pt))
		draw_polyline(local_pts, path_col, 2.2 if is_sel else 1.5, true)

	var queued: Array[Dictionary] = sq.get_queued_waypoints()
	var wp_index: int = 1
	if not queued.is_empty():
		# Draw intermediate marker at end of current active leg.
		var leg1_end: Vector2 = to_local(sq._order_target_pos)
		draw_arc(leg1_end, 10.0, 0.0, TAU, 20, path_col, 1.6, true)
		if font != null:
			draw_string(font, leg1_end + Vector2(-4.0, 4.0), "%d" % wp_index, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, path_col)
		wp_index += 1

		for q_idx: int in range(queued.size()):
			var wp: Dictionary = queued[q_idx]
			var raw_pts: Array = wp["path_points"] as Array
			if raw_pts.size() >= 2:
				var local_q: PackedVector2Array = PackedVector2Array()
				for item: Variant in raw_pts:
					local_q.append(to_local(item as Vector2))
				draw_polyline(local_q, path_col.lerp(Color(0.65, 0.95, 1.0, path_col.a), 0.3), 2.0 if is_sel else 1.4, true)
			var wp_local: Vector2 = to_local(wp["pos"] as Vector2)
			draw_arc(wp_local, 10.0, 0.0, TAU, 20, path_col, 1.6, true)
			if font != null:
				draw_string(font, wp_local + Vector2(-4.0, 4.0), "%d" % wp_index, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, path_col)
			wp_index += 1

	var dest_pos: Vector2 = sq.get_final_order_pos()
	var dest_facing: float = sq.get_final_order_facing()
	var dest_local: Vector2 = to_local(dest_pos)
	var bow: Vector2 = Vector2.RIGHT.rotated(dest_facing)
	draw_arc(dest_local, 14.0, 0.0, TAU, 24, path_col, 1.8, true)
	draw_line(dest_local, dest_local + bow * 42.0, path_col, 2.0, true)

	var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_pos, dest_facing)
	_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, fs_fill, fs_line)


## Clean Unselected Screen Rule: when Spacebar is NOT held, draw active/queued waypoints
## ONLY for currently selected Squadrons and active selected Groups.
func _draw_selected_active_paths() -> void:
	var font: Font = ThemeDB.fallback_font
	for grp: GroupAnchor in group_anchors:
		if not is_instance_valid(grp) or not grp.is_active():
			continue
		var grp_selected: bool = false
		for m: SquadronAnchor in grp.member_squadrons:
			if is_instance_valid(m) and selected_squadron_ids.has(m.squadron_id):
				grp_selected = true
				break
		if not grp_selected:
			continue
		_draw_group_waypoint_chain(grp, Color(0.25, 0.95, 1.0, 0.65), font)

	var path_col: Color = Color(0.0, 0.92, 1.0, 0.72)
	var ghost_fill: Color = Color(0.0, 0.88, 1.0, 0.14)
	var ghost_line: Color = Color(0.0, 0.94, 1.0, 0.54)
	var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.20)
	var fs_line: Color = Color(1.0, 0.84, 0.20, 0.82)
	for sq: SquadronAnchor in get_selected_squadrons():
		if sq.has_active_order():
			_draw_waypoint_chain_for_squadron(sq, true, path_col, ghost_fill, ghost_line, fs_fill, fs_line)


func _draw_group_waypoint_chain(grp: GroupAnchor, col: Color, font: Font) -> void:
	var grp_pts: PackedVector2Array = grp.get_active_path_points()
	if grp_pts.size() >= 2:
		var local_grp: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in grp_pts:
			local_grp.append(to_local(pt))
		draw_polyline(local_grp, col, 2.4, true)
	var queued: Array[Dictionary] = grp.get_queued_waypoints()
	if not queued.is_empty():
		var leg1_local: Vector2 = to_local(grp._order_target_pos)
		draw_arc(leg1_local, 11.0, 0.0, TAU, 20, col, 1.8, true)
		if font != null:
			draw_string(font, leg1_local + Vector2(-4.0, 4.0), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
		var wp_n: int = 2
		for wp: Dictionary in queued:
			var raw_pts: Array = wp["path_points"] as Array
			if raw_pts.size() >= 2:
				var local_q: PackedVector2Array = PackedVector2Array()
				for item: Variant in raw_pts:
					local_q.append(to_local(item as Vector2))
				draw_polyline(local_q, col, 2.2, true)
			var p_loc: Vector2 = to_local(wp["pos"] as Vector2)
			draw_arc(p_loc, 11.0, 0.0, TAU, 20, col, 1.8, true)
			if font != null:
				draw_string(font, p_loc + Vector2(-4.0, 4.0), "%d" % wp_n, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
			wp_n += 1


func _draw_formation_drag_preview() -> void:
	var delta_world: Vector2 = _formation_drag_current_world - _formation_drag_origin_world
	var angle_delta: float = _formation_drag_angle_delta
	var cyan_solid: Color = Color(0.15, 0.96, 0.85, 0.92)
	var ghost_fill: Color = Color(0.10, 0.92, 0.82, 0.18)
	var ghost_line: Color = Color(0.15, 0.96, 0.88, 0.68)
	var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.24)
	var fs_line: Color = Color(1.0, 0.86, 0.22, 0.92)

	var centroid: Vector2 = Vector2.ZERO
	var valid_n: int = 0
	for sq: SquadronAnchor in _formation_drag_squadrons:
		if is_instance_valid(sq) and _formation_drag_start_positions.has(sq.squadron_id):
			centroid += _formation_drag_start_positions[sq.squadron_id] as Vector2
			valid_n += 1
	if valid_n > 0:
		centroid /= float(valid_n)

	for sq: SquadronAnchor in _formation_drag_squadrons:
		if not is_instance_valid(sq) or not _formation_drag_start_positions.has(sq.squadron_id):
			continue
		var start_p: Vector2 = _formation_drag_start_positions[sq.squadron_id] as Vector2
		var rel: Vector2 = (start_p - centroid).rotated(angle_delta)
		var start_f: float = wrapf(float(_formation_drag_start_facings[sq.squadron_id]) + angle_delta, -PI, PI)
		var dest_world: Vector2 = sq.clamp_point_outside_obstacles(centroid + rel + delta_world)
		var start_local: Vector2 = to_local(start_p)
		var dest_local: Vector2 = to_local(dest_world)
		_draw_dashed_segment(start_local, dest_local, cyan_solid, 1.8, 10.0, 6.0)
		var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_world, start_f)
		_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, fs_fill, fs_line)
		var bow: Vector2 = Vector2.RIGHT.rotated(start_f)
		draw_arc(dest_local, 14.0, 0.0, TAU, 24, cyan_solid, 1.8, true)
		draw_line(dest_local, dest_local + bow * 42.0, cyan_solid, 2.0, true)


## Total-War-style Spacebar Tactical Overlay:
## Displays active paths, queued waypoints, destination ghosts, avoidance_radius rings, Flagship vectors,
## and crisp doctrine/flag badges for ALL Squadrons (bright for selected, softer for unselected).
func _draw_tactical_overlay() -> void:
	var font: Font = ThemeDB.fallback_font

	# Draw active Group shared paths & queued segments first.
	for grp: GroupAnchor in group_anchors:
		if not is_instance_valid(grp) or not grp.is_active():
			continue
		_draw_group_waypoint_chain(grp, Color(0.25, 0.95, 1.0, 0.55), font)

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue

		var is_sel: bool = selected_squadron_ids.has(sq.squadron_id)
		var path_col: Color = Color(0.0, 0.95, 1.0, 0.85) if is_sel else Color(0.45, 0.68, 0.82, 0.42)
		var ghost_fill: Color = Color(0.0, 0.90, 1.0, 0.18) if is_sel else Color(0.45, 0.65, 0.80, 0.08)
		var ghost_line: Color = Color(0.0, 0.96, 1.0, 0.68) if is_sel else Color(0.50, 0.72, 0.86, 0.34)
		var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.24) if is_sel else Color(0.95, 0.76, 0.25, 0.12)
		var fs_line: Color = Color(1.0, 0.86, 0.22, 0.92) if is_sel else Color(0.92, 0.75, 0.30, 0.52)

		# 1. Subtle avoidance_radius rings on live ships.
		var avoid_ring_col: Color = Color(0.0, 0.88, 1.0, 0.18) if is_sel else Color(0.50, 0.68, 0.82, 0.10)
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship) and ship.ship_data != null:
				draw_arc(to_local(ship.global_position), ship.ship_data.avoidance_radius, 0.0, TAU, 24, avoid_ring_col, 1.0, true)

		# 2 & 3. Active movement path, queued waypoints, destination anchor marker & ghosts.
		if sq.has_active_order():
			_draw_waypoint_chain_for_squadron(sq, is_sel, path_col, ghost_fill, ghost_line, fs_fill, fs_line)

		# 4. Flagship live facing vector.
		if sq.flagship != null and is_instance_valid(sq.flagship):
			var fs_pos: Vector2 = to_local(sq.flagship.global_position)
			var fs_bow: Vector2 = Vector2.RIGHT.rotated(sq.flagship.rotation)
			draw_line(fs_pos, fs_pos + fs_bow * 75.0, fs_line, 2.0, true)

		# 5. Crisp tactical badge above Squadron & destination.
		if font != null:
			var flags: Array[String] = []
			if not sq.wait_for_stragglers:
				flags.append("WAIT OFF")
			if sq.allow_pass_through:
				flags.append("PASS ON")
			if sq.lock_facing:
				var tgt_label: String = sq.get_lock_target_display_name()
				if tgt_label.is_empty():
					flags.append("LOCK: NO TGT")
				else:
					flags.append("LOCK: %s" % tgt_label.to_upper())
			if sq.is_flagship_straggler:
				flags.append("STRAGGLER")
			if sq.speed_limit_ratio < 0.99:
				flags.append("SPD %d%%" % int(round(sq.speed_limit_ratio * 100.0)))

			var line1: String = "%s (%d) %s" % [sq.squadron_name, sq.get_alive_ship_count(), sq.get_doctrine_summary()]
			var line2: String = " | ".join(flags)
			var badge_anchor: Vector2 = to_local(sq.global_position) + Vector2(-60.0, -56.0)
			var text_col: Color = Color(0.86, 0.98, 1.0, 0.96) if is_sel else Color(0.68, 0.80, 0.90, 0.72)
			draw_string(font, badge_anchor, line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_col)
			if not line2.is_empty():
				draw_string(font, badge_anchor + Vector2(0.0, 16.0), line2, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.82, 0.25, 0.90))


func _draw_order_preview() -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return

	var shift_held: bool = Input.is_key_pressed(KEY_SHIFT)
	var lock_active: bool = is_selection_lock_facing_active(selected)
	var preview_facing: float = _resolve_order_facing(selected, _drag_start_world, _drag_current_world, shift_held)
	var destinations: Dictionary = compute_multi_squadron_targets(
		_drag_start_world,
		preview_facing,
		selected
	)

	var cyan_solid: Color = Color(0.0, 0.92, 1.0, 0.90)
	var cyan_fill: Color = Color(0.0, 0.92, 1.0, 0.14)
	var cyan_curve: Color = Color(0.0, 0.85, 1.0, 0.58)
	var ghost_fill: Color = Color(0.0, 0.88, 1.0, 0.18)
	var ghost_line: Color = Color(0.0, 0.94, 1.0, 0.58)
	var flagship_ghost_fill: Color = Color(1.0, 0.80, 0.14, 0.22)
	var flagship_ghost_line: Color = Color(1.0, 0.84, 0.20, 0.85)

	var bow_dir: Vector2 = Vector2.RIGHT.rotated(preview_facing)
	var starboard_dir: Vector2 = Vector2(-bow_dir.y, bow_dir.x)

	if selected.size() >= 2:
		var group_path: PackedVector2Array = GroupAnchor.sample_group_path(
			selected,
			_drag_start_world,
			preview_facing,
			36,
			shift_held
		)
		if group_path.size() >= 2:
			var local_grp_path: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in group_path:
				local_grp_path.append(to_local(pt))
			draw_polyline(local_grp_path, Color(0.25, 0.96, 1.0, 0.72), 2.5, true)

	for sq: SquadronAnchor in selected:
		var dest_world: Vector2 = destinations[sq.squadron_id] as Vector2
		var dest_local: Vector2 = to_local(dest_world)

		var world_path: PackedVector2Array = sq.sample_predicted_path(dest_world, preview_facing, 36, shift_held)
		if world_path.size() >= 2:
			var local_path: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in world_path:
				local_path.append(to_local(pt))
			var path_col: Color = cyan_curve if selected.size() == 1 else Color(0.0, 0.82, 1.0, 0.28)
			draw_polyline(local_path, path_col, 2.0 if selected.size() == 1 else 1.4, true)

		var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_world, preview_facing)
		_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, flagship_ghost_fill, flagship_ghost_line)

		draw_circle(dest_local, 15.0, cyan_fill)
		draw_arc(dest_local, 15.0, 0.0, TAU, 28, cyan_solid, 1.8, true)
		var arrow_end: Vector2 = dest_local + bow_dir * 48.0
		draw_line(dest_local, arrow_end, cyan_solid, 2.0, true)
		draw_line(arrow_end, arrow_end - bow_dir * 12.0 + starboard_dir * 6.5, cyan_solid, 2.0, true)
		draw_line(arrow_end, arrow_end - bow_dir * 12.0 - starboard_dir * 6.5, cyan_solid, 2.0, true)

	var start_local: Vector2 = to_local(_drag_start_world)
	var current_local: Vector2 = to_local(_drag_current_world)
	if lock_active:
		var lock_tgt: Node2D = null
		for sq: SquadronAnchor in selected:
			if sq.lock_target != null and is_instance_valid(sq.lock_target):
				lock_tgt = sq.lock_target
				break
		if lock_tgt != null:
			_draw_dashed_segment(start_local, to_local(lock_tgt.global_position), Color(1.0, 0.76, 0.24, 0.72), 1.8, 10.0, 7.0)
	elif start_local.distance_to(current_local) >= min_facing_drag_distance:
		draw_line(start_local, current_local, Color(0.4, 0.96, 1.0, 0.7), 1.8, true)
```

---

## `scenes/sector/CameraRig.gd`

```gdscript
class_name CameraRig
extends Camera2D

## Smooth top-down tactical camera with zoom-scaled WASD panning
## and mouse-wheel zooming.

@export var pan_speed: float = 700.0
@export var zoom_factor: float = 1.15
@export var min_zoom: float = 0.25
@export var max_zoom: float = 1.8
@export var pan_smoothing: float = 12.0
@export var zoom_smoothing: float = 12.0

var _target_position: Vector2 = Vector2.ZERO
var _target_zoom: float = 1.0


func _ready() -> void:
	_target_position = global_position
	_target_zoom = clampf(zoom.x, min_zoom, max_zoom)
	zoom = Vector2(_target_zoom, _target_zoom)


func focus_world_position(world_pos: Vector2) -> void:
	_target_position = world_pos


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_in"):
		_target_zoom = clampf(_target_zoom * zoom_factor, min_zoom, max_zoom)
	elif event.is_action_pressed("zoom_out"):
		_target_zoom = clampf(_target_zoom / zoom_factor, min_zoom, max_zoom)


func _process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("cam_left", "cam_right", "cam_up", "cam_down")
	if input_dir != Vector2.ZERO:
		var zoom_scale: float = 1.0 / maxf(zoom.x, min_zoom)
		_target_position += input_dir * pan_speed * zoom_scale * delta

	var pan_weight: float = 1.0 - exp(-pan_smoothing * delta)
	global_position = global_position.lerp(_target_position, pan_weight)

	var zoom_weight: float = 1.0 - exp(-zoom_smoothing * delta)
	var smoothed_zoom: float = lerpf(zoom.x, _target_zoom, zoom_weight)
	zoom = Vector2(smoothed_zoom, smoothed_zoom)
```

---

## `scenes/sector/DummyTarget.gd`

```gdscript
class_name DummyTarget
extends Node2D

## Lightweight hollow-circle target marker for Lock Facing target-tracking verification.
## Registered in group "lockable_targets". Optional slow circular orbit when patrol_enabled == true.

@export var display_name: String = "DUMMY"
@export var radius: float = 34.0
@export var hit_radius: float = 42.0
@export var patrol_enabled: bool = false:
	set(value):
		patrol_enabled = value
@export var patrol_radius: float = 130.0
@export var patrol_angular_speed: float = 0.45

var _home_position: Vector2 = Vector2.ZERO
var _patrol_angle: float = 0.0
var _current_patrol_radius: float = 0.0


func _ready() -> void:
	add_to_group("lockable_targets")
	_home_position = global_position
	queue_redraw()


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return
	var target_r: float = patrol_radius if patrol_enabled else 0.0
	if patrol_enabled or _current_patrol_radius > 0.05:
		_current_patrol_radius = move_toward(_current_patrol_radius, target_r, 95.0 * sim_delta)
		if patrol_enabled:
			_patrol_angle = wrapf(_patrol_angle + patrol_angular_speed * sim_delta, -PI, PI)
		global_position = _home_position + Vector2(cos(_patrol_angle), sin(_patrol_angle)) * _current_patrol_radius


func set_patrol_enabled(enabled: bool) -> void:
	patrol_enabled = enabled


func reset_to_home() -> void:
	patrol_enabled = false
	_current_patrol_radius = 0.0
	_patrol_angle = 0.0
	global_position = _home_position


func is_point_inside(world_pos: Vector2) -> bool:
	return global_position.distance_to(world_pos) <= hit_radius


func _draw() -> void:
	var outer_col: Color = Color(1.0, 0.80, 0.34, 0.92)
	var inner_col: Color = Color(1.0, 0.94, 0.82, 0.34)
	var cross_col: Color = Color(1.0, 0.84, 0.45, 0.72)

	# Crisp hollow circle outline (no opaque fill).
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, outer_col, 2.4, true)
	draw_arc(Vector2.ZERO, maxf(radius - 5.0, 4.0), 0.0, TAU, 36, inner_col, 1.0, true)

	# Subtle center crosshair with small central gap.
	draw_line(Vector2(-11.0, 0.0), Vector2(-3.5, 0.0), cross_col, 1.4, true)
	draw_line(Vector2(3.5, 0.0), Vector2(11.0, 0.0), cross_col, 1.4, true)
	draw_line(Vector2(0.0, -11.0), Vector2(0.0, -3.5), cross_col, 1.4, true)
	draw_line(Vector2(0.0, 3.5), Vector2(0.0, 11.0), cross_col, 1.4, true)

	var font: Font = ThemeDB.fallback_font
	if font != null:
		var text_size: Vector2 = font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_CENTER, -1, 13)
		var label_pos: Vector2 = Vector2(-text_size.x * 0.5, radius + 16.0)
		draw_string(font, label_pos, display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.88, 0.62, 0.92))
```

---

## `scenes/sector/SectorObstacle.gd`

```gdscript
class_name SectorObstacle
extends Node2D

## Lightweight geometric obstacle supporting SQUARE, TRIANGLE, and CIRCLE shapes.
## Provides exact signed-distance, exterior projection, and tangential avoidance
## queries without requiring PhysicsBody2D.

enum ShapeType {
	SQUARE,
	TRIANGLE,
	CIRCLE,
}

@export var shape_type: ShapeType = ShapeType.SQUARE
@export var obstacle_data: ObstacleData
@export var radius: float = 125.0
@export var rect_extents: Vector2 = Vector2(130.0, 100.0)
@export var circle_segments: int = 32
@export var fill_color: Color = Color(0.14, 0.19, 0.27, 0.90)
@export var border_color: Color = Color(0.42, 0.62, 0.80, 0.95)
@export var border_width: float = 2.5

@onready var shape_polygon: Polygon2D = $ShapePolygon

var _local_polygon: PackedVector2Array = PackedVector2Array()
var _bounding_radius: float = 130.0


func _ready() -> void:
	add_to_group("sector_obstacles")
	rebuild_geometry()


func rebuild_geometry() -> void:
	_local_polygon = _build_local_polygon()
	_bounding_radius = _compute_bounding_radius()
	if shape_polygon != null:
		shape_polygon.polygon = _local_polygon
		shape_polygon.color = fill_color
	queue_redraw()


func _draw() -> void:
	if _local_polygon.size() < 3:
		return

	var outline: PackedVector2Array = PackedVector2Array(_local_polygon)
	outline.append(_local_polygon[0])
	draw_polyline(outline, border_color, border_width, true)


func get_bounding_radius() -> float:
	return _bounding_radius


func is_passable() -> bool:
	if obstacle_data != null:
		return obstacle_data.is_passable
	return true


func get_pass_speed_cap_ratio() -> float:
	if obstacle_data != null:
		return clampf(obstacle_data.pass_speed_cap_ratio, 0.05, 1.0)
	return 0.20


func underpass_bypasses_penalty() -> bool:
	if obstacle_data != null:
		return obstacle_data.underpass_bypasses_penalty
	return false


## Returns true if world-space `point` lies inside the obstacle expanded by `margin`.
func is_point_inside(point: Vector2, margin: float) -> bool:
	if global_position.distance_squared_to(point) > pow(_bounding_radius + margin + 4.0, 2.0):
		return false
	var local_p: Vector2 = to_local(point)
	var sdf: float = _signed_distance_local(local_p)
	return sdf < margin


## Projects world-space `point` to the closest safe exterior point at distance `margin`
## outside the obstacle boundary. Returns `point` unchanged if already outside.
func get_closest_exterior_point(point: Vector2, margin: float) -> Vector2:
	var local_p: Vector2 = to_local(point)
	var sdf: float = _signed_distance_local(local_p)
	if sdf >= margin:
		return point

	var local_out: Vector2 = _project_exterior_local(local_p, margin)
	return to_global(local_out)


## Computes a smooth tangential + outward avoidance steering vector for an agent
## at world `pos` moving with world `vel` needing clearance `margin`.
func get_avoidance_vector(pos: Vector2, vel: Vector2, margin: float) -> Vector2:
	var influence_radius: float = margin + 72.0
	var max_check: float = _bounding_radius + influence_radius + 200.0
	if global_position.distance_squared_to(pos) > max_check * max_check:
		return Vector2.ZERO

	var local_p: Vector2 = to_local(pos)
	var sdf: float = _signed_distance_local(local_p)
	var avoid_world: Vector2 = Vector2.ZERO

	# 1. Near-field smooth repulsion + tangent deflection around boundary.
	if sdf < influence_radius:
		var local_normal: Vector2 = _outward_normal_local(local_p)
		var world_normal: Vector2 = _local_dir_to_world(local_normal)
		var denom: float = maxf(influence_radius - margin * 0.5, 1.0)
		var urgency: float = clampf((influence_radius - sdf) / denom, 0.0, 2.2)

		var tangent_cw: Vector2 = Vector2(-world_normal.y, world_normal.x)
		var tangent_ccw: Vector2 = Vector2(world_normal.y, -world_normal.x)
		var chosen_tangent: Vector2 = tangent_cw

		if vel.length_squared() > 9.0:
			var vel_dir: Vector2 = vel.normalized()
			var dot_cw: float = vel_dir.dot(tangent_cw)
			var dot_ccw: float = vel_dir.dot(tangent_ccw)
			# Starboard-biased tie break prevents head-on stall.
			if dot_ccw > dot_cw + 0.12:
				chosen_tangent = tangent_ccw

		var outward_weight: float = 0.70 + 0.75 * clampf(urgency - 0.55, 0.0, 1.6)
		avoid_world += (world_normal * outward_weight + chosen_tangent * 1.15) * urgency

	# 2. Forward lookahead probe so fast ships/anchors bend around early.
	var speed: float = vel.length()
	if speed > 15.0:
		var probe_dist: float = clampf(speed * 1.35, 45.0, 185.0)
		var vel_dir: Vector2 = vel / speed
		var probe_world: Vector2 = pos + vel_dir * probe_dist
		var probe_local: Vector2 = to_local(probe_world)
		var probe_sdf: float = _signed_distance_local(probe_local)
		var probe_margin: float = margin + 18.0
		if probe_sdf < probe_margin:
			var probe_normal: Vector2 = _local_dir_to_world(_outward_normal_local(probe_local))
			var tangent_cw: Vector2 = Vector2(-probe_normal.y, probe_normal.x)
			var tangent_ccw: Vector2 = Vector2(probe_normal.y, -probe_normal.x)
			var chosen_tangent: Vector2 = tangent_cw
			if vel_dir.dot(tangent_ccw) > vel_dir.dot(tangent_cw) + 0.12:
				chosen_tangent = tangent_ccw

			var look_u: float = clampf((probe_margin - probe_sdf) / maxf(probe_margin, 1.0), 0.0, 1.0)
			avoid_world += (chosen_tangent * 0.95 + probe_normal * 0.45) * look_u

	return avoid_world


func _get_effective_rect_extents() -> Vector2:
	if rect_extents.x > 1.0 and rect_extents.y > 1.0:
		return rect_extents
	return Vector2(radius, radius)


func _build_local_polygon() -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	match shape_type:
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			pts.append(Vector2(-e.x, -e.y))
			pts.append(Vector2(e.x, -e.y))
			pts.append(Vector2(e.x, e.y))
			pts.append(Vector2(-e.x, e.y))
		ShapeType.TRIANGLE:
			# Convex equilateral triangle pointing along +X.
			pts.append(Vector2(radius, 0.0))
			pts.append(Vector2(-0.5 * radius, 0.8660254 * radius))
			pts.append(Vector2(-0.5 * radius, -0.8660254 * radius))
		ShapeType.CIRCLE:
			var segs: int = maxi(circle_segments, 12)
			for i: int in range(segs):
				var angle: float = TAU * float(i) / float(segs)
				pts.append(Vector2(cos(angle), sin(angle)) * radius)
	return pts


func _compute_bounding_radius() -> float:
	match shape_type:
		ShapeType.SQUARE:
			return _get_effective_rect_extents().length()
		ShapeType.TRIANGLE:
			return radius
		ShapeType.CIRCLE:
			return radius
	return radius


func _signed_distance_local(local_p: Vector2) -> float:
	match shape_type:
		ShapeType.CIRCLE:
			return local_p.length() - radius
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var q: Vector2 = local_p.abs() - e
			var outside_d: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
			var inside_d: float = minf(maxf(q.x, q.y), 0.0)
			return outside_d + inside_d
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return local_p.length() - radius
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var min_edge_dist: float = INF
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				min_edge_dist = minf(min_edge_dist, local_p.distance_to(closest))
			return -min_edge_dist if inside_raw else min_edge_dist
	return local_p.length() - radius


func _outward_normal_local(local_p: Vector2) -> Vector2:
	match shape_type:
		ShapeType.CIRCLE:
			if local_p.length_squared() < 0.0001:
				return Vector2.RIGHT
			return local_p.normalized()
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var clamped: Vector2 = Vector2(clampf(local_p.x, -e.x, e.x), clampf(local_p.y, -e.y, e.y))
			var diff: Vector2 = local_p - clamped
			if diff.length_squared() > 0.0001:
				return diff.normalized()
			var dx: float = e.x - absf(local_p.x)
			var dy: float = e.y - absf(local_p.y)
			if dx <= dy:
				return Vector2(1.0 if local_p.x >= 0.0 else -1.0, 0.0)
			return Vector2(0.0, 1.0 if local_p.y >= 0.0 else -1.0)
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return Vector2.RIGHT
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var best_dist: float = INF
			var best_closest: Vector2 = Vector2.ZERO
			var best_normal: Vector2 = Vector2.RIGHT
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				var d: float = local_p.distance_to(closest)
				if d < best_dist:
					best_dist = d
					best_closest = closest
					var edge: Vector2 = b - a
					var n: Vector2 = Vector2(edge.y, -edge.x).normalized()
					if n.dot((a + b) * 0.5) < 0.0:
						n = -n
					best_normal = n
			if not inside_raw and best_dist > 0.001:
				return (local_p - best_closest) / best_dist
			return best_normal
	return Vector2.RIGHT


func _project_exterior_local(local_p: Vector2, margin: float) -> Vector2:
	match shape_type:
		ShapeType.CIRCLE:
			var target_r: float = radius + margin
			if local_p.length_squared() < 0.0001:
				return Vector2(target_r, 0.0)
			return local_p.normalized() * target_r
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var clamped: Vector2 = Vector2(clampf(local_p.x, -e.x, e.x), clampf(local_p.y, -e.y, e.y))
			var diff: Vector2 = local_p - clamped
			if diff.length_squared() > 0.0001:
				return clamped + diff.normalized() * margin
			var dx: float = e.x - absf(local_p.x)
			var dy: float = e.y - absf(local_p.y)
			if dx <= dy:
				return Vector2((e.x + margin) * (1.0 if local_p.x >= 0.0 else -1.0), local_p.y)
			return Vector2(local_p.x, (e.y + margin) * (1.0 if local_p.y >= 0.0 else -1.0))
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return Vector2(radius + margin, 0.0)
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var best_dist: float = INF
			var best_closest: Vector2 = Vector2.ZERO
			var best_normal: Vector2 = Vector2.RIGHT
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				var d: float = local_p.distance_to(closest)
				if d < best_dist:
					best_dist = d
					best_closest = closest
					var edge: Vector2 = b - a
					var n: Vector2 = Vector2(edge.y, -edge.x).normalized()
					if n.dot((a + b) * 0.5) < 0.0:
						n = -n
					best_normal = n
			if inside_raw or best_dist <= 0.001:
				return best_closest + best_normal * margin
			return best_closest + ((local_p - best_closest) / best_dist) * margin
	return local_p


func _local_dir_to_world(local_dir: Vector2) -> Vector2:
	return local_dir.rotated(global_rotation).normalized()
```

---

## `scenes/ui/FleetSetupPopup.gd`

```gdscript
class_name FleetSetupPopup
extends CanvasLayer

## Milestone 1.7e-hotfix F5 Pre-Battle Fleet Setup Popup:
## - Layer 25 (above TacticalHUD and MainMenu), full-screen dim backdrop blocking map & ESC input.
## - Opens automatically on F5 (skipped when running --headless so tests remain non-blocking),
##   pausing SimulationClock until the player configures 1-10 temporary Squadrons and clicks Confirm.
## - Starts at 1 Squadron by default, with 1-click "Load Default (3 SQ)" and "Refresh Ships"
##   auto-discovering both built-in and custom ShipData (.tres) files from ShipDataRegistry.

signal setup_confirmed(specs: Array[Dictionary])
signal popup_toggled(is_open: bool)

const MIN_SQUADRONS: int = 1
const MAX_SQUADRONS: int = 10
const DEFAULT_QTY_TEXT: String = "6"

@onready var root_control: Control = $RootControl
@onready var sq_dec_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqDecButton
@onready var sq_count_label: Label = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqCountLabel
@onready var sq_inc_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqIncButton
@onready var load_default_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/LoadDefaultButton
@onready var refresh_ships_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/RefreshShipsButton
@onready var cards_row: HBoxContainer = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/CardsScroll/CardsRow
@onready var exit_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar/ExitButton
@onready var confirm_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar/ConfirmButton

var _sector: BattleSector = null
var _tactical_hud: TacticalHUD = null
var _is_open: bool = false
var _available_ships: Array[ShipData] = []
var _card_models: Array[Dictionary] = [] # { "name": String, "rows": Array[{ "ship_index": int, "qty_text": String }] }
var _card_ui_refs: Array[Dictionary] = [] # { "panel": PanelContainer, "name_edit": LineEdit, "total_label": Label, "row_options": Array[OptionButton], "row_qty_edits": Array[LineEdit] }

var _style_card: StyleBoxFlat = null
var _style_confirm: StyleBoxFlat = null
var _style_exit: StyleBoxFlat = null


func _ready() -> void:
	_build_accent_styles()
	confirm_button.add_theme_stylebox_override("normal", _style_confirm)
	confirm_button.add_theme_stylebox_override("hover", _style_confirm)
	confirm_button.add_theme_stylebox_override("pressed", _style_confirm)
	confirm_button.add_theme_color_override("font_color", Color(0.84, 0.99, 1.0, 1.0))

	exit_button.add_theme_stylebox_override("normal", _style_exit)
	exit_button.add_theme_stylebox_override("hover", _style_exit)
	exit_button.add_theme_stylebox_override("pressed", _style_exit)
	exit_button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86, 1.0))

	sq_dec_button.pressed.connect(decrement_squadron_count)
	sq_inc_button.pressed.connect(increment_squadron_count)
	load_default_button.pressed.connect(load_default_3_squadrons)
	refresh_ships_button.pressed.connect(refresh_available_ships)
	exit_button.pressed.connect(click_exit)
	confirm_button.pressed.connect(confirm_setup)

	_available_ships = ShipDataRegistry.get_all_ship_datas()
	_reset_models_to_single_squadron()
	root_control.visible = false
	_is_open = false


func setup(sector: BattleSector, hud: TacticalHUD) -> void:
	_sector = sector
	_tactical_hud = hud


func is_popup_open() -> bool:
	return _is_open


func _input(event: InputEvent) -> void:
	if not _is_open:
		return
	# Block ESC MainMenu and Pause hotkeys while Pre-Battle Fleet Setup Popup is active.
	if event.is_action_pressed("toggle_main_menu") or event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()


func open_popup(reset_to_single_squadron: bool = true) -> void:
	_available_ships = ShipDataRegistry.get_all_ship_datas()
	if reset_to_single_squadron or _card_models.is_empty():
		_reset_models_to_single_squadron()
	else:
		_sanitize_card_models()

	if _tactical_hud != null:
		_tactical_hud.close_all_submenus()
		_tactical_hud.close_air_wing_panel()

	SimulationClock.set_time_scale(SimulationClock.SPEED_PAUSE)
	_is_open = true
	root_control.visible = true
	_rebuild_cards_ui()
	popup_toggled.emit(true)


func close_popup() -> void:
	if not _is_open:
		return
	_is_open = false
	root_control.visible = false
	popup_toggled.emit(false)


func click_exit() -> void:
	get_tree().quit()


func get_squadron_count() -> int:
	return _card_models.size()


func set_squadron_count(target_count: int) -> void:
	var clamped: int = clampi(target_count, MIN_SQUADRONS, MAX_SQUADRONS)
	while _card_models.size() < clamped:
		var next_idx: int = _card_models.size() + 1
		_card_models.append(_make_default_card_model("SQ-%d" % next_idx, 0, DEFAULT_QTY_TEXT))
	while _card_models.size() > clamped:
		_card_models.pop_back()
	_rebuild_cards_ui()


func increment_squadron_count() -> void:
	set_squadron_count(_card_models.size() + 1)


func decrement_squadron_count() -> void:
	set_squadron_count(_card_models.size() - 1)


func refresh_available_ships() -> void:
	# Preserve currently selected ship paths across refresh where possible.
	var prev_paths: Array[Array] = []
	for model: Dictionary in _card_models:
		var row_paths: Array[String] = []
		var rows: Array = model["rows"] as Array
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			var s_idx: int = int(r["ship_index"])
			var p: String = (
				_available_ships[s_idx].resource_path
				if s_idx >= 0 and s_idx < _available_ships.size()
				else ""
			)
			row_paths.append(p)
		prev_paths.append(row_paths)

	_available_ships = ShipDataRegistry.get_all_ship_datas()

	for c_idx: int in range(_card_models.size()):
		var rows: Array = _card_models[c_idx]["rows"] as Array
		var row_paths: Array = prev_paths[c_idx]
		for r_idx: int in range(rows.size()):
			var r: Dictionary = rows[r_idx] as Dictionary
			var wanted_path: String = str(row_paths[r_idx]) if r_idx < row_paths.size() else ""
			var new_idx: int = 0
			if not wanted_path.is_empty():
				for s_i: int in range(_available_ships.size()):
					if _available_ships[s_i].resource_path == wanted_path:
						new_idx = s_i
						break
			r["ship_index"] = new_idx

	_rebuild_cards_ui()


func load_default_3_squadrons() -> void:
	_available_ships = ShipDataRegistry.get_all_ship_datas()
	var default_specs: Array[Dictionary] = ShipDataRegistry.build_default_3_squadron_specs()
	_card_models.clear()
	for spec: Dictionary in default_specs:
		var rows: Array[Dictionary] = []
		var entries: Array = spec["entries"] as Array
		for e_item: Variant in entries:
			var entry: Dictionary = e_item as Dictionary
			var sd: ShipData = entry["ship_data"] as ShipData
			var qty: int = maxi(int(entry["quantity"]), 1)
			var ship_idx: int = ShipDataRegistry.find_ship_index_by_data(_available_ships, sd)
			rows.append({
				"ship_index": ship_idx,
				"qty_text": str(qty),
			})
		if rows.is_empty():
			rows.append({"ship_index": 0, "qty_text": DEFAULT_QTY_TEXT})
		_card_models.append({
			"name": str(spec["name"]),
			"rows": rows,
			"spawn_pos": spec.get("spawn_pos", Vector2.INF),
		})
	_rebuild_cards_ui()


func set_card_name(card_idx: int, sq_name: String) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	_card_models[card_idx]["name"] = sq_name
	if card_idx < _card_ui_refs.size():
		var name_edit: LineEdit = _card_ui_refs[card_idx]["name_edit"] as LineEdit
		if name_edit != null and is_instance_valid(name_edit) and name_edit.text != sq_name:
			name_edit.text = sq_name


func add_ship_row_to_card(card_idx: int, ship_idx: int = 0, qty: int = 4) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	var safe_ship_idx: int = clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0))
	rows.append({
		"ship_index": safe_ship_idx,
		"qty_text": str(maxi(qty, 1)),
	})
	_rebuild_cards_ui()


func remove_ship_row_from_card(card_idx: int, row_idx: int) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	if rows.size() <= 1 or row_idx < 0 or row_idx >= rows.size():
		return
	rows.remove_at(row_idx)
	_rebuild_cards_ui()


func set_card_row(card_idx: int, row_idx: int, ship_idx: int, qty_text: String) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	if row_idx < 0 or row_idx >= rows.size():
		return
	var safe_ship_idx: int = clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0))
	var r: Dictionary = rows[row_idx] as Dictionary
	r["ship_index"] = safe_ship_idx
	r["qty_text"] = qty_text

	if card_idx < _card_ui_refs.size():
		var refs: Dictionary = _card_ui_refs[card_idx]
		var opts: Array = refs["row_options"] as Array
		var edits: Array = refs["row_qty_edits"] as Array
		if row_idx < opts.size():
			var opt: OptionButton = opts[row_idx] as OptionButton
			if opt != null and is_instance_valid(opt) and safe_ship_idx < opt.item_count:
				opt.select(safe_ship_idx)
		if row_idx < edits.size():
			var edit: LineEdit = edits[row_idx] as LineEdit
			if edit != null and is_instance_valid(edit) and edit.text != qty_text:
				edit.text = qty_text
	_refresh_card_footer(card_idx)


func get_card_total_ships(card_idx: int) -> int:
	if card_idx < 0 or card_idx >= _card_models.size():
		return 0
	var total: int = 0
	var rows: Array = _card_models[card_idx]["rows"] as Array
	for r_item: Variant in rows:
		var r: Dictionary = r_item as Dictionary
		total += _parse_positive_int(str(r["qty_text"]))
	return total


func get_card_total_label_text(card_idx: int) -> String:
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return ""
	var lbl: Label = _card_ui_refs[card_idx]["total_label"] as Label
	if lbl == null or not is_instance_valid(lbl):
		return ""
	return lbl.text


func get_dropdown_ship_names(card_idx: int = 0) -> Array[String]:
	var names: Array[String] = []
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return names
	var opts: Array = _card_ui_refs[card_idx]["row_options"] as Array
	if opts.is_empty():
		return names
	var opt: OptionButton = opts[0] as OptionButton
	if opt == null or not is_instance_valid(opt):
		return names
	for i: int in range(opt.item_count):
		names.append(opt.get_item_text(i))
	return names


func build_setup_specs() -> Array[Dictionary]:
	if _available_ships.is_empty():
		_available_ships = ShipDataRegistry.get_all_ship_datas()
	var fallback_ship: ShipData = _available_ships[0] if not _available_ships.is_empty() else null

	var specs: Array[Dictionary] = []
	for i: int in range(_card_models.size()):
		var model: Dictionary = _card_models[i]
		var raw_name: String = str(model["name"]).strip_edges()
		var sq_name: String = raw_name if not raw_name.is_empty() else ("SQ-%d" % (i + 1))

		var entries: Array[Dictionary] = []
		var rows: Array = model["rows"] as Array
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			var qty: int = _parse_positive_int(str(r["qty_text"]))
			if qty <= 0:
				continue
			var s_idx: int = clampi(int(r["ship_index"]), 0, maxi(_available_ships.size() - 1, 0))
			var sd: ShipData = _available_ships[s_idx] if s_idx < _available_ships.size() else fallback_ship
			if sd != null:
				entries.append({
					"ship_data": sd,
					"quantity": qty,
				})

		# Prevent empty 0-ship Squadron launch gracefully (default to 1 Destroyer).
		if entries.is_empty() and fallback_ship != null:
			entries.append({
				"ship_data": fallback_ship,
				"quantity": 1,
			})

		var spec: Dictionary = {
			"name": sq_name,
			"entries": entries,
		}
		if model.has("spawn_pos") and (model["spawn_pos"] as Vector2) != Vector2.INF:
			spec["spawn_pos"] = model["spawn_pos"] as Vector2
		specs.append(spec)

	return specs


func confirm_setup() -> void:
	var specs: Array[Dictionary] = build_setup_specs()
	if _sector != null:
		_sector.spawn_from_setup_specs(specs)
	close_popup()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	setup_confirmed.emit(specs)


func _reset_models_to_single_squadron() -> void:
	_card_models.clear()
	_card_models.append(_make_default_card_model("SQ-1", 0, DEFAULT_QTY_TEXT))


func _make_default_card_model(sq_name: String, ship_idx: int, qty_text: String) -> Dictionary:
	var rows: Array[Dictionary] = [
		{
			"ship_index": clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0)),
			"qty_text": qty_text,
		}
	]
	return {
		"name": sq_name,
		"rows": rows,
	}


func _sanitize_card_models() -> void:
	var max_idx: int = maxi(_available_ships.size() - 1, 0)
	for model: Dictionary in _card_models:
		var rows: Array = model["rows"] as Array
		if rows.is_empty():
			rows.append({"ship_index": 0, "qty_text": DEFAULT_QTY_TEXT})
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			r["ship_index"] = clampi(int(r["ship_index"]), 0, max_idx)


func _rebuild_cards_ui() -> void:
	if cards_row == null:
		return
	for child: Node in cards_row.get_children():
		child.queue_free()
	_card_ui_refs.clear()

	sq_count_label.text = "Squadrons: %d / %d" % [_card_models.size(), MAX_SQUADRONS]
	sq_dec_button.disabled = _card_models.size() <= MIN_SQUADRONS
	sq_inc_button.disabled = _card_models.size() >= MAX_SQUADRONS

	for c_idx: int in range(_card_models.size()):
		var model: Dictionary = _card_models[c_idx]
		var card_panel: PanelContainer = PanelContainer.new()
		card_panel.name = "SetupCard_%d" % (c_idx + 1)
		card_panel.custom_minimum_size = Vector2(286.0, 336.0)
		card_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		card_panel.add_theme_stylebox_override("panel", _style_card)

		var margin: MarginContainer = MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_STOP
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
		card_panel.add_child(margin)

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_theme_constant_override("separation", 8)
		margin.add_child(vbox)

		# 1. Squadron Name Input
		var hdr_row: HBoxContainer = HBoxContainer.new()
		hdr_row.mouse_filter = Control.MOUSE_FILTER_STOP
		hdr_row.add_theme_constant_override("separation", 6)
		vbox.add_child(hdr_row)

		var badge: Label = Label.new()
		badge.text = "#%d" % (c_idx + 1)
		badge.add_theme_color_override("font_color", Color(0.32, 0.94, 1.0, 1.0))
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		hdr_row.add_child(badge)

		var name_edit: LineEdit = LineEdit.new()
		name_edit.text = str(model["name"])
		name_edit.placeholder_text = "SQ-%d" % (c_idx + 1)
		name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_edit.mouse_filter = Control.MOUSE_FILTER_STOP
		name_edit.text_changed.connect(
			func(new_text: String) -> void:
				_card_models[c_idx]["name"] = new_text
		)
		hdr_row.add_child(name_edit)

		var top_sep: HSeparator = HSeparator.new()
		top_sep.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(top_sep)

		# Column labels
		var col_hdr: HBoxContainer = HBoxContainer.new()
		col_hdr.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_theme_constant_override("separation", 6)
		vbox.add_child(col_hdr)

		var type_lbl: Label = Label.new()
		type_lbl.text = "Ship Type"
		type_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		type_lbl.add_theme_color_override("font_color", Color(0.66, 0.76, 0.86, 1.0))
		type_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_child(type_lbl)

		var qty_lbl: Label = Label.new()
		qty_lbl.text = "Qty"
		qty_lbl.custom_minimum_size = Vector2(58.0, 0.0)
		qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		qty_lbl.add_theme_color_override("font_color", Color(0.66, 0.76, 0.86, 1.0))
		qty_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_child(qty_lbl)

		# 2. Ship Composition Rows (inside vertical ScrollContainer for mixed classes)
		var rows_scroll: ScrollContainer = ScrollContainer.new()
		rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		rows_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(rows_scroll)

		var rows_box: VBoxContainer = VBoxContainer.new()
		rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows_box.mouse_filter = Control.MOUSE_FILTER_STOP
		rows_box.add_theme_constant_override("separation", 6)
		rows_scroll.add_child(rows_box)

		var row_options: Array[OptionButton] = []
		var row_qty_edits: Array[LineEdit] = []
		var rows: Array = model["rows"] as Array

		for r_idx: int in range(rows.size()):
			var r_dict: Dictionary = rows[r_idx] as Dictionary
			var row_hbox: HBoxContainer = HBoxContainer.new()
			row_hbox.mouse_filter = Control.MOUSE_FILTER_STOP
			row_hbox.add_theme_constant_override("separation", 6)
			rows_box.add_child(row_hbox)

			var ship_opt: OptionButton = OptionButton.new()
			ship_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ship_opt.custom_minimum_size = Vector2(142.0, 30.0)
			ship_opt.focus_mode = Control.FOCUS_NONE
			ship_opt.mouse_filter = Control.MOUSE_FILTER_STOP
			for s_i: int in range(_available_ships.size()):
				ship_opt.add_item(ShipDataRegistry.get_ship_display_label(_available_ships[s_i]), s_i)
			var cur_ship_idx: int = clampi(int(r_dict["ship_index"]), 0, maxi(ship_opt.item_count - 1, 0))
			if ship_opt.item_count > 0:
				ship_opt.select(cur_ship_idx)
			ship_opt.item_selected.connect(
				func(selected_idx: int) -> void:
					var m_rows: Array = _card_models[c_idx]["rows"] as Array
					if r_idx < m_rows.size():
						(m_rows[r_idx] as Dictionary)["ship_index"] = selected_idx
			)
			row_hbox.add_child(ship_opt)
			row_options.append(ship_opt)

			var qty_edit: LineEdit = LineEdit.new()
			qty_edit.custom_minimum_size = Vector2(56.0, 30.0)
			qty_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
			qty_edit.placeholder_text = "0"
			qty_edit.text = str(r_dict["qty_text"])
			qty_edit.mouse_filter = Control.MOUSE_FILTER_STOP
			qty_edit.text_changed.connect(
				func(new_txt: String) -> void:
					var m_rows: Array = _card_models[c_idx]["rows"] as Array
					if r_idx < m_rows.size():
						(m_rows[r_idx] as Dictionary)["qty_text"] = new_txt
					_refresh_card_footer(c_idx)
			)
			row_hbox.add_child(qty_edit)
			row_qty_edits.append(qty_edit)

			if rows.size() > 1:
				var del_btn: Button = Button.new()
				del_btn.text = "x"
				del_btn.custom_minimum_size = Vector2(26.0, 30.0)
				del_btn.tooltip_text = "Remove this ship type row"
				del_btn.focus_mode = Control.FOCUS_NONE
				del_btn.mouse_filter = Control.MOUSE_FILTER_STOP
				del_btn.pressed.connect(remove_ship_row_from_card.bind(c_idx, r_idx))
				row_hbox.add_child(del_btn)

		var add_row_btn: Button = Button.new()
		add_row_btn.text = "+ Add Type"
		add_row_btn.custom_minimum_size = Vector2(0.0, 28.0)
		add_row_btn.tooltip_text = "Mix another Ship class into this Squadron"
		add_row_btn.focus_mode = Control.FOCUS_NONE
		add_row_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		add_row_btn.pressed.connect(add_ship_row_to_card.bind(c_idx, 0, 2))
		rows_box.add_child(add_row_btn)

		# 3. Card Footer: Live Total Ships Readout
		var bot_sep: HSeparator = HSeparator.new()
		bot_sep.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(bot_sep)

		var total_label: Label = Label.new()
		total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		total_label.mouse_filter = Control.MOUSE_FILTER_STOP
		total_label.add_theme_font_size_override("font_size", 15)
		total_label.add_theme_color_override("font_color", Color(0.95, 0.84, 0.32, 1.0))
		vbox.add_child(total_label)

		cards_row.add_child(card_panel)
		_card_ui_refs.append({
			"panel": card_panel,
			"name_edit": name_edit,
			"total_label": total_label,
			"row_options": row_options,
			"row_qty_edits": row_qty_edits,
		})
		_refresh_card_footer(c_idx)


func _refresh_card_footer(card_idx: int) -> void:
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return
	var total: int = get_card_total_ships(card_idx)
	var lbl: Label = _card_ui_refs[card_idx]["total_label"] as Label
	if lbl == null or not is_instance_valid(lbl):
		return
	lbl.text = "Total: %d Ships" % total
	if total <= 0:
		lbl.add_theme_color_override("font_color", Color(1.0, 0.38, 0.35, 1.0))
	else:
		lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.32, 1.0))


func _parse_positive_int(raw: String) -> int:
	var trimmed: String = raw.strip_edges()
	if trimmed.is_empty():
		return 0
	var digits: String = ""
	for i: int in range(trimmed.length()):
		var ch: String = trimmed.substr(i, 1)
		if ch >= "0" and ch <= "9":
			digits += ch
	if digits.is_empty():
		return 0
	return clampi(int(digits), 0, 60)


func _build_accent_styles() -> void:
	_style_card = StyleBoxFlat.new()
	_style_card.bg_color = Color(0.06, 0.09, 0.14, 0.96)
	_style_card.border_color = Color(0.24, 0.42, 0.56, 0.90)
	_style_card.set_border_width_all(2)
	_style_card.set_corner_radius_all(6)

	_style_confirm = StyleBoxFlat.new()
	_style_confirm.bg_color = Color(0.06, 0.26, 0.34, 0.98)
	_style_confirm.border_color = Color(0.0, 0.94, 1.0, 1.0)
	_style_confirm.set_border_width_all(2)
	_style_confirm.set_corner_radius_all(5)

	_style_exit = StyleBoxFlat.new()
	_style_exit.bg_color = Color(0.28, 0.10, 0.12, 0.96)
	_style_exit.border_color = Color(0.92, 0.36, 0.36, 0.95)
	_style_exit.set_border_width_all(2)
	_style_exit.set_corner_radius_all(5)
```

---

## `scenes/ui/MainMenu.gd`

```gdscript
class_name MainMenu
extends CanvasLayer

## Milestone 1.7e ESC Main Menu & Temporary Session-Only Keybinding Panel:
## - Layer 20 (above TacticalHUD), MOUSE_FILTER_STOP dim backdrop blocking map input while open.
## - Opening saves pre-menu pause state, pauses SimulationClock, and closes open HUD submenus.
## - Closing (ESC or Resume) restores pre-menu SimulationClock speed (1x/3x) unless already paused.
## - Temporary Keybinding Panel captures default InputMap events in memory on startup (NO user:// save)
##   and provides live rebinding + 1-click Default reset.

signal menu_toggled(is_open: bool)
signal keybinding_changed(action_name: String)

static var REBINDABLE_ACTIONS: Array[Dictionary] = [
	{"action": "cam_up", "label": "Camera Up"},
	{"action": "cam_down", "label": "Camera Down"},
	{"action": "cam_left", "label": "Camera Left"},
	{"action": "cam_right", "label": "Camera Right"},
	{"action": "tactical_overlay_hold", "label": "Tactical Overlay"},
	{"action": "toggle_pause", "label": "Pause / Resume"},
	{"action": "stop_selected", "label": "Stop Selected"},
	{"action": "focus_selected", "label": "Focus Camera on Selected"},
	{"action": "toggle_lock_facing", "label": "Toggle Lock Facing"},
	{"action": "formation_rank_inc", "label": "Increase Ranks"},
	{"action": "formation_rank_dec", "label": "Decrease Ranks"},
]

@onready var root_control: Control = $RootControl
@onready var main_vbox: VBoxContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox
@onready var resume_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/ResumeButton
@onready var keybinding_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/KeybindingButton
@onready var exit_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/ExitButton

@onready var keybinding_vbox: VBoxContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox
@onready var keybind_grid: GridContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindGrid
@onready var default_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter/DefaultButton
@onready var back_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter/BackButton

var _tactical_hud: TacticalHUD = null
var _fleet_setup_popup: FleetSetupPopup = null
var _is_open: bool = false
var _was_paused_before_menu: bool = false
var _pre_menu_time_scale: float = SimulationClock.SPEED_NORMAL
var _listening_action: String = ""
var _default_bindings: Dictionary = {} # String action_name -> Array[InputEvent]
var _action_buttons: Dictionary = {} # String action_name -> Button


func _ready() -> void:
	_capture_default_bindings()
	_build_keybinding_rows()

	resume_button.pressed.connect(click_resume)
	keybinding_button.pressed.connect(show_keybinding_panel)
	exit_button.pressed.connect(click_exit)
	default_button.pressed.connect(reset_to_default_bindings)
	back_button.pressed.connect(show_main_panel)

	_enforce_no_focus_recursive(root_control)
	root_control.visible = false
	main_vbox.visible = true
	keybinding_vbox.visible = false
	_is_open = false


func setup(hud: TacticalHUD, fleet_popup: FleetSetupPopup = null) -> void:
	_tactical_hud = hud
	_fleet_setup_popup = fleet_popup


func is_menu_open() -> bool:
	return _is_open


func is_listening_for_key() -> bool:
	return not _listening_action.is_empty()


func _input(event: InputEvent) -> void:
	if _fleet_setup_popup != null and _fleet_setup_popup.is_popup_open():
		return
	if _is_open and not _listening_action.is_empty():
		if event is InputEventKey:
			var key_ev: InputEventKey = event as InputEventKey
			if key_ev.pressed and not key_ev.echo:
				if key_ev.keycode == KEY_ESCAPE or key_ev.physical_keycode == KEY_ESCAPE:
					_cancel_key_listening()
				else:
					var resolved_code: Key = key_ev.keycode if key_ev.keycode != KEY_NONE else key_ev.physical_keycode
					rebind_action_to_keycode(_listening_action, resolved_code)
					_listening_action = ""
					_refresh_keybinding_labels()
				get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_main_menu"):
		if _is_open:
			close_menu()
		else:
			open_menu()
		get_viewport().set_input_as_handled()


func open_menu() -> void:
	if _is_open:
		return
	_was_paused_before_menu = SimulationClock.is_paused()
	_pre_menu_time_scale = SimulationClock.current_time_scale
	if not _was_paused_before_menu:
		SimulationClock.set_time_scale(SimulationClock.SPEED_PAUSE)
	if _tactical_hud != null:
		_tactical_hud.close_all_submenus()
		_tactical_hud.close_air_wing_panel()

	_is_open = true
	_listening_action = ""
	root_control.visible = true
	show_main_panel()
	menu_toggled.emit(true)


func close_menu() -> void:
	if not _is_open:
		return
	_listening_action = ""
	_is_open = false
	root_control.visible = false
	if not _was_paused_before_menu:
		var restore_scale: float = (
			_pre_menu_time_scale
			if _pre_menu_time_scale > 0.0001
			else SimulationClock.SPEED_NORMAL
		)
		SimulationClock.set_time_scale(restore_scale)
	menu_toggled.emit(false)


func click_resume() -> void:
	close_menu()


func click_exit() -> void:
	get_tree().quit()


func show_main_panel() -> void:
	_cancel_key_listening()
	main_vbox.visible = true
	keybinding_vbox.visible = false


func show_keybinding_panel() -> void:
	_cancel_key_listening()
	main_vbox.visible = false
	keybinding_vbox.visible = true
	_refresh_keybinding_labels()


func begin_key_listening(action_name: String) -> void:
	_listening_action = action_name
	_refresh_keybinding_labels()


func _cancel_key_listening() -> void:
	if not _listening_action.is_empty():
		_listening_action = ""
		_refresh_keybinding_labels()


func rebind_action_to_keycode(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name) or keycode == KEY_NONE:
		return
	InputMap.action_erase_events(action_name)
	var new_ev: InputEventKey = InputEventKey.new()
	new_ev.keycode = keycode
	new_ev.physical_keycode = keycode
	InputMap.action_add_event(action_name, new_ev)
	_refresh_keybinding_labels()
	keybinding_changed.emit(action_name)


func reset_to_default_bindings() -> void:
	_cancel_key_listening()
	for action_key: Variant in _default_bindings.keys():
		var action_name: String = str(action_key)
		if not InputMap.has_action(action_name):
			continue
		InputMap.action_erase_events(action_name)
		var defaults: Array = _default_bindings[action_key] as Array
		for item: Variant in defaults:
			var ev: InputEvent = item as InputEvent
			if ev != null:
				InputMap.action_add_event(action_name, ev.duplicate())
		keybinding_changed.emit(action_name)
	_refresh_keybinding_labels()


func get_action_binding_text(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "Unbound"
	var events: Array[InputEvent] = InputMap.action_get_events(action_name)
	if events.is_empty():
		return "Unbound"
	var ev: InputEvent = events[0]
	if ev is InputEventKey:
		var kev: InputEventKey = ev as InputEventKey
		var code: Key = kev.keycode if kev.keycode != KEY_NONE else kev.physical_keycode
		return OS.get_keycode_string(code)
	return ev.as_text()


func _capture_default_bindings() -> void:
	_default_bindings.clear()
	for spec: Dictionary in REBINDABLE_ACTIONS:
		var action_name: String = str(spec["action"])
		if not InputMap.has_action(action_name):
			continue
		var copies: Array[InputEvent] = []
		for ev: InputEvent in InputMap.action_get_events(action_name):
			if ev != null:
				copies.append(ev.duplicate())
		_default_bindings[action_name] = copies


func _build_keybinding_rows() -> void:
	for child: Node in keybind_grid.get_children():
		child.queue_free()
	_action_buttons.clear()

	for spec: Dictionary in REBINDABLE_ACTIONS:
		var action_name: String = str(spec["action"])
		var nice_label: String = str(spec["label"])

		var lbl: Label = Label.new()
		lbl.text = nice_label
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		keybind_grid.add_child(lbl)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(148.0, 32.0)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.text = get_action_binding_text(action_name)
		btn.pressed.connect(begin_key_listening.bind(action_name))
		keybind_grid.add_child(btn)
		_action_buttons[action_name] = btn


func _refresh_keybinding_labels() -> void:
	for action_key: Variant in _action_buttons.keys():
		var action_name: String = str(action_key)
		var btn: Button = _action_buttons[action_key] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		if _listening_action == action_name:
			btn.text = "Press any key..."
		else:
			btn.text = get_action_binding_text(action_name)


func _enforce_no_focus_recursive(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).focus_mode = Control.FOCUS_NONE
	for child: Node in node.get_children():
		_enforce_no_focus_recursive(child)
```

---

## `scenes/ui/TacticalHUD.gd`

```gdscript
class_name TacticalHUD
extends CanvasLayer

## Milestone 1.7b Full Tactical HUD:
## 1. Centered 2-Row Navigation Bar (scale 0.85, preserving elevated bottom margin):
##    - Top Row (Command Bar): STOP, FORMATION, INTERVAL, COMPOSITION, FLAGSHIP, RANKS, WAIT, PASS
##    - Centered Horizontal Sub-Menus directly above Formation / Interval / Composition / Flagship
##    - Bottom Row: Unit Cards (up to 10 Squadrons, stroke selection highlight, [1]..[0] hotkey badges)
## 2. Fine-Control Arrow Pad (horizontally centered just above Navigation Bar)
## 3. Bottom-Left Speed (25/50/75/100%) & LOCK FACING Panel
## 4. Top-Right Collapsible Sandbox Config Panel (Templates, -1/+1 counts, live Underpass Scale)
## CRITICAL: ALL interactive buttons use focus_mode = FOCUS_NONE and mouse_filter = MOUSE_FILTER_STOP.

static var SPEED_STEPS: PackedFloat32Array = PackedFloat32Array([0.25, 0.50, 0.75, 1.0])
const PROFILE_SPEED_UPDATE_INTERVAL: float = 0.22
const PROFILE_SPEED_DEADBAND_KMS: float = 1.5

@onready var root_control: Control = $RootControl
@onready var nav_bar_panel: PanelContainer = $RootControl/NavBarPanel
@onready var stop_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/StopButton
@onready var formation_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/FormationButton
@onready var interval_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/IntervalButton
@onready var composition_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/CompositionButton
@onready var flagship_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/FlagshipButton
@onready var rank_dec_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankDecButton
@onready var rank_label: Label = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankLabel
@onready var rank_inc_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankIncButton
@onready var wait_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/WaitButton
@onready var pass_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/PassButton
@onready var air_wings_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/AirWingsButton
@onready var time_pause_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimePauseButton
@onready var time_normal_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimeNormalButton
@onready var time_fast_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimeFastButton
@onready var unit_cards_container: HBoxContainer = $RootControl/NavBarPanel/NavMargin/NavVBox/UnitCardsRow

@onready var submenu_panel: PanelContainer = $RootControl/SubMenuPanel
@onready var submenu_row: HBoxContainer = $RootControl/SubMenuPanel/SubMenuMargin/SubMenuRow

@onready var air_wing_panel: PanelContainer = $RootControl/AirWingPanel
@onready var all_wings_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/AllWingsButton
@onready var wing_cards_row: HBoxContainer = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingCardsScroll/WingCardsRow
@onready var wing_cap_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow/WingCapButton
@onready var wing_intercept_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow/WingInterceptButton
@onready var wing_strike_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow/WingStrikeButton
@onready var wing_recall_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow/WingRecallButton
@onready var wing_close_button: Button = $RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow/WingCloseButton

@onready var arrow_pad_panel: PanelContainer = $RootControl/ArrowPadPanel
@onready var rot_port_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/RotPortButton
@onready var nudge_up_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeUpButton
@onready var rot_stbd_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/RotStbdButton
@onready var nudge_port_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgePortButton
@onready var nudge_down_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeDownButton
@onready var nudge_stbd_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeStbdButton

@onready var speed_panel: PanelContainer = $RootControl/SpeedPanel
@onready var speed_dec_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedDecButton
@onready var speed_label: Label = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedLabel
@onready var speed_inc_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedIncButton
@onready var lock_facing_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/LockFacingButton
@onready var lock_status_label: Label = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/LockStatusLabel

@onready var unit_profile_panel: PanelContainer = $RootControl/UnitProfilePanel
@onready var profile_header_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileHeaderLabel
@onready var profile_speed_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileSpeedLabel
@onready var profile_max_cap_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileMaxCapLabel
@onready var profile_roster_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileRosterLabel
## Reserved invisible placeholder for future M2 combat metrics (Heat, Weapons, Evasion).
@onready var future_combat_metrics_container: VBoxContainer = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/FutureCombatMetricsContainer

@onready var minimap_container: PanelContainer = $RootControl/MinimapContainer
@onready var tactical_minimap: TacticalMinimap = $RootControl/MinimapContainer/TacticalMinimap
@onready var minimap_magnify_button: Button = $RootControl/MinimapContainer/TacticalMinimap/MinimapMagnifyButton
@onready var sandbox_config_anchor: MarginContainer = $RootControl/SandboxConfigAnchor

@onready var config_toggle_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigToggleButton
@onready var config_panel: PanelContainer = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel
@onready var fleet_setup_popup_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow/FleetSetupPopupBtn
@onready var reset_default_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow/ResetDefaultBtn
@onready var sq_count_label: Label = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/SqCountLabel
@onready var add_sq_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/AddSqButton
@onready var remove_sq_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/RemoveSqButton
@onready var target_sq_option: OptionButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TargetSqRow/TargetSqOption

@onready var tpl_destroyer_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplDestroyerBtn
@onready var tpl_cruiser_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplCruiserBtn
@onready var tpl_battleship_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplBattleshipBtn
@onready var tpl_mixed_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplMixedBtn

@onready var dd_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DdDecBtn
@onready var destroyer_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DestroyerSpin
@onready var dd_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DdIncBtn
@onready var ca_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CaDecBtn
@onready var cruiser_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CruiserSpin
@onready var ca_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CaIncBtn
@onready var bb_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BbDecBtn
@onready var battleship_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BattleshipSpin
@onready var bb_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BbIncBtn
@onready var cv_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow/CvDecBtn
@onready var carrier_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow/CarrierSpin
@onready var cv_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow/CvIncBtn
@onready var apply_roster_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/ApplyRosterButton

@onready var underpass_scale_slider: HSlider = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow/UnderpassScaleSlider
@onready var underpass_scale_label: Label = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow/UnderpassScaleLabel
@onready var straggler_timeout_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TimeoutRow/StragglerTimeoutSpin
@onready var same_class_underpass_check: CheckButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SameClassUnderpassCheck
@onready var dummy_patrol_check: CheckButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DummyPatrolCheck

var _sector: BattleSector = null
var _card_buttons: Dictionary = {}
var _open_submenu_id: String = ""
var _air_wing_panel_open: bool = false
var _selected_wing_ids: Array[int] = []
var _armed_wing_order: int = -1
var _wing_card_buttons: Dictionary = {}

var _style_card_normal: StyleBoxFlat = null
var _style_card_selected: StyleBoxFlat = null
var _style_active_cyan: StyleBoxFlat = null
var _style_muted_amber: StyleBoxFlat = null
var _style_stop_red: StyleBoxFlat = null

var _profile_speed_timer: float = 0.0
var _smoothed_profile_speed_kms: float = 0.0
var _displayed_profile_speed_kms: float = 0.0
var _profile_speed_initialized: bool = false
var _minimap_magnified: bool = false


func _ready() -> void:
	_build_styles()
	_apply_panel_and_button_styles()

	nav_bar_panel.scale = Vector2(0.85, 0.85)
	arrow_pad_panel.scale = Vector2(0.85, 0.85)
	speed_panel.scale = Vector2(0.85, 0.85)
	unit_profile_panel.scale = Vector2(0.85, 0.85)
	submenu_panel.scale = Vector2(0.85, 0.85)
	air_wing_panel.scale = Vector2(0.85, 0.85)

	submenu_panel.visible = false
	air_wing_panel.visible = false
	config_panel.visible = false
	config_toggle_button.text = "Config [v]"

	nav_bar_panel.resized.connect(_update_nav_pivots)
	arrow_pad_panel.resized.connect(_update_nav_pivots)
	speed_panel.resized.connect(_update_nav_pivots)
	unit_profile_panel.resized.connect(_update_nav_pivots)
	submenu_panel.resized.connect(_update_nav_pivots)
	air_wing_panel.resized.connect(_update_nav_pivots)

	stop_button.pressed.connect(click_stop)
	formation_button.pressed.connect(func() -> void: toggle_submenu("formation", formation_button))
	interval_button.pressed.connect(func() -> void: toggle_submenu("interval", interval_button))
	composition_button.pressed.connect(func() -> void: toggle_submenu("composition", composition_button))
	flagship_button.pressed.connect(func() -> void: toggle_submenu("flagship", flagship_button))
	rank_dec_button.pressed.connect(click_rank_dec)
	rank_inc_button.pressed.connect(click_rank_inc)
	wait_button.pressed.connect(click_wait_toggle)
	pass_button.pressed.connect(click_pass_through_toggle)
	air_wings_button.pressed.connect(toggle_air_wing_panel)
	all_wings_button.pressed.connect(select_all_air_wings)
	wing_cap_button.pressed.connect(click_wing_order_cap)
	wing_intercept_button.pressed.connect(click_wing_order_intercept)
	wing_strike_button.pressed.connect(click_wing_order_strike)
	wing_recall_button.pressed.connect(click_wing_order_recall)
	wing_close_button.pressed.connect(close_air_wing_panel)
	time_pause_button.pressed.connect(click_time_pause)
	time_normal_button.pressed.connect(click_time_normal)
	time_fast_button.pressed.connect(click_time_fast)

	if not SimulationClock.time_scale_changed.is_connected(_on_time_scale_changed):
		SimulationClock.time_scale_changed.connect(_on_time_scale_changed)

	_wire_arrow_pad_hold_button(nudge_up_button, Vector2(1.0, 0.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_down_button, Vector2(-1.0, 0.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_port_button, Vector2(0.0, -1.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_stbd_button, Vector2(0.0, 1.0), 0.0)
	_wire_arrow_pad_hold_button(rot_port_button, Vector2.ZERO, -1.0)
	_wire_arrow_pad_hold_button(rot_stbd_button, Vector2.ZERO, 1.0)

	speed_dec_button.pressed.connect(click_speed_dec)
	speed_inc_button.pressed.connect(click_speed_inc)
	lock_facing_button.pressed.connect(click_lock_facing_toggle)
	minimap_magnify_button.pressed.connect(toggle_minimap_magnify)
	_apply_minimap_and_config_layout()

	config_toggle_button.pressed.connect(_on_config_toggle_pressed)
	fleet_setup_popup_button.pressed.connect(_on_fleet_setup_popup_pressed)
	reset_default_button.pressed.connect(_on_reset_default_pressed)
	add_sq_button.pressed.connect(_on_add_sq_pressed)
	remove_sq_button.pressed.connect(_on_remove_sq_pressed)
	target_sq_option.item_selected.connect(_on_target_sq_selected)

	tpl_destroyer_btn.pressed.connect(func() -> void: _apply_template(8, 0, 0))
	tpl_cruiser_btn.pressed.connect(func() -> void: _apply_template(0, 4, 0))
	tpl_battleship_btn.pressed.connect(func() -> void: _apply_template(0, 0, 2))
	tpl_mixed_btn.pressed.connect(func() -> void: _apply_template(5, 2, 1))

	dd_dec_btn.pressed.connect(func() -> void: destroyer_spin.value = maxf(0.0, destroyer_spin.value - 1.0))
	dd_inc_btn.pressed.connect(func() -> void: destroyer_spin.value = minf(30.0, destroyer_spin.value + 1.0))
	ca_dec_btn.pressed.connect(func() -> void: cruiser_spin.value = maxf(0.0, cruiser_spin.value - 1.0))
	ca_inc_btn.pressed.connect(func() -> void: cruiser_spin.value = minf(20.0, cruiser_spin.value + 1.0))
	bb_dec_btn.pressed.connect(func() -> void: battleship_spin.value = maxf(0.0, battleship_spin.value - 1.0))
	bb_inc_btn.pressed.connect(func() -> void: battleship_spin.value = minf(15.0, battleship_spin.value + 1.0))
	cv_dec_btn.pressed.connect(func() -> void: carrier_spin.value = maxf(0.0, carrier_spin.value - 1.0))
	cv_inc_btn.pressed.connect(func() -> void: carrier_spin.value = minf(6.0, carrier_spin.value + 1.0))

	apply_roster_button.pressed.connect(_on_apply_roster_pressed)
	underpass_scale_slider.value_changed.connect(_on_underpass_scale_changed)
	straggler_timeout_spin.value_changed.connect(_on_straggler_timeout_changed)
	same_class_underpass_check.toggled.connect(_on_same_class_underpass_toggled)
	dummy_patrol_check.toggled.connect(_on_dummy_patrol_toggled)

	_enforce_no_focus_recursive(root_control)
	_refresh_time_controls()
	call_deferred("_update_nav_pivots")


func _exit_tree() -> void:
	if SimulationClock.time_scale_changed.is_connected(_on_time_scale_changed):
		SimulationClock.time_scale_changed.disconnect(_on_time_scale_changed)


func _process(delta: float) -> void:
	if _sector != null:
		_refresh_unit_profile_panel(delta, false)


func setup(sector: BattleSector) -> void:
	_sector = sector
	if _sector == null:
		return

	if not _sector.selection_changed.is_connected(_on_selection_changed):
		_sector.selection_changed.connect(_on_selection_changed)
	if not _sector.squadrons_changed.is_connected(_on_squadrons_changed):
		_sector.squadrons_changed.connect(_on_squadrons_changed)
	if not _sector.hotkeys_changed.is_connected(_on_hotkeys_changed):
		_sector.hotkeys_changed.connect(_on_hotkeys_changed)

	_connect_squadron_signals()
	_rebuild_unit_cards()
	_rebuild_config_dropdown()
	if tactical_minimap != null:
		tactical_minimap.setup(_sector, self)
	refresh_all()


func is_minimap_magnified() -> bool:
	return _minimap_magnified


func toggle_minimap_magnify() -> void:
	_minimap_magnified = not _minimap_magnified
	_apply_minimap_and_config_layout()


func _apply_minimap_and_config_layout() -> void:
	var dim: float = TacticalMinimap.MAGNIFIED_SIZE if _minimap_magnified else TacticalMinimap.BASE_SIZE
	if minimap_container != null:
		minimap_container.offset_right = -12.0
		minimap_container.offset_left = -12.0 - dim
		minimap_container.offset_top = 12.0
		minimap_container.offset_bottom = 12.0 + dim
	if minimap_magnify_button != null:
		minimap_magnify_button.text = "1.0x" if _minimap_magnified else "1.5x"
	if sandbox_config_anchor != null:
		# Keep Config [v] cleanly to the left of TacticalMinimap with zero overlap at 1.0x or 1.5x.
		var right_edge: float = -(dim + 26.0)
		sandbox_config_anchor.offset_right = right_edge
		sandbox_config_anchor.offset_left = right_edge - 318.0


func refresh_all() -> void:
	_refresh_unit_cards()
	_refresh_order_controls()
	_refresh_air_wing_controls()
	_refresh_speed_panel()
	_refresh_time_controls()
	_refresh_unit_profile_panel(0.0, true)
	_refresh_config_panel_state()
	call_deferred("_update_nav_pivots")


func get_open_submenu_id() -> String:
	return _open_submenu_id


func is_air_wing_panel_open() -> bool:
	return _air_wing_panel_open


func get_armed_wing_order() -> int:
	return _armed_wing_order


func clear_armed_wing_order() -> void:
	_armed_wing_order = -1
	_refresh_wing_order_buttons()


func close_all_submenus() -> void:
	_open_submenu_id = ""
	if submenu_panel != null:
		submenu_panel.visible = false
	_sync_arrow_pad_visibility()


func close_air_wing_panel() -> void:
	_air_wing_panel_open = false
	_armed_wing_order = -1
	if air_wing_panel != null:
		air_wing_panel.visible = false
	_sync_wing_selection_visuals(false)
	_refresh_air_wing_button_state()
	_sync_arrow_pad_visibility()


func open_air_wing_panel() -> void:
	var wings: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	if wings.is_empty():
		close_air_wing_panel()
		return
	close_all_submenus()
	if _sector != null:
		_sector.end_arrow_pad_hold(false)
	_air_wing_panel_open = true
	_armed_wing_order = -1
	if air_wing_panel != null:
		air_wing_panel.visible = true
	_prune_or_default_selected_wings(wings)
	_rebuild_wing_cards(wings)
	_sync_wing_selection_visuals(true)
	_refresh_air_wing_button_state()
	_refresh_wing_order_buttons()
	_sync_arrow_pad_visibility()
	call_deferred("_update_nav_pivots")


func toggle_air_wing_panel() -> void:
	if _air_wing_panel_open:
		close_air_wing_panel()
	else:
		open_air_wing_panel()


func _sync_arrow_pad_visibility() -> void:
	if arrow_pad_panel != null:
		arrow_pad_panel.visible = _open_submenu_id.is_empty() and not _air_wing_panel_open


func toggle_submenu(menu_id: String, anchor_btn: Button) -> void:
	if _open_submenu_id == menu_id and submenu_panel.visible:
		close_all_submenus()
		return

	if _air_wing_panel_open:
		close_air_wing_panel()
	close_all_submenus()
	if _sector != null:
		_sector.end_arrow_pad_hold(false)
	_open_submenu_id = menu_id
	_populate_submenu(menu_id)
	submenu_panel.visible = true
	_sync_arrow_pad_visibility()
	_position_submenu_above(anchor_btn)
	call_deferred("_position_submenu_above", anchor_btn)


func _wire_arrow_pad_hold_button(btn: Button, local_dir: Vector2, rot_sign: float) -> void:
	btn.button_down.connect(func() -> void: begin_arrow_hold(local_dir, rot_sign))
	btn.button_up.connect(func() -> void: end_arrow_hold(true))
	btn.mouse_exited.connect(func() -> void: end_arrow_hold(false))


func begin_arrow_hold(local_dir: Vector2, rot_sign: float) -> void:
	close_all_submenus()
	if _sector != null:
		_sector.begin_arrow_pad_hold(local_dir, rot_sign)


func end_arrow_hold(apply_tap_completion: bool = true) -> void:
	if _sector != null:
		_sector.end_arrow_pad_hold(apply_tap_completion)


func click_unit_card(squadron_id: int, shift_held: bool = false) -> void:
	close_all_submenus()
	if _sector == null:
		return
	_sector.select_squadron_by_click(squadron_id, shift_held)


func click_stop() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_stop_order(sq.squadron_id)


func click_rank_dec() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, -1)


func click_rank_inc() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, 1)


func click_wait_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var any_waiting: bool = false
	for sq: SquadronAnchor in selected:
		if sq.wait_for_stragglers:
			any_waiting = true
			break
	var next_wait: bool = not any_waiting
	for sq: SquadronAnchor in selected:
		CommandBus.issue_wait_toggle_order(sq.squadron_id, next_wait)


func click_pass_through_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var next_pt: bool = not selected[0].allow_pass_through
	for sq: SquadronAnchor in selected:
		CommandBus.issue_pass_through_order(sq.squadron_id, next_pt)


func click_nudge_advance() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(1.0, 0.0))


func click_nudge_fallback() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(-1.0, 0.0))


func click_nudge_port() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(0.0, -1.0))


func click_nudge_starboard() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(0.0, 1.0))


func click_rotate_port() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_rotate(-_sector.arrow_pad_rotate_deg)


func click_rotate_starboard() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_rotate(_sector.arrow_pad_rotate_deg)


func click_speed_dec() -> void:
	close_all_submenus()
	_step_speed_limit(-1)


func click_speed_inc() -> void:
	close_all_submenus()
	_step_speed_limit(1)


func click_lock_facing_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var next_lock: bool = not selected[0].lock_facing
	for sq: SquadronAnchor in selected:
		CommandBus.issue_lock_facing_order(sq.squadron_id, next_lock)


func click_time_pause() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_PAUSE)


func click_time_normal() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_NORMAL)


func click_time_fast() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_FAST)


func _step_speed_limit(step_delta: int) -> void:
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return

	var cur_ratio: float = selected[0].speed_limit_ratio
	var best_idx: int = SPEED_STEPS.size() - 1
	var best_diff: float = INF
	for i: int in range(SPEED_STEPS.size()):
		var diff: float = absf(SPEED_STEPS[i] - cur_ratio)
		if diff < best_diff:
			best_diff = diff
			best_idx = i

	var next_idx: int = clampi(best_idx + step_delta, 0, SPEED_STEPS.size() - 1)
	var next_ratio: float = SPEED_STEPS[next_idx]
	for sq: SquadronAnchor in selected:
		CommandBus.issue_speed_limit_order(sq.squadron_id, next_ratio)


func _populate_submenu(menu_id: String) -> void:
	for child: Node in submenu_row.get_children():
		child.queue_free()

	match menu_id:
		"formation":
			_add_submenu_option("Line", "Horizontal Line Abreast (per Squadron)", func() -> void: _issue_formation(CommandBus.FormationType.LINE))
			_add_submenu_option("Column", "Vertical Depth Column (per Squadron)", func() -> void: _issue_formation(CommandBus.FormationType.COLUMN))
			_add_submenu_option("Wedge", "Spearhead Wedge (per Squadron)", func() -> void: _issue_formation(CommandBus.FormationType.WEDGE))
			_add_submenu_option("Dispersed", "Organic Scatter (min >= 1.35x avoidance_radius; disables Ranks)", func() -> void: _issue_formation(CommandBus.FormationType.DISPERSED))
			if _sector != null and _sector.is_selection_bound_group():
				var sep: VSeparator = VSeparator.new()
				sep.mouse_filter = Control.MOUSE_FILTER_STOP
				submenu_row.add_child(sep)
				_add_submenu_option("Line (GROUP)", "Unified Mega-Line pooling all Ships across this bound Group", func() -> void: _issue_group_unified_formation(CommandBus.FormationType.LINE))
				_add_submenu_option("Column (GROUP)", "Unified Mega-Column pooling all Ships across this bound Group", func() -> void: _issue_group_unified_formation(CommandBus.FormationType.COLUMN))
				_add_submenu_option("Wedge (GROUP)", "Unified Mega-Wedge pooling all Ships across this bound Group", func() -> void: _issue_group_unified_formation(CommandBus.FormationType.WEDGE))
				_add_submenu_option("Dispersed (GROUP)", "Unified Mega-Dispersed pooling all Ships across this bound Group", func() -> void: _issue_group_unified_formation(CommandBus.FormationType.DISPERSED))
			elif _sector != null and _sector.selected_squadron_ids.size() >= 2:
				var hint_btn: Button = Button.new()
				hint_btn.text = "Bind Ctrl+1..0\nfor (GROUP)"
				hint_btn.tooltip_text = "Bind this Group with Ctrl+1..0 to unlock unified (GROUP) mega-formations"
				hint_btn.disabled = true
				hint_btn.focus_mode = Control.FOCUS_NONE
				hint_btn.mouse_filter = Control.MOUSE_FILTER_STOP
				submenu_row.add_child(hint_btn)
		"interval":
			_add_submenu_option("Close", "1.0x Tight Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.CLOSE))
			_add_submenu_option("Compact", "1.3x Compact Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.COMPACT))
			_add_submenu_option("Standard", "1.6x Standard Spacing (Default)", func() -> void: _issue_interval(CommandBus.IntervalType.STANDARD))
			_add_submenu_option("Loose", "2.1x Loose Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.LOOSE))
			_add_submenu_option("Independent", "2.6x Wide Autonomy", func() -> void: _issue_interval(CommandBus.IntervalType.INDEPENDENT))
		"composition":
			_add_submenu_option("Capital Lead", "Battleship -> Cruiser -> Destroyer", func() -> void: _issue_composition(CommandBus.CompositionType.CAPITAL_LEAD))
			_add_submenu_option("Cruiser Lead", "Cruiser -> Destroyer -> Battleship", func() -> void: _issue_composition(CommandBus.CompositionType.CRUISER_LEAD))
			_add_submenu_option("Destroyer Screen", "Destroyer -> Cruiser -> Battleship", func() -> void: _issue_composition(CommandBus.CompositionType.DESTROYER_SCREEN))
			_add_submenu_option("Balanced", "Even combat mix across ranks", func() -> void: _issue_composition(CommandBus.CompositionType.BALANCED))
			_add_submenu_option("Citadel", "Largest ships in protected center", func() -> void: _issue_composition(CommandBus.CompositionType.CITADEL))
			_add_submenu_option("Bulwark", "Highest armor_rating ships in front", func() -> void: _issue_composition(CommandBus.CompositionType.BULWARK))
		"flagship":
			_add_submenu_option("Front", "Place Flagship at Front-Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.FRONT))
			_add_submenu_option("Center", "Place Flagship at Formation Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.CENTER))
			_add_submenu_option("Rear", "Place Flagship at Rear-Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.REAR))


func _add_submenu_option(label_text: String, tip: String, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.tooltip_text = tip
	btn.custom_minimum_size = Vector2(92.0, 34.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.pressed.connect(
		func() -> void:
			callback.call()
			close_all_submenus()
	)
	submenu_row.add_child(btn)


func _position_submenu_above(anchor_btn: Button) -> void:
	if anchor_btn == null or not is_instance_valid(anchor_btn) or not submenu_panel.visible:
		return
	submenu_panel.reset_size()
	var btn_rect: Rect2 = anchor_btn.get_global_rect()
	var sub_w: float = submenu_panel.size.x * submenu_panel.scale.x
	var sub_h: float = submenu_panel.size.y * submenu_panel.scale.y
	var target_x: float = btn_rect.position.x + btn_rect.size.x * 0.5 - sub_w * 0.5
	var target_y: float = btn_rect.position.y - sub_h - 8.0
	var vp_size: Vector2 = root_control.size
	if vp_size.x > 100.0:
		target_x = clampf(target_x, 12.0, vp_size.x - sub_w - 12.0)
	submenu_panel.global_position = Vector2(target_x, maxf(12.0, target_y))


func _issue_formation(f: CommandBus.FormationType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		_sector.break_unified_group_for_squadron(sq)
		CommandBus.issue_formation_order(sq.squadron_id, f)


func _issue_group_unified_formation(f: CommandBus.FormationType) -> void:
	if _sector == null or not _sector.is_selection_bound_group():
		return
	CommandBus.issue_group_unified_formation_order(_sector.selected_squadron_ids.duplicate(), f)


func _issue_interval(i: CommandBus.IntervalType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_interval_order(sq.squadron_id, i)


func _issue_composition(c: CommandBus.CompositionType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_composition_order(sq.squadron_id, c)


func _issue_flagship_pos(p: CommandBus.FlagshipPosition) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_flagship_pos_order(sq.squadron_id, p)


func _connect_squadron_signals() -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.squadrons:
		if not sq.roster_changed.is_connected(_on_squadron_updated):
			sq.roster_changed.connect(_on_squadron_updated)
		if not sq.state_changed.is_connected(_on_squadron_updated):
			sq.state_changed.connect(_on_squadron_updated)
		if not sq.wings_changed.is_connected(_on_squadron_wings_updated):
			sq.wings_changed.connect(_on_squadron_wings_updated)


func _rebuild_unit_cards() -> void:
	for child: Node in unit_cards_container.get_children():
		child.queue_free()
	_card_buttons.clear()

	if _sector == null:
		return

	var shown: int = mini(_sector.squadrons.size(), BattleSector.MAX_SQUADRONS)
	for i: int in range(shown):
		var sq: SquadronAnchor = _sector.squadrons[i]
		var card: Button = Button.new()
		card.name = "UnitCard_%d" % sq.squadron_id
		card.custom_minimum_size = Vector2(82.0, 68.0)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.focus_mode = Control.FOCUS_NONE
		card.tooltip_text = "Click to select %s (Shift+Click for Group; Ctrl+1..0 to bind)" % sq.squadron_name
		card.pressed.connect(_on_unit_card_pressed.bind(sq.squadron_id))
		unit_cards_container.add_child(card)
		_card_buttons[sq.squadron_id] = card


func _refresh_unit_cards() -> void:
	if _sector == null:
		return

	for sq: SquadronAnchor in _sector.squadrons:
		if not _card_buttons.has(sq.squadron_id):
			continue
		var card: Button = _card_buttons[sq.squadron_id] as Button
		if card == null or not is_instance_valid(card):
			continue

		var alive_count: int = sq.get_alive_ship_count()
		var badges: Array[int] = _sector.get_custom_hotkey_badges_for_squadron(sq.squadron_id)
		var badge_str: String = ""
		if not badges.is_empty():
			var parts: Array[String] = []
			for b: int in badges:
				parts.append("[%d]" % (0 if b == 10 else b))
			badge_str = " " + "".join(parts)

		card.text = "%s%s\n%d ships" % [sq.squadron_name, badge_str, alive_count]

		var is_sel: bool = _sector.selected_squadron_ids.has(sq.squadron_id)
		var active_style: StyleBoxFlat = _style_card_selected if is_sel else _style_card_normal
		card.add_theme_stylebox_override("normal", active_style)
		card.add_theme_stylebox_override("hover", active_style)
		card.add_theme_stylebox_override("pressed", active_style)
		card.add_theme_color_override(
			"font_color",
			Color(0.90, 0.99, 1.0, 1.0) if is_sel else Color(0.68, 0.76, 0.85, 1.0)
		)


func _refresh_order_controls() -> void:
	if _sector == null:
		return

	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	var has_sel: bool = not selected.is_empty()

	stop_button.disabled = not has_sel
	formation_button.disabled = not has_sel
	interval_button.disabled = not has_sel
	composition_button.disabled = not has_sel
	flagship_button.disabled = not has_sel
	wait_button.disabled = not has_sel
	pass_button.disabled = not has_sel

	for btn: Button in [
		nudge_up_button,
		nudge_down_button,
		nudge_port_button,
		nudge_stbd_button,
		rot_port_button,
		rot_stbd_button,
	]:
		btn.disabled = not has_sel

	if not has_sel:
		formation_button.text = "FORMATION\n-"
		interval_button.text = "INTERVAL\n-"
		composition_button.text = "COMPOSITION\n-"
		flagship_button.text = "FLAGSHIP\n-"
		rank_label.text = "R-"
		rank_dec_button.disabled = true
		rank_inc_button.disabled = true
		wait_button.text = "WAIT ON"
		pass_button.text = "AVOID"
		return

	var primary: SquadronAnchor = selected[0]
	var form_names: Array[String] = ["LINE", "COLUMN", "WEDGE", "DISPERSED"]
	var int_names: Array[String] = ["CLOSE", "COMPACT", "STANDARD", "LOOSE", "INDEP"]
	var comp_names: Array[String] = ["CAPITAL", "CRUISER", "DD SCRN", "BALANCED", "CITADEL", "BULWARK"]
	var fs_names: Array[String] = ["FRONT", "CENTER", "REAR"]

	formation_button.text = "FORMATION\n%s" % form_names[int(primary.current_formation)]
	interval_button.text = "INTERVAL\n%s" % int_names[int(primary.current_interval)]
	composition_button.text = "COMPOSITION\n%s" % comp_names[int(primary.current_composition)]
	flagship_button.text = "FLAGSHIP\n%s" % fs_names[int(primary.flagship_position)]

	var dispersed_active: bool = (primary.current_formation == CommandBus.FormationType.DISPERSED)
	rank_dec_button.disabled = dispersed_active
	rank_inc_button.disabled = dispersed_active
	rank_label.text = "RANKS\n--" if dispersed_active else "RANKS\nR%d" % primary.rank_count

	var wait_on_count: int = 0
	for sq: SquadronAnchor in selected:
		if sq.wait_for_stragglers:
			wait_on_count += 1

	if wait_on_count == selected.size():
		wait_button.text = "WAIT ON"
		wait_button.tooltip_text = "Wait for Stragglers: ON (25% floor, Flagship never ignored)"
		wait_button.add_theme_stylebox_override("normal", _style_active_cyan)
		wait_button.add_theme_stylebox_override("hover", _style_active_cyan)
		wait_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		wait_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
	elif wait_on_count == 0:
		wait_button.text = "NO WAIT"
		wait_button.tooltip_text = "Wait for Stragglers: OFF (Squadron/Group ignores stragglers)"
		wait_button.add_theme_stylebox_override("normal", _style_muted_amber)
		wait_button.add_theme_stylebox_override("hover", _style_muted_amber)
		wait_button.add_theme_stylebox_override("pressed", _style_muted_amber)
		wait_button.add_theme_color_override("font_color", Color(1.0, 0.80, 0.35, 1.0))
	else:
		wait_button.text = "WAIT MIX"
		wait_button.tooltip_text = "Mixed Wait-for-Stragglers state across Group (click to set ALL OFF)"
		wait_button.add_theme_stylebox_override("normal", _style_muted_amber)
		wait_button.add_theme_stylebox_override("hover", _style_muted_amber)
		wait_button.add_theme_stylebox_override("pressed", _style_muted_amber)
		wait_button.add_theme_color_override("font_color", Color(1.0, 0.80, 0.35, 1.0))

	if primary.allow_pass_through:
		pass_button.text = "PASS ON"
		pass_button.tooltip_text = "Pass-Through ON: Cut straight through passable obstacles (speed penalized per ObstacleData)"
		pass_button.add_theme_stylebox_override("normal", _style_active_cyan)
		pass_button.add_theme_stylebox_override("hover", _style_active_cyan)
		pass_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		pass_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
	else:
		pass_button.text = "AVOID"
		pass_button.tooltip_text = "Pass-Through OFF: Detour smoothly around obstacles"
		_clear_dynamic_button_override(pass_button)


func _refresh_speed_panel() -> void:
	if _sector == null:
		return

	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	var has_sel: bool = not selected.is_empty()
	speed_dec_button.disabled = not has_sel
	speed_inc_button.disabled = not has_sel
	lock_facing_button.disabled = not has_sel

	if not has_sel:
		speed_label.text = "--%"
		lock_facing_button.text = "LOCK FACING"
		if lock_status_label != null:
			lock_status_label.visible = false
			lock_status_label.text = ""
		return

	var primary: SquadronAnchor = selected[0]
	speed_label.text = "%d%%" % int(round(primary.speed_limit_ratio * 100.0))

	if primary.lock_facing:
		lock_facing_button.text = "LOCK FACING: ON"
		lock_facing_button.add_theme_stylebox_override("normal", _style_active_cyan)
		lock_facing_button.add_theme_stylebox_override("hover", _style_active_cyan)
		lock_facing_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		lock_facing_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
		if lock_status_label != null:
			lock_status_label.visible = true
			var tgt_name: String = primary.get_lock_target_display_name()
			if tgt_name.is_empty():
				lock_status_label.text = "NO TARGET LOCKED"
				lock_status_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.28, 1.0))
			else:
				lock_status_label.text = "TARGET: %s" % tgt_name.to_upper()
				lock_status_label.add_theme_color_override("font_color", Color(0.28, 0.96, 1.0, 1.0))
	else:
		lock_facing_button.text = "LOCK FACING"
		_clear_dynamic_button_override(lock_facing_button)
		if lock_status_label != null:
			lock_status_label.visible = false
			lock_status_label.text = ""


func _refresh_time_controls() -> void:
	if time_pause_button == null:
		return
	var cur: float = SimulationClock.current_time_scale
	var is_p: bool = is_equal_approx(cur, SimulationClock.SPEED_PAUSE)
	var is_1x: bool = is_equal_approx(cur, SimulationClock.SPEED_NORMAL)
	var is_3x: bool = is_equal_approx(cur, SimulationClock.SPEED_FAST)

	_apply_time_btn_style(time_pause_button, is_p, _style_muted_amber, Color(1.0, 0.82, 0.35, 1.0))
	_apply_time_btn_style(time_normal_button, is_1x, _style_active_cyan, Color(0.80, 0.98, 1.0, 1.0))
	_apply_time_btn_style(time_fast_button, is_3x, _style_active_cyan, Color(0.80, 0.98, 1.0, 1.0))


func _apply_time_btn_style(btn: Button, active: bool, active_style: StyleBoxFlat, active_color: Color) -> void:
	if active:
		btn.add_theme_stylebox_override("normal", active_style)
		btn.add_theme_stylebox_override("hover", active_style)
		btn.add_theme_stylebox_override("pressed", active_style)
		btn.add_theme_color_override("font_color", active_color)
	else:
		_clear_dynamic_button_override(btn)


func _clear_dynamic_button_override(btn: Button) -> void:
	btn.remove_theme_stylebox_override("normal")
	btn.remove_theme_stylebox_override("hover")
	btn.remove_theme_stylebox_override("pressed")
	btn.remove_theme_color_override("font_color")


func reset_profile_speed_smoothing() -> void:
	_profile_speed_initialized = false
	_profile_speed_timer = 0.0
	_smoothed_profile_speed_kms = 0.0
	_displayed_profile_speed_kms = 0.0


func update_profile_speed_readout(
	raw_speed_px_s: float,
	delta: float,
	force_immediate: bool = false
) -> String:
	var raw_kms: float = TacticalUnits.px_per_sec_to_km_per_sec(raw_speed_px_s)
	if not _profile_speed_initialized or force_immediate:
		_smoothed_profile_speed_kms = raw_kms
		_displayed_profile_speed_kms = 0.0 if raw_kms < 1.0 else raw_kms
		_profile_speed_initialized = true
		_profile_speed_timer = 0.0
	else:
		var alpha: float = clampf(1.0 - exp(-6.0 * maxf(delta, 0.0)), 0.0, 1.0)
		_smoothed_profile_speed_kms = lerpf(_smoothed_profile_speed_kms, raw_kms, alpha)
		_profile_speed_timer += maxf(delta, 0.0)
		if _profile_speed_timer >= PROFILE_SPEED_UPDATE_INTERVAL:
			_profile_speed_timer = 0.0
			if _smoothed_profile_speed_kms < 1.0:
				_displayed_profile_speed_kms = 0.0
			elif absf(_smoothed_profile_speed_kms - _displayed_profile_speed_kms) >= PROFILE_SPEED_DEADBAND_KMS:
				_displayed_profile_speed_kms = _smoothed_profile_speed_kms

	var formatted: String = "AVG SPEED: %.1f km/s" % _displayed_profile_speed_kms
	if profile_speed_label != null:
		profile_speed_label.text = formatted
	return formatted


func _refresh_unit_profile_panel(delta: float = 0.0, force_speed_sync: bool = false) -> void:
	if unit_profile_panel == null or _sector == null:
		return
	var summary: Dictionary = _sector.get_selected_combat_summary()
	var sel_count: int = int(summary["selected_count"])
	if sel_count <= 0:
		unit_profile_panel.visible = false
		reset_profile_speed_smoothing()
		return

	unit_profile_panel.visible = true
	profile_header_label.text = str(summary["header"])
	profile_header_label.add_theme_color_override("font_color", Color(0.32, 0.94, 1.0, 1.0))
	update_profile_speed_readout(float(summary["avg_speed"]), delta, force_speed_sync)
	if profile_max_cap_label != null:
		var max_cap_kms: float = TacticalUnits.px_per_sec_to_km_per_sec(float(summary["effective_max_speed"]))
		profile_max_cap_label.text = "MAX CAP: %.1f km/s" % max_cap_kms
		profile_max_cap_label.add_theme_color_override("font_color", Color(0.72, 0.88, 0.96, 1.0))

	var counts: Dictionary = summary["ship_counts"]
	var ordered_classes: Array[String] = ["Carrier", "Battleship", "Cruiser", "Destroyer"]
	var lines: Array[String] = []
	for cls_name: String in ordered_classes:
		if counts.has(cls_name) and int(counts[cls_name]) > 0:
			lines.append("%s: %d" % [cls_name, int(counts[cls_name])])
	for cls_key: Variant in counts.keys():
		var k_str: String = str(cls_key)
		if not ordered_classes.has(k_str) and int(counts[cls_key]) > 0:
			lines.append("%s: %d" % [k_str, int(counts[cls_key])])
	profile_roster_label.text = "\n".join(lines) if not lines.is_empty() else "No Ships"


func _on_time_scale_changed(_new_scale: float) -> void:
	_refresh_time_controls()


func _rebuild_config_dropdown() -> void:
	if _sector == null:
		return

	var prev_selected_id: int = -1
	if target_sq_option.selected >= 0 and target_sq_option.selected < target_sq_option.item_count:
		prev_selected_id = target_sq_option.get_item_id(target_sq_option.selected)

	target_sq_option.clear()
	var select_idx: int = 0
	for i: int in range(_sector.squadrons.size()):
		var sq: SquadronAnchor = _sector.squadrons[i]
		target_sq_option.add_item(sq.squadron_name, sq.squadron_id)
		if sq.squadron_id == prev_selected_id:
			select_idx = i

	if target_sq_option.item_count > 0:
		target_sq_option.select(select_idx)
		_sync_roster_spinboxes_for_selected_option()


func _refresh_config_panel_state() -> void:
	if _sector == null:
		return

	var count: int = _sector.squadrons.size()
	sq_count_label.text = "Squadrons: %d / %d" % [count, BattleSector.MAX_SQUADRONS]
	add_sq_button.disabled = count >= BattleSector.MAX_SQUADRONS
	remove_sq_button.disabled = count <= BattleSector.MIN_SQUADRONS

	underpass_scale_slider.set_value_no_signal(_sector.global_underpass_scale)
	underpass_scale_label.text = "%.2fx" % _sector.global_underpass_scale
	straggler_timeout_spin.set_value_no_signal(_sector.global_straggler_timeout)
	same_class_underpass_check.set_pressed_no_signal(_sector.global_allow_same_class_underpass)
	if dummy_patrol_check != null:
		dummy_patrol_check.set_pressed_no_signal(_sector.is_dummy_patrol_enabled())


func _sync_roster_spinboxes_for_selected_option() -> void:
	if _sector == null or target_sq_option.selected < 0:
		return
	var sq_id: int = target_sq_option.get_item_id(target_sq_option.selected)
	var sq: SquadronAnchor = _sector.get_squadron_by_id(sq_id)
	if sq == null:
		return
	var counts: Vector3i = sq.get_class_counts()
	destroyer_spin.set_value_no_signal(counts.x)
	cruiser_spin.set_value_no_signal(counts.y)
	battleship_spin.set_value_no_signal(counts.z)
	if carrier_spin != null:
		carrier_spin.set_value_no_signal(sq.get_carrier_count())


func _apply_template(d_count: int, c_count: int, b_count: int, cv_count: int = 0) -> void:
	destroyer_spin.set_value_no_signal(d_count)
	cruiser_spin.set_value_no_signal(c_count)
	battleship_spin.set_value_no_signal(b_count)
	if carrier_spin != null:
		carrier_spin.set_value_no_signal(cv_count)
	_on_apply_roster_pressed()


func _update_nav_pivots() -> void:
	if nav_bar_panel != null:
		nav_bar_panel.pivot_offset = Vector2(nav_bar_panel.size.x * 0.5, nav_bar_panel.size.y)
	if air_wing_panel != null:
		air_wing_panel.pivot_offset = Vector2(air_wing_panel.size.x * 0.5, air_wing_panel.size.y)
	if arrow_pad_panel != null:
		arrow_pad_panel.pivot_offset = Vector2(arrow_pad_panel.size.x * 0.5, arrow_pad_panel.size.y)
	if speed_panel != null:
		speed_panel.pivot_offset = Vector2(0.0, speed_panel.size.y)
	if unit_profile_panel != null:
		unit_profile_panel.pivot_offset = Vector2(unit_profile_panel.size.x, unit_profile_panel.size.y)


func _enforce_no_focus_recursive(node: Node) -> void:
	if node is BaseButton:
		var b: BaseButton = node as BaseButton
		b.focus_mode = Control.FOCUS_NONE
	for child: Node in node.get_children():
		_enforce_no_focus_recursive(child)


func _on_unit_card_pressed(squadron_id: int) -> void:
	click_unit_card(squadron_id, Input.is_key_pressed(KEY_SHIFT))


func _on_selection_changed(_selected_ids: Array[int]) -> void:
	reset_profile_speed_smoothing()
	refresh_all()


func _on_hotkeys_changed() -> void:
	_refresh_unit_cards()


func _on_squadron_updated(_squadron_id: int) -> void:
	refresh_all()
	_sync_roster_spinboxes_for_selected_option()


func _on_squadron_wings_updated(_squadron_id: int) -> void:
	_refresh_air_wing_controls()


func get_available_air_wings_for_selection() -> Array[StrikeWingUnit]:
	var wings: Array[StrikeWingUnit] = []
	if _sector == null:
		return wings
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		for w: StrikeWingUnit in sq.get_air_wings():
			wings.append(w)
	return wings


func get_selected_air_wings() -> Array[StrikeWingUnit]:
	var available: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	var selected: Array[StrikeWingUnit] = []
	for w: StrikeWingUnit in available:
		if _selected_wing_ids.has(w.get_instance_id()):
			selected.append(w)
	return selected


func select_all_air_wings() -> void:
	var wings: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	_selected_wing_ids.clear()
	for w: StrikeWingUnit in wings:
		_selected_wing_ids.append(w.get_instance_id())
	_refresh_wing_card_styles(wings)
	_sync_wing_selection_visuals(_air_wing_panel_open)
	_refresh_wing_order_buttons()


func click_wing_card(wing_instance_id: int, shift_held: bool = false) -> void:
	if shift_held:
		if _selected_wing_ids.has(wing_instance_id):
			_selected_wing_ids.erase(wing_instance_id)
		else:
			_selected_wing_ids.append(wing_instance_id)
	else:
		_selected_wing_ids = [wing_instance_id]
	var wings: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	_refresh_wing_card_styles(wings)
	_sync_wing_selection_visuals(_air_wing_panel_open)
	_refresh_wing_order_buttons()


func click_wing_order_cap() -> void:
	_armed_wing_order = -1
	var sel: Array[StrikeWingUnit] = get_selected_air_wings()
	if sel.is_empty():
		return
	var ids: Array[int] = _wing_ids_from_list(sel)
	CommandBus.issue_wing_order(ids, StrikeWingUnit.WingOrder.CAP, Vector2.ZERO, null)
	_refresh_air_wing_controls()


func click_wing_order_intercept() -> void:
	var sel: Array[StrikeWingUnit] = get_selected_air_wings()
	if sel.is_empty():
		return
	var lock_tgt: Node2D = _find_selection_lock_target()
	if lock_tgt != null:
		_armed_wing_order = -1
		CommandBus.issue_wing_order(_wing_ids_from_list(sel), StrikeWingUnit.WingOrder.INTERCEPT, lock_tgt.global_position, lock_tgt)
	else:
		_armed_wing_order = (
			-1
			if _armed_wing_order == int(StrikeWingUnit.WingOrder.INTERCEPT)
			else int(StrikeWingUnit.WingOrder.INTERCEPT)
		)
	_refresh_air_wing_controls()


func click_wing_order_strike() -> void:
	var sel: Array[StrikeWingUnit] = get_selected_air_wings()
	if sel.is_empty():
		return
	var lock_tgt: Node2D = _find_selection_lock_target()
	if lock_tgt != null:
		_armed_wing_order = -1
		CommandBus.issue_wing_order(_wing_ids_from_list(sel), StrikeWingUnit.WingOrder.STRIKE, lock_tgt.global_position, lock_tgt)
	else:
		_armed_wing_order = (
			-1
			if _armed_wing_order == int(StrikeWingUnit.WingOrder.STRIKE)
			else int(StrikeWingUnit.WingOrder.STRIKE)
		)
	_refresh_air_wing_controls()


func click_wing_order_recall() -> void:
	_armed_wing_order = -1
	var sel: Array[StrikeWingUnit] = get_selected_air_wings()
	if sel.is_empty():
		return
	CommandBus.issue_wing_order(_wing_ids_from_list(sel), StrikeWingUnit.WingOrder.RECALL, Vector2.ZERO, null)
	_refresh_air_wing_controls()


func _find_selection_lock_target() -> Node2D:
	if _sector == null:
		return null
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		if sq.lock_facing and sq.lock_target != null and is_instance_valid(sq.lock_target):
			return sq.lock_target
	return null


func _wing_ids_from_list(wings: Array[StrikeWingUnit]) -> Array[int]:
	var ids: Array[int] = []
	for w: StrikeWingUnit in wings:
		if is_instance_valid(w):
			ids.append(w.get_instance_id())
	return ids


func _prune_or_default_selected_wings(available: Array[StrikeWingUnit]) -> void:
	var avail_ids: Dictionary = {}
	for w: StrikeWingUnit in available:
		avail_ids[w.get_instance_id()] = true
	var kept: Array[int] = []
	for wid: int in _selected_wing_ids:
		if avail_ids.has(wid):
			kept.append(wid)
	if kept.is_empty():
		for w: StrikeWingUnit in available:
			kept.append(w.get_instance_id())
	_selected_wing_ids = kept


func _refresh_air_wing_controls() -> void:
	if air_wings_button == null:
		return
	var wings: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	if wings.is_empty():
		if _air_wing_panel_open:
			close_air_wing_panel()
		_selected_wing_ids.clear()
		_refresh_air_wing_button_state()
		return

	_refresh_air_wing_button_state()
	if _air_wing_panel_open:
		_prune_or_default_selected_wings(wings)
		_rebuild_wing_cards(wings)
		_sync_wing_selection_visuals(true)
		_refresh_wing_order_buttons()


func _refresh_air_wing_button_state() -> void:
	if air_wings_button == null:
		return
	var wings: Array[StrikeWingUnit] = get_available_air_wings_for_selection()
	var count: int = wings.size()
	air_wings_button.disabled = (count == 0)
	air_wings_button.text = "AIR WINGS\n(%d)" % count if count > 0 else "AIR WINGS"
	if _air_wing_panel_open and count > 0:
		air_wings_button.add_theme_stylebox_override("normal", _style_active_cyan)
		air_wings_button.add_theme_stylebox_override("hover", _style_active_cyan)
		air_wings_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		air_wings_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
	else:
		_clear_dynamic_button_override(air_wings_button)


func _rebuild_wing_cards(wings: Array[StrikeWingUnit]) -> void:
	if wing_cards_row == null:
		return
	for child: Node in wing_cards_row.get_children():
		child.queue_free()
	_wing_card_buttons.clear()

	for w: StrikeWingUnit in wings:
		var wid: int = w.get_instance_id()
		var btn: Button = Button.new()
		btn.name = "WingCard_%d" % wid
		btn.custom_minimum_size = Vector2(118.0, 62.0)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.tooltip_text = "Click to select %s (Shift+Click for multi-select)" % w.wing_name
		btn.text = "%s\n%s | %s" % [w.wing_name, w.get_wing_type_label(), w.get_order_label()]
		btn.pressed.connect(
			func() -> void:
				click_wing_card(wid, Input.is_key_pressed(KEY_SHIFT))
		)
		wing_cards_row.add_child(btn)
		_wing_card_buttons[wid] = btn

	_refresh_wing_card_styles(wings)


func _refresh_wing_card_styles(wings: Array[StrikeWingUnit]) -> void:
	for w: StrikeWingUnit in wings:
		var wid: int = w.get_instance_id()
		if not _wing_card_buttons.has(wid):
			continue
		var btn: Button = _wing_card_buttons[wid] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		btn.text = "%s\n%s | %s" % [w.wing_name, w.get_wing_type_label(), w.get_order_label()]
		var is_sel: bool = _selected_wing_ids.has(wid)
		var st: StyleBoxFlat = _style_card_selected if is_sel else _style_card_normal
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", st)
		btn.add_theme_stylebox_override("pressed", st)
		var txt_col: Color = (
			Color(0.88, 0.99, 1.0, 1.0)
			if is_sel
			else (Color(0.70, 0.90, 0.98, 1.0) if w.wing_type == StrikeWingUnit.WingType.FIGHTER else Color(0.98, 0.82, 0.45, 1.0))
		)
		btn.add_theme_color_override("font_color", txt_col)


func _refresh_wing_order_buttons() -> void:
	if wing_cap_button == null:
		return
	var has_sel: bool = not get_selected_air_wings().is_empty()
	wing_cap_button.disabled = not has_sel
	wing_intercept_button.disabled = not has_sel
	wing_strike_button.disabled = not has_sel
	wing_recall_button.disabled = not has_sel

	if _armed_wing_order == int(StrikeWingUnit.WingOrder.INTERCEPT):
		wing_intercept_button.add_theme_stylebox_override("normal", _style_muted_amber)
		wing_intercept_button.add_theme_stylebox_override("hover", _style_muted_amber)
		wing_intercept_button.add_theme_stylebox_override("pressed", _style_muted_amber)
		wing_intercept_button.add_theme_color_override("font_color", Color(1.0, 0.84, 0.35, 1.0))
	else:
		_clear_dynamic_button_override(wing_intercept_button)

	if _armed_wing_order == int(StrikeWingUnit.WingOrder.STRIKE):
		wing_strike_button.add_theme_stylebox_override("normal", _style_stop_red)
		wing_strike_button.add_theme_stylebox_override("hover", _style_stop_red)
		wing_strike_button.add_theme_stylebox_override("pressed", _style_stop_red)
		wing_strike_button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86, 1.0))
	else:
		_clear_dynamic_button_override(wing_strike_button)


func _sync_wing_selection_visuals(panel_active: bool) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.squadrons:
		if not is_instance_valid(sq):
			continue
		for w: StrikeWingUnit in sq.get_air_wings():
			w.set_selected(panel_active and _selected_wing_ids.has(w.get_instance_id()))


func _on_squadrons_changed() -> void:
	_connect_squadron_signals()
	_rebuild_unit_cards()
	_rebuild_config_dropdown()
	refresh_all()


func _on_config_toggle_pressed() -> void:
	config_panel.visible = not config_panel.visible
	config_toggle_button.text = "Config [^]" if config_panel.visible else "Config [v]"


func _on_fleet_setup_popup_pressed() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.open_fleet_setup_popup(false)


func _on_reset_default_pressed() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.reset_to_default_squadrons()


func _on_add_sq_pressed() -> void:
	if _sector != null:
		_sector.add_sandbox_squadron(6, 0, 0)


func _on_remove_sq_pressed() -> void:
	if _sector != null:
		_sector.remove_sandbox_squadron()


func _on_target_sq_selected(_index: int) -> void:
	_sync_roster_spinboxes_for_selected_option()


func _on_apply_roster_pressed() -> void:
	if _sector == null or target_sq_option.selected < 0:
		return
	var sq_id: int = target_sq_option.get_item_id(target_sq_option.selected)
	_sector.apply_squadron_roster(
		sq_id,
		int(destroyer_spin.value),
		int(cruiser_spin.value),
		int(battleship_spin.value),
		int(carrier_spin.value) if carrier_spin != null else 0
	)


func _on_underpass_scale_changed(value: float) -> void:
	underpass_scale_label.text = "%.2fx" % value
	if _sector != null:
		_sector.set_global_underpass_scale(value)


func _on_straggler_timeout_changed(value: float) -> void:
	if _sector != null:
		_sector.set_global_straggler_timeout(value)


func _on_same_class_underpass_toggled(toggled_on: bool) -> void:
	if _sector != null:
		_sector.set_global_same_class_underpass(toggled_on)


func _on_dummy_patrol_toggled(toggled_on: bool) -> void:
	if _sector != null:
		_sector.set_dummy_patrol_enabled(toggled_on)


func _build_styles() -> void:
	# Dynamic highlight state overrides only; base PanelContainer/Button/Label/Input styles
	# come directly from res://assets/themes/tactical_ui_theme.tres for Theme Editor customization.
	_style_card_normal = StyleBoxFlat.new()
	_style_card_normal.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	_style_card_normal.border_color = Color(0.24, 0.34, 0.46, 0.85)
	_style_card_normal.set_border_width_all(2)
	_style_card_normal.set_corner_radius_all(4)

	_style_card_selected = StyleBoxFlat.new()
	_style_card_selected.bg_color = Color(0.08, 0.22, 0.32, 0.98)
	_style_card_selected.border_color = Color(0.0, 0.94, 1.0, 1.0)
	_style_card_selected.set_border_width_all(3)
	_style_card_selected.set_corner_radius_all(4)

	_style_active_cyan = StyleBoxFlat.new()
	_style_active_cyan.bg_color = Color(0.06, 0.24, 0.32, 0.96)
	_style_active_cyan.border_color = Color(0.0, 0.92, 1.0, 1.0)
	_style_active_cyan.set_border_width_all(2)
	_style_active_cyan.set_corner_radius_all(4)

	_style_muted_amber = StyleBoxFlat.new()
	_style_muted_amber.bg_color = Color(0.24, 0.17, 0.08, 0.94)
	_style_muted_amber.border_color = Color(0.95, 0.68, 0.22, 0.92)
	_style_muted_amber.set_border_width_all(2)
	_style_muted_amber.set_corner_radius_all(4)

	_style_stop_red = StyleBoxFlat.new()
	_style_stop_red.bg_color = Color(0.30, 0.10, 0.12, 0.96)
	_style_stop_red.border_color = Color(0.95, 0.35, 0.35, 0.95)
	_style_stop_red.set_border_width_all(2)
	_style_stop_red.set_corner_radius_all(4)


func _apply_panel_and_button_styles() -> void:
	# Base panel and button visuals inherit from tactical_ui_theme.tres.
	# Apply only the semantic Red accent for STOP.
	stop_button.add_theme_stylebox_override("normal", _style_stop_red)
	stop_button.add_theme_stylebox_override("hover", _style_stop_red)
	stop_button.add_theme_stylebox_override("pressed", _style_stop_red)
	stop_button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86, 1.0))
```

---

## `scenes/ui/TacticalMinimap.gd`

```gdscript
class_name TacticalMinimap
extends Control

## Top-Right Tactical Radar Minimap for Millennial Sin: Battlefleet.
## - Maps BattleSector.grid_extent (-extent .. +extent) cleanly to minimap space.
## - Draws CameraRig viewport rect, SectorObstacles, DummyTarget, Friendly Squadrons
##   (rotated chevron + selection ring + gold Flagship pip), and airborne StrikeWingUnits.
## - Supports Left-Click/Drag camera panning and Right-Click tactical move/wing orders.
## - Includes future M2-M4 iconography helpers (Enemy diamond, Convoy hexagon, HQ star).

const BASE_SIZE: float = 220.0
const MAGNIFIED_SIZE: float = 330.0
const PAD_PX: float = 6.0

var _sector: BattleSector = null
var _hud: TacticalHUD = null
var _is_left_dragging: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true


func setup(sector: BattleSector, hud: TacticalHUD) -> void:
	_sector = sector
	_hud = hud
	queue_redraw()


func _process(_delta: float) -> void:
	if visible and _sector != null:
		queue_redraw()


func get_map_extent() -> float:
	if _sector != null and _sector.grid_extent > 100.0:
		return _sector.grid_extent
	return TacticalUnits.TEST_MAP_EXTENT_PX


func world_to_minimap(world_pos: Vector2) -> Vector2:
	var extent: float = get_map_extent()
	var usable: Vector2 = Vector2(maxf(size.x - PAD_PX * 2.0, 1.0), maxf(size.y - PAD_PX * 2.0, 1.0))
	var nx: float = clampf((world_pos.x + extent) / (extent * 2.0), 0.0, 1.0)
	var ny: float = clampf((world_pos.y + extent) / (extent * 2.0), 0.0, 1.0)
	return Vector2(PAD_PX + nx * usable.x, PAD_PX + ny * usable.y)


func minimap_to_world(local_pos: Vector2) -> Vector2:
	var extent: float = get_map_extent()
	var usable: Vector2 = Vector2(maxf(size.x - PAD_PX * 2.0, 1.0), maxf(size.y - PAD_PX * 2.0, 1.0))
	var nx: float = clampf((local_pos.x - PAD_PX) / usable.x, 0.0, 1.0)
	var ny: float = clampf((local_pos.y - PAD_PX) / usable.y, 0.0, 1.0)
	return Vector2((nx * 2.0 - 1.0) * extent, (ny * 2.0 - 1.0) * extent)


func click_minimap_left(local_pos: Vector2) -> Vector2:
	var world_pos: Vector2 = minimap_to_world(local_pos)
	if _sector != null and _sector.camera_rig != null:
		_sector.camera_rig.focus_world_position(world_pos)
	queue_redraw()
	return world_pos


func click_minimap_right(local_pos: Vector2, shift_held: bool = false) -> Vector2:
	var world_pos: Vector2 = minimap_to_world(local_pos)
	if _sector != null:
		if _hud != null and _hud.is_air_wing_panel_open() and not _hud.get_selected_air_wings().is_empty():
			_sector.handle_wing_right_click_order(world_pos)
		else:
			_sector.handle_right_click_order(world_pos, world_pos, shift_held)
	queue_redraw()
	return world_pos


func _gui_input(event: InputEvent) -> void:
	if _sector == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_left_dragging = true
				click_minimap_left(mb.position)
			else:
				_is_left_dragging = false
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				click_minimap_right(mb.position, mb.shift_pressed)
			accept_event()
	elif event is InputEventMouseMotion:
		if _is_left_dragging:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			click_minimap_left(mm.position)
			accept_event()


func _draw() -> void:
	# 1. Radar background & tactical grid crosshairs.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.06, 0.10, 0.94), true)
	var mid: Vector2 = size * 0.5
	var grid_col: Color = Color(0.14, 0.24, 0.34, 0.38)
	draw_line(Vector2(mid.x, PAD_PX), Vector2(mid.x, size.y - PAD_PX), grid_col, 1.0)
	draw_line(Vector2(PAD_PX, mid.y), Vector2(size.x - PAD_PX, mid.y), grid_col, 1.0)
	for frac: float in [0.25, 0.75]:
		var gx: float = PAD_PX + (size.x - PAD_PX * 2.0) * frac
		var gy: float = PAD_PX + (size.y - PAD_PX * 2.0) * frac
		draw_line(Vector2(gx, PAD_PX), Vector2(gx, size.y - PAD_PX), Color(0.12, 0.20, 0.28, 0.22), 1.0)
		draw_line(Vector2(PAD_PX, gy), Vector2(size.x - PAD_PX, gy), Color(0.12, 0.20, 0.28, 0.22), 1.0)

	if _sector == null or not is_instance_valid(_sector) or not _sector.is_inside_tree():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.44, 0.58, 0.85), false, 1.5)
		return

	# 2. SectorObstacles (muted dark-slate silhouettes).
	for node: Node in _sector.get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs):
			continue
		if obs.shape_polygon != null and obs.shape_polygon.polygon.size() >= 3:
			var mapped: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in obs.shape_polygon.polygon:
				mapped.append(world_to_minimap(obs.to_global(pt)))
			draw_colored_polygon(mapped, Color(0.24, 0.32, 0.42, 0.72))
			var outline: PackedVector2Array = PackedVector2Array(mapped)
			outline.append(mapped[0])
			draw_polyline(outline, Color(0.45, 0.60, 0.74, 0.80), 1.0, true)
		else:
			var c: Vector2 = world_to_minimap(obs.global_position)
			draw_circle(c, 4.5, Color(0.28, 0.36, 0.46, 0.78))

	# 3. DummyTarget (hollow amber circle).
	for dt: DummyTarget in _sector.get_dummy_targets():
		var dt_pos: Vector2 = world_to_minimap(dt.global_position)
		draw_arc(dt_pos, 4.5, 0.0, TAU, 16, Color(1.0, 0.78, 0.24, 0.94), 1.5, true)

	# 4. Friendly Squadrons (cyan directional chevron, selection ring, gold Flagship pip) & Airborne Wings.
	for sq: SquadronAnchor in _sector.squadrons:
		if not is_instance_valid(sq):
			continue
		var is_sel: bool = _sector.selected_squadron_ids.has(sq.squadron_id)
		var sq_pt: Vector2 = world_to_minimap(sq.global_position)
		var fwd: Vector2 = Vector2.RIGHT.rotated(sq.rotation)
		var stbd: Vector2 = Vector2(-fwd.y, fwd.x)

		var chev_col: Color = Color(0.16, 0.96, 1.0, 1.0) if is_sel else Color(0.18, 0.74, 0.88, 0.88)
		var tip: Vector2 = sq_pt + fwd * 6.5
		var wing_l: Vector2 = sq_pt - fwd * 4.5 - stbd * 4.5
		var wing_r: Vector2 = sq_pt - fwd * 4.5 + stbd * 4.5
		draw_colored_polygon(PackedVector2Array([tip, wing_r, sq_pt - fwd * 2.0, wing_l]), chev_col)

		if is_sel:
			draw_arc(sq_pt, 8.5, 0.0, TAU, 18, Color(0.42, 0.98, 1.0, 0.92), 1.4, true)

		if sq.flagship != null and is_instance_valid(sq.flagship):
			var fs_pt: Vector2 = world_to_minimap(sq.flagship.global_position)
			draw_circle(fs_pt, 2.2, Color(1.0, 0.84, 0.20, 0.98))

		# Airborne Wings (fast-moving V-ticks).
		for w: StrikeWingUnit in sq.get_air_wings():
			if not w.visible:
				continue
			var wp: Vector2 = world_to_minimap(w.global_position)
			var wf: Vector2 = Vector2.RIGHT.rotated(w.global_rotation)
			var ws: Vector2 = Vector2(-wf.y, wf.x)
			var w_col: Color = (
				Color(0.55, 0.98, 1.0, 0.96)
				if w.wing_type == StrikeWingUnit.WingType.FIGHTER
				else Color(1.0, 0.68, 0.24, 0.96)
			)
			draw_line(wp + wf * 3.2, wp - wf * 2.4 + ws * 2.6, w_col, 1.3, true)
			draw_line(wp + wf * 3.2, wp - wf * 2.4 - ws * 2.6, w_col, 1.3, true)

	# 5. Live CameraRig viewport rectangle.
	if _sector.camera_rig != null and is_instance_valid(_sector.camera_rig):
		var cam: CameraRig = _sector.camera_rig
		var vp_size: Vector2 = get_viewport_rect().size
		if vp_size.x > 10.0 and vp_size.y > 10.0:
			var safe_zoom: Vector2 = Vector2(maxf(cam.zoom.x, 0.05), maxf(cam.zoom.y, 0.05))
			var half_world: Vector2 = (vp_size / safe_zoom) * 0.5
			var tl: Vector2 = world_to_minimap(cam.global_position - half_world)
			var br: Vector2 = world_to_minimap(cam.global_position + half_world)
			draw_rect(Rect2(tl, br - tl), Color(0.82, 0.96, 1.0, 0.82), false, 1.3)

	# Outer radar frame.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.44, 0.58, 0.90), false, 1.5)


## Future M2-M4 Iconography Helpers (Enemy crimson diamond, Convoy green hexagon, HQ gold star).
func draw_enemy_icon(world_pos: Vector2, col: Color = Color(0.95, 0.22, 0.24, 0.95)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var r: float = 5.0
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0.0, -r),
		c + Vector2(r, 0.0),
		c + Vector2(0.0, r),
		c + Vector2(-r, 0.0),
	]), col)


func draw_convoy_icon(world_pos: Vector2, col: Color = Color(0.30, 0.92, 0.45, 0.95)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(6):
		var a: float = float(i) * TAU / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * 5.0)
	draw_colored_polygon(pts, col)


func draw_hq_icon(world_pos: Vector2, col: Color = Color(1.0, 0.84, 0.20, 0.98)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(10):
		var a: float = float(i) * TAU / 10.0 - PI * 0.5
		var rad: float = 6.5 if (i % 2 == 0) else 2.8
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	draw_colored_polygon(pts, col)
```

---

## `scenes/units/GroupAnchor.gd`

```gdscript
class_name GroupAnchor
extends Node2D

## Cohesive Group Formation controller for 2+ selected Squadrons.
## - Zero-jump continuity on frame 0: starts strictly at the live arithmetic centroid of
##   member Squadrons and blends each Squadron smoothly from its exact current offset into
##   its target Port-to-Starboard lateral slot during transit (eliminates -Y jump & stalling).
## - Strict Port/Starboard ID Rule (Option A): higher squadron_id is ALWAYS placed on the
##   Port (left, -Y when facing +X) flank and lower squadron_id on the Starboard (+Y) flank,
##   strictly centered around 0.0 (weighted arithmetic midpoint == 0.0 -> zero cumulative drift).
##
## Future Hooks:
## - Instant 180-deg Flip / Retreat doctrine can opt into side-preserving flip ordering.
## - Ctrl+1..0 Group Merge into a unified mega-squadron can reuse this controller's member list.

@export var group_arrival_radius: float = 180.0

var member_squadrons: Array[SquadronAnchor] = []
var _start_local_offsets: Array[Vector2] = []
var _target_local_offsets: Array[Vector2] = []
var _offset_blend: float = 1.0

var is_unified_formation: bool = false
var unified_formation_type: CommandBus.FormationType = CommandBus.FormationType.LINE
var _unified_ship_offsets: Dictionary = {} # int ship_instance_id -> Vector2 local offset relative to GroupAnchor

var _is_moving: bool = false
var _is_wheeling_in_place: bool = false
var _order_target_pos: Vector2 = Vector2.ZERO
var _order_target_facing: float = 0.0
var _group_speed: float = 0.0
var _is_reversing_locked: bool = false
var _locked_group_facing: float = 0.0
var _group_lock_target: Node2D = null
var _group_padding: float = 135.0
var _active_preserve_layout: bool = false
var _waypoint_queue: Array[Dictionary] = []

var _path_points: Array[Vector2] = []
var _path_cum_lengths: Array[float] = []
var _path_total_length: float = 0.0
var _path_distance: float = 0.0


func is_active() -> bool:
	return not member_squadrons.is_empty() and (is_unified_formation or _is_moving or _is_wheeling_in_place or not _waypoint_queue.is_empty())


func is_group_waiting_for_stragglers() -> bool:
	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq) and sq.wait_for_stragglers:
			return true
	return false


func get_queued_waypoints() -> Array[Dictionary]:
	return _waypoint_queue


func matches_members(squadrons_list: Array[SquadronAnchor]) -> bool:
	if squadrons_list.size() != member_squadrons.size():
		return false
	for sq: SquadronAnchor in squadrons_list:
		if not member_squadrons.has(sq):
			return false
	return true


func get_active_path_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in _path_points:
		out.append(pt)
	return out


func get_order_target_pos() -> Vector2:
	if not _waypoint_queue.is_empty():
		return _waypoint_queue[_waypoint_queue.size() - 1]["pos"] as Vector2
	return _order_target_pos


func get_order_target_facing() -> float:
	if not _waypoint_queue.is_empty():
		return float(_waypoint_queue[_waypoint_queue.size() - 1]["facing"])
	return _order_target_facing


func detach_squadron(sq: SquadronAnchor) -> void:
	var idx: int = member_squadrons.find(sq)
	if idx == -1:
		return
	sq.set_unified_group_slots_active(false)
	sq.set_group_controlled(false)
	member_squadrons.remove_at(idx)
	if idx < _start_local_offsets.size():
		_start_local_offsets.remove_at(idx)
	if idx < _target_local_offsets.size():
		_target_local_offsets.remove_at(idx)
	if is_unified_formation:
		if member_squadrons.size() < 2:
			clear_group()
		else:
			_rebuild_unified_formation_slots()
	elif member_squadrons.is_empty():
		_is_moving = false
		_is_wheeling_in_place = false


func clear_group() -> void:
	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq):
			sq.set_unified_group_slots_active(false)
			sq.set_group_controlled(false)
	member_squadrons.clear()
	_start_local_offsets.clear()
	_target_local_offsets.clear()
	is_unified_formation = false
	_unified_ship_offsets.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_group_speed = 0.0
	_group_lock_target = null
	_active_preserve_layout = false
	_waypoint_queue.clear()


## Pools ALL alive Ships across bound member Squadrons into ONE seamless unified mega-formation
## (Line (GROUP), Column (GROUP), Wedge (GROUP), or Dispersed (GROUP)).
func start_unified_formation(
	squadrons_list: Array[SquadronAnchor],
	formation: CommandBus.FormationType
) -> void:
	if squadrons_list.size() < 2:
		return

	var preserve_members: bool = matches_members(squadrons_list) and is_unified_formation
	if not preserve_members:
		clear_group()
		for sq: SquadronAnchor in squadrons_list:
			if is_instance_valid(sq):
				member_squadrons.append(sq)

		var centroid: Vector2 = Vector2.ZERO
		var heading_sum: Vector2 = Vector2.ZERO
		for sq: SquadronAnchor in member_squadrons:
			centroid += sq.global_position
			heading_sum += Vector2.RIGHT.rotated(sq.rotation)
		centroid /= float(member_squadrons.size())
		var avg_facing: float = (
			heading_sum.angle()
			if heading_sum.length_squared() > 0.01
			else member_squadrons[0].rotation
		)
		global_position = centroid
		rotation = wrapf(avg_facing, -PI, PI)
		_order_target_pos = global_position
		_order_target_facing = rotation
		_start_local_offsets.clear()
		_target_local_offsets.clear()
		for sq: SquadronAnchor in member_squadrons:
			var loc: Vector2 = (sq.global_position - global_position).rotated(-rotation)
			_start_local_offsets.append(loc)
			_target_local_offsets.append(loc)
		_offset_blend = 1.0

	is_unified_formation = true
	unified_formation_type = formation
	for sq: SquadronAnchor in member_squadrons:
		sq.set_group_controlled(true)
		sq.set_unified_group_slots_active(true)
		sq.current_formation = formation
		sq.state_changed.emit(sq.squadron_id)

	_rebuild_unified_formation_slots()
	_drive_unified_members(Vector2.ZERO, 0.0)


func _rebuild_unified_formation_slots() -> void:
	_unified_ship_offsets.clear()
	if member_squadrons.is_empty():
		return

	var pooled_ships: Array[ShipUnit] = []
	var max_avoid: float = 54.0
	var max_hull: float = 20.0
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				pooled_ships.append(ship)
				if ship.ship_data != null:
					max_avoid = maxf(max_avoid, ship.ship_data.avoidance_radius)
					max_hull = maxf(max_hull, ship.ship_data.hull_radius)

	if pooled_ships.is_empty():
		return

	var ref_sq: SquadronAnchor = member_squadrons[0]
	var total_n: int = pooled_ships.size()
	var unified_ranks: int = clampi(ref_sq.rank_count, 1, total_n)
	if total_n > 12 and unified_ranks == 1 and unified_formation_type != CommandBus.FormationType.DISPERSED:
		unified_ranks = 2

	# Compute one unified formation geometry scaled to the largest ship across the entire Group.
	var base_close: float = maxf(max_avoid * 1.15, max_hull * 2.6 + 18.0)
	var mult: float = ref_sq.get_interval_multiplier(ref_sq.current_interval)
	var spacing: float = maxf(base_close * mult, ref_sq.get_interval_spacing(ref_sq.current_interval))
	var offsets: Array[Vector2] = _compute_unified_offsets(total_n, unified_formation_type, unified_ranks, spacing, max_avoid)

	# Assign each pooled ship cleanly to its nearest available slot (minimizing crossing paths).
	var used_slots: Array[bool] = []
	used_slots.resize(offsets.size())
	used_slots.fill(false)

	var assigned_slot: Array[int] = []
	assigned_slot.resize(total_n)
	assigned_slot.fill(0)

	# Greedy nearest assignment in local Group frame.
	for i: int in range(total_n):
		var ship_local: Vector2 = (pooled_ships[i].global_position - global_position).rotated(-rotation)
		var best_j: int = -1
		var best_d2: float = INF
		for j: int in range(offsets.size()):
			if used_slots[j]:
				continue
			var d2: float = ship_local.distance_squared_to(offsets[j])
			if d2 < best_d2:
				best_d2 = d2
				best_j = j
		if best_j == -1:
			best_j = mini(i, offsets.size() - 1)
		used_slots[best_j] = true
		assigned_slot[i] = best_j

	# 2-opt swap refinement to guarantee zero crossing paths across the mega-formation.
	var local_positions: Array[Vector2] = []
	for ship: ShipUnit in pooled_ships:
		local_positions.append((ship.global_position - global_position).rotated(-rotation))
	for _pass: int in range(4):
		var improved: bool = false
		for i: int in range(total_n):
			for j: int in range(i + 1, total_n):
				var si: int = assigned_slot[i]
				var sj: int = assigned_slot[j]
				var cur_cost: float = local_positions[i].distance_squared_to(offsets[si]) + local_positions[j].distance_squared_to(offsets[sj])
				var swap_cost: float = local_positions[i].distance_squared_to(offsets[sj]) + local_positions[j].distance_squared_to(offsets[si])
				if swap_cost + 1.0 < cur_cost:
					assigned_slot[i] = sj
					assigned_slot[j] = si
					improved = true
		if not improved:
			break

	for i: int in range(total_n):
		_unified_ship_offsets[pooled_ships[i].get_instance_id()] = offsets[assigned_slot[i]]


static func _compute_unified_offsets(
	count: int,
	formation: CommandBus.FormationType,
	ranks: int,
	spacing: float,
	max_avoid: float
) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	if count <= 0:
		return offsets
	var safe_ranks: int = clampi(ranks, 1, count)

	match formation:
		CommandBus.FormationType.LINE:
			var base_per_rank: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var center_r: float = float(safe_ranks - 1) * 0.5
			for r: int in range(safe_ranks):
				var cols: int = base_per_rank + (1 if r < rem else 0)
				var x_pos: float = (center_r - float(r)) * spacing
				var center_c: float = float(cols - 1) * 0.5
				for c: int in range(cols):
					offsets.append(Vector2(x_pos, (float(c) - center_c) * spacing))

		CommandBus.FormationType.COLUMN:
			var base_per_col: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var center_c: float = float(safe_ranks - 1) * 0.5
			for col: int in range(safe_ranks):
				var rows: int = base_per_col + (1 if col < rem else 0)
				var y_pos: float = (float(col) - center_c) * spacing
				var center_r: float = float(rows - 1) * 0.5
				for r: int in range(rows):
					offsets.append(Vector2((center_r - float(r)) * spacing, y_pos))

		CommandBus.FormationType.WEDGE:
			var raw: Array[Vector2] = []
			var base_per_layer: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var wing_x: float = spacing * 0.75
			var wing_y: float = spacing * 0.85
			var layer_x: float = spacing * 1.25
			var sum_x: float = 0.0
			for layer: int in range(safe_ranks):
				var layer_ships: int = base_per_layer + (1 if layer < rem else 0)
				var front_x: float = -float(layer) * layer_x
				if layer_ships % 2 == 1:
					raw.append(Vector2(front_x, 0.0))
					sum_x += front_x
					var pairs: int = floori(float(layer_ships - 1) * 0.5)
					for k: int in range(1, pairs + 1):
						var px: float = front_x - float(k) * wing_x
						var py: float = float(k) * wing_y
						raw.append(Vector2(px, py))
						raw.append(Vector2(px, -py))
						sum_x += px * 2.0
				else:
					var pairs: int = floori(float(layer_ships) * 0.5)
					for k: int in range(pairs):
						var sf: float = float(k) + 0.5
						var px: float = front_x - sf * wing_x
						var py: float = sf * wing_y
						raw.append(Vector2(px, py))
						raw.append(Vector2(px, -py))
						sum_x += px * 2.0
			var mean_x: float = sum_x / float(count)
			for v: Vector2 in raw:
				offsets.append(Vector2(v.x - mean_x, v.y))

		CommandBus.FormationType.DISPERSED:
			var min_sep: float = maxf(max_avoid * 1.38, spacing * 0.95)
			var golden: float = 2.39996323
			for i: int in range(count):
				if i == 0:
					offsets.append(Vector2.ZERO)
				else:
					var r: float = min_sep * 0.72 * sqrt(float(i))
					var theta: float = float(i) * golden
					offsets.append(Vector2(cos(theta), sin(theta)) * r)
			for _it: int in range(20):
				for i: int in range(count):
					for j: int in range(i + 1, count):
						var diff: Vector2 = offsets[j] - offsets[i]
						var d: float = diff.length()
						if d < min_sep:
							var dir: Vector2 = diff / d if d > 0.001 else Vector2.RIGHT.rotated(float(i + j))
							var push: float = (min_sep - d) * 0.52
							offsets[i] -= dir * push
							offsets[j] += dir * push
	return offsets


func get_unified_preview_ghosts(dest_pos: Vector2, dest_facing: float) -> Array[Dictionary]:
	var ghosts: Array[Dictionary] = []
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var sid: int = ship.get_instance_id()
			if not _unified_ship_offsets.has(sid):
				continue
			var loc: Vector2 = _unified_ship_offsets[sid] as Vector2
			var v_scale: float = ship.ship_data.visual_scale if ship.ship_data != null else 1.0
			ghosts.append({
				"pos": dest_pos + loc.rotated(dest_facing),
				"facing": dest_facing,
				"scale": v_scale,
				"is_flagship": ship.is_flagship,
			})
	return ghosts


func nudge_unified_group(world_delta: Vector2) -> void:
	if not is_unified_formation:
		return
	global_position += world_delta
	_order_target_pos = global_position
	_is_moving = false
	_is_wheeling_in_place = false
	_drive_unified_members(Vector2.ZERO, 0.0)


func rotate_unified_group(angle_delta_rad: float) -> void:
	if not is_unified_formation:
		return
	rotation = wrapf(rotation + angle_delta_rad, -PI, PI)
	_order_target_facing = rotation
	_is_moving = false
	_is_wheeling_in_place = false
	_drive_unified_members(Vector2.ZERO, 0.0)


func _drive_unified_members(lin_vel: Vector2, omega: float) -> void:
	var moving_flag: bool = _is_moving or _is_wheeling_in_place
	var ship_slots: Dictionary = {}
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var sid: int = ship.get_instance_id()
			if not _unified_ship_offsets.has(sid):
				continue
			var loc: Vector2 = _unified_ship_offsets[sid] as Vector2
			var world_off: Vector2 = loc.rotated(rotation)
			var w_pos: Vector2 = global_position + world_off
			var tang_vel: Vector2 = Vector2(-world_off.y, world_off.x) * omega
			ship_slots[sid] = {
				"pos": w_pos,
				"vel": lin_vel + tang_vel,
			}

	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq):
			sq.drive_unified_group_ships(ship_slots, rotation, lin_vel, moving_flag)


## Computes strict Port/Starboard lateral Group layout (Option A):
## Higher squadron_id is ALWAYS on Port (-Y in +X bow frame), lower squadron_id on Starboard (+Y).
## Offsets are strictly centered around 0.0 (arithmetic mean == 0.0) so repeated Group orders
## have zero cumulative drift and the Group midpoint matches the exact target click position.
static func compute_port_starboard_group_layout(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float
) -> Dictionary:
	var count: int = squadrons_list.size()
	var result: Dictionary = {
		"local_offsets": {},
		"world_targets": {},
		"ordered_squadrons": [],
	}
	if count == 0:
		return result

	# Sort strictly by squadron_id DESCENDING: highest ID -> Port (-Y), lowest ID -> Starboard (+Y).
	var ordered: Array[SquadronAnchor] = squadrons_list.duplicate()
	ordered.sort_custom(
		func(a: SquadronAnchor, b: SquadronAnchor) -> bool:
			return a.squadron_id > b.squadron_id
	)

	var raw_y: Array[float] = []
	var cursor: float = 0.0
	var sum_y: float = 0.0
	for k: int in range(count):
		var w: float = ordered[k].get_formation_width()
		var center_y: float = cursor + w * 0.5
		raw_y.append(center_y)
		sum_y += center_y
		cursor += w + padding

	# Strict symmetric centering around 0.0 (exact arithmetic midpoint == 0.0).
	var mean_y: float = sum_y / float(count)
	var forward_dir: Vector2 = Vector2.RIGHT.rotated(target_facing)
	var perp_starboard: Vector2 = Vector2(-forward_dir.y, forward_dir.x)

	var local_map: Dictionary = {}
	var world_map: Dictionary = {}
	for k: int in range(count):
		var sq: SquadronAnchor = ordered[k]
		var centered_y: float = raw_y[k] - mean_y
		var local_off: Vector2 = Vector2(0.0, centered_y)
		var raw_world: Vector2 = target_pos + perp_starboard * centered_y
		var safe_world: Vector2 = sq.clamp_point_outside_obstacles(raw_world)
		local_map[sq.squadron_id] = local_off
		world_map[sq.squadron_id] = safe_world

	result["local_offsets"] = local_map
	result["world_targets"] = world_map
	result["ordered_squadrons"] = ordered
	return result


## Backward-compatible alias used by BattleSector preview and tests.
static func compute_optimal_group_layout(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float
) -> Dictionary:
	return compute_port_starboard_group_layout(squadrons_list, target_pos, target_facing, padding)


func start_group_move(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float,
	preserve_layout: bool = false
) -> void:
	var keep_unified: bool = is_unified_formation and matches_members(squadrons_list)
	var saved_unified_type: CommandBus.FormationType = unified_formation_type
	var saved_unified_offsets: Dictionary = _unified_ship_offsets.duplicate()
	clear_group()
	if squadrons_list.is_empty():
		return
	if keep_unified:
		is_unified_formation = true
		unified_formation_type = saved_unified_type
		_unified_ship_offsets = saved_unified_offsets

	var clean_facing: float = wrapf(target_facing, -PI, PI)
	_group_padding = padding
	_active_preserve_layout = preserve_layout

	# 1. Compute exact live arithmetic centroid & average facing of participating Squadrons.
	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var all_lock_facing: bool = true
	var shared_lock_target: Node2D = null
	for sq: SquadronAnchor in squadrons_list:
		member_squadrons.append(sq)
		centroid += sq.global_position
		heading_sum += Vector2.RIGHT.rotated(sq.rotation)
		if not sq.lock_facing:
			all_lock_facing = false
		if shared_lock_target == null and sq.lock_target != null and is_instance_valid(sq.lock_target):
			shared_lock_target = sq.lock_target

	centroid /= float(member_squadrons.size())
	var start_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else member_squadrons[0].rotation
	)

	_is_reversing_locked = all_lock_facing
	_group_lock_target = shared_lock_target if _is_reversing_locked else null

	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var start_to_tgt: Vector2 = _group_lock_target.global_position - centroid
			_locked_group_facing = start_to_tgt.angle() if start_to_tgt.length_squared() > 1.0 else start_facing
			var dest_to_tgt: Vector2 = _group_lock_target.global_position - target_pos
			clean_facing = dest_to_tgt.angle() if dest_to_tgt.length_squared() > 1.0 else _locked_group_facing
		else:
			_locked_group_facing = member_squadrons[0].locked_facing_angle
			clean_facing = _locked_group_facing
		start_facing = _locked_group_facing

	var layout: Dictionary = compute_port_starboard_group_layout(
		squadrons_list,
		target_pos,
		clean_facing,
		padding
	)
	var local_map: Dictionary = layout["local_offsets"]

	global_position = centroid
	rotation = wrapf(start_facing, -PI, PI)
	_order_target_pos = target_pos
	_order_target_facing = clean_facing
	if not _is_reversing_locked:
		_locked_group_facing = rotation

	# 2. Zero-Jump Continuity: capture each Squadron's EXACT current world offset at frame 0!
	# Blending _start_local_offsets -> _target_local_offsets smoothly guarantees 0.0 px frame-0 jump.
	# When preserve_layout == true (Alt+Left-Drag Pure Translation), keep exact relative offsets!
	_start_local_offsets.clear()
	_target_local_offsets.clear()
	var preserved_world_targets: Dictionary = {}
	for sq: SquadronAnchor in member_squadrons:
		var exact_start_local: Vector2 = (sq.global_position - centroid).rotated(-rotation)
		_start_local_offsets.append(exact_start_local)
		if preserve_layout:
			_target_local_offsets.append(exact_start_local)
			preserved_world_targets[sq.squadron_id] = sq.clamp_point_outside_obstacles(
				target_pos + exact_start_local.rotated(clean_facing)
			)
		else:
			_target_local_offsets.append(local_map[sq.squadron_id] as Vector2)

	var final_world_targets: Dictionary = preserved_world_targets if preserve_layout else layout["world_targets"]
	_offset_blend = 1.0 if preserve_layout else 0.0

	for sq: SquadronAnchor in member_squadrons:
		sq.set_group_controlled(true)
		sq.set_unified_group_slots_active(is_unified_formation)
		sq.prepare_for_group_move()

	var dist: float = centroid.distance_to(target_pos)
	if dist < 8.0:
		_path_points = [centroid, target_pos]
		_path_cum_lengths = [0.0, dist]
		_path_total_length = maxf(dist, 0.001)
		_path_distance = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and (absf(angle_difference(rotation, clean_facing)) > 0.01 or _max_offset_delta() > 2.0)
		)
		# Do NOT teleport members on frame 0; only update their target facing/order metadata.
		_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)
		return

	var path_start_facing: float = (target_pos - centroid).angle() if _is_reversing_locked else rotation
	var path_end_facing: float = (target_pos - centroid).angle() if _is_reversing_locked else clean_facing
	_build_shared_bezier_path(centroid, path_start_facing, target_pos, path_end_facing)
	_is_moving = true
	_is_wheeling_in_place = false
	_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)


func enqueue_group_waypoint(
	target_pos: Vector2,
	target_facing: float,
	padding: float,
	preserve_layout: bool = false
) -> void:
	if member_squadrons.is_empty():
		return
	var seg_start: Vector2 = get_order_target_pos()
	var seg_start_facing: float = get_order_target_facing()
	var clean_facing: float = wrapf(target_facing, -PI, PI)
	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var to_t: Vector2 = _group_lock_target.global_position - target_pos
			clean_facing = to_t.angle() if to_t.length_squared() > 1.0 else _locked_group_facing
		else:
			clean_facing = _locked_group_facing

	var path_start_f: float = (target_pos - seg_start).angle() if (_is_reversing_locked and seg_start.distance_to(target_pos) >= 8.0) else seg_start_facing
	var path_end_f: float = (target_pos - seg_start).angle() if (_is_reversing_locked and seg_start.distance_to(target_pos) >= 8.0) else clean_facing
	var pts: Array[Vector2] = _generate_group_bezier_samples(seg_start, path_start_f, target_pos, path_end_f, 48)
	var should_detour: bool = false
	for sq: SquadronAnchor in member_squadrons:
		if not sq.allow_pass_through:
			should_detour = true
			break
	if should_detour:
		pts = member_squadrons[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	var final_world_targets: Dictionary = {}
	if preserve_layout:
		for i: int in range(member_squadrons.size()):
			var sq: SquadronAnchor = member_squadrons[i]
			var off: Vector2 = _target_local_offsets[i] if i < _target_local_offsets.size() else Vector2.ZERO
			final_world_targets[sq.squadron_id] = sq.clamp_point_outside_obstacles(target_pos + off.rotated(clean_facing))
	else:
		var layout: Dictionary = compute_port_starboard_group_layout(member_squadrons, target_pos, clean_facing, padding)
		final_world_targets = layout["world_targets"]

	_waypoint_queue.append({
		"pos": target_pos,
		"facing": clean_facing,
		"path_points": pts,
		"preserve_layout": preserve_layout,
		"world_targets": final_world_targets,
	})
	_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)


static func sample_group_path(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	segments: int = 36,
	from_queue_tail: bool = false
) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	if squadrons_list.is_empty():
		return result

	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var any_detour: bool = false
	var all_locked: bool = true
	for sq: SquadronAnchor in squadrons_list:
		var use_tail: bool = from_queue_tail and sq.has_active_order()
		var sq_pos: Vector2 = sq.get_final_order_pos() if use_tail else sq.global_position
		var sq_rot: float = sq.get_final_order_facing() if use_tail else sq.rotation
		centroid += sq_pos
		heading_sum += Vector2.RIGHT.rotated(sq_rot)
		if not sq.allow_pass_through:
			any_detour = true
		if not sq.lock_facing:
			all_locked = false
	centroid /= float(squadrons_list.size())
	var fallback_rot: float = (
		squadrons_list[0].get_final_order_facing()
		if (from_queue_tail and squadrons_list[0].has_active_order())
		else squadrons_list[0].rotation
	)
	var start_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else fallback_rot
	)

	var path_start_f: float = (target_pos - centroid).angle() if (all_locked and centroid.distance_to(target_pos) >= 8.0) else start_facing
	var path_end_f: float = (target_pos - centroid).angle() if (all_locked and centroid.distance_to(target_pos) >= 8.0) else target_facing
	var pts: Array[Vector2] = _generate_group_bezier_samples(
		centroid,
		path_start_f,
		target_pos,
		path_end_f,
		maxi(segments, 4)
	)
	if any_detour and not squadrons_list.is_empty():
		pts = squadrons_list[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	for pt: Vector2 in pts:
		result.append(pt)
	return result


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_group_physics(step_dt)


func _step_group_physics(delta: float) -> void:
	if member_squadrons.is_empty():
		return

	for i: int in range(member_squadrons.size() - 1, -1, -1):
		if not is_instance_valid(member_squadrons[i]):
			member_squadrons.remove_at(i)
			if i < _start_local_offsets.size():
				_start_local_offsets.remove_at(i)
			if i < _target_local_offsets.size():
				_target_local_offsets.remove_at(i)
	if member_squadrons.is_empty():
		_is_moving = false
		_is_wheeling_in_place = false
		_waypoint_queue.clear()
		return

	if not _is_moving and not _is_wheeling_in_place:
		if not _pop_next_group_waypoint():
			if is_unified_formation:
				_drive_unified_members(Vector2.ZERO, 0.0)
			return

	# Sync live target lock changes if player locks/retargets during Group transit.
	if _is_reversing_locked and not member_squadrons.is_empty():
		var live_tgt: Node2D = member_squadrons[0].lock_target
		if live_tgt != _group_lock_target:
			_group_lock_target = live_tgt
		if _group_lock_target != null and not is_instance_valid(_group_lock_target):
			_group_lock_target = null

	var prev_pos: Vector2 = global_position
	var prev_rot: float = rotation

	if _is_moving:
		_step_group_bezier(delta)
	elif _is_wheeling_in_place:
		_step_group_wheel(delta)

	var safe_delta: float = maxf(delta, 0.0001)
	var lin_vel: Vector2 = (global_position - prev_pos) / safe_delta
	var omega: float = angle_difference(prev_rot, rotation) / safe_delta
	if is_unified_formation:
		_drive_unified_members(lin_vel, omega)
	else:
		_drive_members(lin_vel, omega)

	if not is_unified_formation and not _is_moving and not _is_wheeling_in_place and _waypoint_queue.is_empty():
		for sq: SquadronAnchor in member_squadrons:
			sq.set_group_controlled(false)
		member_squadrons.clear()
		_start_local_offsets.clear()
		_target_local_offsets.clear()


func _step_group_bezier(delta: float) -> void:
	var group_cruise_ceiling: float = INF
	var group_min_floor: float = INF
	var group_regulated_speed: float = INF
	var group_accel: float = INF
	var group_turn_rad: float = INF
	var group_r_max: float = 1.0

	var group_wait_enabled: bool = is_group_waiting_for_stragglers()
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_cruise_speed_ceiling())
		group_min_floor = minf(group_min_floor, sq.get_min_fleet_speed())
		if group_wait_enabled and sq.wait_for_stragglers:
			group_regulated_speed = minf(group_regulated_speed, sq.get_straggler_regulated_speed())
		group_accel = minf(group_accel, sq._get_min_ship_acceleration() * 0.85)
		group_turn_rad = minf(group_turn_rad, sq._get_min_ship_turn_rate_rad() * 0.85)
		group_r_max = maxf(group_r_max, _target_local_offsets[i].length() + sq.get_formation_width() * 0.5)
	if not group_wait_enabled:
		group_regulated_speed = group_cruise_ceiling

	# Respect Lock-Facing Reverse speed cap when moving astern of locked heading.
	if _is_reversing_locked:
		var locked_fwd: Vector2 = Vector2.RIGHT.rotated(_locked_group_facing)
		var path_dir: Vector2 = Vector2.RIGHT.rotated(_sample_path_heading(_path_distance))
		if path_dir.dot(locked_fwd) < 0.0:
			var min_rev_speed: float = INF
			for sq: SquadronAnchor in member_squadrons:
				min_rev_speed = minf(min_rev_speed, sq.get_reverse_speed_cap())
			group_cruise_ceiling = minf(group_cruise_ceiling, min_rev_speed)

	# Respect obstacle speed cap when passing through non-bypassed passable obstacles.
	for sq: SquadronAnchor in member_squadrons:
		var obs_cap: float = sq._get_active_obstacle_speed_cap_ratio()
		if obs_cap < 1.0:
			group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_current_max_speed() * obs_cap)

	var outer_budget: float = (group_cruise_ceiling / 0.8) * 0.94
	var remaining_dist: float = maxf(_path_total_length - _path_distance, 0.0)
	var in_final_braking: bool = _waypoint_queue.is_empty() and remaining_dist < group_arrival_radius

	var look_ds: float = clampf(maxf(_group_speed * 0.35, 28.0), 18.0, 68.0)
	var t_now: float = _sample_path_heading(_path_distance)
	var t_ahead: float = _sample_path_heading(minf(_path_distance + look_ds, _path_total_length))
	var curvature: float = absf(angle_difference(t_now, t_ahead)) / maxf(look_ds, 1.0)

	var wheel_cap: float = outer_budget / (1.0 + curvature * group_r_max)
	if curvature > 0.0001 and not _is_reversing_locked:
		wheel_cap = minf(wheel_cap, group_turn_rad / curvature)

	var desired_speed: float = minf(minf(group_cruise_ceiling, group_regulated_speed), wheel_cap)
	if in_final_braking:
		var brake_arrival: float = sqrt(2.0 * group_accel * remaining_dist)
		desired_speed = minf(desired_speed, brake_arrival)
	else:
		desired_speed = maxf(desired_speed, minf(group_min_floor, group_cruise_ceiling))

	var accel_rate: float = group_accel if desired_speed >= _group_speed else group_accel * 1.5
	_group_speed = move_toward(_group_speed, desired_speed, accel_rate * delta)

	_path_distance = minf(_path_distance + _group_speed * delta, _path_total_length)
	global_position = _sample_path_position(_path_distance)

	# Smoothly blend lateral offsets from exact start positions into Port/Starboard Group slots.
	var progress_blend: float = clampf(_path_distance / maxf(_path_total_length * 0.65, 60.0), 0.0, 1.0)
	_offset_blend = maxf(_offset_blend, progress_blend)
	_offset_blend = move_toward(_offset_blend, 1.0, delta * 0.45)

	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var to_tgt: Vector2 = _group_lock_target.global_position - global_position
			if to_tgt.length_squared() > 1.0:
				_locked_group_facing = to_tgt.angle()
			var dest_to_tgt: Vector2 = _group_lock_target.global_position - _order_target_pos
			if dest_to_tgt.length_squared() > 1.0:
				_order_target_facing = dest_to_tgt.angle()
				var live_layout: Dictionary = compute_port_starboard_group_layout(
					member_squadrons,
					_order_target_pos,
					_order_target_facing,
					_group_padding
				)
				_broadcast_final_order_preview_metadata(live_layout["world_targets"], _order_target_facing)
		rotation = _locked_group_facing
	else:
		var desired_heading: float = _sample_path_heading(_path_distance)
		var new_remaining: float = maxf(_path_total_length - _path_distance, 0.0)
		if new_remaining < 48.0:
			var blend: float = 1.0 - (new_remaining / 48.0)
			desired_heading = lerp_angle(desired_heading, _order_target_facing, blend)

		var max_omega_outer: float = (
			maxf(outer_budget - _group_speed, group_cruise_ceiling * 0.2) / maxf(group_r_max, 1.0)
		)
		var max_omega: float = minf(group_turn_rad, max_omega_outer)
		var heading_err: float = angle_difference(rotation, desired_heading)
		rotation = wrapf(rotation + clampf(heading_err, -max_omega * delta, max_omega * delta), -PI, PI)

	if maxf(_path_total_length - _path_distance, 0.0) <= 0.5:
		global_position = _order_target_pos
		_offset_blend = 1.0
		if _pop_next_group_waypoint():
			return
		_group_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)


func _pop_next_group_waypoint() -> bool:
	if _waypoint_queue.is_empty():
		return false
	var next_wp: Dictionary = _waypoint_queue.pop_front()
	var next_pos: Vector2 = next_wp["pos"] as Vector2
	var next_facing: float = float(next_wp["facing"])
	var raw_pts: Array = next_wp["path_points"] as Array
	var pts: Array[Vector2] = []
	for item: Variant in raw_pts:
		pts.append(item as Vector2)

	_order_target_pos = next_pos
	_order_target_facing = _locked_group_facing if _is_reversing_locked else next_facing
	_active_preserve_layout = bool(next_wp["preserve_layout"])

	if not _active_preserve_layout:
		var layout: Dictionary = compute_port_starboard_group_layout(
			member_squadrons,
			next_pos,
			_order_target_facing,
			_group_padding
		)
		var local_map: Dictionary = layout["local_offsets"]
		_start_local_offsets = _target_local_offsets.duplicate()
		_target_local_offsets.clear()
		for sq: SquadronAnchor in member_squadrons:
			_target_local_offsets.append(local_map[sq.squadron_id] as Vector2)
		_offset_blend = 0.0

	if pts.size() >= 2 and global_position.distance_to(next_pos) >= 8.0:
		_load_group_path_points(pts)
		_is_moving = true
		_is_wheeling_in_place = false
	else:
		global_position = next_pos
		_group_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)
	return true


func _step_group_wheel(delta: float) -> void:
	var group_cruise_ceiling: float = INF
	var group_turn_rad: float = INF
	var group_r_max: float = 1.0
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_cruise_speed_ceiling())
		group_turn_rad = minf(group_turn_rad, sq._get_min_ship_turn_rate_rad() * 0.85)
		group_r_max = maxf(group_r_max, _target_local_offsets[i].length() + sq.get_formation_width() * 0.5)

	_offset_blend = move_toward(_offset_blend, 1.0, delta * 0.65)
	var max_omega: float = minf(group_turn_rad, group_cruise_ceiling / maxf(group_r_max, 1.0))
	var err: float = angle_difference(rotation, _order_target_facing)
	var step: float = max_omega * delta
	if absf(err) <= step:
		rotation = _order_target_facing
		if _offset_blend >= 0.999:
			_is_wheeling_in_place = false
	else:
		rotation = wrapf(rotation + signf(err) * step, -PI, PI)


func _drive_members(lin_vel: Vector2, omega: float) -> void:
	var moving_flag: bool = _is_moving or _is_wheeling_in_place
	var smooth_b: float = _offset_blend * _offset_blend * (3.0 - 2.0 * _offset_blend)
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		var local_off: Vector2 = _start_local_offsets[i].lerp(_target_local_offsets[i], smooth_b)
		var world_off: Vector2 = local_off.rotated(rotation)
		var raw_pos: Vector2 = global_position + world_off
		var world_pos: Vector2 = sq.clamp_point_outside_obstacles(raw_pos) if _offset_blend > 0.05 else raw_pos
		var tang_vel: Vector2 = Vector2(-world_off.y, world_off.x) * omega
		sq.drive_from_group_anchor(world_pos, rotation, lin_vel + tang_vel, omega, moving_flag)


func _broadcast_final_order_preview_metadata(world_targets: Dictionary, final_facing: float) -> void:
	for sq: SquadronAnchor in member_squadrons:
		if world_targets.has(sq.squadron_id):
			sq.set_group_order_destination_metadata(
				world_targets[sq.squadron_id] as Vector2,
				final_facing
			)


func _max_offset_delta() -> float:
	var max_d: float = 0.0
	for i: int in range(mini(_start_local_offsets.size(), _target_local_offsets.size())):
		max_d = maxf(max_d, _start_local_offsets[i].distance_to(_target_local_offsets[i]))
	return max_d


func _build_shared_bezier_path(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> void:
	var pts: Array[Vector2] = _generate_group_bezier_samples(start_pos, start_facing, end_pos, end_facing, 48)

	# Preserve Pass-Through behavior: detour around obstacles if any member has allow_pass_through == false.
	var should_detour: bool = false
	for sq: SquadronAnchor in member_squadrons:
		if not sq.allow_pass_through:
			should_detour = true
			break
	if should_detour and not member_squadrons.is_empty():
		pts = member_squadrons[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	_load_group_path_points(pts)


func _load_group_path_points(pts: Array[Vector2]) -> void:
	_path_points.clear()
	_path_cum_lengths.clear()
	if pts.is_empty():
		_path_total_length = 0.001
		_path_distance = 0.0
		return

	var total_len: float = 0.0
	_path_points.append(pts[0])
	_path_cum_lengths.append(0.0)
	for i: int in range(1, pts.size()):
		total_len += pts[i - 1].distance_to(pts[i])
		_path_points.append(pts[i])
		_path_cum_lengths.append(total_len)

	_path_total_length = maxf(total_len, 0.001)
	_path_distance = 0.0


static func _generate_group_bezier_samples(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	sample_count: int
) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var chord: Vector2 = end_pos - start_pos
	var dist: float = chord.length()
	if dist < 8.0:
		pts.append(start_pos)
		pts.append(end_pos)
		return pts

	var start_dir: Vector2 = Vector2.RIGHT.rotated(start_facing)
	var end_dir: Vector2 = Vector2.RIGHT.rotated(end_facing)
	var handle: float = clampf(dist * 0.38, 30.0, 480.0)
	var p0: Vector2 = start_pos
	var p3: Vector2 = end_pos
	var p1: Vector2 = p0 + start_dir * handle
	var p2: Vector2 = p3 - end_dir * handle

	# Avoid a degenerate collinear cusp if backtracking directly along the start heading.
	var chord_dir: Vector2 = chord / dist
	if chord_dir.dot(start_dir) < -0.85:
		var starboard: Vector2 = Vector2(-start_dir.y, start_dir.x)
		p1 += starboard * (handle * 0.40)

	for i: int in range(sample_count + 1):
		var t: float = float(i) / float(sample_count)
		var u: float = 1.0 - t
		var pt: Vector2 = (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3
		pts.append(pt)

	return pts


func _sample_path_position(dist: float) -> Vector2:
	if _path_points.is_empty():
		return global_position
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length:
		return _path_points[last_idx]

	for i: int in range(last_idx):
		var len_a: float = _path_cum_lengths[i]
		var len_b: float = _path_cum_lengths[i + 1]
		if clamped <= len_b:
			var seg_len: float = maxf(len_b - len_a, 0.0001)
			return _path_points[i].lerp(_path_points[i + 1], clampf((clamped - len_a) / seg_len, 0.0, 1.0))

	return _path_points[last_idx]


func _sample_path_heading(dist: float) -> float:
	if _path_points.size() < 2:
		return _order_target_facing
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length - 0.5:
		return _order_target_facing

	for i: int in range(last_idx):
		if clamped <= _path_cum_lengths[i + 1]:
			var seg: Vector2 = _path_points[i + 1] - _path_points[i]
			if seg.length_squared() > 0.0001:
				return seg.angle()

	return _order_target_facing
```

---

## `scenes/units/ShipUnit.gd`

```gdscript
class_name ShipUnit
extends Node2D

## Lightweight kinematic Node2D ship with:
## - True velocity/angular inertia & 2-second RCS planar translation
## - SpatialHashGrid neighbor lookup (O(1) average per ship)
## - 3-Phase Space Underpass: 1.0s DIVING (<=75%) -> SUBMERGED (100% ships/bypassed, or obstacle cap) -> 1.0s CLIMBING (<=75%)
## - Lookahead trigger (current_speed * underpass_dive_duration) before hull_radius
## - Flagship Swap locked facing, moving Front->Rear sidestep, Lock-Facing / Reverse (<=50% speed)
## - Interval autonomy scaling & Flagship/Selection/Straggler visuals
## Orientation convention: 0 radians (+X, right) is always Bow (Forward).

enum UnderpassPhase {
	NORMAL,
	DIVING,
	SUBMERGED,
	CLIMBING,
}

class AvoidanceResult:
	var vector: Vector2 = Vector2.ZERO
	var urgency: float = 0.0
	var forward_block: float = 0.0
	var depenetration: Vector2 = Vector2.ZERO
	var wants_underpass: bool = false
	var wants_intra_squadron_underpass: bool = false
	var wants_inter_squadron_underpass: bool = false
	var wants_obstacle_underpass: bool = false
	var inside_non_bypass_obstacle: bool = false
	var obstacle_speed_cap_ratio: float = 1.0


static var BASE_HULL_POLYGON: PackedVector2Array = PackedVector2Array([
	Vector2(24.0, 0.0),
	Vector2(14.0, 6.0),
	Vector2(-4.0, 8.0),
	Vector2(-18.0, 6.0),
	Vector2(-22.0, 3.0),
	Vector2(-20.0, 0.0),
	Vector2(-22.0, -3.0),
	Vector2(-18.0, -6.0),
	Vector2(-4.0, -8.0),
	Vector2(14.0, -6.0),
])

const UNDERPASS_Z_INDEX: int = -5
const UNDERPASS_HYSTERESIS_PX: float = 18.0

@export var ship_data: ShipData

@onready var hull_polygon: Polygon2D = $HullPolygon
@onready var bridge_polygon: Polygon2D = $BridgePolygon
@onready var hull_sprite_node: Sprite2D = $HullSprite

var active_hitbox_polygon: PackedVector2Array = PackedVector2Array()

var squadron_id: int = 0
var ship_index: int = 0
var owner_squadron: SquadronAnchor = null
var is_flagship: bool = false
var is_flagship_straggler: bool = false
var is_squadron_selected: bool = false
var is_intra_squadron_underpassing: bool = false
var is_inter_squadron_underpassing: bool = false
var is_obstacle_underpassing: bool = false
var use_extended_slide_window: bool = false
var squadron_flagship: ShipUnit = null

var target_slot_pos: Vector2 = Vector2.ZERO
var target_slot_facing: float = 0.0
var target_slot_velocity: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var angular_velocity: float = 0.0
var current_speed: float = 0.0

var _spatial_grid: SpatialHashGrid = null
var _peer_ships: Array[ShipUnit] = []
var _neighbor_buffer: Array[ShipUnit] = []
var _is_rcs_mode: bool = true
var _underpass_phase: UnderpassPhase = UnderpassPhase.NORMAL
var _underpass_blend: float = 0.0
var _active_speed_cap_ratio: float = 1.0
var _straggler_pulse_time: float = 0.0
var _warned_missing_data: bool = false


func _ready() -> void:
	add_to_group("ships")
	apply_ship_data_visuals()


func apply_ship_data_visuals() -> void:
	if ship_data == null:
		return
	var visual_mult: float = lerpf(1.0, ship_data.underpass_scale, _underpass_blend)
	var final_scale: float = ship_data.visual_scale * visual_mult
	var scale_vec: Vector2 = Vector2(final_scale, final_scale)

	if ship_data.hull_sprite != null and hull_sprite_node != null:
		hull_sprite_node.visible = true
		hull_sprite_node.texture = ship_data.hull_sprite
		hull_sprite_node.scale = scale_vec
		if hull_polygon != null:
			hull_polygon.visible = false
		if bridge_polygon != null:
			bridge_polygon.visible = false

		var base_poly: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(
			ship_data.hull_sprite,
			ship_data.hitbox_epsilon
		)
		var scaled_poly: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in base_poly:
			scaled_poly.append(pt * ship_data.visual_scale)
		active_hitbox_polygon = scaled_poly
	else:
		if hull_sprite_node != null:
			hull_sprite_node.visible = false
			hull_sprite_node.texture = null
		if hull_polygon != null:
			hull_polygon.visible = true
			hull_polygon.scale = scale_vec
			hull_polygon.color = ship_data.hull_color
		if bridge_polygon != null:
			bridge_polygon.visible = true
			bridge_polygon.scale = scale_vec
			bridge_polygon.color = ship_data.hull_color.darkened(0.35)

		var fallback_poly: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in BASE_HULL_POLYGON:
			fallback_poly.append(pt * ship_data.visual_scale)
		active_hitbox_polygon = fallback_poly
	queue_redraw()


func _draw() -> void:
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	var visual_mult: float = lerpf(1.0, sub_scale, _underpass_blend)
	var hull_r: float = (ship_data.hull_radius if ship_data != null else 20.0) * visual_mult

	if is_squadron_selected:
		var sel_color: Color = Color(0.0, 0.92, 1.0, 0.62)
		draw_arc(Vector2.ZERO, hull_r + 7.0 * visual_mult, 0.0, TAU, 28, sel_color, 1.6, true)

	if is_flagship:
		var gold_bright: Color = Color(1.0, 0.80, 0.14, 0.96)
		var gold_fill: Color = Color(1.0, 0.78, 0.12, 0.12)
		var diamond_r: float = hull_r + 12.0 * visual_mult
		var diamond: PackedVector2Array = PackedVector2Array([
			Vector2(diamond_r, 0.0),
			Vector2(0.0, diamond_r * 0.82),
			Vector2(-diamond_r, 0.0),
			Vector2(0.0, -diamond_r * 0.82),
			Vector2(diamond_r, 0.0),
		])
		draw_colored_polygon(
			PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3]]),
			gold_fill
		)
		draw_polyline(diamond, gold_bright, 2.2, true)
		draw_arc(Vector2.ZERO, hull_r + 14.5 * visual_mult, 0.0, TAU, 32, Color(1.0, 0.78, 0.12, 0.45), 1.4, true)

		var shaft_start: Vector2 = Vector2(diamond_r + 2.0, 0.0)
		var shaft_tip: Vector2 = Vector2(diamond_r + 24.0 * visual_mult, 0.0)
		draw_line(shaft_start, shaft_tip, gold_bright, 2.4, true)
		draw_line(shaft_tip, shaft_tip + Vector2(-8.0, -5.5) * visual_mult, gold_bright, 2.4, true)
		draw_line(shaft_tip, shaft_tip + Vector2(-8.0, 5.5) * visual_mult, gold_bright, 2.4, true)

		if is_flagship_straggler:
			var pulse: float = 0.5 + 0.5 * sin(_straggler_pulse_time * 7.5)
			var straggler_r: float = hull_r + (19.0 + pulse * 6.0) * visual_mult
			var amber_pulse: Color = Color(1.0, 0.52, 0.08, 0.45 + 0.50 * pulse)
			draw_arc(Vector2.ZERO, straggler_r, 0.0, TAU, 32, amber_pulse, 2.8, true)


func set_spatial_grid(grid: SpatialHashGrid) -> void:
	_spatial_grid = grid


func set_peer_ships(peers: Array[ShipUnit]) -> void:
	_peer_ships = peers


func set_is_flagship(flag: bool) -> void:
	if is_flagship != flag:
		is_flagship = flag
		if not is_flagship:
			is_flagship_straggler = false
		queue_redraw()


func set_flagship_straggler(straggler: bool) -> void:
	if is_flagship_straggler != straggler:
		is_flagship_straggler = straggler
		queue_redraw()


func set_squadron_selected(selected: bool) -> void:
	if is_squadron_selected != selected:
		is_squadron_selected = selected
		queue_redraw()


func set_squadron_flagship(leader: ShipUnit) -> void:
	squadron_flagship = leader


func is_in_rcs_mode() -> bool:
	return _is_rcs_mode


func get_underpass_phase() -> UnderpassPhase:
	return _underpass_phase


func is_underpassing() -> bool:
	return _underpass_phase == UnderpassPhase.DIVING or _underpass_phase == UnderpassPhase.SUBMERGED


func get_underpass_blend() -> float:
	return _underpass_blend


func is_lower_layer() -> bool:
	return _underpass_phase == UnderpassPhase.SUBMERGED or _underpass_blend >= 0.45


func get_current_visual_scale() -> float:
	if hull_sprite_node != null and hull_sprite_node.visible:
		return hull_sprite_node.scale.x
	if hull_polygon != null:
		return hull_polygon.scale.x
	var base: float = ship_data.visual_scale if ship_data != null else 1.0
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	return base * lerpf(1.0, sub_scale, _underpass_blend)


func get_altitude_scale_factor() -> float:
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	return lerpf(1.0, sub_scale, _underpass_blend)


func get_squadron_is_moving() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.is_squadron_active_moving()
	return velocity.length() > 15.0 or target_slot_velocity.length() > 5.0


func get_squadron_current_max_speed() -> float:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.get_squadron_current_max_speed()
	return ship_data.max_speed if ship_data != null else 150.0


func get_allow_pass_through() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.get_effective_pass_through()
	return false


func get_allow_same_class_underpass() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.allow_same_class_underpass
	return true


func set_target_slot(
	slot_pos: Vector2,
	slot_facing: float,
	slot_velocity: Vector2 = Vector2.ZERO
) -> void:
	target_slot_pos = slot_pos
	target_slot_facing = wrapf(slot_facing, -PI, PI)
	target_slot_velocity = slot_velocity


func snap_to_slot(slot_pos: Vector2, slot_facing: float) -> void:
	target_slot_pos = slot_pos
	target_slot_facing = wrapf(slot_facing, -PI, PI)
	target_slot_velocity = Vector2.ZERO
	global_position = target_slot_pos
	rotation = target_slot_facing
	velocity = Vector2.ZERO
	angular_velocity = 0.0
	current_speed = 0.0
	_is_rcs_mode = true
	_underpass_phase = UnderpassPhase.NORMAL
	_underpass_blend = 0.0
	is_intra_squadron_underpassing = false
	is_inter_squadron_underpassing = false
	is_obstacle_underpassing = false
	_active_speed_cap_ratio = 1.0
	_update_underpass_visuals()


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	# Sub-step when running at accelerated speeds (e.g., 3x) to preserve identical steering stability.
	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_ship_physics(step_dt)


func _step_ship_physics(delta: float) -> void:
	if ship_data == null:
		if not _warned_missing_data:
			push_warning("ShipUnit '%s' has no ShipData assigned." % name)
			_warned_missing_data = true
		return

	if is_flagship_straggler:
		_straggler_pulse_time += delta
		queue_redraw()

	var effective_target_pos: Vector2 = target_slot_pos
	var swapping_flagship: bool = (
		owner_squadron != null
		and is_instance_valid(owner_squadron)
		and owner_squadron.is_swapping_flagship
	)
	var lock_facing_active: bool = (
		owner_squadron != null
		and is_instance_valid(owner_squadron)
		and owner_squadron.lock_facing
	)

	# Moving Front -> Rear Flagship Swap: Flagship holds forward heading, brakes, and sidesteps
	# slightly laterally so the rest of the formation overtakes it cleanly without spinning.
	var moving_flagship_front_to_rear: bool = (
		swapping_flagship
		and is_flagship
		and owner_squadron.flagship_swap_direction == -1
		and owner_squadron.is_squadron_active_moving()
	)
	if moving_flagship_front_to_rear:
		var ref_fwd: Vector2 = Vector2.RIGHT.rotated(owner_squadron.formation_reference_facing)
		var ref_starboard: Vector2 = Vector2(-ref_fwd.y, ref_fwd.x)
		var behind_dist: float = (global_position - target_slot_pos).dot(ref_fwd)
		if behind_dist > 18.0:
			effective_target_pos = target_slot_pos + ref_starboard * 30.0

	var to_slot: Vector2 = effective_target_pos - global_position
	var dist_to_slot: float = to_slot.length()
	var slot_speed: float = target_slot_velocity.length()

	var avoidance: AvoidanceResult = _evaluate_neighbors_and_obstacles(dist_to_slot)
	_update_3phase_underpass_state(avoidance, delta)

	var speed_limit_ratio: float = 1.0
	if owner_squadron != null and is_instance_valid(owner_squadron):
		speed_limit_ratio = owner_squadron.speed_limit_ratio
		# Allow catch-up headroom above cruise limit if ship lags, while honoring explicit slow limits.
		if dist_to_slot > 80.0 and not lock_facing_active:
			speed_limit_ratio = minf(1.0, speed_limit_ratio + 0.15)

	var effective_max_speed: float = ship_data.max_speed * minf(_active_speed_cap_ratio, speed_limit_ratio)

	# Special Mode A: Lock Facing / Reverse Movement (never spin nose toward rear waypoints!).
	if lock_facing_active:
		_is_rcs_mode = false
		_step_lock_facing_mode(
			delta,
			to_slot,
			dist_to_slot,
			owner_squadron.locked_facing_angle,
			effective_max_speed,
			avoidance
		)
	# Special Mode B: Moving Front -> Rear Flagship overtake (hold forward facing, brake & sidestep).
	elif moving_flagship_front_to_rear:
		_is_rcs_mode = true
		_step_locked_overtake_mode(
			delta,
			to_slot,
			dist_to_slot,
			owner_squadron.formation_reference_facing,
			minf(ship_data.max_speed * 0.40, effective_max_speed),
			avoidance
		)
	else:
		var rcs_speed: float = ship_data.max_speed * ship_data.rcs_speed_ratio
		var est_slide_time: float = dist_to_slot / maxf(rcs_speed, 1.0)
		var extended_slide: bool = (
			use_extended_slide_window
			or (
				owner_squadron != null
				and is_instance_valid(owner_squadron)
				and owner_squadron.use_extended_slide_window
			)
		)
		var max_slide_sec: float = (
			ship_data.arrow_pad_max_slide_time_sec
			if extended_slide
			else ship_data.rcs_max_slide_time_sec
		)
		var reenter_slide_sec: float = (
			ship_data.arrow_pad_reenter_slide_time_sec
			if extended_slide
			else ship_data.rcs_reenter_slide_time_sec
		)

		# Select RCS Planar Translation vs Main-Engine Turn-and-Burn with hysteresis.
		# Arrow Pad orders enable the extended 5.0s slide window without kicking out on hold speed.
		if not extended_slide and slot_speed > rcs_speed * 0.65:
			_is_rcs_mode = false
		else:
			if _is_rcs_mode:
				if est_slide_time > max_slide_sec:
					_is_rcs_mode = false
			else:
				if est_slide_time <= reenter_slide_sec:
					_is_rcs_mode = true

		if _is_rcs_mode:
			_step_rcs_planar_mode(
				delta,
				to_slot,
				dist_to_slot,
				minf(rcs_speed, effective_max_speed),
				avoidance,
				swapping_flagship
			)
		else:
			_step_main_engine_mode(
				delta,
				to_slot,
				dist_to_slot,
				slot_speed,
				effective_max_speed,
				avoidance,
				swapping_flagship
			)

	# Hard physical push-out occurs ONLY at hull_radius AND ONLY on same altitude layer.
	if avoidance.depenetration.length_squared() > 0.0001:
		var max_push: float = ship_data.max_speed * 0.85 * delta
		global_position += avoidance.depenetration.limit_length(max_push)

	# Hard non-penetration clamp against non-passable (or Pass-Through OFF) SectorObstacles.
	_resolve_obstacle_penetration()


## 3-Phase Space Underpass state machine:
## 1. DIVING (1.0s): interpolate 1.0 -> underpass_scale, speed <= 75% max_speed (or obstacle cap if tighter).
## 2. SUBMERGED: 100% speed under friendly ships / bypass obstacles, OR pass_speed_cap_ratio inside non-bypass obstacles.
## 3. CLIMBING (1.0s): interpolate underpass_scale -> 1.0, speed <= 75% max_speed.
func _update_3phase_underpass_state(avoidance: AvoidanceResult, delta: float) -> void:
	var dive_duration: float = maxf(ship_data.underpass_dive_duration, 0.05)
	var step_rate: float = 1.0 / dive_duration
	var trans_cap: float = ship_data.underpass_transition_speed_ratio
	var prev_blend: float = _underpass_blend
	var prev_phase: UnderpassPhase = _underpass_phase

	match _underpass_phase:
		UnderpassPhase.NORMAL:
			if avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.DIVING
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = 0.0
				_active_speed_cap_ratio = 1.0

		UnderpassPhase.DIVING:
			if not avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.CLIMBING
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
				if _underpass_blend >= 0.999:
					_underpass_blend = 1.0
					_underpass_phase = UnderpassPhase.SUBMERGED
					_active_speed_cap_ratio = 1.0

		UnderpassPhase.SUBMERGED:
			if not avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.CLIMBING
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = 1.0
				# Fully submerged: 100% speed under friendly ships / bypassed obstacles!
				_active_speed_cap_ratio = 1.0

		UnderpassPhase.CLIMBING:
			if avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.DIVING
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
				if _underpass_blend <= 0.001:
					_underpass_blend = 0.0
					_underpass_phase = UnderpassPhase.NORMAL
					_active_speed_cap_ratio = 1.0

	# Enforce environmental/field obstacle speed penalty (e.g. 20%) whenever inside an obstacle
	# whose underpass_bypasses_penalty == false, regardless of underpass phase.
	if avoidance.inside_non_bypass_obstacle:
		_active_speed_cap_ratio = minf(_active_speed_cap_ratio, avoidance.obstacle_speed_cap_ratio)

	# Explicitly track intra-squadron, inter-squadron, and obstacle underpass separately.
	# Only DIVING/SUBMERGED count (strictly FALSE while CLIMBING or NORMAL).
	var actively_submerged_or_diving: bool = is_underpassing()
	is_intra_squadron_underpassing = avoidance.wants_intra_squadron_underpass and actively_submerged_or_diving
	is_inter_squadron_underpassing = avoidance.wants_inter_squadron_underpass and actively_submerged_or_diving
	is_obstacle_underpassing = avoidance.wants_obstacle_underpass and actively_submerged_or_diving

	if not is_equal_approx(prev_blend, _underpass_blend) or prev_phase != _underpass_phase:
		_update_underpass_visuals()


func _update_underpass_visuals() -> void:
	if ship_data != null:
		var visual_mult: float = lerpf(1.0, ship_data.underpass_scale, _underpass_blend)
		var final_scale: float = ship_data.visual_scale * visual_mult
		var scale_vec: Vector2 = Vector2(final_scale, final_scale)
		if hull_sprite_node != null and hull_sprite_node.visible:
			hull_sprite_node.scale = scale_vec
		if hull_polygon != null:
			hull_polygon.scale = scale_vec
		if bridge_polygon != null:
			bridge_polygon.scale = scale_vec

	z_index = UNDERPASS_Z_INDEX if _underpass_blend > 0.35 else 0
	modulate = Color.WHITE.lerp(Color(0.65, 0.68, 0.76, 0.92), _underpass_blend)
	queue_redraw()


func _step_lock_facing_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	locked_heading: float,
	effective_max_speed: float,
	avoidance: AvoidanceResult
) -> void:
	_apply_angular_inertia(locked_heading, delta)

	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var desired_vel: Vector2 = target_slot_velocity
	if dist_to_slot > 0.5:
		var dir: Vector2 = to_slot / dist_to_slot
		var moving_reverse: bool = dir.dot(forward) < 0.0
		var mode_cap: float = (
			minf(effective_max_speed, ship_data.max_speed * ship_data.reverse_speed_ratio)
			if moving_reverse
			else effective_max_speed
		)
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		var arrival_spd: float = minf(mode_cap, minf(brake_spd, dist_to_slot * 2.4))
		desired_vel += dir * arrival_spd

	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_vel: Vector2 = avoidance.vector.normalized() * minf(effective_max_speed, ship_data.max_speed * 0.6)
		desired_vel = desired_vel.lerp(avoid_vel, clampf(avoidance.urgency * 0.85, 0.0, 1.0))

	# Cap reverse velocity strictly to <= reverse_speed_ratio * max_speed.
	var final_cap: float = effective_max_speed
	if desired_vel.length_squared() > 1.0 and desired_vel.normalized().dot(forward) < 0.0:
		final_cap = minf(effective_max_speed, ship_data.max_speed * ship_data.reverse_speed_ratio)
	desired_vel = desired_vel.limit_length(final_cap)

	velocity = velocity.move_toward(desired_vel, ship_data.acceleration * 1.2 * delta)
	if velocity.length() > final_cap:
		velocity = velocity.normalized() * final_cap
	current_speed = velocity.length()
	global_position += velocity * delta


func _step_locked_overtake_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	ref_facing: float,
	cap_speed: float,
	avoidance: AvoidanceResult
) -> void:
	_apply_angular_inertia(ref_facing, delta)
	var desired_vel: Vector2 = target_slot_velocity * 0.25
	if dist_to_slot > 0.5:
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		desired_vel += (to_slot / dist_to_slot) * minf(cap_speed, brake_spd)
	if avoidance.urgency > 0.05 and avoidance.vector.length_squared() > 0.0001:
		desired_vel = desired_vel.lerp(avoidance.vector.normalized() * cap_speed, avoidance.urgency * 0.7)
	desired_vel = desired_vel.limit_length(cap_speed)
	velocity = velocity.move_toward(desired_vel, ship_data.acceleration * 1.4 * delta)
	current_speed = velocity.length()
	global_position += velocity * delta


func _step_rcs_planar_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	rcs_speed: float,
	avoidance: AvoidanceResult,
	swapping_flagship: bool
) -> void:
	var desired_align_heading: float = target_slot_facing
	if swapping_flagship and owner_squadron != null:
		# Locked facing during Flagship position swap: hold formation_reference_facing!
		desired_align_heading = owner_squadron.formation_reference_facing
	elif not is_flagship and squadron_flagship != null and is_instance_valid(squadron_flagship):
		desired_align_heading = squadron_flagship.rotation

	_apply_angular_inertia(desired_align_heading, delta)

	var desired_planar_vel: Vector2 = target_slot_velocity
	if dist_to_slot > 0.4:
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		var prop_spd: float = dist_to_slot * 3.0
		var slide_mag: float = minf(rcs_speed, minf(brake_spd, prop_spd))
		desired_planar_vel += (to_slot / dist_to_slot) * slide_mag

	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_planar: Vector2 = avoidance.vector.normalized() * rcs_speed
		var override_w: float = clampf(avoidance.urgency * 0.95, 0.0, 1.0)
		desired_planar_vel = desired_planar_vel.lerp(avoid_planar, override_w)

	desired_planar_vel = desired_planar_vel.limit_length(rcs_speed)

	var rcs_accel: float = ship_data.acceleration * 1.15
	if velocity.length() > rcs_speed:
		velocity = velocity.move_toward(desired_planar_vel, ship_data.acceleration * 1.8 * delta)
	else:
		velocity = velocity.move_toward(desired_planar_vel, rcs_accel * delta)
		velocity = velocity.limit_length(rcs_speed)

	current_speed = velocity.length()
	global_position += velocity * delta

	if dist_to_slot <= 0.4 and current_speed < 2.0 and avoidance.urgency <= 0.02 and target_slot_velocity.length_squared() < 1.0:
		global_position = target_slot_pos
		velocity = Vector2.ZERO
		current_speed = 0.0


func _step_main_engine_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	slot_speed: float,
	effective_max_speed: float,
	avoidance: AvoidanceResult,
	swapping_flagship: bool
) -> void:
	var slot_desired_vel: Vector2 = _compute_slot_desired_velocity(
		to_slot,
		dist_to_slot,
		slot_speed,
		effective_max_speed
	)
	var desired_heading: float = rotation

	if swapping_flagship and not is_flagship and owner_squadron != null and dist_to_slot < 45.0:
		# Non-flagship ships hold formation_reference_facing cleanly during Flagship swaps.
		desired_heading = owner_squadron.formation_reference_facing
	elif swapping_flagship and is_flagship and owner_squadron != null and dist_to_slot <= 24.0:
		# Upon arriving at its new slot during a swap, Flagship explicitly aligns nose to reference facing.
		var fs_align: float = 1.0 - clampf((dist_to_slot - 10.0) / 14.0, 0.0, 1.0)
		var base_h: float = slot_desired_vel.angle() if slot_desired_vel.length() > 8.0 else owner_squadron.formation_reference_facing
		desired_heading = lerp_angle(base_h, owner_squadron.formation_reference_facing, fs_align)
	elif slot_desired_vel.length() > 8.0:
		desired_heading = slot_desired_vel.angle()
		if slot_speed > 5.0 and dist_to_slot < 24.0:
			var align_blend: float = 1.0 - clampf(dist_to_slot / 24.0, 0.0, 1.0)
			var ref_angle: float = (
				owner_squadron.formation_reference_facing
				if (swapping_flagship and owner_squadron != null)
				else target_slot_facing
			)
			desired_heading = lerp_angle(desired_heading, ref_angle, align_blend * 0.65)
	elif dist_to_slot > 4.0:
		desired_heading = to_slot.angle()
	else:
		desired_heading = (
			owner_squadron.formation_reference_facing
			if (swapping_flagship and owner_squadron != null)
			else target_slot_facing
		)

	var combined_vel: Vector2 = slot_desired_vel
	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_dir: Vector2 = avoidance.vector.normalized()
		var avoid_speed: float = effective_max_speed * clampf(0.5 + avoidance.urgency * 0.5, 0.5, 1.0)
		var avoid_target_vel: Vector2 = avoid_dir * avoid_speed
		var override_weight: float = clampf(avoidance.urgency * 1.05, 0.0, 1.0)
		combined_vel = slot_desired_vel.lerp(avoid_target_vel, override_weight)
		if combined_vel.length() > 5.0:
			desired_heading = combined_vel.angle()
		else:
			desired_heading = avoid_dir.angle()

	_apply_angular_inertia(desired_heading, delta)

	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var heading_err: float = absf(angle_difference(rotation, desired_heading))
	var alignment_factor: float = clampf(cos(heading_err), 0.0, 1.0)
	var target_speed_mag: float = minf(combined_vel.length(), effective_max_speed)

	if slot_speed <= 5.0 and avoidance.urgency <= 0.05 and heading_err > 0.05:
		var turn_rate_rad: float = deg_to_rad(ship_data.turn_rate_deg)
		var sin_clamped: float = sin(minf(heading_err, PI * 0.5))
		var no_orbit_cap: float = (dist_to_slot * turn_rate_rad) / maxf(2.0 * sin_clamped, 0.001)
		target_speed_mag = minf(target_speed_mag, no_orbit_cap)

	var desired_fwd_speed: float = target_speed_mag * alignment_factor

	if avoidance.forward_block > 0.0:
		desired_fwd_speed *= clampf(1.0 - avoidance.forward_block * 0.80, 0.15, 1.0)

	if avoidance.urgency > 0.5 and avoidance.vector.dot(forward) > 0.2:
		desired_fwd_speed = maxf(desired_fwd_speed, effective_max_speed * 0.35)

	_apply_translational_inertia(desired_fwd_speed, effective_max_speed, delta)


func _compute_slot_desired_velocity(
	to_slot: Vector2,
	dist_to_slot: float,
	slot_speed: float,
	effective_max_speed: float
) -> Vector2:
	if slot_speed > 5.0:
		var catchup_vec: Vector2 = Vector2.ZERO
		if dist_to_slot > 1.0:
			var safe_arrival: float = maxf(ship_data.arrival_radius, 1.0)
			var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
			var prop_spd: float = effective_max_speed * clampf(dist_to_slot / (safe_arrival * 0.75), 0.0, 1.0)
			var catchup_mag: float = minf(effective_max_speed, minf(brake_spd, prop_spd))
			catchup_vec = (to_slot / dist_to_slot) * catchup_mag

		var blended: Vector2 = target_slot_velocity + catchup_vec
		return blended.limit_length(effective_max_speed)

	if dist_to_slot <= 0.5:
		return Vector2.ZERO

	var safe_arrival_radius: float = maxf(ship_data.arrival_radius, 1.0)
	var arrival_factor: float = clampf(dist_to_slot / safe_arrival_radius, 0.0, 1.0)
	var kinematic_brake: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
	var speed_mag: float = minf(effective_max_speed * arrival_factor, kinematic_brake)
	return (to_slot / dist_to_slot) * speed_mag


func _apply_angular_inertia(desired_angle: float, delta: float) -> void:
	var max_turn_rad: float = deg_to_rad(ship_data.turn_rate_deg)
	var ang_accel_rad: float = deg_to_rad(ship_data.angular_accel_deg)
	var angle_err: float = angle_difference(rotation, desired_angle)
	var abs_err: float = absf(angle_err)

	var desired_ang_vel: float = 0.0
	if abs_err > 0.008:
		var brake_ang_vel: float = sqrt(2.0 * ang_accel_rad * abs_err)
		desired_ang_vel = signf(angle_err) * minf(max_turn_rad, brake_ang_vel)

	angular_velocity = move_toward(angular_velocity, desired_ang_vel, ang_accel_rad * delta)

	if abs_err < 0.008 and absf(angular_velocity) < 0.04:
		rotation = desired_angle
		angular_velocity = 0.0
	else:
		rotation = wrapf(rotation + angular_velocity * delta, -PI, PI)


func _apply_translational_inertia(
	desired_fwd_speed: float,
	effective_max_speed: float,
	delta: float
) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var starboard: Vector2 = Vector2(-forward.y, forward.x)

	var fwd_speed: float = velocity.dot(forward)
	var lat_speed: float = velocity.dot(starboard)

	var thrust_rate: float = (
		ship_data.acceleration
		if desired_fwd_speed >= fwd_speed
		else ship_data.acceleration * 1.4
	)
	fwd_speed = move_toward(fwd_speed, desired_fwd_speed, thrust_rate * delta)
	lat_speed *= exp(-ship_data.lateral_drag * delta)

	velocity = forward * fwd_speed + starboard * lat_speed
	var speed_len: float = velocity.length()
	if speed_len > effective_max_speed:
		var clamped_len: float = move_toward(speed_len, effective_max_speed, ship_data.acceleration * 2.5 * delta)
		if _active_speed_cap_ratio < 0.99:
			clamped_len = minf(clamped_len, effective_max_speed)
		velocity = (velocity / speed_len) * clamped_len

	current_speed = velocity.length()
	global_position += velocity * delta


## Deterministic antisymmetric predicate deciding whether `self` should underpass `other`.
func should_yield_underpass_to(other: ShipUnit) -> bool:
	if other == null or other == self or ship_data == null or other.ship_data == null:
		return false

	# Priority 0: Straggler Flagship universal underpass rule.
	if is_flagship_straggler and other.is_flagship_straggler:
		var my_sq_max: float = get_squadron_current_max_speed()
		var other_sq_max: float = other.get_squadron_current_max_speed()
		if absf(my_sq_max - other_sq_max) > 0.1:
			return my_sq_max > other_sq_max
		if squadron_id != other.squadron_id:
			return squadron_id > other.squadron_id
		return ship_index > other.ship_index
	if is_flagship_straggler:
		return true
	if other.is_flagship_straggler:
		return false

	# Rule 3.1: Inter-Squadron Stationary & Crossing Priority.
	if squadron_id != other.squadron_id:
		var my_sq_moving: bool = get_squadron_is_moving()
		var other_sq_moving: bool = other.get_squadron_is_moving()
		if my_sq_moving and not other_sq_moving:
			return true
		if not my_sq_moving and other_sq_moving:
			return false
		var my_sq_max: float = get_squadron_current_max_speed()
		var other_sq_max: float = other.get_squadron_current_max_speed()
		if absf(my_sq_max - other_sq_max) > 0.1:
			return my_sq_max > other_sq_max
		return squadron_id > other.squadron_id

	# Rule 3.2: Intra-Squadron Size Tier Priority (smaller tier underpasses larger tier).
	if ship_data.ship_size_tier != other.ship_data.ship_size_tier:
		return ship_data.ship_size_tier < other.ship_data.ship_size_tier

	# Rule 3.3: Intra-Squadron Same-Class Deterministic Tie-Breaker.
	if not get_allow_same_class_underpass():
		return false

	if absf(current_speed - other.current_speed) > 4.0:
		return current_speed > other.current_speed

	var my_slot_dist: float = global_position.distance_to(target_slot_pos)
	var other_slot_dist: float = other.global_position.distance_to(other.target_slot_pos)
	if absf(my_slot_dist - other_slot_dist) > 8.0:
		return my_slot_dist > other_slot_dist

	return ship_index > other.ship_index


func _evaluate_neighbors_and_obstacles(dist_to_slot: float) -> AvoidanceResult:
	var result: AvoidanceResult = AvoidanceResult.new()
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var my_hull: float = ship_data.hull_radius
	var my_avoid: float = ship_data.avoidance_radius
	var lookahead_dist: float = current_speed * maxf(ship_data.underpass_dive_duration, 0.25)
	var query_radius: float = maxf(my_avoid * 2.5 + lookahead_dist, 240.0)

	if _spatial_grid != null:
		_spatial_grid.query_radius_into(global_position, query_radius, _neighbor_buffer)
	else:
		_neighbor_buffer.clear()
		for p: ShipUnit in _peer_ships:
			if is_instance_valid(p):
				_neighbor_buffer.append(p)

	var allow_pt: bool = get_allow_pass_through()
	var my_lower: bool = is_lower_layer()
	var autonomy_w: float = (
		owner_squadron.get_autonomy_weight()
		if (owner_squadron != null and is_instance_valid(owner_squadron))
		else 0.45
	)
	var move_dir: Vector2 = velocity.normalized() if velocity.length_squared() > 9.0 else forward
	var lookahead_end: Vector2 = global_position + move_dir * lookahead_dist

	for other: ShipUnit in _neighbor_buffer:
		if other == self or not is_instance_valid(other) or other.ship_data == null:
			continue

		var rel_pos: Vector2 = other.global_position - global_position
		var dist_sq: float = rel_pos.length_squared()
		var other_hull: float = other.ship_data.hull_radius
		var other_avoid: float = other.ship_data.avoidance_radius
		var combined_hull: float = my_hull + other_hull
		var trigger_rad: float = maxf(my_avoid, other_avoid)
		var exit_rad: float = trigger_rad + UNDERPASS_HYSTERESIS_PX

		var max_check_r: float = exit_rad + lookahead_dist + 40.0
		if dist_sq > max_check_r * max_check_r:
			continue

		var dist: float = sqrt(dist_sq)
		var away_dir: Vector2 = (
			-rel_pos / dist
			if dist > 0.01
			else Vector2.RIGHT.rotated(float(get_instance_id() % 360) * 0.01745)
		)
		var starboard_tangent: Vector2 = (
			Vector2(-rel_pos.y, rel_pos.x).normalized()
			if dist > 0.01
			else Vector2(-forward.y, forward.x)
		)

		var same_squadron: bool = (squadron_id == other.squadron_id)
		var same_class_intra: bool = (
			same_squadron
			and ship_data.ship_size_tier == other.ship_data.ship_size_tier
			and not is_flagship_straggler
			and not other.is_flagship_straggler
		)

		var yields_to_other: bool = should_yield_underpass_to(other)
		var other_yields_to_me: bool = (not yields_to_other) and other.should_yield_underpass_to(self)

		# Lookahead trigger: start Phase 1 (DIVING) BEFORE reaching physical hull_radius.
		# For same-squadron neighbors, use RELATIVE closing velocity so ships moving together
		# in tight formation at equal cruise velocity never false-dive into each other.
		var lookahead_hit: bool = false
		if same_squadron:
			var rel_vel: Vector2 = velocity - other.velocity
			var dir_to_other: Vector2 = (rel_pos / dist) if dist > 0.01 else forward
			var closing_speed: float = rel_vel.dot(dir_to_other)
			if closing_speed > 10.0:
				var intra_lookahead_dist: float = closing_speed * maxf(ship_data.underpass_dive_duration, 0.25)
				var rel_dir: Vector2 = rel_vel.normalized()
				var intra_ray_end: Vector2 = global_position + rel_dir * intra_lookahead_dist
				var closest_on_rel: Vector2 = Geometry2D.get_closest_point_to_segment(
					other.global_position,
					global_position,
					intra_ray_end
				)
				if closest_on_rel.distance_to(other.global_position) < trigger_rad:
					lookahead_hit = true
		elif lookahead_dist > 10.0 and rel_pos.dot(move_dir) > 0.0:
			var closest_on_ray: Vector2 = Geometry2D.get_closest_point_to_segment(
				other.global_position,
				global_position,
				lookahead_end
			)
			if closest_on_ray.distance_to(other.global_position) < trigger_rad:
				lookahead_hit = true

		var trigger_underpass_here: bool = false
		if yields_to_other:
			if is_underpassing():
				if dist < exit_rad or lookahead_hit:
					trigger_underpass_here = true
			elif not same_class_intra:
				if dist < trigger_rad or lookahead_hit:
					trigger_underpass_here = true
			else:
				var severe_block: bool = (dist < combined_hull * 1.25) or (
					(dist_to_slot > 30.0 or allow_pt) and dist < trigger_rad * 0.78
				)
				if severe_block:
					trigger_underpass_here = true

		if trigger_underpass_here:
			result.wants_underpass = true
			if same_squadron:
				result.wants_intra_squadron_underpass = true
			else:
				result.wants_inter_squadron_underpass = true
			continue

		var other_lower: bool = other.is_lower_layer()
		if my_lower != other_lower:
			continue

		if other_yields_to_me and (other.is_underpassing() or not same_class_intra):
			continue

		# Soft tactical avoidance_radius steering scaled by Interval autonomy.
		if dist < trigger_rad:
			var soft_u: float = clampf((trigger_rad - dist) / maxf(trigger_rad - combined_hull * 0.5, 1.0), 0.0, 1.0)
			var soft_weight: float = lerpf(0.35, 0.80, autonomy_w)
			result.vector += (starboard_tangent * 0.80 + away_dir * 0.55) * (soft_u * soft_weight)
			result.urgency = maxf(result.urgency, soft_u * soft_weight)

			var fwd_dot: float = (-away_dir).dot(forward)
			if fwd_dot > 0.72 and dist < combined_hull * 1.35:
				result.forward_block = maxf(result.forward_block, clampf(soft_u * fwd_dot * 0.7, 0.0, 0.8))

		# Hard non-penetration push-out occurs ONLY at physical hull_radius on SAME altitude layer.
		if dist < combined_hull:
			result.depenetration += away_dir * (combined_hull - dist)
			result.urgency = maxf(result.urgency, 0.85)
			result.vector += away_dir * 1.2

	# 2. SectorObstacle evaluation (Rule 4: Pass-Through + 3-phase underpass penalty rules vs Detour).
	if is_inside_tree():
		var obs_margin: float = my_hull + 14.0
		var probe_vel: Vector2 = velocity if velocity.length_squared() > 16.0 else forward * (ship_data.max_speed * 0.5)
		var obs_lookahead_pt: Vector2 = global_position + move_dir * minf(lookahead_dist, 160.0)
		var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue

			if allow_pt and obs.is_passable():
				var inside_now: bool = obs.is_point_inside(global_position, my_hull + 8.0)
				var inside_hyst: bool = obs.is_point_inside(
					global_position,
					my_hull + (20.0 if is_underpassing() else 12.0)
				)
				var lookahead_obs_hit: bool = (
					lookahead_dist > 10.0 and obs.is_point_inside(obs_lookahead_pt, my_hull + 10.0)
				)
				if inside_hyst or lookahead_obs_hit:
					result.wants_underpass = true
					result.wants_obstacle_underpass = true
				if inside_now and not obs.underpass_bypasses_penalty():
					result.inside_non_bypass_obstacle = true
					result.obstacle_speed_cap_ratio = minf(
						result.obstacle_speed_cap_ratio,
						obs.get_pass_speed_cap_ratio()
					)
			else:
				var obs_avoid: Vector2 = obs.get_avoidance_vector(global_position, probe_vel, obs_margin)
				var obs_len: float = obs_avoid.length()
				if obs_len > 0.01:
					result.vector += obs_avoid * 1.5
					result.urgency = maxf(result.urgency, clampf(obs_len, 0.0, 1.0))

	result.urgency = clampf(result.urgency, 0.0, 1.0)
	return result


func _resolve_obstacle_penetration() -> void:
	if not is_inside_tree() or ship_data == null:
		return

	var allow_pt: bool = get_allow_pass_through()
	var hard_margin: float = ship_data.hull_radius + 2.0
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")

	for _pass: int in range(2):
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if allow_pt and obs.is_passable():
				continue
			if obs.is_point_inside(global_position, hard_margin):
				var safe_pt: Vector2 = obs.get_closest_exterior_point(global_position, hard_margin)
				var push_vec: Vector2 = safe_pt - global_position
				global_position = safe_pt
				if push_vec.length_squared() > 0.0001:
					var push_dir: Vector2 = push_vec.normalized()
					var inward: float = velocity.dot(-push_dir)
					if inward > 0.0:
						velocity += push_dir * inward
						current_speed = velocity.length()
```

---

## `scenes/units/SquadronAnchor.gd`

```gdscript
class_name SquadronAnchor
extends Node2D

## Kinematic Ghost Anchor with:
## - Formations: LINE, COLUMN, WEDGE, DISPERSED (min >= avoidance_radius * 1.35)
## - Intervals: CLOSE (1.0x), COMPACT (1.3x), STANDARD (1.6x default), LOOSE (2.1x), INDEPENDENT (2.6x)
## - Compositions: CAPITAL_LEAD, CRUISER_LEAD, DESTROYER_SCREEN, BALANCED, CITADEL, BULWARK
## - Flagship priority/failover, FRONT/CENTER/REAR locked-facing swap & moving Front<->Rear overtake
## - Flagship Straggler ("รั้งท้าย") state, Wait-for-Stragglers, Pass-Through obstacle rules
## - Speed Limit (25-100%), Lock Facing / Reverse (<=50%), STOP, and Arrow Pad nudge/rotate

signal roster_changed(squadron_id: int)
signal flagship_changed(squadron_id: int, new_flagship: ShipUnit)
signal state_changed(squadron_id: int)
signal wings_changed(squadron_id: int)

const STRIKE_WING_SCENE: PackedScene = preload("res://scenes/units/StrikeWingUnit.tscn")

@export var squadron_id: int = 1
@export var squadron_name: String = "SQ-1"
@export var ship_roster: Array[ShipData] = []
@export var ship_count: int = 6
@export var rank_count: int = 1
@export var ship_scene: PackedScene = preload("res://scenes/units/ShipUnit.tscn")
@export var default_ship_data: ShipData = preload("res://data/destroyer.tres")
@export var slot_spacing: float = 90.0
@export var current_formation: CommandBus.FormationType = CommandBus.FormationType.LINE
@export var current_interval: CommandBus.IntervalType = CommandBus.IntervalType.STANDARD
@export var current_composition: CommandBus.CompositionType = CommandBus.CompositionType.BALANCED
@export var flagship_position: CommandBus.FlagshipPosition = CommandBus.FlagshipPosition.FRONT
@export var wait_for_stragglers: bool = true
@export var allow_pass_through: bool = false
@export var allow_same_class_underpass: bool = true
@export var show_slot_markers: bool = true

@export_group("Co-op Instance Hooks")
@export var battle_id: int = 0
@export var owner_peer_id: int = 1
@export var controller_peer_id: int = 1

@export_group("Flagship & Straggler")
@export var designated_flagship_index: int = -1
@export var flagship_transfer_delay: float = 0.0
@export var flagship_straggler_timeout: float = 3.0
@export var flagship_swap_settle_delay: float = 0.40

@export_group("Anti-Crowding Step-and-Wait")
@export var anti_crowding_wait_sec: float = 2.5
@export var anti_crowding_step_px: float = 16.0
@export var anti_crowding_max_steps: int = 6
@export var anti_crowding_window_sec: float = 16.0

@export_group("Ghost Anchor Kinematics")
@export var cruise_speed_ratio: float = 0.8
@export var anchor_arrival_radius: float = 160.0
@export var lag_throttle_start_dist: float = 45.0
@export var lag_throttle_full_dist: float = 220.0
@export var outlier_ignore_fraction: float = 0.10
@export var min_fleet_speed_ratio: float = 0.25

var formation_spacing: float:
	get:
		return slot_spacing
	set(value):
		slot_spacing = value

var ships: Array[ShipUnit] = []
var air_wings: Array[StrikeWingUnit] = []
var flagship: ShipUnit = null
var target_facing: float = 0.0
var is_selected: bool = false
var show_tactical_overlay_visuals: bool = false
var is_flagship_straggler: bool = false
var last_replacement_rule_used: int = 0

var speed_limit_ratio: float = 1.0
var lock_facing: bool = false
var locked_facing_angle: float = 0.0
var lock_target: Node2D = null
var use_extended_slide_window: bool = false
var close_spacing_shift: float = 0.0
var dynamic_spacing_bonus: float:
	get:
		return close_spacing_shift
	set(value):
		close_spacing_shift = value

var _is_swapping_flagship: bool = false
var is_swapping_flagship: bool:
	get:
		return _is_swapping_flagship
	set(value):
		_is_swapping_flagship = value
var formation_reference_facing: float = 0.0
var flagship_swap_direction: int = 0 # +1 = REAR->FRONT, -1 = FRONT->REAR, 0 = other

var _spatial_grid: SpatialHashGrid = null
var _local_slot_offsets: Array[Vector2] = []
var _slot_class_names: Array[String] = []
var _ship_slot_indices: Array[int] = []

var _is_moving: bool = false
var _is_wheeling_in_place: bool = false
var _controlled_by_group: bool = false
var _unified_group_slots_active: bool = false
var _group_active_moving: bool = false
var _order_target_pos: Vector2 = Vector2.ZERO
var _order_target_facing: float = 0.0
var _group_final_dest_pos: Vector2 = Vector2.ZERO
var _group_final_dest_facing: float = 0.0
var _anchor_speed: float = 0.0
var _last_anchor_velocity: Vector2 = Vector2.ZERO
var _flagship_transfer_timer: float = 0.0
var _flagship_lag_timer: float = 0.0
var _flagship_swap_timer: float = 0.0
var _flagship_settle_hold_timer: float = 0.0
var _anti_crowding_steps_used: int = 0
var _anti_crowding_window_remaining: float = 0.0
var _anti_crowding_cooldown: float = 0.0
var _anti_crowding_detect_timer: float = 0.0
var _is_tearing_down: bool = false

var _active_path_pass_through: bool = false
var _waypoint_queue: Array[Dictionary] = []
var _path_points: Array[Vector2] = []
var _path_cum_lengths: Array[float] = []
var _path_total_length: float = 0.0
var _path_distance: float = 0.0


func _ready() -> void:
	target_facing = wrapf(rotation, -PI, PI)
	rotation = target_facing
	_order_target_pos = global_position
	_order_target_facing = target_facing
	_group_final_dest_pos = global_position
	_group_final_dest_facing = target_facing
	locked_facing_angle = target_facing
	formation_reference_facing = target_facing

	CommandBus.squadron_move_ordered.connect(_on_squadron_move_ordered)
	CommandBus.squadron_formation_ordered.connect(_on_squadron_formation_ordered)
	CommandBus.squadron_rank_ordered.connect(_on_squadron_rank_ordered)
	CommandBus.squadron_interval_ordered.connect(_on_squadron_interval_ordered)
	CommandBus.squadron_composition_ordered.connect(_on_squadron_composition_ordered)
	CommandBus.squadron_wait_toggle_ordered.connect(_on_squadron_wait_toggle_ordered)
	CommandBus.squadron_pass_through_ordered.connect(_on_squadron_pass_through_ordered)
	CommandBus.squadron_flagship_pos_ordered.connect(_on_squadron_flagship_pos_ordered)
	CommandBus.squadron_speed_limit_ordered.connect(_on_squadron_speed_limit_ordered)
	CommandBus.squadron_lock_facing_ordered.connect(_on_squadron_lock_facing_ordered)
	CommandBus.squadron_lock_target_ordered.connect(_on_squadron_lock_target_ordered)
	CommandBus.squadron_stop_ordered.connect(_on_squadron_stop_ordered)
	CommandBus.squadron_nudge_ordered.connect(_on_squadron_nudge_ordered)
	CommandBus.squadron_rotate_ordered.connect(_on_squadron_rotate_ordered)

	_spawn_ships()

	var spawned_count: int = ships.size()
	if spawned_count > 10 and rank_count == 1:
		rank_count = 2
	rank_count = clampi(rank_count, 1, maxi(spawned_count, 1))

	select_flagship(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, true)
	_rebuild_carrier_wings()


func _exit_tree() -> void:
	_is_tearing_down = true
	if CommandBus.squadron_move_ordered.is_connected(_on_squadron_move_ordered):
		CommandBus.squadron_move_ordered.disconnect(_on_squadron_move_ordered)
	if CommandBus.squadron_formation_ordered.is_connected(_on_squadron_formation_ordered):
		CommandBus.squadron_formation_ordered.disconnect(_on_squadron_formation_ordered)
	if CommandBus.squadron_rank_ordered.is_connected(_on_squadron_rank_ordered):
		CommandBus.squadron_rank_ordered.disconnect(_on_squadron_rank_ordered)
	if CommandBus.squadron_interval_ordered.is_connected(_on_squadron_interval_ordered):
		CommandBus.squadron_interval_ordered.disconnect(_on_squadron_interval_ordered)
	if CommandBus.squadron_composition_ordered.is_connected(_on_squadron_composition_ordered):
		CommandBus.squadron_composition_ordered.disconnect(_on_squadron_composition_ordered)
	if CommandBus.squadron_wait_toggle_ordered.is_connected(_on_squadron_wait_toggle_ordered):
		CommandBus.squadron_wait_toggle_ordered.disconnect(_on_squadron_wait_toggle_ordered)
	if CommandBus.squadron_pass_through_ordered.is_connected(_on_squadron_pass_through_ordered):
		CommandBus.squadron_pass_through_ordered.disconnect(_on_squadron_pass_through_ordered)
	if CommandBus.squadron_flagship_pos_ordered.is_connected(_on_squadron_flagship_pos_ordered):
		CommandBus.squadron_flagship_pos_ordered.disconnect(_on_squadron_flagship_pos_ordered)
	if CommandBus.squadron_speed_limit_ordered.is_connected(_on_squadron_speed_limit_ordered):
		CommandBus.squadron_speed_limit_ordered.disconnect(_on_squadron_speed_limit_ordered)
	if CommandBus.squadron_lock_facing_ordered.is_connected(_on_squadron_lock_facing_ordered):
		CommandBus.squadron_lock_facing_ordered.disconnect(_on_squadron_lock_facing_ordered)
	if CommandBus.squadron_lock_target_ordered.is_connected(_on_squadron_lock_target_ordered):
		CommandBus.squadron_lock_target_ordered.disconnect(_on_squadron_lock_target_ordered)
	if CommandBus.squadron_stop_ordered.is_connected(_on_squadron_stop_ordered):
		CommandBus.squadron_stop_ordered.disconnect(_on_squadron_stop_ordered)
	if CommandBus.squadron_nudge_ordered.is_connected(_on_squadron_nudge_ordered):
		CommandBus.squadron_nudge_ordered.disconnect(_on_squadron_nudge_ordered)
	if CommandBus.squadron_rotate_ordered.is_connected(_on_squadron_rotate_ordered):
		CommandBus.squadron_rotate_ordered.disconnect(_on_squadron_rotate_ordered)


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_squadron_physics(step_dt)


func _step_squadron_physics(delta: float) -> void:
	if _flagship_transfer_timer > 0.0:
		_flagship_transfer_timer = maxf(_flagship_transfer_timer - delta, 0.0)

	_prune_invalid_ships()
	if ships.is_empty():
		return

	if flagship == null or not is_instance_valid(flagship):
		select_flagship(false)

	# Continuous target-tracking Lock Facing update.
	if lock_facing and lock_target != null:
		if not is_instance_valid(lock_target) or not lock_target.is_inside_tree():
			lock_target = null
			state_changed.emit(squadron_id)
		elif not _controlled_by_group:
			var tracked_angle: float = compute_lock_facing_toward(global_position, lock_target)
			locked_facing_angle = tracked_angle
			rotation = tracked_angle
			target_facing = tracked_angle
			_order_target_facing = tracked_angle

	_update_flagship_swap_completion(delta)
	_update_flagship_straggler_state(delta)
	_update_anti_crowding_spacing(delta)

	if _controlled_by_group:
		return

	var prev_pos: Vector2 = global_position
	var prev_rot: float = rotation

	if _controlled_by_group and _unified_group_slots_active:
		return
	if _is_moving:
		_step_bezier_path(delta)
	elif _is_wheeling_in_place:
		_step_wheel_in_place(delta)

	var safe_delta: float = maxf(delta, 0.0001)
	var anchor_vel: Vector2 = (global_position - prev_pos) / safe_delta
	var anchor_omega: float = angle_difference(prev_rot, rotation) / safe_delta
	_last_anchor_velocity = anchor_vel

	_broadcast_slots(anchor_vel, anchor_omega, false)


func _draw() -> void:
	if not show_slot_markers:
		return
	# Clean Unselected Screen Rule: hide Ghost Anchor & slot markers unless selected or holding Spacebar.
	if not is_selected and not show_tactical_overlay_visuals:
		return

	var marker_color: Color = Color(0.0, 0.90, 1.0, 0.42) if is_selected else Color(0.0, 0.85, 1.0, 0.24)
	var bow_color: Color = Color(0.0, 0.96, 1.0, 0.68) if is_selected else Color(0.0, 0.90, 1.0, 0.38)

	for offset: Vector2 in _local_slot_offsets:
		draw_arc(offset, 7.5, 0.0, TAU, 16, marker_color, 1.5, true)
		draw_line(offset + Vector2(7.5, 0.0), offset + Vector2(15.0, 0.0), bow_color, 1.5, true)


func set_spatial_grid(grid: SpatialHashGrid) -> void:
	_spatial_grid = grid
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.set_spatial_grid(grid)


func is_command_locked() -> bool:
	return _flagship_transfer_timer > 0.0


func is_squadron_active_moving() -> bool:
	return _is_moving or _is_wheeling_in_place or _group_active_moving


func has_active_order() -> bool:
	return _is_moving or _is_wheeling_in_place or _group_active_moving or _controlled_by_group or not _waypoint_queue.is_empty()


func get_effective_pass_through() -> bool:
	if _is_moving:
		return _active_path_pass_through
	return allow_pass_through


func get_queued_waypoints() -> Array[Dictionary]:
	return _waypoint_queue


func clear_waypoint_queue() -> void:
	_waypoint_queue.clear()


func get_active_path_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if _controlled_by_group:
		out.append(global_position)
		out.append(_group_final_dest_pos)
		return out
	for pt: Vector2 in _path_points:
		out.append(pt)
	return out


func get_final_order_pos() -> Vector2:
	if _controlled_by_group:
		return _group_final_dest_pos
	if not _waypoint_queue.is_empty():
		return _waypoint_queue[_waypoint_queue.size() - 1]["pos"] as Vector2
	return _order_target_pos if has_active_order() else global_position


func get_final_order_facing() -> float:
	if lock_facing:
		if _controlled_by_group:
			return _group_final_dest_facing
		if lock_target != null and is_instance_valid(lock_target):
			return compute_lock_facing_toward(get_final_order_pos(), lock_target)
		return locked_facing_angle
	if _controlled_by_group:
		return _group_final_dest_facing
	if not _waypoint_queue.is_empty():
		return float(_waypoint_queue[_waypoint_queue.size() - 1]["facing"])
	return _order_target_facing if has_active_order() else rotation


func compute_lock_facing_toward(from_pos: Vector2, target_node: Node2D) -> float:
	if target_node == null or not is_instance_valid(target_node):
		return locked_facing_angle
	var diff: Vector2 = target_node.global_position - from_pos
	if diff.length_squared() < 1.0:
		return locked_facing_angle
	return diff.angle()


func get_expected_facing_at_pos(dest_pos: Vector2) -> float:
	if not lock_facing:
		return rotation
	if lock_target != null and is_instance_valid(lock_target):
		return compute_lock_facing_toward(dest_pos, lock_target)
	return locked_facing_angle


func get_lock_target_display_name() -> String:
	if lock_target == null or not is_instance_valid(lock_target):
		return ""
	if lock_target is DummyTarget:
		return (lock_target as DummyTarget).display_name
	if lock_target is SquadronAnchor:
		return (lock_target as SquadronAnchor).squadron_name
	if lock_target is SectorObstacle:
		var obs: SectorObstacle = lock_target as SectorObstacle
		if obs.obstacle_data != null and not obs.obstacle_data.obstacle_name.is_empty():
			return obs.obstacle_data.obstacle_name
	return lock_target.name


func set_group_order_destination_metadata(dest_pos: Vector2, dest_facing: float) -> void:
	_group_final_dest_pos = dest_pos
	_group_final_dest_facing = dest_facing


func set_selected(selected: bool) -> void:
	is_selected = selected
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.set_squadron_selected(selected)
	queue_redraw()


func set_tactical_overlay_visible(visible_flag: bool) -> void:
	if show_tactical_overlay_visuals != visible_flag:
		show_tactical_overlay_visuals = visible_flag
		for wing: StrikeWingUnit in air_wings:
			if is_instance_valid(wing):
				wing.set_tactical_overlay_visible(visible_flag)
		queue_redraw()


func is_ghost_anchor_visible() -> bool:
	return show_slot_markers and (is_selected or show_tactical_overlay_visuals)


func set_group_controlled(active: bool) -> void:
	_controlled_by_group = active
	if active:
		_is_moving = false
		_is_wheeling_in_place = false
	else:
		_unified_group_slots_active = false
		_group_active_moving = false
		_anchor_speed = 0.0


func set_unified_group_slots_active(active: bool) -> void:
	_unified_group_slots_active = active


func is_unified_group_slots_active() -> bool:
	return _unified_group_slots_active


func drive_unified_group_ships(
	ship_slots: Dictionary,
	group_rot: float,
	group_lin_vel: Vector2,
	group_moving: bool
) -> void:
	rotation = wrapf(group_rot, -PI, PI)
	target_facing = rotation
	_order_target_facing = rotation
	_group_active_moving = group_moving
	_anchor_speed = group_lin_vel.length()
	_last_anchor_velocity = group_lin_vel

	var avg_pos: Vector2 = Vector2.ZERO
	var valid_count: int = 0

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		var sid: int = ship.get_instance_id()
		if not ship_slots.has(sid):
			continue
		var info: Dictionary = ship_slots[sid] as Dictionary
		var w_pos: Vector2 = info["pos"] as Vector2
		var w_vel: Vector2 = info["vel"] as Vector2
		avg_pos += w_pos
		valid_count += 1
		ship.set_target_slot(w_pos, rotation, w_vel)
	if valid_count > 0:
		global_position = avg_pos / float(valid_count)
		_order_target_pos = global_position


func drive_from_group_anchor(
	world_pos: Vector2,
	world_rot: float,
	linear_vel: Vector2,
	omega: float,
	group_moving: bool
) -> void:
	global_position = world_pos
	if lock_facing:
		if lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = wrapf(world_rot, -PI, PI)
		rotation = locked_facing_angle
	else:
		rotation = wrapf(world_rot, -PI, PI)
	target_facing = rotation
	_order_target_pos = world_pos
	_order_target_facing = rotation
	_group_active_moving = group_moving
	_anchor_speed = linear_vel.length()
	_last_anchor_velocity = linear_vel
	_broadcast_slots(linear_vel, omega, false)


func prepare_for_group_move(start_facing_override: float = NAN) -> void:
	# New Move order immediately releases any Flagship swap facing lock and resets extended Arrow Pad slide.
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false
	_waypoint_queue.clear()
	if not is_nan(start_facing_override) and not lock_facing:
		rotation = wrapf(start_facing_override, -PI, PI)
		target_facing = rotation
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)


## Layer 1 Dynamic Per-Squadron CLOSE Baseline:
## Derived from actual alive roster's hull_radius and avoidance_radius so mixed BB+DD Squadrons
## automatically start with a wider CLOSE baseline than all-Destroyer Squadrons.
func get_dynamic_close_baseline() -> float:
	var max_hull: float = _get_max_hull_radius()
	var max_avoid: float = _get_max_avoidance_radius()
	var hull_floor: float = max_hull * 2.8
	var avoid_floor: float = max_avoid * 1.15
	return maxf(slot_spacing * 0.70, maxf(hull_floor, avoid_floor))


## Strictly monotonic Interval multipliers derived from dynamic CLOSE baseline:
## Guarantees CLOSE < COMPACT < STANDARD < LOOSE < INDEPENDENT ALWAYS (even after close_spacing_shift).
func get_interval_multiplier(interval: CommandBus.IntervalType = current_interval) -> float:
	match interval:
		CommandBus.IntervalType.CLOSE:
			return 1.00
		CommandBus.IntervalType.COMPACT:
			return 1.25
		CommandBus.IntervalType.STANDARD:
			return 1.55
		CommandBus.IntervalType.LOOSE:
			return 2.00
		CommandBus.IntervalType.INDEPENDENT:
			return 2.50
	return 1.55


func get_interval_spacing(interval: CommandBus.IntervalType = current_interval) -> float:
	var effective_close: float = get_dynamic_close_baseline() + close_spacing_shift
	return effective_close * get_interval_multiplier(interval)


func get_autonomy_weight() -> float:
	if current_formation == CommandBus.FormationType.DISPERSED:
		return 1.0
	match current_interval:
		CommandBus.IntervalType.CLOSE:
			return 0.15
		CommandBus.IntervalType.COMPACT:
			return 0.30
		CommandBus.IntervalType.STANDARD:
			return 0.45
		CommandBus.IntervalType.LOOSE:
			return 0.72
		CommandBus.IntervalType.INDEPENDENT:
			return 1.0
	return 0.45


func get_alive_ship_count() -> int:
	_prune_invalid_ships()
	return ships.size()


func get_current_anchor_speed() -> float:
	return _anchor_speed


func get_squadron_current_max_speed() -> float:
	return _get_min_ship_max_speed()


func get_reverse_speed_cap() -> float:
	var min_rev: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_rev = minf(min_rev, ship.ship_data.max_speed * ship.ship_data.reverse_speed_ratio)
	return min_rev if min_rev < INF else 75.0


## Base cruise ceiling respecting 80% slowest ship, <= 85% Flagship max_speed,
## user speed_limit_ratio, and temporary slow-down during moving REAR -> FRONT Flagship swap.
func get_squadron_cruise_speed_ceiling() -> float:
	var min_max: float = _get_min_ship_max_speed()
	var cruise: float = cruise_speed_ratio * min_max
	if flagship != null and is_instance_valid(flagship) and flagship.ship_data != null:
		cruise = minf(cruise, 0.85 * flagship.ship_data.max_speed)
	cruise = minf(cruise, min_max * speed_limit_ratio)

	# Moving REAR -> FRONT swap: Squadron temporarily slows to ~38% so Flagship overtakes forward.
	if is_swapping_flagship and flagship_swap_direction == 1:
		cruise = minf(cruise, min_max * 0.38)

	return cruise


func get_fleet_avg_max_speed() -> float:
	var sum_speed: float = 0.0
	var count: int = 0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			sum_speed += ship.ship_data.max_speed
			count += 1
	return (sum_speed / float(count)) if count > 0 else 150.0


func get_min_fleet_speed() -> float:
	return min_fleet_speed_ratio * get_fleet_avg_max_speed()


func get_straggler_regulated_speed() -> float:
	return _compute_straggler_regulated_speed(
		get_squadron_cruise_speed_ceiling(),
		get_min_fleet_speed()
	)


func get_formation_width() -> float:
	if _local_slot_offsets.is_empty():
		return get_interval_spacing(current_interval)
	var min_y: float = INF
	var max_y: float = -INF
	for v: Vector2 in _local_slot_offsets:
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)
	return (max_y - min_y) + _get_max_hull_radius() * 2.4


## Returns structured tactical & future M2/M3 combat summary for the Bottom-Right Unit Profile HUD.
func get_combat_summary() -> Dictionary:
	_prune_invalid_ships()
	var total_ships: int = ships.size()
	var speed_sum: float = 0.0
	var evasion_sum: float = 0.0
	var min_traverse: float = INF
	var ship_counts: Dictionary = {}

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		speed_sum += ship.current_speed
		var cls_name: String = _get_ship_class_name(ship)
		ship_counts[cls_name] = int(ship_counts.get(cls_name, 0)) + 1
		if ship.ship_data != null:
			evasion_sum += ship.ship_data.base_evasion_chance
			min_traverse = minf(min_traverse, ship.ship_data.base_traverse_speed)

	var avg_speed: float = (speed_sum / float(total_ships)) if total_ships > 0 else 0.0
	var avg_evasion: float = (evasion_sum / float(total_ships)) if total_ships > 0 else 0.0
	var traverse_speed: float = min_traverse if (total_ships > 0 and min_traverse < INF) else 0.0

	var speed_mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("speed_limit", "Speed Order", StatModifierPipeline.OpType.MULT, speed_limit_ratio),
	]
	var effective_max_speed: float = StatModifierPipeline.evaluate(
		get_squadron_current_max_speed(),
		speed_mods,
		0.0,
		INF
	)

	return {
		"avg_speed": avg_speed,
		"effective_max_speed": effective_max_speed,
		"ship_counts": ship_counts,
		"total_ships": total_ships,
		"avg_heat": 0.0,
		"weapon_summary": {},
		"avg_evasion": avg_evasion,
		"traverse_speed": traverse_speed,
	}


func get_class_counts() -> Vector3i:
	var destroyers: int = 0
	var cruisers: int = 0
	var battleships: int = 0
	for ship: ShipUnit in ships:
		if not is_instance_valid(ship) or ship.ship_data == null:
			continue
		if ship.ship_data.is_carrier:
			continue
		match ship.ship_data.ship_size_tier:
			1:
				destroyers += 1
			2:
				cruisers += 1
			3:
				battleships += 1
			_:
				destroyers += 1
	return Vector3i(destroyers, cruisers, battleships)


func get_carrier_count() -> int:
	var count: int = 0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null and ship.ship_data.is_carrier:
			count += 1
	return count


func has_carriers() -> bool:
	return get_carrier_count() > 0 or not get_air_wings().is_empty()


func get_air_wings() -> Array[StrikeWingUnit]:
	var valid: Array[StrikeWingUnit] = []
	for wing: StrikeWingUnit in air_wings:
		if is_instance_valid(wing) and not wing.is_queued_for_deletion():
			valid.append(wing)
	if valid.size() != air_wings.size():
		air_wings = valid
	return valid


func get_doctrine_summary() -> String:
	var f_str: String = ["LINE", "COL", "WEDGE", "DISP"][int(current_formation)]
	var i_str: String = ["CLS", "CMP", "STD", "LSE", "IND"][int(current_interval)]
	var c_str: String = ["CAP", "CRU", "DD", "BAL", "CIT", "BUL"][int(current_composition)]
	return "%s | %s | %s" % [f_str, i_str, c_str]


func respawn_with_roster(new_roster: Array[ShipData]) -> void:
	if new_roster.is_empty():
		return

	_is_tearing_down = true
	_clear_air_wings()
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.queue_free()
	ships.clear()
	flagship = null
	is_flagship_straggler = false
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	_arm_anti_crowding_window(true)
	_waypoint_queue.clear()
	_flagship_lag_timer = 0.0
	_is_moving = false
	_is_wheeling_in_place = false
	_controlled_by_group = false
	_group_active_moving = false
	_anchor_speed = 0.0
	_is_tearing_down = false

	ship_roster = new_roster.duplicate()
	ship_count = ship_roster.size()
	_spawn_ships()

	rank_count = clampi(rank_count, 1, maxi(ships.size(), 1))
	if ships.size() > 10 and rank_count == 1:
		rank_count = 2

	select_flagship(false)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, true)
	_rebuild_carrier_wings()

	roster_changed.emit(squadron_id)
	state_changed.emit(squadron_id)
	queue_redraw()


func select_flagship(allow_designated: bool = false) -> void:
	_prune_invalid_ships()
	if ships.is_empty():
		flagship = null
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		flagship_changed.emit(squadron_id, null)
		return

	var chosen: ShipUnit = null
	if allow_designated and designated_flagship_index >= 0 and designated_flagship_index < ships.size():
		chosen = ships[designated_flagship_index]
	else:
		var highest_tier: int = -999999
		for ship: ShipUnit in ships:
			var tier: int = ship.ship_data.ship_size_tier if ship.ship_data != null else 1
			if tier > highest_tier:
				highest_tier = tier

		var candidates: Array[ShipUnit] = []
		for ship: ShipUnit in ships:
			var tier: int = ship.ship_data.ship_size_tier if ship.ship_data != null else 1
			if tier == highest_tier:
				candidates.append(ship)

		if not candidates.is_empty():
			chosen = candidates.pick_random()

	flagship = chosen
	is_flagship_straggler = false
	_flagship_lag_timer = 0.0
	for ship: ShipUnit in ships:
		ship.set_is_flagship(ship == flagship)
		ship.set_flagship_straggler(false)
		ship.set_squadron_flagship(flagship)

	flagship_changed.emit(squadron_id, flagship)
	state_changed.emit(squadron_id)


func clamp_point_outside_obstacles(
	point: Vector2,
	margin: float = -1.0,
	pass_through_override: int = -1
) -> Vector2:
	if not is_inside_tree():
		return point

	var resolved_margin: float = margin if margin > 0.0 else _get_anchor_obstacle_margin()
	var use_pass_through: bool = allow_pass_through if pass_through_override == -1 else (pass_through_override == 1)
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	var clamped: Vector2 = point

	for _pass: int in range(3):
		var moved: bool = false
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if use_pass_through and obs.is_passable():
				continue
			if obs.is_point_inside(clamped, resolved_margin):
				clamped = obs.get_closest_exterior_point(clamped, resolved_margin)
				moved = true
		if not moved:
			break

	return clamped


func should_flip_in_place_start(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> bool:
	if lock_facing:
		return false

	var chord: Vector2 = end_pos - start_pos
	var dist: float = chord.length()
	var facing_change: float = absf(angle_difference(start_facing, end_facing))

	if dist < maxf(slot_spacing * 0.75, 48.0) and facing_change >= deg_to_rad(115.0):
		return true

	if dist >= 8.0:
		var start_dir: Vector2 = Vector2.RIGHT.rotated(start_facing)
		var chord_dir: Vector2 = chord / dist
		if chord_dir.dot(start_dir) < -0.45 and facing_change >= deg_to_rad(115.0):
			return true

	return false


func build_bezier_control_points(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> Array[Vector2]:
	var p0: Vector2 = start_pos
	var p3: Vector2 = end_pos
	var chord: Vector2 = p3 - p0
	var dist: float = chord.length()

	var effective_start_facing: float = start_facing
	if should_flip_in_place_start(start_pos, start_facing, end_pos, end_facing):
		effective_start_facing = wrapf(start_facing + PI, -PI, PI)

	var start_dir: Vector2 = Vector2.RIGHT.rotated(effective_start_facing)
	var end_dir: Vector2 = Vector2.RIGHT.rotated(end_facing)
	var handle: float = clampf(dist * 0.38, 30.0, 480.0)

	var p1: Vector2 = p0 + start_dir * handle
	var p2: Vector2 = p3 - end_dir * handle

	if dist >= 8.0:
		var chord_dir: Vector2 = chord / dist
		if chord_dir.dot(start_dir) < -0.85 and end_dir.dot(start_dir) > 0.5:
			var starboard: Vector2 = Vector2(-start_dir.y, start_dir.x)
			p1 += starboard * (handle * 0.45)

	var points: Array[Vector2] = [p0, p1, p2, p3]
	return points


func sample_predicted_path(
	end_pos: Vector2,
	end_facing: float,
	segments: int = 36,
	from_queue_tail: bool = false
) -> PackedVector2Array:
	var origin_pos: Vector2 = get_final_order_pos() if (from_queue_tail and has_active_order()) else global_position
	var origin_facing: float = get_final_order_facing() if (from_queue_tail and has_active_order()) else rotation
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var start_f: float = (clamped_end - origin_pos).angle() if (lock_facing and origin_pos.distance_to(clamped_end) >= 8.0) else origin_facing
	var end_f: float = (clamped_end - origin_pos).angle() if (lock_facing and origin_pos.distance_to(clamped_end) >= 8.0) else end_facing
	var raw_points: Array[Vector2] = _generate_path_samples(
		origin_pos,
		start_f,
		clamped_end,
		end_f,
		maxi(segments, 4)
	)
	var result: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in raw_points:
		result.append(pt)
	return result


func get_preview_slot_positions(end_pos: Vector2, end_facing: float) -> Array[Vector2]:
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var offsets: Array[Vector2] = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	var world_slots: Array[Vector2] = []
	for offset: Vector2 in offsets:
		world_slots.append(clamped_end + offset.rotated(end_facing))
	return world_slots


func get_preview_ship_ghosts(end_pos: Vector2, end_facing: float) -> Array[Dictionary]:
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var offsets: Array[Vector2] = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	var ghosts: Array[Dictionary] = []
	var count: int = mini(ships.size(), offsets.size())
	for i: int in range(count):
		var ship: ShipUnit = ships[i]
		if not is_instance_valid(ship):
			continue
		var slot_idx: int = _ship_slot_indices[i] if i < _ship_slot_indices.size() else i
		slot_idx = clampi(slot_idx, 0, offsets.size() - 1)
		var world_slot: Vector2 = clamped_end + offsets[slot_idx].rotated(end_facing)
		var v_scale: float = ship.ship_data.visual_scale if ship.ship_data != null else 1.0
		ghosts.append({
			"pos": world_slot,
			"facing": end_facing,
			"scale": v_scale,
			"is_flagship": ship.is_flagship,
		})
	return ghosts


func compute_formation_offsets(
	count: int,
	formation: CommandBus.FormationType,
	ranks: int,
	interval: CommandBus.IntervalType = current_interval
) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	if count <= 0:
		return offsets

	var safe_ranks: int = clampi(ranks, 1, count)
	var spacing: float = get_interval_spacing(interval)

	match formation:
		CommandBus.FormationType.LINE:
			var base_per_rank: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var center_rank: float = float(safe_ranks - 1) * 0.5

			for r: int in range(safe_ranks):
				var cols: int = base_per_rank + (1 if r < remainder else 0)
				var x_pos: float = (center_rank - float(r)) * spacing
				var center_col: float = float(cols - 1) * 0.5
				for c: int in range(cols):
					var y_pos: float = (float(c) - center_col) * spacing
					offsets.append(Vector2(x_pos, y_pos))

		CommandBus.FormationType.COLUMN:
			var base_per_col: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var center_col: float = float(safe_ranks - 1) * 0.5

			for col: int in range(safe_ranks):
				var rows: int = base_per_col + (1 if col < remainder else 0)
				var y_pos: float = (float(col) - center_col) * spacing
				var center_row: float = float(rows - 1) * 0.5
				for r: int in range(rows):
					var x_pos: float = (center_row - float(r)) * spacing
					offsets.append(Vector2(x_pos, y_pos))

		CommandBus.FormationType.WEDGE:
			var raw_offsets: Array[Vector2] = []
			var base_per_layer: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var wing_step_x: float = spacing * 0.75
			var wing_step_y: float = spacing * 0.85
			var layer_step_x: float = spacing * 1.25
			var sum_x: float = 0.0

			for layer: int in range(safe_ranks):
				var layer_ships: int = base_per_layer + (1 if layer < remainder else 0)
				var layer_front_x: float = -float(layer) * layer_step_x

				if layer_ships % 2 == 1:
					raw_offsets.append(Vector2(layer_front_x, 0.0))
					sum_x += layer_front_x
					var pairs: int = floori(float(layer_ships - 1) * 0.5)
					for k: int in range(1, pairs + 1):
						var px: float = layer_front_x - float(k) * wing_step_x
						var py: float = float(k) * wing_step_y
						raw_offsets.append(Vector2(px, py))
						raw_offsets.append(Vector2(px, -py))
						sum_x += px * 2.0
				else:
					var pairs: int = floori(float(layer_ships) * 0.5)
					for k: int in range(pairs):
						var step_factor: float = float(k) + 0.5
						var px: float = layer_front_x - step_factor * wing_step_x
						var py: float = step_factor * wing_step_y
						raw_offsets.append(Vector2(px, py))
						raw_offsets.append(Vector2(px, -py))
						sum_x += px * 2.0

			var mean_x: float = sum_x / float(count)
			for raw: Vector2 in raw_offsets:
				offsets.append(Vector2(raw.x - mean_x, raw.y))

		CommandBus.FormationType.DISPERSED:
			# Organic scattered layout with HARD minimum pairwise spacing >= avoidance_radius * 1.35
			# even when paired with IntervalType.CLOSE.
			var min_dispersed_sep: float = maxf(_get_max_avoidance_radius() * 1.38, spacing * 0.95)
			var golden_angle: float = 2.39996323
			for i: int in range(count):
				if i == 0:
					offsets.append(Vector2.ZERO)
				else:
					var r: float = min_dispersed_sep * 0.72 * sqrt(float(i))
					var theta: float = float(i) * golden_angle + float(squadron_id) * 0.47
					var jitter_r: float = sin(float(i * 17 + squadron_id * 11)) * (min_dispersed_sep * 0.12)
					offsets.append(Vector2(cos(theta), sin(theta)) * (r + jitter_r))

			# Relaxation pass mathematically guarantees pairwise distance >= avoidance_radius * 1.35.
			var target_sep: float = maxf(_get_max_avoidance_radius() * 1.38, min_dispersed_sep)
			for _iter: int in range(28):
				var moved_any: bool = false
				for i: int in range(count):
					for j: int in range(i + 1, count):
						var diff: Vector2 = offsets[j] - offsets[i]
						var d: float = diff.length()
						if d < target_sep:
							var push_dir: Vector2 = (
								diff / d
								if d > 0.001
								else Vector2.RIGHT.rotated(float(i + j) * 1.1)
							)
							var half_push: float = (target_sep - d) * 0.52
							offsets[i] -= push_dir * half_push
							offsets[j] += push_dir * half_push
							moved_any = true
				if not moved_any:
					break

			var centroid: Vector2 = Vector2.ZERO
			for v: Vector2 in offsets:
				centroid += v
			centroid /= float(count)
			for i: int in range(count):
				offsets[i] -= centroid

	return offsets


func get_assigned_slot_index(ship_index: int) -> int:
	if ship_index < 0 or ship_index >= _ship_slot_indices.size():
		return -1
	return _ship_slot_indices[ship_index]


func get_ship_world_slot(ship: ShipUnit) -> Vector2:
	var idx: int = ships.find(ship)
	if idx == -1 or idx >= _ship_slot_indices.size():
		return global_position
	var slot_idx: int = _ship_slot_indices[idx]
	if slot_idx < 0 or slot_idx >= _local_slot_offsets.size():
		return global_position
	return global_position + _local_slot_offsets[slot_idx].rotated(rotation)


func _spawn_ships() -> void:
	if ship_scene == null:
		push_error("SquadronAnchor '%s' has no ship_scene assigned." % name)
		return

	var spawn_list: Array[ShipData] = []
	if not ship_roster.is_empty():
		for data: ShipData in ship_roster:
			spawn_list.append(data if data != null else default_ship_data)
	else:
		for _i: int in range(ship_count):
			spawn_list.append(default_ship_data)

	for i: int in range(spawn_list.size()):
		var instance: Node = ship_scene.instantiate()
		var ship: ShipUnit = instance as ShipUnit
		if ship == null:
			push_error("SquadronAnchor '%s': ship_scene root must be ShipUnit." % name)
			instance.queue_free()
			continue

		ship.name = "%s_Ship_%d" % [squadron_name, i]
		ship.squadron_id = squadron_id
		ship.ship_index = i
		ship.owner_squadron = self
		ship.ship_data = spawn_list[i]
		ship.top_level = true
		add_child(ship)
		ship.apply_ship_data_visuals()
		ship.set_squadron_selected(is_selected)
		ship.set_spatial_grid(_spatial_grid)
		ship.tree_exiting.connect(_on_ship_exiting.bind(ship))
		ships.append(ship)

	for ship: ShipUnit in ships:
		ship.set_peer_ships(ships)


func _on_ship_exiting(removed_ship: ShipUnit) -> void:
	if _is_tearing_down:
		return

	var idx: int = ships.find(removed_ship)
	if idx == -1:
		return

	ships.remove_at(idx)
	for i: int in range(ships.size()):
		ships[i].ship_index = i

	if removed_ship.ship_data != null and removed_ship.ship_data.is_carrier:
		_handle_carrier_ship_removed(removed_ship)

	var was_flagship: bool = (removed_ship == flagship)
	if was_flagship:
		flagship = null
		is_flagship_straggler = false
		is_swapping_flagship = false
		flagship_swap_direction = 0
		_flagship_lag_timer = 0.0
		if flagship_transfer_delay > 0.0:
			_flagship_transfer_timer = flagship_transfer_delay

	if not ships.is_empty():
		rank_count = clampi(rank_count, 1, ships.size())
		_rebuild_formation_geometry()
		if was_flagship:
			select_flagship(false)
		_assign_slots_by_composition(false)
		_broadcast_slots(Vector2.ZERO, 0.0, false)
	else:
		_local_slot_offsets.clear()
		_slot_class_names.clear()
		_ship_slot_indices.clear()
		if was_flagship:
			flagship_changed.emit(squadron_id, null)

	roster_changed.emit(squadron_id)
	state_changed.emit(squadron_id)
	queue_redraw()


func _prune_invalid_ships() -> void:
	var changed: bool = false
	for i: int in range(ships.size() - 1, -1, -1):
		if not is_instance_valid(ships[i]) or ships[i].is_queued_for_deletion():
			ships.remove_at(i)
			changed = true

	if changed:
		for i: int in range(ships.size()):
			ships[i].ship_index = i
		if not ships.is_empty():
			rank_count = clampi(rank_count, 1, ships.size())
			_rebuild_formation_geometry()
			_assign_slots_by_composition(false)
		roster_changed.emit(squadron_id)


func _on_squadron_move_ordered(
	order_squadron_id: int,
	target_position: Vector2,
	order_facing: float,
	queue_order: bool = false
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	# If Shift-queuing onto an already-active Squadron order, append pre-computed segment with Pass-Through snapshot.
	if queue_order and has_active_order() and not _controlled_by_group:
		var seg_start_pos: Vector2 = get_final_order_pos()
		var seg_start_facing: float = get_final_order_facing()
		var safe_queued_target: Vector2 = clamp_point_outside_obstacles(target_position)
		var clean_queued_facing: float = (
			get_expected_facing_at_pos(safe_queued_target)
			if lock_facing
			else wrapf(order_facing, -PI, PI)
		)
		var q_start_f: float = (
			(safe_queued_target - seg_start_pos).angle()
			if (lock_facing and seg_start_pos.distance_to(safe_queued_target) >= 8.0)
			else seg_start_facing
		)
		var q_end_f: float = (
			(safe_queued_target - seg_start_pos).angle()
			if (lock_facing and seg_start_pos.distance_to(safe_queued_target) >= 8.0)
			else clean_queued_facing
		)
		var precomputed_pts: Array[Vector2] = _generate_path_samples(
			seg_start_pos,
			q_start_f,
			safe_queued_target,
			q_end_f,
			48,
			allow_pass_through,
			true
		)
		_waypoint_queue.append({
			"pos": safe_queued_target,
			"facing": clean_queued_facing,
			"path_points": precomputed_pts,
			"pass_through": allow_pass_through,
		})
		state_changed.emit(squadron_id)
		queue_redraw()
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	# Issuing a new Move order immediately releases any Flagship swap facing lock
	# and resets the extended 5.0s Arrow Pad slide window back to standard 2.0s.
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false

	var safe_target: Vector2 = clamp_point_outside_obstacles(target_position)
	var clean_facing: float = (
		get_expected_facing_at_pos(safe_target)
		if lock_facing
		else wrapf(order_facing, -PI, PI)
	)
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
	_order_target_pos = safe_target
	_order_target_facing = clean_facing
	target_facing = clean_facing
	_active_path_pass_through = allow_pass_through

	var dist: float = global_position.distance_to(safe_target)
	var flip_start: bool = should_flip_in_place_start(
		global_position,
		rotation,
		safe_target,
		clean_facing
	)

	if dist < 8.0:
		_is_moving = false
		_anchor_speed = 0.0
		global_position = safe_target
		if lock_facing:
			rotation = locked_facing_angle
			_is_wheeling_in_place = false
		elif flip_start:
			rotation = clean_facing
			_is_wheeling_in_place = false
		else:
			_is_wheeling_in_place = absf(angle_difference(rotation, clean_facing)) > 0.01
		_assign_slots_by_composition(false)
		_broadcast_slots(Vector2.ZERO, 0.0, false)
		queue_redraw()
		return

	if flip_start:
		rotation = wrapf(rotation + PI, -PI, PI)
		_anchor_speed = 0.0

	var path_start_facing: float = (safe_target - global_position).angle() if lock_facing else rotation
	var path_end_facing: float = (safe_target - global_position).angle() if lock_facing else clean_facing
	_build_arc_length_path(global_position, path_start_facing, safe_target, path_end_facing, _active_path_pass_through, true)
	_is_moving = true
	_is_wheeling_in_place = false
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _on_squadron_formation_ordered(
	order_squadron_id: int,
	formation: CommandBus.FormationType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_formation = formation
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_rank_ordered(order_squadron_id: int, rank_delta: int) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return
	# RANKS adjustment is disabled while DISPERSED formation is active.
	if current_formation == CommandBus.FormationType.DISPERSED:
		return

	var max_ranks: int = maxi(ships.size(), 1)
	var new_rank_count: int = clampi(rank_count + rank_delta, 1, max_ranks)
	if new_rank_count == rank_count:
		return

	rank_count = new_rank_count
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_interval_ordered(
	order_squadron_id: int,
	interval: CommandBus.IntervalType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_interval = interval
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_composition_ordered(
	order_squadron_id: int,
	composition: CommandBus.CompositionType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_composition = composition
	var is_stationary: bool = not is_squadron_active_moving()
	_assign_slots_by_composition(is_stationary)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_wait_toggle_ordered(order_squadron_id: int, wait_enabled: bool) -> void:
	if order_squadron_id != squadron_id:
		return

	wait_for_stragglers = wait_enabled
	if not wait_for_stragglers and is_flagship_straggler:
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		if flagship != null and is_instance_valid(flagship):
			flagship.set_flagship_straggler(false)
	state_changed.emit(squadron_id)


func _on_squadron_pass_through_ordered(order_squadron_id: int, pass_through: bool) -> void:
	if order_squadron_id != squadron_id:
		return

	# CRITICAL RULE: Toggling Pass-Through mid-transit NEVER recalculates already-queued waypoints.
	# Each queued segment keeps its planned path snapshot; only newly issued orders use the new toggle.
	allow_pass_through = pass_through
	state_changed.emit(squadron_id)


func _on_squadron_flagship_pos_ordered(
	order_squadron_id: int,
	pos_mode: CommandBus.FlagshipPosition
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	var prev_pos_mode: CommandBus.FlagshipPosition = flagship_position
	# Capture formation_reference_facing BEFORE changing slots so all ships hold heading during swap.
	if flagship != null and is_instance_valid(flagship):
		formation_reference_facing = flagship.rotation
	else:
		formation_reference_facing = rotation

	var prev_slots: Array[int] = _ship_slot_indices.duplicate()
	flagship_position = pos_mode
	if prev_pos_mode == CommandBus.FlagshipPosition.FRONT and pos_mode == CommandBus.FlagshipPosition.REAR:
		flagship_swap_direction = -1
	elif prev_pos_mode == CommandBus.FlagshipPosition.REAR and pos_mode == CommandBus.FlagshipPosition.FRONT:
		flagship_swap_direction = 1
	else:
		flagship_swap_direction = 0

	# Composition-Aware Reassignment: pin Flagship first, then re-allocate remaining N - 1 alive ships
	# strictly obeying active CompositionType priority with minimal displacement within each tier.
	_assign_slots_by_composition(true)

	var slots_changed: bool = (prev_slots.size() != _ship_slot_indices.size())
	if not slots_changed:
		for i: int in range(_ship_slot_indices.size()):
			if prev_slots[i] != _ship_slot_indices[i]:
				slots_changed = true
				break

	if slots_changed:
		_is_swapping_flagship = true
		_flagship_swap_timer = 0.0
		_flagship_settle_hold_timer = 0.0

	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_speed_limit_ordered(order_squadron_id: int, speed_ratio: float) -> void:
	if order_squadron_id != squadron_id:
		return
	speed_limit_ratio = clampf(speed_ratio, 0.25, 1.0)
	state_changed.emit(squadron_id)


func _on_squadron_lock_facing_ordered(order_squadron_id: int, locked: bool) -> void:
	if order_squadron_id != squadron_id:
		return
	lock_facing = locked
	if lock_facing:
		if lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		else:
			locked_facing_angle = (
				flagship.rotation
				if (flagship != null and is_instance_valid(flagship))
				else rotation
			)
	else:
		lock_target = null
	state_changed.emit(squadron_id)


func _on_squadron_lock_target_ordered(order_squadron_id: int, target_node: Node2D) -> void:
	if order_squadron_id != squadron_id:
		return
	if target_node == self:
		return
	lock_target = target_node
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		if not _controlled_by_group:
			rotation = locked_facing_angle
			target_facing = locked_facing_angle
			_order_target_facing = locked_facing_angle
			_broadcast_slots(_last_anchor_velocity, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_stop_ordered(order_squadron_id: int) -> void:
	if order_squadron_id != squadron_id:
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false
	_anchor_speed = 0.0
	_path_points.clear()
	_path_cum_lengths.clear()
	_path_total_length = 0.0
	_path_distance = 0.0

	# Reform Squadron around a short braking point ahead of its own Flagship.
	if flagship != null and is_instance_valid(flagship):
		var brake_point: Vector2 = flagship.global_position + flagship.velocity * 0.30
		var flagship_local_off: Vector2 = Vector2.ZERO
		var f_idx: int = ships.find(flagship)
		if f_idx != -1 and f_idx < _ship_slot_indices.size():
			var s_idx: int = _ship_slot_indices[f_idx]
			if s_idx >= 0 and s_idx < _local_slot_offsets.size():
				flagship_local_off = _local_slot_offsets[s_idx]
		var stop_facing: float = flagship.rotation
		var anchor_stop_pos: Vector2 = brake_point - flagship_local_off.rotated(stop_facing)
		global_position = clamp_point_outside_obstacles(anchor_stop_pos)
		if lock_facing and lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
			rotation = locked_facing_angle
			target_facing = locked_facing_angle
			_order_target_facing = locked_facing_angle
		else:
			rotation = stop_facing
			target_facing = stop_facing
			_order_target_facing = stop_facing
			if lock_facing:
				locked_facing_angle = stop_facing
		_order_target_pos = global_position

	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_nudge_ordered(order_squadron_id: int, world_delta: Vector2) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_anchor_speed = 0.0
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = true

	var next_pos: Vector2 = clamp_point_outside_obstacles(global_position + world_delta)
	global_position = next_pos
	_order_target_pos = next_pos
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		rotation = locked_facing_angle
		target_facing = locked_facing_angle
	_order_target_facing = rotation
	_path_points = [global_position]
	_path_cum_lengths = [0.0]
	_path_total_length = 0.0
	_path_distance = 0.0
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _on_squadron_rotate_ordered(order_squadron_id: int, angle_delta_rad: float) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	set_group_controlled(false)
	_is_moving = false
	_anchor_speed = 0.0
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = true

	var is_continuous_step: bool = absf(angle_delta_rad) <= deg_to_rad(4.0)
	var base_angle: float = _order_target_facing if (_is_wheeling_in_place and not is_continuous_step) else rotation
	var next_angle: float = wrapf(base_angle + angle_delta_rad, -PI, PI)
	_order_target_facing = next_angle
	target_facing = next_angle
	if lock_facing:
		if lock_target == null:
			locked_facing_angle = next_angle
			rotation = next_angle
		_is_wheeling_in_place = false
	elif is_continuous_step:
		rotation = next_angle
		_is_wheeling_in_place = false
	else:
		_is_wheeling_in_place = true
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _update_flagship_swap_completion(delta: float) -> void:
	if not _is_swapping_flagship:
		_flagship_settle_hold_timer = 0.0
		return

	_flagship_swap_timer += delta
	if flagship == null or not is_instance_valid(flagship):
		_is_swapping_flagship = false
		flagship_swap_direction = 0
		_flagship_settle_hold_timer = 0.0
		return

	# Strict 3-condition settle gate: ALL 3 must hold continuously for >= flagship_swap_settle_delay (0.40s).
	var fs_slot: Vector2 = get_ship_world_slot(flagship)
	var pos_ok: bool = flagship.global_position.distance_to(fs_slot) <= 12.0
	var ang_ok: bool = absf(angle_difference(flagship.rotation, formation_reference_facing)) <= deg_to_rad(3.0)
	var vel_ok: bool = false
	if is_squadron_active_moving():
		vel_ok = (flagship.velocity - _last_anchor_velocity).length() <= 12.0
	else:
		vel_ok = flagship.velocity.length() <= 8.0

	if pos_ok and ang_ok and vel_ok:
		_flagship_settle_hold_timer += delta
		if _flagship_settle_hold_timer >= flagship_swap_settle_delay:
			_is_swapping_flagship = false
			flagship_swap_direction = 0
			_flagship_settle_hold_timer = 0.0
			state_changed.emit(squadron_id)
	else:
		_flagship_settle_hold_timer = 0.0


func _arm_anti_crowding_window(reset_shift: bool = true) -> void:
	if reset_shift:
		close_spacing_shift = 0.0
		_anti_crowding_steps_used = 0
	_anti_crowding_window_remaining = anti_crowding_window_sec
	_anti_crowding_cooldown = 0.0
	_anti_crowding_detect_timer = 0.0


## Layer 2 Controlled Step-and-Wait Fallback:
## - ONLY active during the bounded settling window opened after Formation/Interval/Ranks/Roster change.
## - Strictly ignores CLIMBING, inter-squadron underpass, obstacle underpass, and active transit.
## - Applies ONE discrete +anti_crowding_step_px shift, then WAITS anti_crowding_wait_sec (2.5s)
##   before re-checking (capped at anti_crowding_max_steps).
func _update_anti_crowding_spacing(delta: float) -> void:
	if _anti_crowding_window_remaining <= 0.0 or _anti_crowding_steps_used >= anti_crowding_max_steps:
		return

	if is_squadron_active_moving() or _is_swapping_flagship or ships.size() <= 1:
		_anti_crowding_detect_timer = 0.0
		return

	_anti_crowding_window_remaining = maxf(_anti_crowding_window_remaining - delta, 0.0)
	if _anti_crowding_cooldown > 0.0:
		_anti_crowding_cooldown = maxf(_anti_crowding_cooldown - delta, 0.0)
		return

	var any_pure_intra_trapped: bool = false
	var any_climbing_or_unsettled: bool = false
	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		var phase: ShipUnit.UnderpassPhase = ship.get_underpass_phase()
		var slot_dist: float = ship.global_position.distance_to(get_ship_world_slot(ship))
		if phase == ShipUnit.UnderpassPhase.CLIMBING or slot_dist > 22.0:
			any_climbing_or_unsettled = true

		# Strictly ignore CLIMBING, NORMAL, inter-squadron underpass, and obstacle underpass.
		if (
			ship.is_intra_squadron_underpassing
			and not ship.is_inter_squadron_underpassing
			and not ship.is_obstacle_underpassing
			and (phase == ShipUnit.UnderpassPhase.DIVING or phase == ShipUnit.UnderpassPhase.SUBMERGED)
			and slot_dist <= 40.0
		):
			any_pure_intra_trapped = true
			break

	if any_pure_intra_trapped:
		_anti_crowding_detect_timer += delta
		if _anti_crowding_detect_timer >= 0.35:
			close_spacing_shift += anti_crowding_step_px
			_anti_crowding_steps_used += 1
			_anti_crowding_cooldown = anti_crowding_wait_sec
			_anti_crowding_detect_timer = 0.0
			_rebuild_formation_geometry()
			queue_redraw()
	else:
		_anti_crowding_detect_timer = 0.0
		var elapsed_in_window: float = anti_crowding_window_sec - _anti_crowding_window_remaining
		if not any_climbing_or_unsettled and elapsed_in_window >= 2.0:
			_anti_crowding_window_remaining = 0.0


func _update_flagship_straggler_state(delta: float) -> void:
	if flagship == null or not is_instance_valid(flagship) or flagship.ship_data == null:
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		return

	if not wait_for_stragglers:
		if is_flagship_straggler:
			is_flagship_straggler = false
			flagship.set_flagship_straggler(false)
		_flagship_lag_timer = 0.0
		return

	var flagship_slot: Vector2 = get_ship_world_slot(flagship)
	var dist_to_slot: float = flagship.global_position.distance_to(flagship_slot)
	var lag_tol: float = maxf(flagship.ship_data.hull_radius * 2.2, 65.0)
	var recover_tol: float = maxf(flagship.ship_data.hull_radius * 1.4, 38.0)

	if not is_flagship_straggler:
		if dist_to_slot > lag_tol:
			_flagship_lag_timer += delta
			if _flagship_lag_timer >= flagship_straggler_timeout:
				is_flagship_straggler = true
				flagship.set_flagship_straggler(true)
				state_changed.emit(squadron_id)
		else:
			_flagship_lag_timer = maxf(_flagship_lag_timer - delta * 2.0, 0.0)
	else:
		if dist_to_slot <= recover_tol:
			is_flagship_straggler = false
			_flagship_lag_timer = 0.0
			flagship.set_flagship_straggler(false)
			state_changed.emit(squadron_id)


func _rebuild_formation_geometry() -> void:
	_local_slot_offsets = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	_slot_class_names.clear()
	for i: int in range(ships.size()):
		_slot_class_names.append(_get_ship_class_name(ships[i]))


func _init_direct_slot_mapping() -> void:
	_ship_slot_indices.clear()
	for i: int in range(ships.size()):
		_ship_slot_indices.append(i)


func _find_flagship_target_slot_index(pos_mode: CommandBus.FlagshipPosition) -> int:
	var count: int = _local_slot_offsets.size()
	if count == 0:
		return -1

	var best_idx: int = 0
	match pos_mode:
		CommandBus.FlagshipPosition.FRONT:
			var best_x: float = -INF
			var best_abs_y: float = INF
			for i: int in range(count):
				var o: Vector2 = _local_slot_offsets[i]
				if o.x > best_x + 0.5 or (absf(o.x - best_x) <= 0.5 and absf(o.y) < best_abs_y):
					best_x = o.x
					best_abs_y = absf(o.y)
					best_idx = i
		CommandBus.FlagshipPosition.REAR:
			var best_x: float = INF
			var best_abs_y: float = INF
			for i: int in range(count):
				var o: Vector2 = _local_slot_offsets[i]
				if o.x < best_x - 0.5 or (absf(o.x - best_x) <= 0.5 and absf(o.y) < best_abs_y):
					best_x = o.x
					best_abs_y = absf(o.y)
					best_idx = i
		CommandBus.FlagshipPosition.CENTER:
			var best_len_sq: float = INF
			for i: int in range(count):
				var lsq: float = _local_slot_offsets[i].length_squared()
				if lsq < best_len_sq:
					best_len_sq = lsq
					best_idx = i

	return best_idx


## Places Flagship at FRONT / CENTER / REAR slot B and fills old slot A using
## strict replacement fallback priority 6.1 -> 6.2 -> 6.3 -> 6.4 with zero duplicate slots.
func _apply_flagship_slot_position() -> bool:
	last_replacement_rule_used = 0
	var count: int = ships.size()
	if flagship == null or not is_instance_valid(flagship) or count <= 1 or _local_slot_offsets.size() != count:
		return false

	if _ship_slot_indices.size() != count:
		_init_direct_slot_mapping()

	var flagship_idx: int = ships.find(flagship)
	if flagship_idx == -1:
		return false

	var old_slot_a: int = _ship_slot_indices[flagship_idx]
	var target_slot_b: int = _find_flagship_target_slot_index(flagship_position)
	if target_slot_b == -1 or old_slot_a == target_slot_b:
		return false

	var occupant_x_idx: int = -1
	for i: int in range(count):
		if _ship_slot_indices[i] == target_slot_b:
			occupant_x_idx = i
			break

	var slot_a_world: Vector2 = global_position + _local_slot_offsets[old_slot_a].rotated(rotation)
	var flagship_cls: String = _get_ship_class_name(flagship)
	var flagship_tier: int = flagship.ship_data.ship_size_tier if flagship.ship_data != null else 1

	# Priority 6.1: Nearest alive ship of the same class as the Flagship.
	var replacement_y_idx: int = -1
	var best_dist_sq: float = INF
	for i: int in range(count):
		if i == flagship_idx or not is_instance_valid(ships[i]):
			continue
		if _get_ship_class_name(ships[i]) == flagship_cls:
			var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
			if d_sq < best_dist_sq:
				best_dist_sq = d_sq
				replacement_y_idx = i
	if replacement_y_idx != -1:
		last_replacement_rule_used = 61

	# Priority 6.2: Nearest alive ship of a smaller class that fits slot spacing constraints.
	if replacement_y_idx == -1:
		best_dist_sq = INF
		for i: int in range(count):
			if i == flagship_idx or not is_instance_valid(ships[i]) or ships[i].ship_data == null:
				continue
			if ships[i].ship_data.ship_size_tier < flagship_tier:
				if ships[i].ship_data.hull_radius * 2.2 <= slot_spacing:
					var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
					if d_sq < best_dist_sq:
						best_dist_sq = d_sq
						replacement_y_idx = i
		if replacement_y_idx != -1:
			last_replacement_rule_used = 62

	# Priority 6.3: Nearest alive ship of ANY smaller class.
	if replacement_y_idx == -1:
		best_dist_sq = INF
		for i: int in range(count):
			if i == flagship_idx or not is_instance_valid(ships[i]) or ships[i].ship_data == null:
				continue
			if ships[i].ship_data.ship_size_tier < flagship_tier:
				var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
				if d_sq < best_dist_sq:
					best_dist_sq = d_sq
					replacement_y_idx = i
		if replacement_y_idx != -1:
			last_replacement_rule_used = 63

	# Priority 6.4: No eligible replacement found -> keep remaining ships intact without breaking slots.
	if replacement_y_idx == -1:
		last_replacement_rule_used = 64
		if occupant_x_idx != -1:
			_ship_slot_indices[flagship_idx] = target_slot_b
			_ship_slot_indices[occupant_x_idx] = old_slot_a
		return true

	_ship_slot_indices[flagship_idx] = target_slot_b
	if replacement_y_idx == occupant_x_idx:
		_ship_slot_indices[occupant_x_idx] = old_slot_a
	else:
		var slot_c: int = _ship_slot_indices[replacement_y_idx]
		_ship_slot_indices[replacement_y_idx] = old_slot_a
		if occupant_x_idx != -1:
			_ship_slot_indices[occupant_x_idx] = slot_c

	return true


## Composition-driven slot allocator with:
## - FlagshipPosition ALWAYS allocated FIRST (overrides Composition)
## - 6 Doctrines: CAPITAL_LEAD, CRUISER_LEAD, DESTROYER_SCREEN, BALANCED, CITADEL, BULWARK
## - Stationary Partial Movement Rule: ships already holding a valid slot for their role stay put!
func _assign_slots_by_composition(preserve_stationary_valid: bool) -> void:
	var count: int = ships.size()
	if count == 0 or _local_slot_offsets.size() != count:
		return

	if _ship_slot_indices.size() != count:
		_init_direct_slot_mapping()

	var slot_world: Array[Vector2] = []
	slot_world.resize(count)
	for j: int in range(count):
		slot_world[j] = global_position + _local_slot_offsets[j].rotated(rotation)

	# Step 1: Allocate Flagship slot FIRST (FlagshipPosition ALWAYS overrides Composition).
	var flagship_idx: int = ships.find(flagship) if flagship != null else -1
	var reserved_slot: int = -1
	if flagship_idx != -1:
		reserved_slot = _find_flagship_target_slot_index(flagship_position)
		if reserved_slot != -1:
			_ship_slot_indices[flagship_idx] = reserved_slot

	var free_slots: Array[int] = []
	for j: int in range(count):
		if j != reserved_slot:
			free_slots.append(j)

	var remaining_ships: Array[int] = []
	for i: int in range(count):
		if i != flagship_idx or reserved_slot == -1:
			remaining_ships.append(i)

	var m: int = mini(remaining_ships.size(), free_slots.size())
	if m == 0:
		return

	# Step 2: Order remaining slots according to the active Composition doctrine.
	if current_composition == CommandBus.CompositionType.CITADEL:
		var scores: Dictionary = _compute_citadel_protection_scores()
		free_slots.sort_custom(
			func(a: int, b: int) -> bool:
				var sa: float = float(scores[a])
				var sb: float = float(scores[b])
				if absf(sa - sb) > 0.01:
					return sa > sb
				return _local_slot_offsets[a].length_squared() < _local_slot_offsets[b].length_squared()
		)
	else:
		# Front-to-rear (+X descending), centerline-out (|Y| ascending).
		free_slots.sort_custom(
			func(a: int, b: int) -> bool:
				var oa: Vector2 = _local_slot_offsets[a]
				var ob: Vector2 = _local_slot_offsets[b]
				if absf(oa.x - ob.x) > 1.0:
					return oa.x > ob.x
				return absf(oa.y) < absf(ob.y)
		)

	# Step 3: Partition remaining ships into ordered role buckets by Composition doctrine.
	var buckets: Array[Array] = _build_composition_ship_buckets(remaining_ships)

	# Step 4: Assign each bucket to its corresponding contiguous slice of prioritized slots.
	# Within each bucket, preserve valid stationary slots first, then optimize remaining with 2-Opt.
	var slot_cursor: int = 0
	for bucket_raw: Array in buckets:
		var bucket_ships: Array[int] = []
		for item: Variant in bucket_raw:
			bucket_ships.append(int(item))
		var b_len: int = bucket_ships.size()
		if b_len == 0:
			continue

		var bucket_slots: Array[int] = []
		for k: int in range(b_len):
			if slot_cursor + k < free_slots.size():
				bucket_slots.append(free_slots[slot_cursor + k])
		slot_cursor += b_len

		var unpinned_ships: Array[int] = []
		var unpinned_slots: Array[int] = bucket_slots.duplicate()

		if preserve_stationary_valid:
			for s_i: int in bucket_ships:
				var cur_slot: int = _ship_slot_indices[s_i]
				if unpinned_slots.has(cur_slot):
					unpinned_slots.erase(cur_slot)
				else:
					unpinned_ships.append(s_i)
		else:
			unpinned_ships = bucket_ships.duplicate()

		_assign_bucket_2opt(unpinned_ships, unpinned_slots, slot_world)


func _build_composition_ship_buckets(ship_indices: Array[int]) -> Array[Array]:
	var buckets: Array[Array] = []
	match current_composition:
		CommandBus.CompositionType.CAPITAL_LEAD:
			buckets = [_filter_tier(ship_indices, 3), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1)]
		CommandBus.CompositionType.CRUISER_LEAD:
			# Cruiser -> Destroyer -> Battleship (missing Cruisers filled by Destroyers before Battleships).
			buckets = [_filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1), _filter_tier(ship_indices, 3)]
		CommandBus.CompositionType.DESTROYER_SCREEN:
			buckets = [_filter_tier(ship_indices, 1), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 3)]
		CommandBus.CompositionType.CITADEL:
			buckets = [_filter_tier(ship_indices, 3), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1)]
		CommandBus.CompositionType.BULWARK:
			# Group by armor_rating descending so highest armor sits in front slots.
			var armor_groups: Dictionary = {}
			var armor_keys: Array[float] = []
			for idx: int in ship_indices:
				var ar: float = ships[idx].ship_data.armor_rating if ships[idx].ship_data != null else 100.0
				if not armor_groups.has(ar):
					armor_groups[ar] = []
					armor_keys.append(ar)
				var arr: Array = armor_groups[ar]
				arr.append(idx)
			armor_keys.sort_custom(func(a: float, b: float) -> bool: return a > b)
			for k: float in armor_keys:
				buckets.append(armor_groups[k])
		CommandBus.CompositionType.BALANCED:
			# Evenly interleave combat ships across tiers, followed by non-combat ships.
			var combat_t3: Array[int] = []
			var combat_t2: Array[int] = []
			var combat_t1: Array[int] = []
			var support: Array[int] = []
			for idx: int in ship_indices:
				var d: ShipData = ships[idx].ship_data
				if d == null or not d.is_combat_ship:
					support.append(idx)
				elif d.ship_size_tier >= 3:
					combat_t3.append(idx)
				elif d.ship_size_tier == 2:
					combat_t2.append(idx)
				else:
					combat_t1.append(idx)
			var interleaved: Array[int] = []
			var max_len: int = maxi(combat_t3.size(), maxi(combat_t2.size(), combat_t1.size()))
			for k: int in range(max_len):
				if k < combat_t2.size():
					interleaved.append(combat_t2[k])
				if k < combat_t1.size():
					interleaved.append(combat_t1[k])
				if k < combat_t3.size():
					interleaved.append(combat_t3[k])
			for s_i: int in support:
				interleaved.append(s_i)
			# Single unified bucket for BALANCED lets 2-Opt minimize travel while keeping combat mix!
			buckets.append(interleaved)

	return buckets


func _filter_tier(ship_indices: Array[int], tier: int) -> Array[int]:
	var out: Array[int] = []
	for idx: int in ship_indices:
		var t: int = ships[idx].ship_data.ship_size_tier if ships[idx].ship_data != null else 1
		if t == tier:
			out.append(idx)
	return out


func _compute_citadel_protection_scores() -> Dictionary:
	var scores: Dictionary = {}
	var count: int = _local_slot_offsets.size()
	if count == 0:
		return scores

	var min_x: float = INF
	var max_x: float = -INF
	var min_y: float = INF
	var max_y: float = -INF
	for v: Vector2 in _local_slot_offsets:
		min_x = minf(min_x, v.x)
		max_x = maxf(max_x, v.x)
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)

	var max_r: float = maxf(_get_max_slot_radius(), 1.0)
	for i: int in range(count):
		var o: Vector2 = _local_slot_offsets[i]
		var edge_dist: float = minf(minf(o.x - min_x, max_x - o.x), minf(o.y - min_y, max_y - o.y))
		var center_bonus: float = (max_r - o.length()) * 0.5
		scores[i] = edge_dist + center_bonus

	return scores


func _assign_bucket_2opt(
	bucket_ships: Array[int],
	bucket_slots: Array[int],
	slot_world: Array[Vector2]
) -> void:
	var m: int = mini(bucket_ships.size(), bucket_slots.size())
	if m == 0:
		return

	var assigned_slot: Array[int] = []
	assigned_slot.resize(m)
	var taken: Array[bool] = []
	taken.resize(m)
	taken.fill(false)

	for a: int in range(m):
		var ship_pos: Vector2 = ships[bucket_ships[a]].global_position
		var best_b: int = -1
		var best_d_sq: float = INF
		for b: int in range(m):
			if taken[b]:
				continue
			var d_sq: float = ship_pos.distance_squared_to(slot_world[bucket_slots[b]])
			if d_sq < best_d_sq:
				best_d_sq = d_sq
				best_b = b
		taken[best_b] = true
		assigned_slot[a] = bucket_slots[best_b]

	var improved: bool = true
	var passes: int = 0
	var max_passes: int = m * m + 16
	while improved and passes < max_passes:
		improved = false
		passes += 1
		for a: int in range(m):
			var pos_a: Vector2 = ships[bucket_ships[a]].global_position
			for b: int in range(a + 1, m):
				var pos_b: Vector2 = ships[bucket_ships[b]].global_position
				var slot_a: Vector2 = slot_world[assigned_slot[a]]
				var slot_b: Vector2 = slot_world[assigned_slot[b]]
				var cur_cost: float = pos_a.distance_squared_to(slot_a) + pos_b.distance_squared_to(slot_b)
				var swap_cost: float = pos_a.distance_squared_to(slot_b) + pos_b.distance_squared_to(slot_a)
				if swap_cost + 0.01 < cur_cost:
					var tmp: int = assigned_slot[a]
					assigned_slot[a] = assigned_slot[b]
					assigned_slot[b] = tmp
					improved = true

	for a: int in range(m):
		_ship_slot_indices[bucket_ships[a]] = assigned_slot[a]


func _generate_path_samples(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	sample_count: int,
	use_pass_through: bool = false,
	use_explicit_pass_through: bool = false
) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	if start_pos.distance_to(end_pos) < 8.0:
		pts.append(start_pos)
		pts.append(end_pos)
		return pts

	var ctrl: Array[Vector2] = build_bezier_control_points(
		start_pos,
		start_facing,
		end_pos,
		end_facing
	)
	for i: int in range(sample_count + 1):
		var t: float = float(i) / float(sample_count)
		pts.append(_eval_cubic_bezier(ctrl[0], ctrl[1], ctrl[2], ctrl[3], t))

	var pt_flag: bool = use_pass_through if use_explicit_pass_through else allow_pass_through
	return _deflect_path_around_obstacles(pts, _get_anchor_obstacle_margin() + 18.0, 1 if pt_flag else 0)


func _deflect_path_around_obstacles(
	points: Array[Vector2],
	margin: float,
	pass_through_override: int = -1
) -> Array[Vector2]:
	if not is_inside_tree() or points.size() < 3:
		return points

	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	if obstacles.is_empty():
		return points

	var use_pt: bool = allow_pass_through if pass_through_override == -1 else (pass_through_override == 1)
	var deflected: Array[Vector2] = points.duplicate()
	var n: int = deflected.size()
	var chord: Vector2 = deflected[n - 1] - deflected[0]
	var chord_dir: Vector2 = chord.normalized() if chord.length_squared() > 1.0 else Vector2.RIGHT
	var perp: Vector2 = Vector2(-chord_dir.y, chord_dir.x)

	for _round: int in range(3):
		var any_hit: bool = false
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if use_pt and obs.is_passable():
				continue

			var first_hit: int = -1
			var last_hit: int = -1
			for i: int in range(1, n - 1):
				if obs.is_point_inside(deflected[i], margin):
					if first_hit == -1:
						first_hit = i
					last_hit = i

			if first_hit == -1:
				continue

			any_hit = true
			var obs_r: float = obs.get_bounding_radius()
			var obs_offset_perp: float = (obs.global_position - deflected[0]).dot(perp)
			var detour_side: float = -1.0 if obs_offset_perp >= 0.0 else 1.0
			var side_dir: Vector2 = perp * detour_side
			var arc_clearance: float = obs_r + margin + 55.0
			var apex: Vector2 = obs.global_position + side_dir * arc_clearance
			var lead_radius: float = obs_r * 1.5 + margin

			var lead_in: int = first_hit
			while lead_in > 0 and deflected[lead_in].distance_to(obs.global_position) < lead_radius:
				lead_in -= 1
			var lead_out: int = last_hit
			while lead_out < n - 1 and deflected[lead_out].distance_to(obs.global_position) < lead_radius:
				lead_out += 1

			var span_steps: int = lead_out - lead_in
			if span_steps >= 2:
				var p_start: Vector2 = deflected[lead_in]
				var p_end: Vector2 = deflected[lead_out]
				var span_vec: Vector2 = p_end - p_start
				var span_len: float = span_vec.length()
				var arc_dir: Vector2 = (span_vec / span_len) if span_len > 1.0 else chord_dir
				var midpoint: Vector2 = (p_start + p_end) * 0.5
				# Construct cubic Bezier whose exact t=0.5 point equals wide outer apex (low curvature, no kink).
				var mid_ctrl: Vector2 = (4.0 * apex - midpoint) / 3.0
				var handle_len: float = clampf(span_len * 0.24, obs_r * 0.65, 340.0)
				var c1: Vector2 = mid_ctrl - arc_dir * handle_len
				var c2: Vector2 = mid_ctrl + arc_dir * handle_len

				for k: int in range(1, span_steps):
					var t: float = float(k) / float(span_steps)
					var arc_pt: Vector2 = _eval_cubic_bezier(p_start, c1, c2, p_end, t)
					if obs.is_point_inside(arc_pt, margin):
						arc_pt = obs.get_closest_exterior_point(arc_pt, margin)
					deflected[lead_in + k] = arc_pt

		if any_hit:
			# Gentle 2-pass smoothing at joins while maintaining strict obstacle clearance.
			for _smooth: int in range(2):
				var smoothed: Array[Vector2] = deflected.duplicate()
				for i: int in range(1, n - 1):
					var avg: Vector2 = (deflected[i - 1] + deflected[i] * 2.0 + deflected[i + 1]) * 0.25
					smoothed[i] = clamp_point_outside_obstacles(avg, margin, 1 if use_pt else 0)
				deflected = smoothed
		else:
			break

	return deflected


func _load_arc_length_path_points(pts: Array[Vector2]) -> void:
	_path_points.clear()
	_path_cum_lengths.clear()
	if pts.is_empty():
		_path_total_length = 0.001
		_path_distance = 0.0
		return

	var total_len: float = 0.0
	_path_points.append(pts[0])
	_path_cum_lengths.append(0.0)

	for i: int in range(1, pts.size()):
		total_len += pts[i - 1].distance_to(pts[i])
		_path_points.append(pts[i])
		_path_cum_lengths.append(total_len)

	_path_total_length = maxf(total_len, 0.001)
	_path_distance = 0.0


func _build_arc_length_path(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	use_pass_through: bool = false,
	use_explicit_pass_through: bool = false
) -> void:
	var pts: Array[Vector2] = _generate_path_samples(
		start_pos,
		start_facing,
		end_pos,
		end_facing,
		48,
		use_pass_through,
		use_explicit_pass_through
	)
	_load_arc_length_path_points(pts)


func _pop_next_queued_waypoint() -> bool:
	if _waypoint_queue.is_empty():
		return false
	var next_wp: Dictionary = _waypoint_queue.pop_front()
	var next_pos: Vector2 = next_wp["pos"] as Vector2
	var next_facing: float = float(next_wp["facing"])
	var next_pts_raw: Array = next_wp["path_points"] as Array
	var next_pts: Array[Vector2] = []
	for item: Variant in next_pts_raw:
		next_pts.append(item as Vector2)

	_active_path_pass_through = bool(next_wp["pass_through"])
	_order_target_pos = next_pos
	_order_target_facing = locked_facing_angle if lock_facing else next_facing
	target_facing = _order_target_facing

	if next_pts.size() >= 2 and global_position.distance_to(next_pos) >= 8.0:
		_load_arc_length_path_points(next_pts)
		_is_moving = true
		_is_wheeling_in_place = false
	else:
		global_position = next_pos
		_anchor_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not lock_facing)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)
	state_changed.emit(squadron_id)
	queue_redraw()
	return true


func _step_bezier_path(delta: float) -> void:
	var min_max_speed: float = _get_min_ship_max_speed()
	var base_cruise_speed: float = get_squadron_cruise_speed_ceiling()
	var min_fleet_speed: float = get_min_fleet_speed()
	var anchor_accel: float = _get_min_ship_acceleration() * 0.85
	var r_max: float = _get_max_slot_radius()
	var max_ship_turn_rad: float = _get_min_ship_turn_rate_rad() * 0.85
	var outer_speed_budget: float = min_max_speed * 0.94

	# Lock-Facing Reverse speed cap when moving astern of locked heading.
	if lock_facing:
		var locked_fwd: Vector2 = Vector2.RIGHT.rotated(locked_facing_angle)
		var path_dir: Vector2 = Vector2.RIGHT.rotated(_sample_path_heading(_path_distance))
		if path_dir.dot(locked_fwd) < 0.0:
			base_cruise_speed = minf(base_cruise_speed, get_reverse_speed_cap())

	# If passing through a non-bypassed passable obstacle, respect obstacle_data.pass_speed_cap_ratio (e.g. 20%).
	var obstacle_cap_ratio: float = _get_active_obstacle_speed_cap_ratio()
	if obstacle_cap_ratio < 1.0:
		base_cruise_speed = minf(base_cruise_speed, min_max_speed * obstacle_cap_ratio)

	var remaining_dist: float = maxf(_path_total_length - _path_distance, 0.0)
	var in_final_braking: bool = _waypoint_queue.is_empty() and remaining_dist < anchor_arrival_radius

	var transit_speed: float = _compute_straggler_regulated_speed(base_cruise_speed, min_fleet_speed)

	var look_ds: float = clampf(maxf(_anchor_speed * 0.35, 24.0), 16.0, 60.0)
	var tangent_now: float = _sample_path_heading(_path_distance)
	var tangent_ahead: float = _sample_path_heading(minf(_path_distance + look_ds, _path_total_length))
	var local_curvature: float = absf(angle_difference(tangent_now, tangent_ahead)) / maxf(look_ds, 1.0)

	var wheeling_speed_cap: float = outer_speed_budget / (1.0 + local_curvature * r_max)
	if local_curvature > 0.0001 and not lock_facing:
		wheeling_speed_cap = minf(wheeling_speed_cap, max_ship_turn_rad / local_curvature)

	var desired_speed: float = minf(transit_speed, wheeling_speed_cap)

	if in_final_braking:
		var brake_arrival: float = sqrt(2.0 * anchor_accel * remaining_dist)
		desired_speed = minf(desired_speed, brake_arrival)
	else:
		desired_speed = maxf(desired_speed, minf(min_fleet_speed, base_cruise_speed))

	var accel_rate: float = anchor_accel if desired_speed >= _anchor_speed else anchor_accel * 1.5
	_anchor_speed = move_toward(_anchor_speed, desired_speed, accel_rate * delta)

	_path_distance = minf(_path_distance + _anchor_speed * delta, _path_total_length)
	global_position = clamp_point_outside_obstacles(
		_sample_path_position(_path_distance),
		-1.0,
		1 if _active_path_pass_through else 0
	)

	var new_remaining: float = maxf(_path_total_length - _path_distance, 0.0)
	if lock_facing:
		rotation = locked_facing_angle
	else:
		var desired_heading: float = _sample_path_heading(_path_distance)
		if new_remaining < 36.0:
			var end_blend: float = 1.0 - (new_remaining / 36.0)
			desired_heading = lerp_angle(desired_heading, _order_target_facing, end_blend)

		var max_omega_outer: float = (
			maxf(outer_speed_budget - _anchor_speed, min_max_speed * 0.15) / maxf(r_max, 1.0)
		)
		var max_omega: float = minf(max_ship_turn_rad, max_omega_outer)
		var heading_err: float = angle_difference(rotation, desired_heading)
		rotation = wrapf(rotation + clampf(heading_err, -max_omega * delta, max_omega * delta), -PI, PI)

	if new_remaining <= 0.5:
		global_position = _order_target_pos
		if _pop_next_queued_waypoint():
			return
		_anchor_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not lock_facing)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)


func _step_wheel_in_place(delta: float) -> void:
	var min_max_speed: float = _get_min_ship_max_speed()
	var r_max: float = _get_max_slot_radius()
	var max_ship_turn_rad: float = _get_min_ship_turn_rate_rad() * 0.85

	var outer_budget: float = min_max_speed * 0.85
	var max_omega: float = minf(max_ship_turn_rad, outer_budget / maxf(r_max, 1.0))
	var heading_err: float = angle_difference(rotation, _order_target_facing)
	var max_step: float = max_omega * delta

	if absf(heading_err) <= max_step:
		rotation = _order_target_facing
		_is_wheeling_in_place = false
		_pop_next_queued_waypoint()
	else:
		rotation = wrapf(rotation + signf(heading_err) * max_step, -PI, PI)


func _compute_straggler_regulated_speed(
	base_cruise_speed: float,
	min_fleet_speed: float
) -> float:
	if not wait_for_stragglers or ships.is_empty():
		return base_cruise_speed

	if is_flagship_straggler:
		return minf(min_fleet_speed, base_cruise_speed)

	var total_ships: int = ships.size()
	var severe_stragglers: int = 0
	var min_normal_speed: float = base_cruise_speed
	var min_all_speed: float = base_cruise_speed
	var flagship_requested_speed: float = base_cruise_speed
	var lag_span: float = maxf(lag_throttle_full_dist - lag_throttle_start_dist, 1.0)

	for i: int in range(total_ships):
		var ship: ShipUnit = ships[i]
		var slot_idx: int = _ship_slot_indices[i]
		var world_slot: Vector2 = global_position + _local_slot_offsets[slot_idx].rotated(rotation)
		var lag: float = ship.global_position.distance_to(world_slot)

		var ship_throttle: float = 1.0
		if lag > lag_throttle_start_dist:
			var t: float = clampf((lag - lag_throttle_start_dist) / lag_span, 0.0, 1.0)
			ship_throttle = lerpf(1.0, 0.0, t)

		var requested_speed: float = base_cruise_speed * ship_throttle
		min_all_speed = minf(min_all_speed, requested_speed)

		if ship == flagship:
			flagship_requested_speed = requested_speed
			min_normal_speed = minf(min_normal_speed, requested_speed)
			if requested_speed < min_fleet_speed:
				severe_stragglers += 1
		else:
			if requested_speed < min_fleet_speed:
				severe_stragglers += 1
			else:
				min_normal_speed = minf(min_normal_speed, requested_speed)

	var severe_fraction: float = float(severe_stragglers) / float(total_ships)
	if severe_stragglers > 0 and severe_fraction < outlier_ignore_fraction:
		return maxf(minf(min_normal_speed, flagship_requested_speed), minf(min_fleet_speed, base_cruise_speed))

	return maxf(min_all_speed, minf(min_fleet_speed, base_cruise_speed))


func _get_active_obstacle_speed_cap_ratio() -> float:
	if not get_effective_pass_through() or not is_inside_tree():
		return 1.0
	var cap: float = 1.0
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	for node: Node in obstacles:
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or not obs.is_passable():
			continue
		if obs.underpass_bypasses_penalty():
			continue
		if obs.is_point_inside(global_position, _get_max_hull_radius() + 20.0):
			cap = minf(cap, obs.get_pass_speed_cap_ratio())
	return cap


func _broadcast_slots(
	anchor_vel: Vector2,
	anchor_omega: float,
	snap_immediately: bool
) -> void:
	if _unified_group_slots_active and not snap_immediately:
		return
	var count: int = ships.size()
	for i: int in range(count):
		var ship: ShipUnit = ships[i]
		if not is_instance_valid(ship):
			continue
		var slot_idx: int = _ship_slot_indices[i]
		var world_offset: Vector2 = _local_slot_offsets[slot_idx].rotated(rotation)
		var world_slot_pos: Vector2 = global_position + world_offset

		if snap_immediately:
			ship.snap_to_slot(world_slot_pos, rotation)
		else:
			var tangential_vel: Vector2 = Vector2(-world_offset.y, world_offset.x) * anchor_omega
			var slot_vel: Vector2 = anchor_vel + tangential_vel
			ship.set_target_slot(world_slot_pos, rotation, slot_vel)


func _sample_path_position(dist: float) -> Vector2:
	if _path_points.is_empty():
		return global_position
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length:
		return _path_points[last_idx]

	for i: int in range(last_idx):
		var len_a: float = _path_cum_lengths[i]
		var len_b: float = _path_cum_lengths[i + 1]
		if clamped <= len_b:
			var seg_len: float = maxf(len_b - len_a, 0.0001)
			var alpha: float = clampf((clamped - len_a) / seg_len, 0.0, 1.0)
			return _path_points[i].lerp(_path_points[i + 1], alpha)

	return _path_points[last_idx]


func _sample_path_heading(dist: float) -> float:
	if _path_points.size() < 2:
		return _order_target_facing
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length - 0.5:
		return _order_target_facing

	for i: int in range(last_idx):
		if clamped <= _path_cum_lengths[i + 1]:
			var seg: Vector2 = _path_points[i + 1] - _path_points[i]
			if seg.length_squared() > 0.0001:
				return seg.angle()

	return _order_target_facing


func _eval_cubic_bezier(
	p0: Vector2,
	p1: Vector2,
	p2: Vector2,
	p3: Vector2,
	t: float
) -> Vector2:
	var u: float = 1.0 - t
	var tt: float = t * t
	var uu: float = u * u
	return (uu * u) * p0 + (3.0 * uu * t) * p1 + (3.0 * u * tt) * p2 + (tt * t) * p3


func _get_min_ship_max_speed() -> float:
	var min_speed: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_speed = minf(min_speed, ship.ship_data.max_speed)
	return min_speed if min_speed < INF else 150.0


func _get_min_ship_acceleration() -> float:
	var min_accel: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_accel = minf(min_accel, ship.ship_data.acceleration)
	return min_accel if min_accel < INF else 75.0


func _get_min_ship_turn_rate_rad() -> float:
	var min_turn_deg: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_turn_deg = minf(min_turn_deg, ship.ship_data.turn_rate_deg)
	var resolved_deg: float = min_turn_deg if min_turn_deg < INF else 55.0
	return deg_to_rad(resolved_deg)


func _get_max_hull_radius() -> float:
	var max_r: float = 20.0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			max_r = maxf(max_r, ship.ship_data.hull_radius)
	return max_r


func _get_max_avoidance_radius() -> float:
	var max_a: float = 54.0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			max_a = maxf(max_a, ship.ship_data.avoidance_radius)
	return max_a


func _get_anchor_obstacle_margin() -> float:
	return maxf(_get_max_hull_radius() + 34.0, 62.0)


func _get_max_slot_radius() -> float:
	var max_r: float = 1.0
	for offset: Vector2 in _local_slot_offsets:
		max_r = maxf(max_r, offset.length())
	return max_r


func _get_ship_class_name(ship: ShipUnit) -> String:
	if is_instance_valid(ship) and ship.ship_data != null:
		return ship.ship_data.ship_class_name
	return "Unknown"


func _clear_air_wings() -> void:
	for wing: StrikeWingUnit in air_wings:
		if is_instance_valid(wing):
			if wing.wing_state_changed.is_connected(_on_wing_state_changed):
				wing.wing_state_changed.disconnect(_on_wing_state_changed)
			if wing.get_parent() == self:
				remove_child(wing)
			wing.queue_free()
	air_wings.clear()


func _rebuild_carrier_wings() -> void:
	_clear_air_wings()
	var ftr_idx: int = 0
	var bmb_idx: int = 0
	var seed_idx: int = 0

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship) or ship.ship_data == null or not ship.ship_data.is_carrier:
			continue
		var sd: ShipData = ship.ship_data
		for _f: int in range(maxi(sd.fighter_wing_capacity, 0)):
			ftr_idx += 1
			seed_idx += 1
			var wing: StrikeWingUnit = STRIKE_WING_SCENE.instantiate() as StrikeWingUnit
			if wing == null:
				continue
			wing.name = "Wing_%d_FTR_%d" % [squadron_id, ftr_idx]
			add_child(wing)
			wing.configure(
				"%s FTR-%d" % [squadron_name, ftr_idx],
				StrikeWingUnit.WingType.FIGHTER,
				sd.craft_per_wing,
				squadron_id,
				ship,
				seed_idx
			)
			wing.set_tactical_overlay_visible(show_tactical_overlay_visuals)
			wing.wing_state_changed.connect(_on_wing_state_changed)
			air_wings.append(wing)

		for _b: int in range(maxi(sd.bomber_wing_capacity, 0)):
			bmb_idx += 1
			seed_idx += 1
			var wing: StrikeWingUnit = STRIKE_WING_SCENE.instantiate() as StrikeWingUnit
			if wing == null:
				continue
			wing.name = "Wing_%d_BMB_%d" % [squadron_id, bmb_idx]
			add_child(wing)
			wing.configure(
				"%s BMB-%d" % [squadron_name, bmb_idx],
				StrikeWingUnit.WingType.BOMBER,
				sd.craft_per_wing,
				squadron_id,
				ship,
				seed_idx
			)
			wing.set_tactical_overlay_visible(show_tactical_overlay_visuals)
			wing.wing_state_changed.connect(_on_wing_state_changed)
			air_wings.append(wing)

	wings_changed.emit(squadron_id)


func _handle_carrier_ship_removed(removed_carrier: ShipUnit) -> void:
	var fallback_carrier: ShipUnit = null
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship != removed_carrier and ship.ship_data != null and ship.ship_data.is_carrier:
			fallback_carrier = ship
			break

	for i: int in range(air_wings.size() - 1, -1, -1):
		var wing: StrikeWingUnit = air_wings[i]
		if not is_instance_valid(wing):
			air_wings.remove_at(i)
			continue
		if wing.parent_carrier == removed_carrier:
			if fallback_carrier != null:
				wing.reassign_parent_carrier(fallback_carrier)
			elif wing.current_order == StrikeWingUnit.WingOrder.DOCKED:
				if wing.wing_state_changed.is_connected(_on_wing_state_changed):
					wing.wing_state_changed.disconnect(_on_wing_state_changed)
				air_wings.remove_at(i)
				wing.queue_free()
			else:
				wing.reassign_parent_carrier(null)

	wings_changed.emit(squadron_id)


func _on_wing_state_changed(_wing: StrikeWingUnit) -> void:
	wings_changed.emit(squadron_id)
```

---

## `scenes/units/StrikeWingUnit.gd`

```gdscript
class_name StrikeWingUnit
extends Node2D

## Independent Strike Craft Layer (z_index = 15) for Carrier Fighter Wings & Bomber Wings.
## - Flies completely above the main fleet layer (top_level = true).
## - NEVER registered in SpatialHashGrid, NEVER collides with Ship hull_radius,
##   and NEVER triggers Ship 3-Phase Underpass.
## - Steps strictly using SimulationClock.get_sim_delta(delta).
## - Terminology: always "Wings" (Fighter Wings / Bomber Wings).

signal wing_state_changed(wing: StrikeWingUnit)

enum WingType {
	FIGHTER,
	BOMBER,
}

enum WingOrder {
	DOCKED,
	CAP,
	INTERCEPT,
	STRIKE,
	RECALL,
}

const FIGHTER_MAX_SPEED: float = 260.0 # 520.0 km/s (Option 2: 1 px = 2.0 km)
const FIGHTER_TURN_RATE_DEG: float = 150.0
const BOMBER_MAX_SPEED: float = 210.0 # 420.0 km/s
const BOMBER_TURN_RATE_DEG: float = 105.0

@export var cap_orbit_radius: float = 140.0
@export var intercept_orbit_radius: float = 78.0
@export var dock_distance: float = 24.0

var wing_name: String = "SQ-1 FTR-1"
var wing_type: WingType = WingType.FIGHTER
var current_order: WingOrder = WingOrder.DOCKED
var craft_count: int = 4
var owner_squadron_id: int = 1
var parent_carrier: ShipUnit = null
var target_node: Node2D = null
var target_pos: Vector2 = Vector2.ZERO

var is_selected: bool = false
var show_tactical_overlay: bool = false
var is_orphaned: bool = false

var velocity: Vector2 = Vector2.ZERO
var current_speed: float = 0.0

var _orbit_angle: float = 0.0
var _strike_overshoot_timer: float = 0.0
var _strike_pass_dir: Vector2 = Vector2.RIGHT
var _wing_seed_angle: float = 0.0


func _ready() -> void:
	top_level = true
	z_index = 15
	if not CommandBus.wing_order_issued.is_connected(_on_wing_order_issued):
		CommandBus.wing_order_issued.connect(_on_wing_order_issued)
	_sync_docked_visibility()


func _exit_tree() -> void:
	if CommandBus.wing_order_issued.is_connected(_on_wing_order_issued):
		CommandBus.wing_order_issued.disconnect(_on_wing_order_issued)


func configure(
	p_name: String,
	p_type: WingType,
	p_craft_count: int,
	p_squadron_id: int,
	p_carrier: ShipUnit,
	p_seed_idx: int
) -> void:
	wing_name = p_name
	wing_type = p_type
	craft_count = clampi(p_craft_count, 1, 8)
	owner_squadron_id = p_squadron_id
	parent_carrier = p_carrier
	is_orphaned = (p_carrier == null or not is_instance_valid(p_carrier))
	_wing_seed_angle = float(p_seed_idx) * 1.37
	_orbit_angle = _wing_seed_angle
	current_order = WingOrder.DOCKED
	velocity = Vector2.ZERO
	current_speed = 0.0
	if parent_carrier != null and is_instance_valid(parent_carrier):
		global_position = parent_carrier.global_position
		global_rotation = parent_carrier.global_rotation
	_sync_docked_visibility()
	queue_redraw()


func get_max_speed() -> float:
	return FIGHTER_MAX_SPEED if wing_type == WingType.FIGHTER else BOMBER_MAX_SPEED


func get_turn_rate_rad() -> float:
	return deg_to_rad(FIGHTER_TURN_RATE_DEG if wing_type == WingType.FIGHTER else BOMBER_TURN_RATE_DEG)


func get_wing_type_label() -> String:
	return "FIGHTER" if wing_type == WingType.FIGHTER else "BOMBER"


func get_order_label() -> String:
	match current_order:
		WingOrder.DOCKED:
			return "DOCKED"
		WingOrder.CAP:
			return "CAP"
		WingOrder.INTERCEPT:
			return "INTERCEPT"
		WingOrder.STRIKE:
			return "STRIKE"
		WingOrder.RECALL:
			return "RECALL"
	return "DOCKED"


func set_selected(selected: bool) -> void:
	if is_selected != selected:
		is_selected = selected
		queue_redraw()


func set_tactical_overlay_visible(active: bool) -> void:
	if show_tactical_overlay != active:
		show_tactical_overlay = active
		queue_redraw()


func reassign_parent_carrier(new_carrier: ShipUnit) -> void:
	parent_carrier = new_carrier
	is_orphaned = (parent_carrier == null or not is_instance_valid(parent_carrier))
	if is_orphaned and current_order == WingOrder.RECALL:
		current_order = WingOrder.CAP
		target_node = null
		target_pos = global_position
		wing_state_changed.emit(self)


func apply_order(order_type: WingOrder, p_target_pos: Vector2 = Vector2.ZERO, p_target_node: Node2D = null) -> void:
	var was_docked: bool = (current_order == WingOrder.DOCKED)

	if order_type == WingOrder.RECALL:
		if parent_carrier == null or not is_instance_valid(parent_carrier):
			# Orphaned Wing cannot dock; fall back to local CAP hold.
			current_order = WingOrder.CAP
			target_node = null
			target_pos = global_position
			wing_state_changed.emit(self)
			queue_redraw()
			return
		if was_docked:
			wing_state_changed.emit(self)
			return
		current_order = WingOrder.RECALL
		target_node = parent_carrier
		target_pos = parent_carrier.global_position
		wing_state_changed.emit(self)
		queue_redraw()
		return

	if order_type == WingOrder.DOCKED:
		current_order = WingOrder.DOCKED
		target_node = null
		velocity = Vector2.ZERO
		current_speed = 0.0
		_sync_docked_visibility()
		wing_state_changed.emit(self)
		queue_redraw()
		return

	# Launching from Carrier bay if currently DOCKED.
	if was_docked:
		if parent_carrier != null and is_instance_valid(parent_carrier):
			global_position = parent_carrier.global_position + Vector2(18.0, 0.0).rotated(parent_carrier.global_rotation)
			global_rotation = parent_carrier.global_rotation
		current_speed = get_max_speed() * 0.55
		velocity = Vector2.RIGHT.rotated(global_rotation) * current_speed

	current_order = order_type
	target_node = p_target_node if (p_target_node != null and is_instance_valid(p_target_node)) else null
	if target_node != null:
		target_pos = target_node.global_position
	elif p_target_pos != Vector2.ZERO or order_type != WingOrder.CAP:
		target_pos = p_target_pos
	elif parent_carrier != null and is_instance_valid(parent_carrier):
		target_pos = parent_carrier.global_position
	else:
		target_pos = global_position

	_strike_overshoot_timer = 0.0
	_sync_docked_visibility()
	wing_state_changed.emit(self)
	queue_redraw()


func _on_wing_order_issued(
	wing_instance_ids: Array[int],
	order_type: int,
	p_target_pos: Vector2,
	p_target_node: Node2D
) -> void:
	if not wing_instance_ids.has(get_instance_id()):
		return
	var safe_order: WingOrder = clampi(order_type, int(WingOrder.DOCKED), int(WingOrder.RECALL)) as WingOrder
	apply_order(safe_order, p_target_pos, p_target_node)


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_wing_physics(step_dt)

	if visible and (is_selected or show_tactical_overlay):
		queue_redraw()


func _step_wing_physics(delta: float) -> void:
	if target_node != null and not is_instance_valid(target_node):
		target_node = null
	if parent_carrier != null and not is_instance_valid(parent_carrier):
		parent_carrier = null
		is_orphaned = true

	if current_order == WingOrder.DOCKED:
		if parent_carrier != null:
			global_position = parent_carrier.global_position
			global_rotation = parent_carrier.global_rotation
		velocity = Vector2.ZERO
		current_speed = 0.0
		visible = false
		return

	visible = true
	var max_spd: float = get_max_speed()
	var turn_rad: float = get_turn_rate_rad()
	var desired_point: Vector2 = global_position

	match current_order:
		WingOrder.CAP:
			var center: Vector2 = _resolve_cap_center()
			var omega: float = (max_spd * 0.85) / maxf(cap_orbit_radius, 40.0)
			_orbit_angle = wrapf(_orbit_angle + omega * delta, -PI, PI)
			var lead_angle: float = _orbit_angle + 0.42
			desired_point = center + Vector2(cos(lead_angle), sin(lead_angle)) * cap_orbit_radius

		WingOrder.INTERCEPT:
			var tgt: Vector2 = target_node.global_position if target_node != null else target_pos
			target_pos = tgt
			var dist_to_tgt: float = global_position.distance_to(tgt)
			if dist_to_tgt > intercept_orbit_radius * 1.15:
				desired_point = tgt
			else:
				var omega: float = max_spd / maxf(intercept_orbit_radius, 35.0)
				_orbit_angle = wrapf(_orbit_angle + omega * delta, -PI, PI)
				desired_point = tgt + Vector2(cos(_orbit_angle), sin(_orbit_angle)) * intercept_orbit_radius

		WingOrder.STRIKE:
			var tgt: Vector2 = target_node.global_position if target_node != null else target_pos
			target_pos = tgt
			if _strike_overshoot_timer > 0.0:
				_strike_overshoot_timer = maxf(_strike_overshoot_timer - delta, 0.0)
				desired_point = global_position + _strike_pass_dir * 160.0
			else:
				desired_point = tgt
				if global_position.distance_to(tgt) <= 34.0:
					_strike_pass_dir = Vector2.RIGHT.rotated(global_rotation)
					_strike_overshoot_timer = 0.72

		WingOrder.RECALL:
			if parent_carrier == null:
				current_order = WingOrder.CAP
				target_node = null
				target_pos = global_position
				wing_state_changed.emit(self)
				return
			var carrier_pos: Vector2 = parent_carrier.global_position
			target_pos = carrier_pos
			if global_position.distance_to(carrier_pos) <= dock_distance:
				current_order = WingOrder.DOCKED
				global_position = carrier_pos
				velocity = Vector2.ZERO
				current_speed = 0.0
				_sync_docked_visibility()
				wing_state_changed.emit(self)
				queue_redraw()
				return
			desired_point = carrier_pos

	var to_target: Vector2 = desired_point - global_position
	var steer_dir: Vector2 = to_target.normalized() if to_target.length_squared() > 1.0 else Vector2.RIGHT.rotated(global_rotation)
	steer_dir = _apply_massive_obstacle_detour(steer_dir, max_spd)

	if steer_dir.length_squared() > 0.01:
		var desired_angle: float = steer_dir.angle()
		var ang_err: float = angle_difference(global_rotation, desired_angle)
		var max_step: float = turn_rad * delta
		global_rotation = wrapf(global_rotation + clampf(ang_err, -max_step, max_step), -PI, PI)

	var accel: float = max_spd * 2.4
	current_speed = move_toward(current_speed, max_spd, accel * delta)
	velocity = Vector2.RIGHT.rotated(global_rotation) * current_speed
	global_position += velocity * delta
	_clamp_outside_detour_obstacles()


func _apply_massive_obstacle_detour(desired_dir: Vector2, max_spd: float) -> Vector2:
	if not is_inside_tree():
		return desired_dir
	var margin: float = 28.0
	var lookahead: float = maxf(max_spd * 0.55, 95.0)
	var deflect: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or obs.obstacle_data == null:
			continue
		if not obs.obstacle_data.wings_must_detour:
			continue
		var obs_r: float = obs.get_bounding_radius() + margin
		var to_obs: Vector2 = obs.global_position - global_position
		var dist: float = to_obs.length()
		if dist > obs_r + lookahead:
			continue
		var avoid_vec: Vector2 = obs.get_avoidance_vector(global_position, desired_dir * max_spd, margin)
		if avoid_vec.length_squared() > 0.001:
			deflect += avoid_vec * 2.2
		elif dist < obs_r + lookahead * 0.85:
			var proj: float = to_obs.dot(desired_dir)
			if proj > 0.0 and proj < lookahead + obs_r:
				var perp: Vector2 = to_obs - desired_dir * proj
				if perp.length() < obs_r:
					var side: Vector2 = (
						-perp.normalized()
						if perp.length_squared() > 1.0
						else Vector2(-desired_dir.y, desired_dir.x)
					)
					var weight: float = clampf(1.0 - (perp.length() / maxf(obs_r, 1.0)), 0.25, 1.0)
					deflect += side * (weight * 2.0)
	if deflect.length_squared() > 0.001:
		return (desired_dir + deflect).normalized()
	return desired_dir


func _clamp_outside_detour_obstacles() -> void:
	if not is_inside_tree():
		return
	var margin: float = 18.0
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or obs.obstacle_data == null:
			continue
		if not obs.obstacle_data.wings_must_detour:
			continue
		if obs.is_point_inside(global_position, margin):
			global_position = obs.get_closest_exterior_point(global_position, margin)


func _resolve_cap_center() -> Vector2:
	if target_node != null and is_instance_valid(target_node):
		target_pos = target_node.global_position
		return target_pos
	if parent_carrier != null and is_instance_valid(parent_carrier):
		target_pos = parent_carrier.global_position
		return target_pos
	return target_pos


func _sync_docked_visibility() -> void:
	visible = (current_order != WingOrder.DOCKED)


func _draw() -> void:
	if not visible:
		return

	# Clean Screen Visuals: only draw flight path/target vector when Wing is selected or holding Spacebar.
	if is_selected or show_tactical_overlay:
		var world_goal: Vector2 = _resolve_draw_goal()
		var local_goal: Vector2 = to_local(world_goal)
		var line_col: Color = _get_order_color()
		_draw_dashed_line_local(Vector2.ZERO, local_goal, line_col, 1.5, 9.0, 6.0)
		draw_arc(local_goal, 11.0, 0.0, TAU, 18, line_col, 1.5, true)
		if current_order == WingOrder.CAP:
			draw_arc(local_goal, cap_orbit_radius, 0.0, TAU, 36, Color(line_col.r, line_col.g, line_col.b, 0.25), 1.2, true)

	if is_selected:
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 24, Color(0.20, 0.98, 1.0, 0.90), 1.8, true)

	# Draw V-formation cluster of individual Fighter or Bomber strike craft (+X bow).
	var offsets: Array[Vector2] = _compute_craft_v_offsets()
	for off: Vector2 in offsets:
		if wing_type == WingType.FIGHTER:
			_draw_fighter_craft(off)
		else:
			_draw_bomber_craft(off)


func _resolve_draw_goal() -> Vector2:
	if current_order == WingOrder.CAP:
		return _resolve_cap_center()
	if current_order == WingOrder.RECALL and parent_carrier != null and is_instance_valid(parent_carrier):
		return parent_carrier.global_position
	if target_node != null and is_instance_valid(target_node):
		return target_node.global_position
	return target_pos


func _get_order_color() -> Color:
	match current_order:
		WingOrder.CAP:
			return Color(0.25, 0.94, 1.0, 0.78)
		WingOrder.INTERCEPT:
			return Color(1.0, 0.80, 0.22, 0.84)
		WingOrder.STRIKE:
			return Color(1.0, 0.36, 0.30, 0.86)
		WingOrder.RECALL:
			return Color(0.55, 0.95, 0.58, 0.78)
	return Color(0.65, 0.82, 0.92, 0.65)


func _compute_craft_v_offsets() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step_x: float = 9.0 if wing_type == WingType.FIGHTER else 11.0
	var step_y: float = 8.5 if wing_type == WingType.FIGHTER else 10.5
	for i: int in range(craft_count):
		if i == 0:
			pts.append(Vector2(6.0, 0.0))
		else:
			var rank: int = ceili(float(i) * 0.5)
			var side: float = 1.0 if (i % 2 == 1) else -1.0
			pts.append(Vector2(6.0 - float(rank) * step_x, side * float(rank) * step_y))
	return pts


func _draw_fighter_craft(center: Vector2) -> void:
	# Crisp delta-wing arrowhead pointing +X.
	var poly: PackedVector2Array = PackedVector2Array([
		center + Vector2(6.5, 0.0),
		center + Vector2(-4.5, 4.5),
		center + Vector2(-2.2, 0.0),
		center + Vector2(-4.5, -4.5),
	])
	draw_colored_polygon(poly, Color(0.70, 0.96, 1.0, 0.95))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color(0.10, 0.40, 0.52, 0.95), 1.0, true)


func _draw_bomber_craft(center: Vector2) -> void:
	# Heavier twin-hull strike bomber pointing +X.
	var poly: PackedVector2Array = PackedVector2Array([
		center + Vector2(7.0, -2.5),
		center + Vector2(7.0, 2.5),
		center + Vector2(1.0, 5.5),
		center + Vector2(-6.0, 4.2),
		center + Vector2(-4.5, 0.0),
		center + Vector2(-6.0, -4.2),
		center + Vector2(1.0, -5.5),
	])
	draw_colored_polygon(poly, Color(1.0, 0.78, 0.28, 0.96))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4], poly[5], poly[6], poly[0]]), Color(0.45, 0.26, 0.06, 0.95), 1.0, true)


func _draw_dashed_line_local(
	from_pt: Vector2,
	to_pt: Vector2,
	col: Color,
	width: float,
	dash_len: float,
	gap_len: float
) -> void:
	var diff: Vector2 = to_pt - from_pt
	var total: float = diff.length()
	if total < 2.0:
		return
	var dir: Vector2 = diff / total
	var dist: float = 0.0
	var step: float = dash_len + gap_len
	while dist < total:
		var seg_end: float = minf(dist + dash_len, total)
		draw_line(from_pt + dir * dist, from_pt + dir * seg_end, col, width, true)
		dist += step
```

---

## `scripts/core/CommandBus.gd`

```gdscript
extends Node

## Central command dispatcher for all player tactical orders.
## Keeps input and HUD strictly decoupled from simulation nodes and prepares
## for Host-Authoritative Co-op RPC routing in Milestone 4.

## Multi-instance Co-op routing hook (0 = default local sector battle instance).
var active_battle_id: int = 0

enum FormationType {
	LINE,
	COLUMN,
	WEDGE,
	DISPERSED,
}

enum IntervalType {
	CLOSE,
	COMPACT,
	STANDARD,
	LOOSE,
	INDEPENDENT,
}

enum CompositionType {
	CAPITAL_LEAD,
	CRUISER_LEAD,
	DESTROYER_SCREEN,
	BALANCED,
	CITADEL,
	BULWARK,
}

enum FlagshipPosition {
	FRONT,
	CENTER,
	REAR,
}

signal squadron_move_ordered(squadron_id: int, target_position: Vector2, target_facing: float, queue_order: bool)
signal squadron_formation_ordered(squadron_id: int, formation: FormationType)
signal squadron_rank_ordered(squadron_id: int, rank_delta: int)
signal squadron_interval_ordered(squadron_id: int, interval: IntervalType)
signal squadron_composition_ordered(squadron_id: int, composition: CompositionType)
signal squadron_wait_toggle_ordered(squadron_id: int, wait_enabled: bool)
signal squadron_pass_through_ordered(squadron_id: int, allow_pass_through: bool)
signal squadron_flagship_pos_ordered(squadron_id: int, pos_mode: FlagshipPosition)
signal squadron_speed_limit_ordered(squadron_id: int, speed_ratio: float)
signal squadron_lock_facing_ordered(squadron_id: int, locked: bool)
signal squadron_lock_target_ordered(squadron_id: int, target_node: Node2D)
signal squadron_stop_ordered(squadron_id: int)
signal squadron_nudge_ordered(squadron_id: int, world_delta: Vector2)
signal squadron_rotate_ordered(squadron_id: int, angle_delta_rad: float)
signal group_move_ordered(squadron_ids: Array[int], target_pos: Vector2, target_facing: float, queue_order: bool, preserve_layout: bool)
signal group_unified_formation_ordered(squadron_ids: Array[int], formation: FormationType)
signal wing_order_issued(wing_instance_ids: Array[int], order_type: int, target_pos: Vector2, target_node: Node2D)


func issue_move_order(
	squadron_id: int,
	target_position: Vector2,
	target_facing: float,
	queue_order: bool = false
) -> void:
	squadron_move_ordered.emit(squadron_id, target_position, target_facing, queue_order)


func issue_formation_order(squadron_id: int, formation: FormationType) -> void:
	squadron_formation_ordered.emit(squadron_id, formation)


func issue_rank_order(squadron_id: int, rank_delta: int) -> void:
	squadron_rank_ordered.emit(squadron_id, rank_delta)


func issue_interval_order(squadron_id: int, interval: IntervalType) -> void:
	squadron_interval_ordered.emit(squadron_id, interval)


func issue_composition_order(squadron_id: int, composition: CompositionType) -> void:
	squadron_composition_ordered.emit(squadron_id, composition)


func issue_wait_toggle_order(squadron_id: int, wait_enabled: bool) -> void:
	squadron_wait_toggle_ordered.emit(squadron_id, wait_enabled)


func issue_pass_through_order(squadron_id: int, allow_pass_through: bool) -> void:
	squadron_pass_through_ordered.emit(squadron_id, allow_pass_through)


func issue_flagship_pos_order(squadron_id: int, pos_mode: FlagshipPosition) -> void:
	squadron_flagship_pos_ordered.emit(squadron_id, pos_mode)


func issue_speed_limit_order(squadron_id: int, speed_ratio: float) -> void:
	squadron_speed_limit_ordered.emit(squadron_id, speed_ratio)


func issue_lock_facing_order(squadron_id: int, locked: bool) -> void:
	squadron_lock_facing_ordered.emit(squadron_id, locked)


func issue_lock_target_order(squadron_id: int, target_node: Node2D) -> void:
	squadron_lock_target_ordered.emit(squadron_id, target_node)


func issue_stop_order(squadron_id: int) -> void:
	squadron_stop_ordered.emit(squadron_id)


func issue_nudge_order(squadron_id: int, world_delta: Vector2) -> void:
	squadron_nudge_ordered.emit(squadron_id, world_delta)


func issue_rotate_order(squadron_id: int, angle_delta_rad: float) -> void:
	squadron_rotate_ordered.emit(squadron_id, angle_delta_rad)


func issue_group_move_order(
	squadron_ids: Array[int],
	target_pos: Vector2,
	target_facing: float,
	queue_order: bool = false,
	preserve_layout: bool = false
) -> void:
	group_move_ordered.emit(squadron_ids, target_pos, target_facing, queue_order, preserve_layout)


func issue_group_unified_formation_order(
	squadron_ids: Array[int],
	formation: FormationType
) -> void:
	group_unified_formation_ordered.emit(squadron_ids, formation)


func issue_wing_order(
	wing_instance_ids: Array[int],
	order_type: int,
	target_pos: Vector2 = Vector2.ZERO,
	target_node: Node2D = null
) -> void:
	wing_order_issued.emit(wing_instance_ids, order_type, target_pos, target_node)
```

---

## `scripts/core/ShipDataRegistry.gd`

```gdscript
@tool
class_name ShipDataRegistry
extends RefCounted

## Central catalog discovering all available ShipData (.tres) resources for the
## F5 Pre-Battle Fleet Setup Popup, BattleSector Default Reset, and Object Designer.
##
## Order guarantee:
##   1. Built-in Default 3 Ships (always first, fixed order): Destroyer, Cruiser, Battleship.
##   2. Any Custom Ships auto-discovered from res://data/custom_ships/ and res://data/.

static var DEFAULT_SHIP_PATHS: Array[String] = [
	"res://data/destroyer.tres",
	"res://data/cruiser.tres",
	"res://data/battleship.tres",
	"res://data/carrier.tres",
]

static var DEFAULT_OBSTACLE_PATHS: Array[String] = [
	"res://data/obstacle_square.tres",
	"res://data/obstacle_triangle.tres",
	"res://data/obstacle_circle.tres",
]

const CUSTOM_SHIPS_DIR: String = "res://data/custom_ships"
const CUSTOM_OBSTACLES_DIR: String = "res://data/custom_obstacles"
const DATA_ROOT_DIR: String = "res://data"


static func is_default_ship_path(res_path: String) -> bool:
	return DEFAULT_SHIP_PATHS.has(res_path)


static func get_default_ship_datas() -> Array[ShipData]:
	var result: Array[ShipData] = []
	for path: String in DEFAULT_SHIP_PATHS:
		if ResourceLoader.exists(path):
			var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res is ShipData:
				result.append(res as ShipData)
	return result


static func get_custom_ship_datas() -> Array[ShipData]:
	var seen_paths: Dictionary = {}
	for def_path: String in DEFAULT_SHIP_PATHS:
		seen_paths[def_path] = true

	var found: Array[ShipData] = []
	_scan_dir_for_ships(CUSTOM_SHIPS_DIR, seen_paths, found, true)
	_scan_dir_for_ships(DATA_ROOT_DIR, seen_paths, found, false)

	found.sort_custom(
		func(a: ShipData, b: ShipData) -> bool:
			var name_a: String = a.ship_class_name.to_lower() if not a.ship_class_name.is_empty() else a.resource_path.to_lower()
			var name_b: String = b.ship_class_name.to_lower() if not b.ship_class_name.is_empty() else b.resource_path.to_lower()
			if name_a != name_b:
				return name_a < name_b
			return a.resource_path < b.resource_path
	)
	return found


static func get_all_ship_datas() -> Array[ShipData]:
	var all_ships: Array[ShipData] = get_default_ship_datas()
	for custom_ship: ShipData in get_custom_ship_datas():
		all_ships.append(custom_ship)
	return all_ships


static func get_all_obstacle_datas() -> Array[ObstacleData]:
	var result: Array[ObstacleData] = []
	var seen: Dictionary = {}
	for def_path: String in DEFAULT_OBSTACLE_PATHS:
		seen[def_path] = true
		if ResourceLoader.exists(def_path):
			var res: Resource = ResourceLoader.load(def_path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res is ObstacleData:
				result.append(res as ObstacleData)
	_scan_dir_for_obstacles(CUSTOM_OBSTACLES_DIR, seen, result, true)
	_scan_dir_for_obstacles(DATA_ROOT_DIR, seen, result, false)
	return result


static func get_ship_display_label(ship_data: ShipData) -> String:
	if ship_data == null:
		return "Unknown"
	var base_name: String = (
		ship_data.ship_class_name
		if not ship_data.ship_class_name.is_empty()
		else ship_data.resource_path.get_file().get_basename()
	)
	if is_default_ship_path(ship_data.resource_path):
		return base_name
	return "%s [Custom]" % base_name


static func find_ship_index_by_data(all_ships: Array[ShipData], target: ShipData) -> int:
	if target == null:
		return 0
	for i: int in range(all_ships.size()):
		if all_ships[i] == target:
			return i
		if not target.resource_path.is_empty() and all_ships[i].resource_path == target.resource_path:
			return i
	for i: int in range(all_ships.size()):
		if all_ships[i].ship_class_name == target.ship_class_name:
			return i
	return 0


## Canonical 3 Default Test Squadrons:
##   SQ-1: 12 Destroyers
##   SQ-2: 1 Battleship + 1 Cruiser + 6 Destroyers
##   SQ-3: 6 Destroyers
static func build_default_3_squadron_specs() -> Array[Dictionary]:
	var defaults: Array[ShipData] = get_default_ship_datas()
	var dd: ShipData = defaults[0] if defaults.size() > 0 else null
	var ca: ShipData = defaults[1] if defaults.size() > 1 else dd
	var bb: ShipData = defaults[2] if defaults.size() > 2 else dd

	var specs: Array[Dictionary] = [
		{
			"name": "SQ-1",
			"spawn_pos": Vector2(-360.0, 40.0),
			"entries": [
				{"ship_data": dd, "quantity": 12},
			],
		},
		{
			"name": "SQ-2",
			"spawn_pos": Vector2(-90.0, 40.0),
			"entries": [
				{"ship_data": bb, "quantity": 1},
				{"ship_data": ca, "quantity": 1},
				{"ship_data": dd, "quantity": 6},
			],
		},
		{
			"name": "SQ-3",
			"spawn_pos": Vector2(200.0, 40.0),
			"entries": [
				{"ship_data": dd, "quantity": 6},
			],
		},
	]
	return specs


static func _scan_dir_for_ships(
	dir_path: String,
	seen_paths: Dictionary,
	out_ships: Array[ShipData],
	recursive: bool
) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if entry == "." or entry == ".." or entry.begins_with("."):
			entry = dir.get_next()
			continue

		var full_path: String = dir_path.path_join(entry)
		if dir.current_is_dir():
			if recursive:
				_scan_dir_for_ships(full_path, seen_paths, out_ships, true)
		elif entry.ends_with(".tres"):
			if not seen_paths.has(full_path):
				seen_paths[full_path] = true
				var loaded: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
				if loaded is ShipData:
					out_ships.append(loaded as ShipData)
		entry = dir.get_next()
	dir.list_dir_end()


static func _scan_dir_for_obstacles(
	dir_path: String,
	seen_paths: Dictionary,
	out_obs: Array[ObstacleData],
	recursive: bool
) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if entry == "." or entry == ".." or entry.begins_with("."):
			entry = dir.get_next()
			continue

		var full_path: String = dir_path.path_join(entry)
		if dir.current_is_dir():
			if recursive:
				_scan_dir_for_obstacles(full_path, seen_paths, out_obs, true)
		elif entry.ends_with(".tres"):
			if not seen_paths.has(full_path):
				seen_paths[full_path] = true
				var loaded: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
				if loaded is ObstacleData:
					out_obs.append(loaded as ObstacleData)
		entry = dir.get_next()
	dir.list_dir_end()
```

---

## `scripts/core/SimulationClock.gd`

```gdscript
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
```

---

## `scripts/core/SpatialHashGrid.gd`

```gdscript
class_name SpatialHashGrid
extends RefCounted

## Lightweight 2D uniform cell hash grid rebuilt once per physics tick.
## Eliminates O(N^2) full-scene ship scans so 10 Squadrons (100-250+ ships)
## query nearby neighbors for avoidance_radius, hull_radius, and underpass in O(1) average time.

var cell_size: float = 160.0
var _inv_cell_size: float = 1.0 / 160.0
var _cells: Dictionary = {}
var _ship_count: int = 0


func _init(p_cell_size: float = 160.0) -> void:
	cell_size = maxf(p_cell_size, 32.0)
	_inv_cell_size = 1.0 / cell_size


func clear() -> void:
	_cells.clear()
	_ship_count = 0


func get_ship_count() -> int:
	return _ship_count


func insert(ship: ShipUnit) -> void:
	if ship == null or not is_instance_valid(ship):
		return
	var key: Vector2i = _world_to_cell(ship.global_position)
	if not _cells.has(key):
		var bucket: Array[ShipUnit] = []
		bucket.append(ship)
		_cells[key] = bucket
	else:
		var existing: Array = _cells[key]
		existing.append(ship)
	_ship_count += 1


func rebuild_from_ships(all_ships: Array[ShipUnit]) -> void:
	clear()
	for ship: ShipUnit in all_ships:
		insert(ship)


func query_radius_into(center: Vector2, radius: float, out_results: Array[ShipUnit]) -> void:
	out_results.clear()
	if _ship_count == 0:
		return

	var min_cx: int = floori((center.x - radius) * _inv_cell_size)
	var max_cx: int = floori((center.x + radius) * _inv_cell_size)
	var min_cy: int = floori((center.y - radius) * _inv_cell_size)
	var max_cy: int = floori((center.y + radius) * _inv_cell_size)
	var radius_sq: float = radius * radius

	for cx: int in range(min_cx, max_cx + 1):
		for cy: int in range(min_cy, max_cy + 1):
			var key: Vector2i = Vector2i(cx, cy)
			if not _cells.has(key):
				continue
			var bucket: Array = _cells[key]
			for item: Variant in bucket:
				var ship: ShipUnit = item as ShipUnit
				if ship != null and is_instance_valid(ship):
					if center.distance_squared_to(ship.global_position) <= radius_sq:
						out_results.append(ship)


func query_radius(center: Vector2, radius: float) -> Array[ShipUnit]:
	var results: Array[ShipUnit] = []
	query_radius_into(center, radius, results)
	return results


func _world_to_cell(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x * _inv_cell_size), floori(pos.y * _inv_cell_size))
```

---

## `scripts/core/SpriteHitboxGenerator.gd`

```gdscript
class_name SpriteHitboxGenerator
extends RefCounted

## Generates and caches simplified centered hull polygons from Sprite2D Texture2D alpha masks.
## Runs ONCE per (texture, epsilon, alpha_threshold) via Godot 4 BitMap.opaque_to_polygons()
## and caches results in memory so zero per-frame alpha pixel scanning ever occurs.

static var _cache: Dictionary = {}


static func _make_cache_key(texture: Texture2D, epsilon: float, alpha_threshold: float) -> String:
	return "%d_%.3f_%.3f" % [texture.get_instance_id(), epsilon, alpha_threshold]


static func has_cached(
	texture: Texture2D,
	epsilon: float = 2.0,
	alpha_threshold: float = 0.1
) -> bool:
	if texture == null:
		return false
	return _cache.has(_make_cache_key(texture, epsilon, alpha_threshold))


static func clear_cache() -> void:
	_cache.clear()


static func generate_hitbox_polygon(
	texture: Texture2D,
	epsilon: float = 2.0,
	alpha_threshold: float = 0.1
) -> PackedVector2Array:
	if texture == null:
		return PackedVector2Array()

	var key: String = _make_cache_key(texture, epsilon, alpha_threshold)
	if _cache.has(key):
		var cached: PackedVector2Array = _cache[key] as PackedVector2Array
		return PackedVector2Array(cached)

	var img: Image = texture.get_image()
	if img == null or img.is_empty():
		return PackedVector2Array()

	var img_size: Vector2i = img.get_size()
	var half_size: Vector2 = Vector2(float(img_size.x) * 0.5, float(img_size.y) * 0.5)

	var bitmap: BitMap = BitMap.new()
	bitmap.create_from_image_alpha(img, clampf(alpha_threshold, 0.01, 0.99))

	var raw_polys: Array[PackedVector2Array] = bitmap.opaque_to_polygons(
		Rect2i(Vector2i.ZERO, img_size),
		maxf(epsilon, 0.5)
	)

	var best_poly: PackedVector2Array = PackedVector2Array()
	var best_area: float = -1.0
	for poly: PackedVector2Array in raw_polys:
		if poly.size() < 3:
			continue
		var area: float = _polygon_abs_area(poly)
		if area > best_area:
			best_area = area
			best_poly = poly

	var centered: PackedVector2Array = PackedVector2Array()
	if best_poly.size() >= 3:
		for pt: Vector2 in best_poly:
			centered.append(pt - half_size)
	else:
		# Safe fallback bounding box if texture alpha is fully transparent/empty.
		centered = PackedVector2Array([
			Vector2(-half_size.x, -half_size.y),
			Vector2(half_size.x, -half_size.y),
			Vector2(half_size.x, half_size.y),
			Vector2(-half_size.x, half_size.y),
		])

	_cache[key] = centered
	return PackedVector2Array(centered)


static func compute_bounding_radius(polygon: PackedVector2Array) -> float:
	var max_r_sq: float = 0.0
	for pt: Vector2 in polygon:
		max_r_sq = maxf(max_r_sq, pt.length_squared())
	return sqrt(max_r_sq)


static func _polygon_abs_area(poly: PackedVector2Array) -> float:
	var n: int = poly.size()
	if n < 3:
		return 0.0
	var area2: float = 0.0
	for i: int in range(n):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		area2 += a.x * b.y - b.x * a.y
	return absf(area2) * 0.5
```

---

## `scripts/core/StatModifierPipeline.gd`

```gdscript
class_name StatModifierPipeline
extends RefCounted

## HOI4-style labeled stat modifier pipeline foundation for Speed, Heat, Weapons & Evasion.
## Formula:
##   Effective = clampf((base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult, min_val, max_val)
## Each ModifierEntry carries source_id and label so future M2/M3 tooltips can show exact breakdowns.

enum OpType {
	FLAT,
	ADD_PCT,
	MULT,
}


class ModifierEntry extends RefCounted:
	var source_id: String = ""
	var label: String = ""
	var op_type: OpType = OpType.FLAT
	var value: float = 0.0

	func _init(
		p_source_id: String = "",
		p_label: String = "",
		p_op_type: OpType = OpType.FLAT,
		p_value: float = 0.0
	) -> void:
		source_id = p_source_id
		label = p_label
		op_type = p_op_type
		value = p_value


static func make_entry(
	source_id: String,
	label: String,
	op_type: OpType,
	value: float
) -> ModifierEntry:
	return ModifierEntry.new(source_id, label, op_type, value)


static func evaluate(
	base_val: float,
	modifiers: Array[ModifierEntry],
	min_val: float = -INF,
	max_val: float = INF
) -> float:
	var sum_flat: float = 0.0
	var sum_add_pct: float = 0.0
	var prod_mult: float = 1.0

	for entry: ModifierEntry in modifiers:
		if entry == null:
			continue
		match entry.op_type:
			OpType.FLAT:
				sum_flat += entry.value
			OpType.ADD_PCT:
				sum_add_pct += entry.value
			OpType.MULT:
				prod_mult *= entry.value

	var raw_val: float = (base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult
	return clampf(raw_val, min_val, max_val)


static func build_breakdown(
	base_val: float,
	modifiers: Array[ModifierEntry],
	min_val: float = -INF,
	max_val: float = INF
) -> Dictionary:
	var sum_flat: float = 0.0
	var sum_add_pct: float = 0.0
	var prod_mult: float = 1.0
	var entries: Array[Dictionary] = []

	for entry: ModifierEntry in modifiers:
		if entry == null:
			continue
		match entry.op_type:
			OpType.FLAT:
				sum_flat += entry.value
			OpType.ADD_PCT:
				sum_add_pct += entry.value
			OpType.MULT:
				prod_mult *= entry.value
		entries.append({
			"source_id": entry.source_id,
			"label": entry.label,
			"op_type": entry.op_type,
			"value": entry.value,
		})

	var effective: float = clampf(
		(base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult,
		min_val,
		max_val
	)
	return {
		"base": base_val,
		"sum_flat": sum_flat,
		"sum_add_pct": sum_add_pct,
		"prod_mult": prod_mult,
		"effective": effective,
		"entries": entries,
	}
```

---

## `scripts/core/TacticalUnits.gd`

```gdscript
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
```

---

## `tests/verify_m1_7a.gd`

```gdscript
extends Node

## Mandatory Milestone 1.7a Headless Verification Suite
## Tests:
## 1. Group Formation & Non-Crossing (3 Squadrons, shared Group path, preserved internal formations, 180 flip)
## 2. Underpass Rules (3.1 Inter-Squadron, 3.2 Intra-Squadron Size, 3.3 Same-Class Tie-Breaker) & Hull Separation
## 3. Pass-Through Obstacle Modifier (allow_pass_through = true speed cap vs false detour)
## 4. Flagship Position (6.1 -> 6.2 -> 6.3 -> 6.4 zero duplicate slots) & Flagship Straggler (3.0s)
## 5. 10-Squadron Scalability (100+ ships via SpatialHashGrid) & Sandbox Config API

var _errors: Array[String] = []


func _ready() -> void:
	var sector_scene: PackedScene = load("res://scenes/sector/BattleSector.tscn") as PackedScene
	if sector_scene == null:
		_errors.append("Failed to load res://scenes/sector/BattleSector.tscn")
		_finish()
		return

	var sector: BattleSector = sector_scene.instantiate() as BattleSector
	if sector == null:
		_errors.append("BattleSector root is not BattleSector")
		_finish()
		return

	add_child(sector)

	_test_group_formation_and_non_crossing(sector)
	_test_underpass_rules_and_hull_separation(sector)
	_test_pass_through_obstacle_modifier(sector)
	_test_flagship_position_and_straggler(sector)
	_test_10_squadron_scalability_and_sandbox_config(sector)

	sector.free()
	_finish()


func _step_world(sector: BattleSector, seconds: float, dt: float = 1.0 / 60.0) -> void:
	var steps: int = int(seconds / dt)
	for _s: int in range(steps):
		sector.rebuild_spatial_grid()
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(dt)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(dt)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(dt)


func _test_group_formation_and_non_crossing(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Assign distinct internal formations to each Squadron.
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE_ABREAST)
	CommandBus.issue_formation_order(2, CommandBus.FormationType.WEDGE)
	CommandBus.issue_formation_order(3, CommandBus.FormationType.LINE_AHEAD)

	# Position SQ-1 (North), SQ-2 (Center), SQ-3 (South) facing East (0 rad) in open space.
	var positions: Array[Vector2] = [
		Vector2(-1500.0, -500.0),
		Vector2(-1500.0, 0.0),
		Vector2(-1500.0, 500.0),
	]
	var sqs: Array[SquadronAnchor] = [sq1, sq2, sq3]
	for k: int in range(3):
		sqs[k].global_position = positions[k]
		sqs[k].rotation = 0.0
		sqs[k]._broadcast_slots(Vector2.ZERO, 0.0, true)

	# Issue Group move + 180-degree reversal order via CommandBus.
	var group_dest: Vector2 = Vector2(-2100.0, 0.0)
	var reverse_facing: float = PI
	CommandBus.issue_group_move_order([1, 2, 3], group_dest, reverse_facing)

	if sector.group_anchors.is_empty():
		_errors.append("[Group] CommandBus.group_move_ordered did not create a GroupAnchor")
		return

	# Verify optimal non-crossing assignment keeps North SQ-1 on North (y < 0) and South SQ-3 on South (y > 0).
	var layout: Dictionary = GroupAnchor.compute_optimal_group_layout(
		sqs,
		group_dest,
		reverse_facing,
		sector.multi_squadron_padding
	)
	var targets: Dictionary = layout["world_targets"]
	var sq1_dest: Vector2 = targets[1] as Vector2
	var sq3_dest: Vector2 = targets[3] as Vector2
	if not (sq1_dest.y < 0.0 and sq3_dest.y > 0.0):
		_errors.append(
			"[Group] 180-deg reversal crossed flanks! SQ-1 dest=%s, SQ-3 dest=%s"
			% [sq1_dest, sq3_dest]
		)

	_step_world(sector, 14.0)

	# Confirm each Squadron preserved its own internal formation throughout Group transit.
	if sq1.current_formation != CommandBus.FormationType.LINE_ABREAST:
		_errors.append("[Group] SQ-1 lost LINE_ABREAST formation during Group move")
	if sq2.current_formation != CommandBus.FormationType.WEDGE:
		_errors.append("[Group] SQ-2 lost WEDGE formation during Group move")
	if sq3.current_formation != CommandBus.FormationType.LINE_AHEAD:
		_errors.append("[Group] SQ-3 lost LINE_AHEAD formation during Group move")

	# Confirm Group cohesive arrival without flank crossing.
	if not (sq1.global_position.y < sq2.global_position.y and sq2.global_position.y < sq3.global_position.y):
		_errors.append(
			"[Group] Flank ordering broke after Group move: y=[%.1f, %.1f, %.1f]"
			% [sq1.global_position.y, sq2.global_position.y, sq3.global_position.y]
		)


func _test_underpass_rules_and_hull_separation(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Detach any active groups.
	for grp: GroupAnchor in sector.group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()

	# --- Rule 3.1: Moving Squadron (SQ-1) passes through Stationary Squadron (SQ-3) ---
	sq3.global_position = Vector2(1800.0, 1400.0)
	sq3.rotation = 0.0
	sq3._is_moving = false
	sq3._is_wheeling_in_place = false
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)

	sq1.global_position = Vector2(1400.0, 1400.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)

	CommandBus.issue_move_order(1, Vector2(2300.0, 1400.0), 0.0)

	var moving_underpassed: bool = false
	var min_moving_scale_ratio: float = 1.0
	var saw_lower_z: bool = false
	var exceeded_underpass_speed: bool = false
	var stationary_dove: bool = false

	for _s: int in range(600):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		sq3._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			if ship.is_underpassing():
				moving_underpassed = true
				var ratio: float = ship.get_current_visual_scale() / ship.ship_data.visual_scale
				min_moving_scale_ratio = minf(min_moving_scale_ratio, ratio)
				if ship.z_index < 0:
					saw_lower_z = true
				if ship.get_underpass_blend() > 0.8:
					if ship.velocity.length() > ship.ship_data.max_speed * ship.ship_data.underpass_speed_ratio + 2.0:
						exceeded_underpass_speed = true
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if ship.is_underpassing():
				stationary_dove = true

	if not moving_underpassed:
		_errors.append("[Underpass 3.1] Moving Squadron SQ-1 failed to underpass stationary SQ-3")
	if min_moving_scale_ratio > 0.60:
		_errors.append("[Underpass 3.1] Underpassing ship scale did not shrink toward 0.5 (min_ratio=%.2f)" % min_moving_scale_ratio)
	if not saw_lower_z:
		_errors.append("[Underpass 3.1] Underpassing ship z_index did not drop below 0")
	if exceeded_underpass_speed:
		_errors.append("[Underpass 3.1] Underpassing ship exceeded 75%% max_speed cap")
	if stationary_dove:
		_errors.append("[Underpass 3.1] Stationary Squadron SQ-3 should NOT dive when crossed by moving Squadron")

	# Verify moving ships rise cleanly back to normal scale == 1.0 after clearing SQ-3.
	_step_world(sector, 4.0)
	for ship: ShipUnit in sq1.ships:
		var back_ratio: float = ship.get_current_visual_scale() / ship.ship_data.visual_scale
		if ship.is_underpassing() or absf(back_ratio - 1.0) > 0.05 or ship.z_index != 0:
			_errors.append(
				"[Underpass 3.1] %s did not return to normal altitude after clearing (under=%s, scale=%.2f, z=%d)"
				% [ship.name, ship.is_underpassing(), back_ratio, ship.z_index]
			)
			break

	# --- Rule 3.2: Intra-Squadron Smaller Class underpasses Larger Class ---
	var sq2_bb: ShipUnit = null
	var sq2_dd: ShipUnit = null
	for ship: ShipUnit in sq2.ships:
		if ship.ship_data.ship_size_tier == 3:
			sq2_bb = ship
		elif ship.ship_data.ship_size_tier == 1:
			sq2_dd = ship
	if sq2_bb != null and sq2_dd != null:
		if not sq2_dd.should_yield_underpass_to(sq2_bb):
			_errors.append("[Underpass 3.2] Destroyer (T1) did not yield underpass to Battleship (T3)")
		if sq2_bb.should_yield_underpass_to(sq2_dd):
			_errors.append("[Underpass 3.2] Battleship (T3) should NOT yield underpass to Destroyer (T1)")

	# --- Rule 3.3: Same-Class Deterministic Antisymmetric Tie-Breaker & Same-Layer Hull Separation ---
	var ship_a: ShipUnit = sq1.ships[0]
	var ship_b: ShipUnit = sq1.ships[1]
	var a_yields: bool = ship_a.should_yield_underpass_to(ship_b)
	var b_yields: bool = ship_b.should_yield_underpass_to(ship_a)
	if a_yields and b_yields:
		_errors.append("[Underpass 3.3] Both same-class ships yielded underpass simultaneously!")
	if not a_yields and not b_yields:
		_errors.append("[Underpass 3.3] Deterministic tie-breaker failed to pick one ship")

	# Same-layer hull_radius separation check (with same-class underpass disabled).
	sector.set_global_same_class_underpass(false)
	var test_center: Vector2 = Vector2(-2800.0, 2200.0)
	ship_a.snap_to_slot(test_center + Vector2(-8.0, 0.0), 0.0)
	ship_b.snap_to_slot(test_center + Vector2(8.0, 0.0), 0.0)
	var init_sep: float = ship_a.global_position.distance_to(ship_b.global_position)
	for _s: int in range(45):
		sector.rebuild_spatial_grid()
		ship_a._physics_process(dt)
		ship_b._physics_process(dt)
	var after_sep: float = ship_a.global_position.distance_to(ship_b.global_position)
	if after_sep <= init_sep + 5.0:
		_errors.append("[Hull Separation] Same-layer overlapping ships did not separate at hull_radius (%.1f -> %.1f)" % [init_sep, after_sep])
	sector.set_global_same_class_underpass(true)


func _test_pass_through_obstacle_modifier(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var circle_obs: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	if circle_obs == null:
		_errors.append("[Obstacle] ObstacleCircle missing")
		return

	var obs_cap_ratio: float = circle_obs.get_pass_speed_cap_ratio() # 0.55

	# Case A: allow_pass_through = true -> transits through obstacle at <= obs_cap_ratio * max_speed.
	CommandBus.issue_pass_through_order(3, true)
	var start_p: Vector2 = circle_obs.global_position + Vector2(-340.0, 0.0)
	var end_p: Vector2 = circle_obs.global_position + Vector2(340.0, 0.0)
	sq3.global_position = start_p
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_p, 0.0)

	var entered_obstacle: bool = false
	var exceeded_obs_cap: bool = false
	for _s: int in range(600):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, 0.0):
				entered_obstacle = true
				var allowed_spd: float = ship.ship_data.max_speed * obs_cap_ratio
				if ship.velocity.length() > allowed_spd + 3.0:
					exceeded_obs_cap = true

	if not entered_obstacle:
		_errors.append("[Obstacle Pass-Through] With allow_pass_through=true, ships did not pass through ObstacleCircle")
	if exceeded_obs_cap:
		_errors.append("[Obstacle Pass-Through] Ship exceeded ObstacleCircle speed cap (ratio=%.2f)" % obs_cap_ratio)

	# Case B: allow_pass_through = false -> detours around obstacle with zero interior penetration.
	CommandBus.issue_pass_through_order(3, false)
	sq3.global_position = start_p
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_p, 0.0)

	var penetrated_when_off: bool = false
	for _s: int in range(650):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, ship.ship_data.hull_radius * 0.85):
				penetrated_when_off = true

	if penetrated_when_off:
		_errors.append("[Obstacle Detour] With allow_pass_through=false, ship penetrated ObstacleCircle")


func _test_flagship_position_and_straggler(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	# --- Flagship Position Replacement 6.1 (Same class: SQ-1 all Destroyers) ---
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE_AHEAD)
	CommandBus.issue_flagship_pos_order(1, CommandBus.FlagshipPosition.FRONT)
	CommandBus.issue_flagship_pos_order(1, CommandBus.FlagshipPosition.REAR)
	if sq1.last_replacement_rule_used != 61:
		_errors.append("[Flagship Pos] Expected Rule 6.1 for same-class SQ-1, got %d" % sq1.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq1, "SQ-1 FRONT->REAR")

	# --- Flagship Position Replacement 6.2 (Mixed class: SQ-2 Battleship -> smaller fitting class) ---
	CommandBus.issue_formation_order(2, CommandBus.FormationType.LINE_AHEAD)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	if sq2.last_replacement_rule_used != 62:
		_errors.append("[Flagship Pos] Expected Rule 6.2 for mixed SQ-2, got %d" % sq2.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq2, "SQ-2 FRONT->REAR")

	# --- Flagship Position Replacement 6.3 (Tight slot spacing fallback to any smaller class) ---
	var saved_spacing: float = sq2.slot_spacing
	sq2.slot_spacing = 30.0
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.CENTER)
	if sq2.last_replacement_rule_used != 63:
		_errors.append("[Flagship Pos] Expected Rule 6.3 fallback when slot_spacing tight, got %d" % sq2.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq2, "SQ-2 REAR->CENTER (6.3)")
	sq2.slot_spacing = saved_spacing

	# --- Flagship Straggler State ("รั้งท้าย", 3.0s timeout) ---
	CommandBus.issue_wait_toggle_order(2, true)
	sq2.flagship_straggler_timeout = 3.0
	sq2.global_position = Vector2(-2400.0, -1800.0)
	sq2.rotation = 0.0
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)

	# Keep Battleship Flagship far behind its slot for 3.3 seconds.
	for _s: int in range(200):
		sq2.flagship.global_position = sq2.get_ship_world_slot(sq2.flagship) + Vector2(-400.0, 0.0)
		sq2._physics_process(dt)

	if not sq2.is_flagship_straggler or not sq2.flagship.is_flagship_straggler:
		_errors.append("[Straggler] Flagship did not enter Straggler State after >3.0s lag")

	# Verify Squadron slows down specifically to wait for Straggler Flagship.
	var regulated: float = sq2.get_straggler_regulated_speed()
	if regulated > sq2.get_min_fleet_speed() + 1.0:
		_errors.append("[Straggler] Squadron did not slow down to wait for Straggler Flagship (%.1f)" % regulated)

	# Verify Straggler Flagship can underpass ANY friendly ship regardless of size tier.
	if not sq2.flagship.should_yield_underpass_to(sq1.ships[0]):
		_errors.append("[Straggler] Straggler Flagship failed universal underpass priority over friendly ship")

	# Straggler Flagship vs Straggler Flagship: higher max-speed Squadron (SQ-1: 160 vs SQ-2: 88) underpasses!
	sq1.is_flagship_straggler = true
	sq1.flagship.set_flagship_straggler(true)
	if not sq1.flagship.should_yield_underpass_to(sq2.flagship):
		_errors.append("[Straggler vs Straggler] Higher max-speed SQ-1 Flagship did not underpass SQ-2 Flagship")
	if sq2.flagship.should_yield_underpass_to(sq1.flagship):
		_errors.append("[Straggler vs Straggler] Slower SQ-2 Flagship should NOT underpass faster SQ-1 Flagship")
	sq1.is_flagship_straggler = false
	sq1.flagship.set_flagship_straggler(false)

	# Move Flagship back to its slot and verify Straggler State clears cleanly.
	sq2.flagship.global_position = sq2.get_ship_world_slot(sq2.flagship)
	sq2._physics_process(dt)
	if sq2.is_flagship_straggler or sq2.flagship.is_flagship_straggler:
		_errors.append("[Straggler] Flagship Straggler State did not clear after returning to slot")


func _test_10_squadron_scalability_and_sandbox_config(sector: BattleSector) -> void:
	# Spawn up to 10 Squadrons via Sandbox Config API (100+ total ships).
	while sector.squadrons.size() < BattleSector.MAX_SQUADRONS:
		var added: SquadronAnchor = sector.add_sandbox_squadron(10, 2, 1)
		if added == null:
			_errors.append("[Sandbox] Failed to add Squadron up to 10")
			break

	# Attempting to add an 11th must be rejected cleanly.
	if sector.add_sandbox_squadron(6, 0, 0) != null:
		_errors.append("[Sandbox] Allowed exceeding MAX_SQUADRONS (10)")

	if sector.squadrons.size() != 10:
		_errors.append("[Sandbox] Expected 10 Squadrons, got %d" % sector.squadrons.size())

	# Test live roster editing on SQ-1.
	sector.apply_squadron_roster(1, 8, 2, 1)
	var sq1_counts: Vector3i = sector.get_squadron_by_id(1).get_class_counts()
	if sq1_counts != Vector3i(8, 2, 1):
		_errors.append("[Sandbox] apply_squadron_roster failed, got %s" % sq1_counts)

	var total_ships: int = sector.get_total_ship_count()
	if total_ships < 100:
		_errors.append("[Scalability] Expected >= 100 total ships across 10 Squadrons, got %d" % total_ships)

	# Step 100+ ship simulation via SpatialHashGrid and confirm clean execution.
	sector.rebuild_spatial_grid()
	if sector.spatial_grid.get_ship_count() != total_ships:
		_errors.append(
			"[SpatialHashGrid] Ship count mismatch (%d != %d)"
			% [sector.spatial_grid.get_ship_count(), total_ships]
		)

	_step_world(sector, 1.0)

	# Verify removing a Squadron works cleanly down to 9.
	if not sector.remove_sandbox_squadron():
		_errors.append("[Sandbox] remove_sandbox_squadron failed")
	if sector.squadrons.size() != 9:
		_errors.append("[Sandbox] Expected 9 Squadrons after removal, got %d" % sector.squadrons.size())


func _assert_no_duplicate_slots(sq: SquadronAnchor, label: String) -> void:
	var seen: Dictionary = {}
	for i: int in range(sq.ships.size()):
		var slot_idx: int = sq.get_assigned_slot_index(i)
		if slot_idx < 0 or seen.has(slot_idx):
			_errors.append("[Slot Integrity] Duplicate or invalid slot %d in %s" % [slot_idx, label])
			return
		seen[slot_idx] = true


func _finish() -> void:
	if _errors.is_empty():
		print("VERIFICATION_M1_7A_PASSED: All Group, Underpass (3.1-3.3), Obstacle, Flagship (6.1-6.4/Straggler), and 10-Squadron SpatialHashGrid tests succeeded!")
		get_tree().quit(0)
	else:
		for err: String in _errors:
			printerr("VERIFICATION_M1_7A_FAILED: ", err)
		get_tree().quit(1)
```

---

## `tests/verify_m1_7b.gd`

```gdscript
extends Node

## Mandatory Milestone 1.7b Headless Verification Suite
## Tests:
## 1. REGRESSION TEST: Zero Upward (-Y) Jump on Group Orders (+X, -X, and 5 repeated orders)
## 2. Spacebar Tactical Overlay & Zero UI Focus Conflict (ALL HUD buttons FOCUS_NONE)
## 3. 3-Phase Underpass (1.0s Dive <=75%, Lookahead, 100% Submerged ships, 20% Test Obstacles, 1.0s Climb <=75%) & Pass-Through non-regression
## 4. Group Port/Starboard Ordering (Option A: highest squadron_id on Port flank, centered at 0.0)
## 5. Flagship Locked Facing & Moving Front<->Rear Swap
## 6. Doctrines: Dispersed (>=1.35x avoidance_radius), Standard Interval (1.6x default), Composition + Stationary Partial Move
## 7. 2-Row Navigation Bar (scale 0.85, Sub-Menus), Hotkeys (1-0, Ctrl+1..0, Alt+1..0), STOP, Arrow Pad & Lock Facing/Reverse

var _errors: Array[String] = []


func _ready() -> void:
	var sector_scene: PackedScene = load("res://scenes/sector/BattleSector.tscn") as PackedScene
	if sector_scene == null:
		_errors.append("Failed to load res://scenes/sector/BattleSector.tscn")
		_finish()
		return

	var sector: BattleSector = sector_scene.instantiate() as BattleSector
	if sector == null:
		_errors.append("BattleSector root is not BattleSector")
		_finish()
		return

	add_child(sector)

	_test_1_group_zero_upward_jump_regression(sector)
	_test_2_spacebar_overlay_and_focus_guard(sector)
	_test_3_three_phase_underpass_and_20pct_obstacle_cap(sector)
	_test_4_group_port_starboard_ordering(sector)
	_test_5_flagship_locked_facing_and_moving_swap(sector)
	_test_6_doctrines_dispersed_interval_composition(sector)
	_test_7_hud_hotkeys_stop_arrow_pad_and_reverse(sector)

	sector.free()
	_finish()


func _step_world(sector: BattleSector, seconds: float, dt: float = 1.0 / 60.0) -> void:
	var steps: int = int(seconds / dt)
	for _s: int in range(steps):
		sector.rebuild_spatial_grid()
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(dt)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(dt)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(dt)


func _test_1_group_zero_upward_jump_regression(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var sqs: Array[SquadronAnchor] = [sq1, sq2, sq3]

	# Place SQ-1, SQ-2, SQ-3 in open space far from obstacles.
	var init_positions: Array[Vector2] = [
		Vector2(-1800.0, 1200.0),
		Vector2(-1500.0, 1200.0),
		Vector2(-1200.0, 1200.0),
	]
	for i: int in range(3):
		sqs[i].global_position = init_positions[i]
		sqs[i].rotation = 0.0
		sqs[i]._broadcast_slots(Vector2.ZERO, 0.0, true)

	# 1a. Group move facing +X: check frame-0 displacement < 1.0 px on every Squadron & GroupAnchor.
	var pre_pos: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
	var pre_centroid: Vector2 = (pre_pos[0] + pre_pos[1] + pre_pos[2]) / 3.0
	CommandBus.issue_group_move_order([1, 2, 3], Vector2(-1000.0, 1200.0), 0.0)

	if sector.group_anchors.is_empty():
		_errors.append("[Group Jump] No GroupAnchor created on group_move_ordered")
		return

	var grp: GroupAnchor = sector.group_anchors[sector.group_anchors.size() - 1]
	if grp.global_position.distance_to(pre_centroid) >= 1.0:
		_errors.append(
			"[Group Jump] GroupAnchor jumped on frame 0 (+X): dist=%.2f"
			% grp.global_position.distance_to(pre_centroid)
		)
	for i: int in range(3):
		var frame0_disp: float = sqs[i].global_position.distance_to(pre_pos[i])
		if frame0_disp >= 1.0:
			_errors.append("[Group Jump] %s jumped %.2f px on frame 0 (+X)" % [sqs[i].squadron_name, frame0_disp])

	# Step 10 ticks and confirm centroid did not drift upward (-Y) toward y < 1190.
	_step_world(sector, 0.20)
	var mid_centroid_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	if mid_centroid_y < pre_centroid.y - 5.0:
		_errors.append("[Group Jump] Group centroid shifted upward (-Y) during +X move: %.2f -> %.2f" % [pre_centroid.y, mid_centroid_y])

	# 1b. Group move facing -X: check frame-0 displacement < 1.0 px.
	var pre_neg_x: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
	CommandBus.issue_group_move_order([1, 2, 3], Vector2(-2200.0, 1200.0), PI)
	for i: int in range(3):
		var d_neg: float = sqs[i].global_position.distance_to(pre_neg_x[i])
		if d_neg >= 1.0:
			_errors.append("[Group Jump] %s jumped %.2f px on frame 0 (-X)" % [sqs[i].squadron_name, d_neg])

	# 1c. 5 repeated Group move orders to the same nearby destination -> zero cumulative -Y drift!
	var repeat_target: Vector2 = Vector2(-1500.0, 1200.0)
	var initial_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	for _rep: int in range(5):
		var before_rep: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
		CommandBus.issue_group_move_order([1, 2, 3], repeat_target, 0.0)
		for i: int in range(3):
			if sqs[i].global_position.distance_to(before_rep[i]) >= 1.0:
				_errors.append("[Group Jump] Repeated order caused frame-0 jump on %s" % sqs[i].squadron_name)
		_step_world(sector, 0.15)

	var after_5_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	if after_5_y < initial_y - 10.0:
		_errors.append("[Group Jump] 5 repeated orders drifted upward (-Y): %.2f -> %.2f" % [initial_y, after_5_y])


func _test_2_spacebar_overlay_and_focus_guard(sector: BattleSector) -> void:
	# Check InputMap tactical_overlay_hold bound to KEY_SPACE (32).
	if not InputMap.has_action("tactical_overlay_hold"):
		_errors.append("[Overlay] Missing InputMap action tactical_overlay_hold")
	else:
		var has_space: bool = false
		for ev: InputEvent in InputMap.action_get_events("tactical_overlay_hold"):
			if ev is InputEventKey:
				var kev: InputEventKey = ev as InputEventKey
				if kev.physical_keycode == KEY_SPACE or kev.keycode == KEY_SPACE:
					has_space = true
		if not has_space:
			_errors.append("[Overlay] tactical_overlay_hold is not bound to KEY_SPACE")

	# Issue active orders to selected SQ-1 and unselected SQ-3, then enable Tactical Overlay.
	sector.select_squadron_by_click(1, false)
	CommandBus.issue_move_order(1, Vector2(-1200.0, 1600.0), 0.0)
	CommandBus.issue_move_order(3, Vector2(-1200.0, 2100.0), 0.0)
	sector.set_tactical_overlay_forced(true)

	var snap: Dictionary = sector.get_tactical_overlay_snapshot()
	if not bool(snap["active"]):
		_errors.append("[Overlay] Tactical overlay did not activate")
	var entries: Array = snap["entries"]
	var saw_selected_active: bool = false
	var saw_unselected_active: bool = false
	for e: Variant in entries:
		var d: Dictionary = e as Dictionary
		var ghosts: Array = d["ghosts"]
		var pts: PackedVector2Array = d["path_points"]
		if bool(d["selected"]) and bool(d["has_active_order"]) and not ghosts.is_empty() and pts.size() >= 2:
			saw_selected_active = true
		if (not bool(d["selected"])) and bool(d["has_active_order"]) and not ghosts.is_empty() and pts.size() >= 2:
			saw_unselected_active = true
	if not saw_selected_active or not saw_unselected_active:
		_errors.append("[Overlay] Overlay did not expose active paths/ghosts for both selected and unselected Squadrons")

	sector.set_tactical_overlay_forced(false)

	# Assert ALL HUD BaseButtons have focus_mode == Control.FOCUS_NONE!
	var bad_focus_buttons: Array[String] = []
	_collect_bad_focus_buttons(sector.tactical_hud.root_control, bad_focus_buttons)
	if not bad_focus_buttons.is_empty():
		_errors.append("[HUD Focus Guard] Buttons with non-NONE focus_mode: %s" % ", ".join(bad_focus_buttons))


func _collect_bad_focus_buttons(node: Node, out_bad: Array[String]) -> void:
	if node is BaseButton:
		var btn: BaseButton = node as BaseButton
		if btn.focus_mode != Control.FOCUS_NONE:
			out_bad.append(btn.name)
	for child: Node in node.get_children():
		_collect_bad_focus_buttons(child, out_bad)


func _test_3_three_phase_underpass_and_20pct_obstacle_cap(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	for grp: GroupAnchor in sector.group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()

	# 3a. Verify all 3 test ObstacleData resources enforce 20% speed cap and underpass_bypasses_penalty == false.
	for obs_name: String in ["ObstacleSquare", "ObstacleTriangle", "ObstacleCircle"]:
		var obs: SectorObstacle = sector.get_node(obs_name) as SectorObstacle
		if obs == null:
			_errors.append("[Underpass] Missing obstacle %s" % obs_name)
			continue
		if obs.underpass_bypasses_penalty():
			_errors.append("[Underpass] %s should have underpass_bypasses_penalty == false" % obs_name)
		if not is_equal_approx(obs.get_pass_speed_cap_ratio(), 0.20):
			_errors.append("[Underpass] %s pass_speed_cap_ratio expected 0.20, got %.2f" % [obs_name, obs.get_pass_speed_cap_ratio()])

	# 3b. 3-Phase Underpass under friendly stationary Squadron (1.0s Dive <=75%, Submerged 100%, 1.0s Climb <=75%).
	sq3.global_position = Vector2(2100.0, 2200.0)
	sq3.rotation = 0.0
	sq3._is_moving = false
	sq3._is_wheeling_in_place = false
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)

	sq1.global_position = Vector2(1500.0, 2200.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(1, Vector2(2800.0, 2200.0), 0.0)

	var saw_diving: bool = false
	var saw_lookahead_dive_before_hull: bool = false
	var saw_submerged: bool = false
	var saw_submerged_above_75pct: bool = false
	var saw_climbing: bool = false
	var exceeded_transition_cap: bool = false

	for _s: int in range(900):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		sq3._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			var phase: ShipUnit.UnderpassPhase = ship.get_underpass_phase()
			var max_spd: float = ship.ship_data.max_speed
			if phase == ShipUnit.UnderpassPhase.DIVING:
				saw_diving = true
				# Check if diving started before reaching hull_radius of any SQ-3 ship.
				var min_sq3_dist: float = INF
				for other: ShipUnit in sq3.ships:
					min_sq3_dist = minf(min_sq3_dist, ship.global_position.distance_to(other.global_position))
				if min_sq3_dist > ship.ship_data.hull_radius * 2.1:
					saw_lookahead_dive_before_hull = true
				if ship.get_underpass_blend() > 0.25 and ship.velocity.length() > max_spd * 0.75 + 2.5:
					exceeded_transition_cap = true
			elif phase == ShipUnit.UnderpassPhase.SUBMERGED:
				saw_submerged = true
				if ship.velocity.length() > max_spd * 0.76:
					saw_submerged_above_75pct = true
			elif phase == ShipUnit.UnderpassPhase.CLIMBING:
				saw_climbing = true
				if ship.get_underpass_blend() < 0.75 and ship.velocity.length() > max_spd * 0.75 + 2.5:
					exceeded_transition_cap = true
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)

	if not saw_diving or not saw_submerged or not saw_climbing:
		_errors.append("[3-Phase Underpass] Did not observe all 3 phases (dive=%s, sub=%s, climb=%s)" % [saw_diving, saw_submerged, saw_climbing])
	if not saw_lookahead_dive_before_hull:
		_errors.append("[3-Phase Underpass] Lookahead did not initiate DIVING before hull_radius")
	if exceeded_transition_cap:
		_errors.append("[3-Phase Underpass] Ship exceeded 75%% speed cap during DIVING/CLIMBING")
	if not saw_submerged_above_75pct:
		# Note: Squadron cruise is 80% max_speed (128 > 120 = 75%), so submerged ships cruising at 80% prove >75% (100% unlocked)!
		_errors.append("[3-Phase Underpass] Submerged ship did not unlock speed above 75%% under friendly ships")

	# 3c. Pass-Through ON -> 20% speed cap inside ObstacleCircle; Pass-Through OFF -> detour non-regression!
	var circle_obs: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	var start_obs: Vector2 = circle_obs.global_position + Vector2(-340.0, 0.0)
	var end_obs: Vector2 = circle_obs.global_position + Vector2(340.0, 0.0)

	CommandBus.issue_pass_through_order(3, true)
	sq3.global_position = start_obs
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_obs, 0.0)

	var entered_circle: bool = false
	var exceeded_20pct: bool = false
	for _s: int in range(900):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, -10.0):
				entered_circle = true
				if ship.velocity.length() > ship.ship_data.max_speed * 0.20 + 3.0:
					exceeded_20pct = true

	if not entered_circle:
		_errors.append("[Pass-Through ON] SQ-3 did not cut straight through passable ObstacleCircle")
	if exceeded_20pct:
		_errors.append("[Pass-Through ON] Ship exceeded 20%% speed cap inside non-bypass ObstacleCircle")

	# Pass-Through OFF -> path must detour cleanly around ObstacleCircle.
	CommandBus.issue_pass_through_order(3, false)
	sq3.global_position = start_obs
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	var detour_path: PackedVector2Array = sq3.sample_predicted_path(end_obs, 0.0, 36)
	var detour_cleared_center: bool = true
	for pt: Vector2 in detour_path:
		if circle_obs.is_point_inside(pt, 0.0):
			detour_cleared_center = false
	if not detour_cleared_center:
		_errors.append("[Pass-Through OFF Regression] Predicted path cut inside ObstacleCircle instead of detouring!")


func _test_4_group_port_starboard_ordering(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var group_list: Array[SquadronAnchor] = [sq1, sq2, sq3]

	# Facing +X (0 rad): Port is -Y, Starboard is +Y -> SQ-3 (highest ID) must have smallest Y, SQ-1 largest Y, mean == 0.0!
	var lay_pos_x: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		group_list,
		Vector2(0.0, 0.0),
		0.0,
		120.0
	)
	var off_pos: Dictionary = lay_pos_x["local_offsets"]
	var y1: float = (off_pos[1] as Vector2).y
	var y2: float = (off_pos[2] as Vector2).y
	var y3: float = (off_pos[3] as Vector2).y
	if not (y3 < y2 and y2 < y1):
		_errors.append("[Port/Starboard +X] Expected SQ-3 < SQ-2 < SQ-1 along Y, got [%.1f, %.1f, %.1f]" % [y3, y2, y1])
	if absf((y1 + y2 + y3) / 3.0) > 0.05:
		_errors.append("[Port/Starboard +X] Offsets not symmetrically centered around 0.0 (mean=%.2f)" % ((y1 + y2 + y3) / 3.0))

	# Facing -X (PI rad): Port is +Y world, Starboard is -Y world -> SQ-3 world Y > SQ-2 world Y > SQ-1 world Y!
	var lay_neg_x: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		group_list,
		Vector2(-2500.0, -2500.0),
		PI,
		120.0
	)
	var world_neg: Dictionary = lay_neg_x["world_targets"]
	var wy1: float = (world_neg[1] as Vector2).y
	var wy2: float = (world_neg[2] as Vector2).y
	var wy3: float = (world_neg[3] as Vector2).y
	if not (wy3 > wy2 and wy2 > wy1):
		_errors.append("[Port/Starboard -X] Expected SQ-3 on Port (+Y world) when facing -X, got [%.1f, %.1f, %.1f]" % [wy3, wy2, wy1])


func _test_5_flagship_locked_facing_and_moving_swap(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	sq2.global_position = Vector2(-2400.0, -1400.0)
	sq2.rotation = 0.0
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	sq2.is_swapping_flagship = false
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)

	# 5a. Stationary FRONT -> REAR: verify formation_reference_facing lock activates & non-flagships hold heading.
	var ref_angle: float = sq2.flagship.rotation
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	if not sq2.is_swapping_flagship:
		_errors.append("[Flagship Swap] is_swapping_flagship did not activate on FRONT->REAR")

	# Tilt Flagship temporarily to ensure non-flagships do NOT follow its nose during swap!
	sq2.flagship.rotation = deg_to_rad(80.0)
	for _s: int in range(30):
		sq2._physics_process(dt)
		for ship: ShipUnit in sq2.ships:
			ship._physics_process(dt)
	for ship: ShipUnit in sq2.ships:
		if ship == sq2.flagship:
			continue
		if absf(angle_difference(ship.rotation, ref_angle)) > deg_to_rad(25.0):
			# Only ships far enough to burn engines might turn to travel, stationary non-swapped ships MUST hold ref_angle.
			if ship.global_position.distance_to(ship.target_slot_pos) < 30.0:
				_errors.append("[Flagship Swap] Stationary non-flagship rotated instead of holding formation_reference_facing")
				break

	# 5b. Issuing a new Move order immediately releases the facing lock.
	CommandBus.issue_move_order(2, Vector2(-1200.0, -1400.0), 0.0)
	if sq2.is_swapping_flagship:
		_errors.append("[Flagship Swap] New Move order did not immediately release is_swapping_flagship lock")

	# 5c. Moving REAR -> FRONT slows Squadron temporarily (~38%) while Flagship advances without spinning.
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	if not sq2.is_swapping_flagship or sq2.flagship_swap_direction != 1:
		_errors.append("[Flagship Swap] Moving REAR->FRONT did not set flagship_swap_direction = +1")
	var slow_ceiling: float = sq2.get_squadron_cruise_speed_ceiling()
	if slow_ceiling > sq2.get_squadron_current_max_speed() * 0.42:
		_errors.append("[Flagship Swap] Moving REAR->FRONT did not temporarily slow Squadron cruise (%.1f)" % slow_ceiling)


func _test_6_doctrines_dispersed_interval_composition(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	# 6a. Default Interval is STANDARD (1.6x).
	if sq1.current_interval != CommandBus.IntervalType.STANDARD:
		_errors.append("[Doctrine] Default interval expected STANDARD, got %d" % sq1.current_interval)
	if not is_equal_approx(sq1.get_interval_multiplier(CommandBus.IntervalType.STANDARD), 1.6):
		_errors.append("[Doctrine] STANDARD interval multiplier expected 1.6")

	# 6b. DISPERSED keeps pairwise spacing >= avoidance_radius * 1.35 even with CLOSE interval.
	CommandBus.issue_interval_order(1, CommandBus.IntervalType.CLOSE)
	CommandBus.issue_formation_order(1, CommandBus.FormationType.DISPERSED)
	var disp_offsets: Array[Vector2] = sq1.compute_formation_offsets(
		sq1.ships.size(),
		CommandBus.FormationType.DISPERSED,
		sq1.rank_count,
		CommandBus.IntervalType.CLOSE
	)
	var min_required: float = sq1._get_max_avoidance_radius() * 1.35
	for i: int in range(disp_offsets.size()):
		for j: int in range(i + 1, disp_offsets.size()):
			var d: float = disp_offsets[i].distance_to(disp_offsets[j])
			if d < min_required - 0.5:
				_errors.append("[Doctrine] DISPERSED spacing %.1f < 1.35 * avoidance_radius (%.1f)" % [d, min_required])
				break

	# RANKS disabled when DISPERSED.
	var rank_before: int = sq1.rank_count
	CommandBus.issue_rank_order(1, 1)
	if sq1.rank_count != rank_before:
		_errors.append("[Doctrine] RANKS changed while DISPERSED was active")

	# Restore LINE + STANDARD on SQ-1.
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE)
	CommandBus.issue_interval_order(1, CommandBus.IntervalType.STANDARD)

	# 6c. FlagshipPosition = REAR overrides CAPITAL_LEAD for Battleship Flagship in SQ-2.
	CommandBus.issue_stop_order(2)
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CAPITAL_LEAD)
	var fs_slot_idx: int = sq2.get_assigned_slot_index(sq2.ships.find(sq2.flagship))
	var rear_slot_idx: int = sq2._find_flagship_target_slot_index(CommandBus.FlagshipPosition.REAR)
	if fs_slot_idx != rear_slot_idx:
		_errors.append("[Composition] FlagshipPosition=REAR did not override CAPITAL_LEAD for Battleship Flagship")

	# 6d. CRUISER_LEAD places Cruisers ahead of Destroyers, and Destroyers ahead of any non-flagship Battleships.
	sector.apply_squadron_roster(2, 3, 2, 2) # 2 Battleships (1 Flagship), 2 Cruisers, 3 Destroyers
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CRUISER_LEAD)
	var max_cruiser_x: float = -INF
	var min_cruiser_x: float = INF
	var max_dd_x: float = -INF
	var non_fs_bb_x: float = INF
	for i: int in range(sq2.ships.size()):
		var sh: ShipUnit = sq2.ships[i]
		if sh == sq2.flagship:
			continue
		var slot_x: float = sq2._local_slot_offsets[sq2.get_assigned_slot_index(i)].x
		if sh.ship_data.ship_size_tier == 2:
			max_cruiser_x = maxf(max_cruiser_x, slot_x)
			min_cruiser_x = minf(min_cruiser_x, slot_x)
		elif sh.ship_data.ship_size_tier == 1:
			max_dd_x = maxf(max_dd_x, slot_x)
		elif sh.ship_data.ship_size_tier == 3:
			non_fs_bb_x = minf(non_fs_bb_x, slot_x)
	if not (min_cruiser_x >= max_dd_x - 1.0 and max_dd_x >= non_fs_bb_x - 1.0):
		_errors.append("[Composition] CRUISER_LEAD ordering failed (cruiser_min_x=%.1f, dd_max_x=%.1f, bb_x=%.1f)" % [min_cruiser_x, max_dd_x, non_fs_bb_x])

	# 6e. Stationary Partial Movement Rule: re-issuing CRUISER_LEAD when stationary keeps ships in place.
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)
	var before_slots: Array[int] = []
	for i: int in range(sq2.ships.size()):
		before_slots.append(sq2.get_assigned_slot_index(i))
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CRUISER_LEAD)
	for i: int in range(sq2.ships.size()):
		if sq2.get_assigned_slot_index(i) != before_slots[i]:
			_errors.append("[Composition] Stationary ship changed valid slot unexpectedly")
			break


func _test_7_hud_hotkeys_stop_arrow_pad_and_reverse(sector: BattleSector) -> void:
	var hud: TacticalHUD = sector.tactical_hud
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var dt: float = 1.0 / 60.0

	# 7a. Navigation Bar scale is 0.85 and Sub-Menus open/close cleanly.
	if not is_equal_approx(hud.nav_bar_panel.scale.x, 0.85) or not is_equal_approx(hud.nav_bar_panel.scale.y, 0.85):
		_errors.append("[HUD] NavBarPanel scale expected 0.85, got %s" % hud.nav_bar_panel.scale)

	hud.toggle_submenu("formation", hud.formation_button)
	if hud.get_open_submenu_id() != "formation" or not hud.submenu_panel.visible:
		_errors.append("[HUD] Formation Sub-Menu failed to open")
	hud.toggle_submenu("interval", hud.interval_button)
	if hud.get_open_submenu_id() != "interval":
		_errors.append("[HUD] Opening Interval Sub-Menu did not switch from Formation")
	hud.close_all_submenus()
	if hud.submenu_panel.visible or hud.get_open_submenu_id() != "":
		_errors.append("[HUD] close_all_submenus did not dismiss active Sub-Menu")

	# 7b. Hotkeys 1-0, Ctrl+1 custom Group override, Alt+1 restore default SQ-1.
	sector.select_squadron_by_click(2, false)
	sector.select_squadron_by_click(3, true) # Selected [2, 3]
	sector.handle_number_hotkey(1, true, false, false) # Ctrl+1 binds [2, 3]
	sector.select_squadron_by_click(1, false)
	sector.handle_number_hotkey(1, false, false, false) # Key 1 should now select [2, 3]!
	if sector.selected_squadron_ids != [2, 3]:
		_errors.append("[Hotkeys] Ctrl+1 custom binding failed, key 1 selected %s" % [sector.selected_squadron_ids])

	sector.handle_number_hotkey(1, false, true, false) # Alt+1 clears binding
	sector.handle_number_hotkey(1, false, false, false) # Key 1 should now select [1]!
	if sector.selected_squadron_ids != [1]:
		_errors.append("[Hotkeys] Alt+1 unbind failed, key 1 selected %s" % [sector.selected_squadron_ids])

	# 7c. STOP command cancels active movement and reforms around Flagship.
	CommandBus.issue_move_order(1, Vector2(3000.0, 3000.0), 0.0)
	hud.click_stop()
	if sq1.has_active_order():
		_errors.append("[STOP] Squadron still had active order after STOP")

	# 7d. Arrow Pad nudge & rotate dispatch cleanly via CommandBus.
	var before_nudge: Vector2 = sq1.global_position
	hud.click_nudge_advance()
	if sq1.global_position.distance_to(before_nudge) < 10.0:
		_errors.append("[Arrow Pad] Advance nudge did not move Squadron anchor")

	var before_rot: float = sq1.get_final_order_facing()
	hud.click_rotate_starboard()
	if absf(angle_difference(before_rot, sq1.get_final_order_facing())) < deg_to_rad(10.0):
		_errors.append("[Arrow Pad] Rotate Starboard did not change target facing")

	# 7e. Speed +/- buttons & LOCK FACING reverse (<= 50% speed without nose reversal).
	hud.click_speed_dec()
	if not is_equal_approx(sq1.speed_limit_ratio, 0.75):
		_errors.append("[Speed] Speed decrement expected 0.75, got %.2f" % sq1.speed_limit_ratio)
	hud.click_speed_inc()
	if not is_equal_approx(sq1.speed_limit_ratio, 1.0):
		_errors.append("[Speed] Speed increment expected 1.0, got %.2f" % sq1.speed_limit_ratio)

	sq1.global_position = Vector2(-1500.0, -2400.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)
	hud.click_lock_facing_toggle()
	if not sq1.lock_facing:
		_errors.append("[Lock Facing] Toggle ON failed")

	# Order behind SQ-1 (-X) while locked facing East (0 rad).
	CommandBus.issue_move_order(1, Vector2(-2200.0, -2400.0), PI)
	var peak_rev_speed: float = 0.0
	var max_nose_drift_deg: float = 0.0
	for _s: int in range(180):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			peak_rev_speed = maxf(peak_rev_speed, ship.velocity.length())
			max_nose_drift_deg = maxf(max_nose_drift_deg, rad_to_deg(absf(angle_difference(ship.rotation, 0.0))))

	var allowed_rev: float = sq1.ships[0].ship_data.max_speed * sq1.ships[0].ship_data.reverse_speed_ratio
	if peak_rev_speed > allowed_rev + 3.0:
		_errors.append("[Lock Facing Reverse] Ship exceeded 50%% reverse speed cap (%.1f > %.1f)" % [peak_rev_speed, allowed_rev])
	if max_nose_drift_deg > 10.0:
		_errors.append("[Lock Facing Reverse] Ship rotated nose %.1f deg instead of holding locked heading" % max_nose_drift_deg)


func _finish() -> void:
	if _errors.is_empty():
		print("VERIFICATION_M1_7B_PASSED: All 7 Milestone 1.7b verification suites succeeded!")
		get_tree().quit(0)
	else:
		for err: String in _errors:
			printerr("VERIFICATION_M1_7B_FAILED: ", err)
		get_tree().quit(1)
```

---

## `tests/verify_m1_7c.gd`

```gdscript
extends Node

## Milestone 1.7c Automated Headless Verification Suite:
## 1. 2-Second Auto-Expanding Interval Anti-Crowding (+ inter-squadron non-trigger + Interval reset)
## 2. Dummy Target & Target-Tracking Lock Facing (+ Red NO TARGET LOCKED warning + Dummy Patrol + aligned previews)
## 3. Composition-Aware Flagship Swap (CAPITAL_LEAD FRONT -> REAR -> FRONT, zero DD pollution, minimal displacement)
## 4. Strict Settle Gate (pos <= 12px, angle <= 3 deg, velocity settled continuously for >= 0.40s; Move clears immediately)
## 5. Auto-Hide Arrow Pad on Sub-Menus & Continuous 5.0s Hold Slide (+ >5.0s main-engine transition + normal RC reset to 2.0s)
## 6. Non-Regression (25/50/75/100% speed, Pass-Through waypoints, Spacebar overlay, NavBar 0.85/-56px, clean boot)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
static var DESTROYER_DATA: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_DATA: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_DATA: ShipData = preload("res://data/battleship.tres")

const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7c Headless Verification Start ===")
	await get_tree().process_frame

	await _test_1_auto_expanding_interval()
	await _test_2_dummy_target_and_lock_facing()
	await _test_3_composition_aware_flagship_swap()
	await _test_4_strict_settle_gate()
	await _test_5_auto_hide_arrow_pad_and_5s_slide()
	await _test_6_non_regression_and_clean_boot()

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7c TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7c VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for msg: String in _failures:
			push_error("FAIL: " + msg)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] " + msg)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_sector(sector: BattleSector, duration_sec: float) -> void:
	var steps: int = maxi(int(round(duration_sec / STEP_DT)), 1)
	for _i: int in range(steps):
		sector._physics_process(STEP_DT)
		for dt: DummyTarget in sector.get_dummy_targets():
			dt._physics_process(STEP_DT)
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(STEP_DT)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(STEP_DT)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(STEP_DT)


func _snap_squadron_to_slots(sq: SquadronAnchor) -> void:
	sq._broadcast_slots(Vector2.ZERO, 0.0, true)


## TEST 1: 2-Second Auto-Expanding Interval Anti-Crowding
func _test_1_auto_expanding_interval() -> void:
	print("--- Test 1: 2-Second Auto-Expanding Interval ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Move existing squadrons far away so they don't interfere.
	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2400.0 + float(existing.squadron_id) * 600.0, -1800.0)
		_snap_squadron_to_slots(existing)

	# 1a. Mixed Squadron (1 BB + 4 DD) at CLOSE interval -> DD starts inside BB avoidance_radius (102px > 95px).
	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(0.0, -900.0))
	_check(sq != null, "T1: failed to spawn mixed squadron")
	if sq == null:
		await _cleanup_sector(sector)
		return

	sq.slot_spacing = 90.0
	sq.rank_count = 1
	CommandBus.issue_interval_order(sq.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq)
	sector.rebuild_spatial_grid()

	# Step 0.6s (< 2.0s): Destroyer must be intra-squadron underpassing, bonus still 0.0.
	_step_sector(sector, 0.6)
	var any_intra: bool = false
	for ship: ShipUnit in sq.ships:
		if ship.is_intra_squadron_underpassing:
			any_intra = true
			break
	_check(any_intra, "T1a: expected at least one Destroyer in intra-squadron underpass at CLOSE interval")
	_check(is_zero_approx(sq.dynamic_spacing_bonus), "T1a: dynamic_spacing_bonus should stay 0.0 before 2.0s (got %.2f)" % sq.dynamic_spacing_bonus)

	# Step forward past 2.0s and allow expansion + 1.0s climb back to normal altitude.
	_step_sector(sector, 6.5)
	_check(sq.dynamic_spacing_bonus > 0.0, "T1a: expected dynamic_spacing_bonus > 0.0 after 2.0s crowding (got %.2f)" % sq.dynamic_spacing_bonus)

	var all_normal: bool = true
	for ship: ShipUnit in sq.ships:
		if ship.is_intra_squadron_underpassing:
			all_normal = false
		if ship.get_underpass_phase() != ShipUnit.UnderpassPhase.NORMAL:
			all_normal = false
		if absf(ship.get_altitude_scale_factor() - 1.0) > 0.02:
			all_normal = false
	_check(all_normal, "T1a: expected all ships cleared back to NORMAL altitude (scale == 1.0) after auto-expansion")

	# 1c. Changing Interval resets dynamic_spacing_bonus == 0.0.
	CommandBus.issue_interval_order(sq.squadron_id, CommandBus.IntervalType.STANDARD)
	_check(is_zero_approx(sq.dynamic_spacing_bonus), "T1c: changing Interval must reset dynamic_spacing_bonus == 0.0 (got %.2f)" % sq.dynamic_spacing_bonus)

	# 1b. Inter-squadron pass must NOT trigger dynamic_spacing_bonus.
	var sq_pass_a: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(-220.0, -1400.0))
	var sq_pass_b: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(0.0, -1400.0))
	_snap_squadron_to_slots(sq_pass_a)
	_snap_squadron_to_slots(sq_pass_b)
	sector.rebuild_spatial_grid()

	CommandBus.issue_move_order(sq_pass_a.squadron_id, Vector2(260.0, -1400.0), 0.0)
	_step_sector(sector, 3.2)
	_check(is_zero_approx(sq_pass_a.dynamic_spacing_bonus), "T1b: moving inter-squadron pass must NOT trigger dynamic_spacing_bonus")
	_check(is_zero_approx(sq_pass_b.dynamic_spacing_bonus), "T1b: stationary inter-squadron pass must NOT trigger dynamic_spacing_bonus")

	await _cleanup_sector(sector)


## TEST 2: Dummy Target & Target-Tracking Lock Facing
func _test_2_dummy_target_and_lock_facing() -> void:
	print("--- Test 2: Dummy Target & Target-Tracking Lock Facing ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var dummies: Array[DummyTarget] = sector.get_dummy_targets()
	_check(dummies.size() >= 1, "T2: BattleSector.tscn must contain at least 1 DummyTarget")
	if dummies.is_empty():
		await _cleanup_sector(sector)
		return

	var dummy: DummyTarget = dummies[0]
	_check(dummy.is_in_group("lockable_targets"), "T2: DummyTarget must belong to group 'lockable_targets'")
	_check(not dummy.patrol_enabled, "T2: DummyTarget patrol_enabled should default to false")

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var hud: TacticalHUD = sector.tactical_hud
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame

	# Turn Lock Facing ON with no target -> red NO TARGET LOCKED warning.
	hud.click_lock_facing_toggle()
	await get_tree().process_frame
	_check(sq1.lock_facing, "T2: SQ-1 lock_facing should be ON")
	_check(hud.lock_status_label.visible, "T2: LockStatusLabel must be visible when Lock Facing is ON")
	_check(hud.lock_status_label.text == "NO TARGET LOCKED", "T2: expected 'NO TARGET LOCKED', got '%s'" % hud.lock_status_label.text)
	var warn_col: Color = hud.lock_status_label.get_theme_color("font_color")
	_check(warn_col.r > 0.85 and warn_col.g < 0.45, "T2: NO TARGET LOCKED warning label must be red")

	# Short Right-Click tap on DummyTarget locks onto it without moving.
	var prev_pos: Vector2 = sq1.global_position
	var tap_res: String = sector.handle_right_click_order(dummy.global_position, dummy.global_position + Vector2(3.0, -2.0))
	await get_tree().process_frame
	_check(tap_res == "lock_target", "T2: short Right-Click on DummyTarget must return 'lock_target'")
	_check(sq1.lock_target == dummy, "T2: SQ-1 lock_target must be set to DummyTarget")
	_check(not sq1.has_active_order(), "T2: locking onto target must NOT issue a move order")
	_check(sq1.global_position.distance_to(prev_pos) < 1.0, "T2: locking onto target must not move anchor")
	_check(hud.lock_status_label.text == "TARGET: DUMMY", "T2: expected 'TARGET: DUMMY', got '%s'" % hud.lock_status_label.text)

	# Self-targeting must be ignored.
	var self_res: String = sector.handle_right_click_order(sq1.flagship.global_position, sq1.flagship.global_position + Vector2(1.0, 0.0))
	_check(sq1.lock_target == dummy, "T2: self-targeting must be ignored (res=%s)" % self_res)

	# Right-Click + Drag preview & order must IGNORE mouse drag angle and face tracked DummyTarget.
	var dest: Vector2 = Vector2(-280.0, 360.0)
	var bogus_drag_end: Vector2 = dest + Vector2(-180.0, 40.0) # Dragging left/away from Dummy!
	var expected_dest_facing: float = (dummy.global_position - dest).angle()
	var sel_one: Array[SquadronAnchor] = [sq1]
	var preview_facing: float = sector._resolve_order_facing(sel_one, dest, bogus_drag_end)
	_check(absf(angle_difference(preview_facing, expected_dest_facing)) <= deg_to_rad(1.0), "T2: Right-Click+Drag preview must face tracked DummyTarget, ignoring drag angle")

	var move_res: String = sector.handle_right_click_order(dest, bogus_drag_end)
	_check(move_res == "move", "T2: Right-Click+Drag while Lock Facing ON must issue move order")
	_check(absf(angle_difference(sq1.get_final_order_facing(), expected_dest_facing)) <= deg_to_rad(1.0), "T2: destination ghost facing must match tracked DummyTarget")

	# Simulate transit and verify flagship tracks DummyTarget live.
	_step_sector(sector, 4.5)
	var live_expected: float = (dummy.global_position - sq1.global_position).angle()
	_check(absf(angle_difference(sq1.locked_facing_angle, live_expected)) <= deg_to_rad(2.0), "T2: anchor locked_facing_angle must track DummyTarget while moving")
	_check(absf(angle_difference(sq1.flagship.rotation, live_expected)) <= deg_to_rad(12.0), "T2: Flagship nose must track DummyTarget while moving")

	# Enable Dummy Patrol and verify continuous tracking as DummyTarget orbits.
	var dummy_start: Vector2 = dummy.global_position
	sector.set_dummy_patrol_enabled(true)
	_step_sector(sector, 2.5)
	_check(dummy.global_position.distance_to(dummy_start) > 30.0, "T2: DummyTarget must move when patrol_enabled == true")
	var patrol_expected: float = (dummy.global_position - sq1.global_position).angle()
	_check(absf(angle_difference(sq1.locked_facing_angle, patrol_expected)) <= deg_to_rad(2.0), "T2: Squadron must continuously track patrolling DummyTarget")

	await _cleanup_sector(sector)


## TEST 3: Composition-Aware Flagship Swap
func _test_3_composition_aware_flagship_swap() -> void:
	print("--- Test 3: Composition-Aware Flagship Swap ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Build CAPITAL_LEAD Squadron: 2 BB, 2 CA, 4 DD.
	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 2, 2, Vector2(-1200.0, -900.0))
	_check(sq != null, "T3: failed to spawn CAPITAL_LEAD test squadron")
	if sq == null:
		await _cleanup_sector(sector)
		return

	CommandBus.issue_rank_order(sq.squadron_id, 1)
	CommandBus.issue_composition_order(sq.squadron_id, CommandBus.CompositionType.CAPITAL_LEAD)
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	sq._is_swapping_flagship = false
	_snap_squadron_to_slots(sq)

	_check(sq.flagship != null and sq.flagship.ship_data.ship_size_tier == 3, "T3: Flagship must be a Battleship (tier 3)")

	var slots_before_rear: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		slots_before_rear[ship.get_instance_id()] = sq.get_assigned_slot_index(ship.ship_index)

	# FRONT -> REAR under CAPITAL_LEAD.
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.REAR)
	_check(_verify_unique_slots(sq), "T3: all ships must hold unique slots after FRONT -> REAR")

	var rear_slot_idx: int = sq._find_flagship_target_slot_index(CommandBus.FlagshipPosition.REAR)
	_check(sq.get_assigned_slot_index(sq.flagship.ship_index) == rear_slot_idx, "T3: Flagship must be pinned to REAR slot")

	# Verify zero Destroyers pollute Capital Lead slots (no DD ahead of any non-flagship BB or CA).
	var min_bb_x: float = INF
	var min_ca_x: float = INF
	var max_dd_x: float = -INF
	var unchanged_count: int = 0
	for ship: ShipUnit in sq.ships:
		var s_idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if int(slots_before_rear[ship.get_instance_id()]) == s_idx:
			unchanged_count += 1
		if ship == sq.flagship:
			continue
		var lx: float = sq._local_slot_offsets[s_idx].x
		match ship.ship_data.ship_size_tier:
			3:
				min_bb_x = minf(min_bb_x, lx)
			2:
				min_ca_x = minf(min_ca_x, lx)
			1:
				max_dd_x = maxf(max_dd_x, lx)

	_check(min_bb_x >= min_ca_x - 1.0, "T3: non-flagship BB must sit at or ahead of CAs after FRONT -> REAR")
	_check(max_dd_x <= min_ca_x + 1.0 and max_dd_x <= min_bb_x + 1.0, "T3: zero Destroyers may pollute Capital Lead BB/CA slots (max_dd_x=%.1f, min_ca_x=%.1f)" % [max_dd_x, min_ca_x])
	_check(unchanged_count >= 3, "T3: minimal displacement expected >= 3 stationary ships unchanged (got %d)" % unchanged_count)

	# REAR -> FRONT back under CAPITAL_LEAD.
	var slots_before_front: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		slots_before_front[ship.get_instance_id()] = sq.get_assigned_slot_index(ship.ship_index)

	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	_check(_verify_unique_slots(sq), "T3: all ships must hold unique slots after REAR -> FRONT")

	var front_slot_idx: int = sq._find_flagship_target_slot_index(CommandBus.FlagshipPosition.FRONT)
	_check(sq.get_assigned_slot_index(sq.flagship.ship_index) == front_slot_idx, "T3: Flagship must return to FRONT slot")

	var unchanged_back: int = 0
	var max_dd_x_back: float = -INF
	var min_cap_x_back: float = INF
	for ship: ShipUnit in sq.ships:
		var s_idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if int(slots_before_front[ship.get_instance_id()]) == s_idx:
			unchanged_back += 1
		var lx: float = sq._local_slot_offsets[s_idx].x
		if ship.ship_data.ship_size_tier >= 2:
			min_cap_x_back = minf(min_cap_x_back, lx)
		else:
			max_dd_x_back = maxf(max_dd_x_back, lx)
	_check(max_dd_x_back <= min_cap_x_back + 1.0, "T3: zero Destroyers ahead of BB/CA after REAR -> FRONT")
	_check(unchanged_back >= 3, "T3: minimal displacement on REAR -> FRONT expected >= 3 unchanged ships (got %d)" % unchanged_back)

	await _cleanup_sector(sector)


func _verify_unique_slots(sq: SquadronAnchor) -> bool:
	var seen: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		var idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if idx < 0 or seen.has(idx):
			return false
		seen[idx] = true
	return seen.size() == sq.ships.size()


## TEST 4: Strict Settle Gate Before Unlocking Flagship Swap Facing
func _test_4_strict_settle_gate() -> void:
	print("--- Test 4: Strict Settle Gate ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 2, 0, Vector2(-1200.0, -1400.0))
	CommandBus.issue_rank_order(sq.squadron_id, 1)
	_snap_squadron_to_slots(sq)

	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.REAR)
	_check(sq._is_swapping_flagship, "T4: _is_swapping_flagship must be true after swap order")

	var fs: ShipUnit = sq.flagship
	var fs_slot: Vector2 = sq.get_ship_world_slot(fs)
	var ref_rot: float = sq.formation_reference_facing

	# 4a. Position > 12px fails gate.
	fs.global_position = fs_slot + Vector2(20.0, 0.0)
	fs.rotation = ref_rot
	fs.velocity = Vector2.ZERO
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4a: must NOT unlock when Flagship dist > 12px")

	# 4b. Angle > 3 deg fails gate.
	fs.global_position = fs_slot
	fs.rotation = wrapf(ref_rot + deg_to_rad(8.0), -PI, PI)
	fs.velocity = Vector2.ZERO
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4b: must NOT unlock when Flagship angle error > 3 deg")

	# 4c. Velocity > 8 px/s (stationary) fails gate.
	fs.global_position = fs_slot
	fs.rotation = ref_rot
	fs.velocity = Vector2(18.0, 0.0)
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4c: must NOT unlock when stationary Flagship speed > 8 px/s")

	# 4d. All 3 met, but duration < 0.40s must stay locked; >= 0.40s continuously unlocks!
	fs.global_position = fs_slot + Vector2(4.0, 0.0)
	fs.rotation = wrapf(ref_rot + deg_to_rad(1.5), -PI, PI)
	fs.velocity = Vector2(3.0, 0.0)
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4d: must NOT unlock before continuous 0.40s settle delay (at 0.25s)")
	sq._update_flagship_swap_completion(0.20)
	_check(not sq._is_swapping_flagship, "T4d: MUST unlock once all 3 conditions hold continuously for >= 0.40s (at 0.45s)")

	# 4e. Explicit Move order clears _is_swapping_flagship immediately.
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	_check(sq._is_swapping_flagship, "T4e: second swap should set _is_swapping_flagship = true")
	CommandBus.issue_move_order(sq.squadron_id, Vector2(-900.0, -1400.0), 0.0)
	_check(not sq._is_swapping_flagship, "T4e: explicit Move order must clear _is_swapping_flagship immediately")

	await _cleanup_sector(sector)


## TEST 5: Auto-Hide Arrow Pad & Continuous 5.0s Hold Slide
func _test_5_auto_hide_arrow_pad_and_5s_slide() -> void:
	print("--- Test 5: Auto-Hide Arrow Pad & Continuous 5.0s Hold Slide ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(hud.arrow_pad_panel.visible, "T5: Arrow Pad should start visible")

	# 5a. Opening each Navigation Bar Sub-Menu hides Arrow Pad; closing restores it.
	hud.toggle_submenu("formation", hud.formation_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening FORMATION submenu must hide Arrow Pad")
	hud.toggle_submenu("interval", hud.interval_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening INTERVAL submenu must hide Arrow Pad")
	hud.toggle_submenu("composition", hud.composition_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening COMPOSITION submenu must hide Arrow Pad")
	hud.toggle_submenu("flagship", hud.flagship_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening FLAGSHIP submenu must hide Arrow Pad")
	hud.close_all_submenus()
	_check(hud.arrow_pad_panel.visible, "T5a: closing all submenus must restore Arrow Pad visibility")

	# 5b. Continuous Arrow Pad hold advances smoothly within 5.0s slide window.
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3) # Pure Destroyers (max_speed=160, rcs=40, 5s=200px)
	sq3.global_position = Vector2(-1200.0, 900.0)
	sq3.rotation = 0.0
	_snap_squadron_to_slots(sq3)
	sector.select_squadron_by_click(3, false)
	await get_tree().process_frame

	var start_x: float = sq3.global_position.x
	hud.begin_arrow_hold(Vector2(1.0, 0.0), 0.0)
	_step_sector(sector, 2.0)
	hud.end_arrow_hold(false)

	var moved_x: float = sq3.global_position.x - start_x
	_check(sq3.use_extended_slide_window, "T5b: Arrow Pad hold must enable use_extended_slide_window")
	_check(moved_x > 80.0, "T5b: holding Arrow Pad for 2.0s must advance Ghost Anchor continuously (moved=%.1f)" % moved_x)
	_check(sq3.flagship.is_in_rcs_mode(), "T5b: ship must stay in RCS slide mode within 5.0s Arrow Pad window")

	# 5c. Slide distance 150px (= 3.75s, > 2.0s normal but <= 5.0s extended) stays in RCS mode;
	#     exceeding 5.0s (> 200px, e.g., 250px = 6.25s) transitions to main-engine transit!
	_snap_squadron_to_slots(sq3)
	CommandBus.issue_nudge_order(sq3.squadron_id, Vector2(0.0, 150.0))
	_step_sector(sector, 0.1)
	_check(sq3.flagship.is_in_rcs_mode(), "T5c: 150px (3.75s) Arrow Pad slide must stay in RCS mode (<= 5.0s)")

	CommandBus.issue_nudge_order(sq3.squadron_id, Vector2(0.0, 120.0))
	_step_sector(sector, 0.1)
	_check(not sq3.flagship.is_in_rcs_mode(), "T5c: >200px (>5.0s) Arrow Pad displacement must transition to main-engine mode")

	# 5d. Normal Right-Click move order resets back to 2.0s threshold.
	CommandBus.issue_move_order(sq3.squadron_id, sq3.global_position, 0.0)
	_check(not sq3.use_extended_slide_window, "T5d: normal move order must reset use_extended_slide_window to false")
	_snap_squadron_to_slots(sq3)
	sq3.flagship.global_position -= Vector2(0.0, 110.0) # 110 / 40 = 2.75s > 2.0s standard limit
	_step_sector(sector, 0.1)
	_check(not sq3.flagship.is_in_rcs_mode(), "T5d: after normal move reset, 2.75s (> 2.0s) must use main-engine mode")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame

	# 6a. NavBar scale 0.85 & elevated bottom margin -56.0.
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6a: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6a: NavBarPanel offset_bottom must remain -56.0")

	# 6b. 25/50/75/100% Speed controls.
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.75), "T6b: speed step down -> 75%")
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.50), "T6b: speed step down -> 50%")
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.25), "T6b: speed step down -> 25%")
	hud.click_speed_inc()
	hud.click_speed_inc()
	hud.click_speed_inc()
	_check(is_equal_approx(sq1.speed_limit_ratio, 1.00), "T6b: speed step up -> 100%")

	# 6c. Pass-Through waypoint switching (OFF detours around ObstacleSquare; ON cuts straight through).
	sq1.global_position = Vector2(260.0, -320.0)
	sq1.rotation = 0.0
	_snap_squadron_to_slots(sq1)
	var obs_sq: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle
	CommandBus.issue_pass_through_order(sq1.squadron_id, false)
	var detour_pts: PackedVector2Array = sq1.sample_predicted_path(Vector2(860.0, -320.0), 0.0, 32)
	var detour_max_y_dev: float = 0.0
	for pt: Vector2 in detour_pts:
		detour_max_y_dev = maxf(detour_max_y_dev, absf(pt.y - obs_sq.global_position.y))

	CommandBus.issue_pass_through_order(sq1.squadron_id, true)
	var straight_pts: PackedVector2Array = sq1.sample_predicted_path(Vector2(860.0, -320.0), 0.0, 32)
	var straight_max_y_dev: float = 0.0
	for pt: Vector2 in straight_pts:
		straight_max_y_dev = maxf(straight_max_y_dev, absf(pt.y - obs_sq.global_position.y))
	_check(detour_max_y_dev > straight_max_y_dev + 45.0, "T6c: Pass-Through OFF must detour around obstacle while ON cuts straight (detour=%.1f vs straight=%.1f)" % [detour_max_y_dev, straight_max_y_dev])

	# 6d. Spacebar Tactical Overlay snapshot.
	sector.set_tactical_overlay_forced(true)
	var snap: Dictionary = sector.get_tactical_overlay_snapshot()
	_check(bool(snap["active"]), "T6d: Spacebar Tactical Overlay must report active")
	_check((snap["entries"] as Array).size() == sector.squadrons.size(), "T6d: overlay must include all Squadrons")
	sector.set_tactical_overlay_forced(false)

	# 6e. Clean simulation boot for 10 frames.
	_step_sector(sector, 10.0 * STEP_DT)
	await _cleanup_sector(sector)
```

---

## `tests/verify_m1_7d.gd`

```gdscript
extends Node

## Milestone 1.7d Automated Headless Verification Suite:
## 1. Dynamic Interval Baseline, Strict Monotonic Ordering & Controlled Step-and-Wait
## 2. Clean Unselected Visuals (hidden highlights/anchors/waypoints when unselected & Spacebar up; Flagship visible)
## 3. SimulationClock (Pause 0x / 1x / 3x, Engine.time_scale==1.0, P hotkey resume, Co-op vote hooks, FOCUS_NONE)
## 4. Total War / RTS Controls (Alt+Left-Drag pure translation & RC cancel, Shift+RC waypoint queue & Pass-Through freeze, Backspace stop)
## 5. Unit Profile Panel & HOI4 StatModifierPipeline (+ traverse_speed min)
## 6. Non-Regression & Clean BattleSector.tscn Boot

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7d Headless Verification Start ===")
	await get_tree().process_frame

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_dynamic_interval_and_step_and_wait()
	await _test_2_clean_unselected_visuals()
	await _test_3_simulation_clock_and_coop_votes()
	await _test_4_rts_controls_alt_drag_waypoints_backspace()
	await _test_5_unit_profile_and_stat_pipeline()
	await _test_6_non_regression_and_clean_boot()

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7d TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7d VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for msg: String in _failures:
			push_error("FAIL: " + msg)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] " + msg)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_sector(sector: BattleSector, duration_sec: float) -> void:
	var steps: int = maxi(int(round(duration_sec / STEP_DT)), 1)
	for _i: int in range(steps):
		sector._physics_process(STEP_DT)
		for dt: DummyTarget in sector.get_dummy_targets():
			dt._physics_process(STEP_DT)
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(STEP_DT)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(STEP_DT)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(STEP_DT)


func _snap_squadron_to_slots(sq: SquadronAnchor) -> void:
	sq._broadcast_slots(Vector2.ZERO, 0.0, true)


func _assert_strict_monotonic_intervals(sq: SquadronAnchor, label: String) -> void:
	var s_close: float = sq.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	var s_compact: float = sq.get_interval_spacing(CommandBus.IntervalType.COMPACT)
	var s_std: float = sq.get_interval_spacing(CommandBus.IntervalType.STANDARD)
	var s_loose: float = sq.get_interval_spacing(CommandBus.IntervalType.LOOSE)
	var s_indep: float = sq.get_interval_spacing(CommandBus.IntervalType.INDEPENDENT)
	_check(
		s_close < s_compact and s_compact < s_std and s_std < s_loose and s_loose < s_indep,
		"%s: strict monotonic ordering violated (%.1f, %.1f, %.1f, %.1f, %.1f)" % [label, s_close, s_compact, s_std, s_loose, s_indep]
	)


## TEST 1: Dynamic Interval Baseline & Controlled Step-and-Wait
func _test_1_dynamic_interval_and_step_and_wait() -> void:
	print("--- Test 1: Dynamic Interval Baseline & Controlled Step-and-Wait ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2600.0 + float(existing.squadron_id) * 600.0, -2200.0)
		_snap_squadron_to_slots(existing)

	var sq_mixed: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(0.0, -1000.0))
	var sq_dd: SquadronAnchor = sector.add_sandbox_squadron(5, 0, 0, Vector2(900.0, -1000.0))
	_check(sq_mixed != null and sq_dd != null, "T1: failed to spawn test squadrons")
	if sq_mixed == null or sq_dd == null:
		await _cleanup_sector(sector)
		return

	# 1a. Strict monotonic ordering on BOTH squadrons + mixed BB+DD CLOSE > all-DD CLOSE.
	_assert_strict_monotonic_intervals(sq_mixed, "T1a-mixed")
	_assert_strict_monotonic_intervals(sq_dd, "T1a-dd")
	var close_mixed: float = sq_mixed.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	var close_dd: float = sq_dd.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	_check(close_mixed > close_dd + 20.0, "T1a: mixed BB+DD CLOSE baseline (%.1f) must exceed all-DD CLOSE baseline (%.1f)" % [close_mixed, close_dd])

	# 1b. Obstacle underpass & inter-squadron underpass for > 4.0s must NEVER increase close_spacing_shift.
	var sq_obs: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 0, Vector2(260.0, -320.0))
	_snap_squadron_to_slots(sq_obs)
	CommandBus.issue_pass_through_order(sq_obs.squadron_id, true)
	CommandBus.issue_move_order(sq_obs.squadron_id, Vector2(860.0, -320.0), 0.0)
	_step_sector(sector, 4.5)
	_check(is_zero_approx(sq_obs.close_spacing_shift), "T1b: obstacle underpass must NEVER increase close_spacing_shift (got %.2f)" % sq_obs.close_spacing_shift)

	var sq_cross_a: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(-240.0, -1500.0))
	var sq_cross_b: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(0.0, -1500.0))
	_snap_squadron_to_slots(sq_cross_a)
	_snap_squadron_to_slots(sq_cross_b)
	sector.rebuild_spatial_grid()
	CommandBus.issue_move_order(sq_cross_a.squadron_id, Vector2(260.0, -1500.0), 0.0)
	_step_sector(sector, 4.2)
	_check(is_zero_approx(sq_cross_a.close_spacing_shift) and is_zero_approx(sq_cross_b.close_spacing_shift), "T1b: inter-squadron pass must NEVER increase close_spacing_shift")

	# 1c. Controlled Step-and-Wait: trigger tight crowding after CLOSE Interval change ->
	#     discrete +16px shift then WAIT >= 2.5s before re-checking (preserving monotonic order).
	sq_mixed.slot_spacing = 90.0
	CommandBus.issue_interval_order(sq_mixed.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq_mixed)
	# Nudge one adjacent Destroyer 16px inward inside Battleship avoidance_radius (102px) while staying near its slot (<= 40px).
	for ship: ShipUnit in sq_mixed.ships:
		if ship != sq_mixed.flagship and ship.global_position.distance_to(sq_mixed.flagship.global_position) < 130.0:
			var inward: Vector2 = (sq_mixed.flagship.global_position - ship.global_position).normalized()
			ship.global_position += inward * 16.0
			break
	sector.rebuild_spatial_grid()

	# Step 0.6s -> should apply AT MOST 1 discrete shift (+16px), NOT expand every frame!
	_step_sector(sector, 0.6)
	var shift_after_first: float = sq_mixed.close_spacing_shift
	_check(is_equal_approx(shift_after_first, sq_mixed.anti_crowding_step_px), "T1c: expected exactly 1 discrete shift (%.1f px), got %.1f px" % [sq_mixed.anti_crowding_step_px, shift_after_first])

	# Step another 1.5s (total 2.1s < 2.5s wait cooldown) -> MUST STILL be waiting, ZERO additional shift!
	_step_sector(sector, 1.5)
	_check(is_equal_approx(sq_mixed.close_spacing_shift, shift_after_first), "T1c: Step-and-Wait MUST wait >= 2.5s before re-checking (shifted early to %.1f)" % sq_mixed.close_spacing_shift)
	_assert_strict_monotonic_intervals(sq_mixed, "T1c-after-shift")

	await _cleanup_sector(sector)


## TEST 2: Clean Unselected Visuals
func _test_2_clean_unselected_visuals() -> void:
	print("--- Test 2: Clean Unselected Visuals ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	sector.select_squadron_by_click(1, false)
	sector.set_tactical_overlay_forced(false)
	await get_tree().process_frame

	_check(sq1.is_selected and sq1.is_ghost_anchor_visible(), "T2: selected SQ-1 must show Ghost Anchor & highlights")
	_check(not sq2.is_selected and not sq2.is_ghost_anchor_visible(), "T2: unselected SQ-2 must HIDE Ghost Anchor & slot markers when Spacebar is up")
	_check(not sector.is_squadron_decorations_visible(sq2), "T2: unselected SQ-2 decorations/waypoints must be hidden")
	_check(sq2.flagship != null and sq2.flagship.is_flagship and sq2.flagship.visible, "T2: unselected SQ-2 must keep Flagship marking visible")
	_check(not sq2.flagship.is_squadron_selected, "T2: unselected SQ-2 ships must hide cyan selection ring")

	# Holding Spacebar reveals unselected decorations & Ghost Anchors.
	sector.set_tactical_overlay_forced(true)
	_check(sq2.is_ghost_anchor_visible() and sector.is_squadron_decorations_visible(sq2), "T2: holding Spacebar must reveal unselected Ghost Anchors & Waypoints")
	sector.set_tactical_overlay_forced(false)
	_check(not sq2.is_ghost_anchor_visible(), "T2: releasing Spacebar must re-hide unselected Ghost Anchors")

	# Selecting SQ-2 reveals its Ghost Anchor & highlights.
	sector.select_squadron_by_click(2, false)
	_check(sq2.is_ghost_anchor_visible() and not sq1.is_ghost_anchor_visible(), "T2: switching selection must show SQ-2 and hide SQ-1 decorations")

	await _cleanup_sector(sector)


## TEST 3: SimulationClock, Time Buttons, P Hotkey & Co-op Vote Hooks
func _test_3_simulation_clock_and_coop_votes() -> void:
	print("--- Test 3: SimulationClock, Time Controls & Co-op Votes ---")
	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Verify all 3 Time Control buttons have FOCUS_NONE.
	_check(hud.time_pause_button.focus_mode == Control.FOCUS_NONE, "T3: TimePauseButton must have FOCUS_NONE")
	_check(hud.time_normal_button.focus_mode == Control.FOCUS_NONE, "T3: TimeNormalButton must have FOCUS_NONE")
	_check(hud.time_fast_button.focus_mode == Control.FOCUS_NONE, "T3: TimeFastButton must have FOCUS_NONE")

	# Order SQ-3 to move, then Pause -> positions stay frozen while Engine.time_scale == 1.0!
	CommandBus.issue_move_order(sq3.squadron_id, sq3.global_position + Vector2(400.0, 0.0), 0.0)
	hud.click_time_pause()
	_check(SimulationClock.is_paused(), "T3: Pause button must set SimulationClock paused (0x)")
	_check(is_equal_approx(Engine.time_scale, 1.0), "T3: Engine.time_scale MUST remain 1.0 while paused")
	_check(is_zero_approx(SimulationClock.get_sim_delta(STEP_DT)), "T3: sim_delta must be 0.0 while paused")

	var frozen_anchor_pos: Vector2 = sq3.global_position
	var frozen_ship_pos: Vector2 = sq3.flagship.global_position
	_step_sector(sector, 1.0)
	_check(sq3.global_position.distance_to(frozen_anchor_pos) < 0.001, "T3: SquadronAnchor must not move while paused")
	_check(sq3.flagship.global_position.distance_to(frozen_ship_pos) < 0.001, "T3: ShipUnit must not move while paused")

	# Switch to 3x, press P (toggle_pause) to pause, press P again -> MUST restore 3x (not 1x)!
	hud.click_time_fast()
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: Fast button must set 3x")
	_check(is_equal_approx(SimulationClock.get_sim_delta(STEP_DT), STEP_DT * 3.0), "T3: 3x sim_delta must equal 3 * raw_delta")
	_step_sector(sector, 0.5)
	_check(sq3.global_position.distance_to(frozen_anchor_pos) > 30.0, "T3: Squadron must advance rapidly at 3x")

	var p_ev: InputEventKey = InputEventKey.new()
	p_ev.keycode = KEY_P
	p_ev.physical_keycode = KEY_P
	p_ev.pressed = true
	sector._unhandled_input(p_ev)
	_check(SimulationClock.is_paused(), "T3: pressing P must pause from 3x")
	sector._unhandled_input(p_ev)
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: pressing P again must restore 3x (got %.1f)" % SimulationClock.current_time_scale)

	# Co-op Host Authority + Unanimous Non-Host Override hooks.
	SimulationClock.reset_coop_state()
	SimulationClock.host_peer_id = 1
	SimulationClock.connected_non_host_peers = [2, 3]
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	# Peer 2 votes Pause -> 1/2 votes, speed stays 1x.
	SimulationClock.request_time_scale(2, SimulationClock.SPEED_PAUSE)
	_check(SimulationClock.get_vote_count(SimulationClock.SPEED_PAUSE) == 1, "T3: 1st non-host vote should record 1/2")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_NORMAL), "T3: single non-host vote must NOT change speed yet")

	# Peer 3 matches vote -> 2/2 unanimous override applies Pause automatically!
	SimulationClock.request_time_scale(3, SimulationClock.SPEED_PAUSE)
	_check(SimulationClock.is_paused(), "T3: unanimous non-host vote (2/2) must trigger override automatically")

	# Host call overrides immediately!
	SimulationClock.request_time_scale(1, SimulationClock.SPEED_FAST)
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: Host request must override immediately")

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	await _cleanup_sector(sector)


## TEST 4: Total War / RTS Controls (Alt+Left-Drag, Shift+Right-Click Queue, Backspace)
func _test_4_rts_controls_alt_drag_waypoints_backspace() -> void:
	print("--- Test 4: RTS Controls (Alt+Left-Drag, Shift+RC Queue, Backspace) ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	sq3.global_position = Vector2(-1200.0, 900.0)
	sq3.rotation = deg_to_rad(35.0)
	_snap_squadron_to_slots(sq3)
	sector.select_squadron_by_click(3, false)

	# 4a. Alt + Left-Drag Pure Translation (including Right-Click cancel test first!).
	var start_pos: Vector2 = sq3.global_position
	var start_rot: float = sq3.rotation
	sector.begin_formation_drag_at(start_pos)
	sector.update_formation_drag_at(start_pos + Vector2(260.0, -140.0))
	_check(sector.is_formation_dragging(), "T4a: FORMATION_DRAG should be active")
	sector.cancel_formation_drag()
	_check(not sector.is_formation_dragging() and not sq3.has_active_order(), "T4a: Right-Click cancel mid-drag must cancel cleanly with zero orders")

	# Commit Pure Translation drag (simulating Alt released mid-drag before Left-Mouse release).
	sector.begin_formation_drag_at(start_pos)
	sector.update_formation_drag_at(start_pos + Vector2(240.0, -120.0))
	var committed: bool = sector.commit_formation_drag(false)
	_check(committed, "T4a: committing Alt+Left-Drag must issue Pure Translation order")
	_check(sq3.get_final_order_pos().distance_to(start_pos + Vector2(240.0, -120.0)) < 2.0, "T4a: translated destination must match exact drag delta")
	_check(absf(angle_difference(sq3.get_final_order_facing(), start_rot)) <= deg_to_rad(1.0), "T4a: Pure Translation MUST preserve exact current facing")

	# 4b. Shift + Right-Click Waypoint Queueing + Pass-Through toggle MUST NOT recalculate queued path!
	CommandBus.issue_stop_order(sq3.squadron_id)
	sq3.global_position = Vector2(180.0, -320.0)
	sq3.rotation = 0.0
	_snap_squadron_to_slots(sq3)
	CommandBus.issue_pass_through_order(sq3.squadron_id, false)

	var wp1: Vector2 = Vector2(240.0, -320.0) # Short leg 1
	var wp2: Vector2 = Vector2(880.0, -320.0) # Leg 2 crosses ObstacleSquare (560, -320) -> planned with detour!
	sector.handle_right_click_order(wp1, wp1, false)
	sector.handle_right_click_order(wp2, wp2, true) # Shift-queued waypoint 2!
	_check(sq3.get_queued_waypoints().size() == 1, "T4b: Shift+Right-Click must append waypoint 2 to queue")

	var queued_pts_before: Array = (sq3.get_queued_waypoints()[0]["path_points"] as Array).duplicate()
	var obs_sq: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle
	var max_dev_before: float = 0.0
	for item: Variant in queued_pts_before:
		max_dev_before = maxf(max_dev_before, absf((item as Vector2).y - obs_sq.global_position.y))
	_check(max_dev_before > 45.0, "T4b: queued leg 2 planned with Pass-Through OFF should detour around ObstacleSquare (dev=%.1f)" % max_dev_before)

	# Toggle Pass-Through ON mid-transit -> queued waypoint 2 MUST NOT be recalculated!
	CommandBus.issue_pass_through_order(sq3.squadron_id, true)
	var queued_pts_after: Array = sq3.get_queued_waypoints()[0]["path_points"] as Array
	var unchanged_queue: bool = (queued_pts_before.size() == queued_pts_after.size())
	if unchanged_queue:
		for i: int in range(queued_pts_before.size()):
			if (queued_pts_before[i] as Vector2).distance_to(queued_pts_after[i] as Vector2) > 0.01:
				unchanged_queue = false
				break
	_check(unchanged_queue, "T4b: toggling Pass-Through mid-transit MUST NOT recalculate already-queued waypoints")

	# Simulate forward: SQ-3 completes wp1, pops wp2, and advances past wp1 toward wp2!
	_step_sector(sector, 3.5)
	_check(sq3.get_queued_waypoints().is_empty(), "T4b: SQ-3 must advance cleanly from wp1 into wp2")
	_check(sq3.global_position.x > wp1.x + 80.0, "T4b: SQ-3 must progress toward wp2 after finishing wp1")

	# 4c. Backspace immediately halts active movement AND clears queued waypoints.
	sector.handle_right_click_order(Vector2(1100.0, -320.0), Vector2(1100.0, -320.0), true)
	_check(sq3.get_queued_waypoints().size() >= 1, "T4c: queued waypoint expected before Backspace")
	var bs_ev: InputEventKey = InputEventKey.new()
	bs_ev.keycode = KEY_BACKSPACE
	bs_ev.physical_keycode = KEY_BACKSPACE
	bs_ev.pressed = true
	sector._unhandled_input(bs_ev)
	_check(not sq3.has_active_order() and sq3.get_queued_waypoints().is_empty(), "T4c: Backspace must stop movement AND clear all queued waypoints")

	await _cleanup_sector(sector)


## TEST 5: Unit Profile Panel & HOI4 StatModifierPipeline
func _test_5_unit_profile_and_stat_pipeline() -> void:
	print("--- Test 5: Unit Profile Panel & HOI4 StatModifierPipeline ---")
	# 5a. StatModifierPipeline math: ((100 + 20) * (1.0 + 0.25 - 0.10)) * 0.5 = 120 * 1.15 * 0.5 = 69.0
	var mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("eng", "Engine Upgrade", StatModifierPipeline.OpType.FLAT, 20.0),
		StatModifierPipeline.make_entry("doc", "Fleet Doctrine", StatModifierPipeline.OpType.ADD_PCT, 0.25),
		StatModifierPipeline.make_entry("dmg", "Minor Drag", StatModifierPipeline.OpType.ADD_PCT, -0.10),
		StatModifierPipeline.make_entry("neb", "Ion Nebula", StatModifierPipeline.OpType.MULT, 0.50),
	]
	var eval_res: float = StatModifierPipeline.evaluate(100.0, mods, 10.0, 200.0)
	_check(is_equal_approx(eval_res, 69.0), "T5a: StatModifierPipeline expected 69.0, got %.3f" % eval_res)

	# Clamping & 0.1 additive floor check: base=100, add_pct=-2.0 -> 100 * max(0.1, -1.0) = 10.0, clamped [15, 50] -> 15.0.
	var floor_mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("sev", "Severe Penalty", StatModifierPipeline.OpType.ADD_PCT, -2.0),
	]
	var floor_res: float = StatModifierPipeline.evaluate(100.0, floor_mods, 15.0, 50.0)
	_check(is_equal_approx(floor_res, 15.0), "T5a: StatModifierPipeline floor+clamp expected 15.0, got %.3f" % floor_res)

	# 5b. Single Squadron & Group Unit Profile Panel + traverse_speed (min of alive ships).
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2) # Mixed BB (220) + CA (300) + DD (380)

	var sq2_sum: Dictionary = sq2.get_combat_summary()
	_check(is_equal_approx(float(sq2_sum["traverse_speed"]), 220.0), "T5b: mixed SQ-2 traverse_speed must be min (220.0), got %.1f" % float(sq2_sum["traverse_speed"]))
	_check(int(sq2_sum["total_ships"]) == sq2.get_alive_ship_count(), "T5b: total_ships must match alive count")

	sector.select_squadron_by_click(1, false)
	hud.refresh_all()
	_check(hud.unit_profile_panel.visible, "T5b: Unit Profile Panel must be visible when SQ-1 is selected")
	_check(hud.profile_header_label.text == "SQ-1", "T5b: expected header 'SQ-1', got '%s'" % hud.profile_header_label.text)
	_check(hud.profile_speed_label.text.begins_with("AVG SPEED:"), "T5b: expected numeric AVG SPEED readout")
	_check(hud.profile_roster_label.text.contains("Cruiser:"), "T5b: SQ-1 roster readout should list Cruiser count")

	# Multi-Squadron Group selection (SQ-1 + SQ-2).
	sector.select_squadron_by_click(2, true)
	hud.refresh_all()
	_check(hud.profile_header_label.text == "GROUP (2 SQs)", "T5b: expected 'GROUP (2 SQs)', got '%s'" % hud.profile_header_label.text)
	_check(hud.profile_roster_label.text.contains("Battleship:") and hud.profile_roster_label.text.contains("Destroyer:"), "T5b: Group profile should aggregate all ship classes")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean BattleSector Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6: NavBarPanel elevated bottom margin must remain -56.0")
	_check(is_equal_approx(hud.unit_profile_panel.offset_bottom, -56.0), "T6: UnitProfilePanel bottom margin must align at -56.0")
	_check(not hud.future_combat_metrics_container.visible, "T6: Future M2 metrics placeholder must stay invisible")
	_check(sector.get_dummy_targets().size() >= 1, "T6: DummyTarget must remain present in BattleSector.tscn")

	# Step 15 clean frames and tear down cleanly.
	_step_sector(sector, 15.0 * STEP_DT)
	await _cleanup_sector(sector)
```

---

## `tests/verify_m1_7e.gd`

```gdscript
extends Node

## Milestone 1.7e Automated Headless Verification Suite:
## 1. TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile (deadband + 4-5 Hz latch)
## 2. Relative-Velocity Intra-Squadron Lookahead, Wide-Arc Obstacle Detour & Group Queue-Tail Preview
## 3. Pre-F5 Inspector Squadron Setup Config (ShipGroupEntry, SquadronSetupConfig, 1..10 spawn)
## 4. Main Menu (ESC + Pause from 3x) & Temporary Keybinding (rebind + Default reset + Resume)
## 5. Custom UI Theme & SpriteHitboxGenerator (alpha polygon + cache hit + ShipUnit HullSprite switch)
## 6. Non-Regression & Clean Headless Boot (all HUD buttons FOCUS_NONE, zero leaks)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const TACTICAL_THEME_PATH: String = "res://assets/themes/tactical_ui_theme.tres"
const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7e Headless Verification Start ===")
	await get_tree().process_frame

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	SpriteHitboxGenerator.clear_cache()

	await _test_1_tactical_units_and_smoothed_profile()
	await _test_2_relative_lookahead_wide_arc_and_group_tail()
	await _test_3_pre_f5_inspector_squadron_setup()
	await _test_4_main_menu_and_temporary_keybinding()
	await _test_5_custom_theme_and_sprite_hitbox()
	await _test_6_non_regression_and_clean_boot()

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	SpriteHitboxGenerator.clear_cache()

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7e TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7e VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for msg: String in _failures:
			push_error("FAIL: " + msg)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] " + msg)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_sector(sector: BattleSector, duration_sec: float) -> void:
	var steps: int = maxi(int(round(duration_sec / STEP_DT)), 1)
	for _i: int in range(steps):
		sector._physics_process(STEP_DT)
		for dt: DummyTarget in sector.get_dummy_targets():
			dt._physics_process(STEP_DT)
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(STEP_DT)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(STEP_DT)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(STEP_DT)


func _snap_squadron_to_slots(sq: SquadronAnchor) -> void:
	sq._broadcast_slots(Vector2.ZERO, 0.0, true)


## TEST 1: TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile
func _test_1_tactical_units_and_smoothed_profile() -> void:
	print("--- Test 1: TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile ---")
	_check(is_equal_approx(TacticalUnits.KM_PER_PIXEL, 2.0), "T1: KM_PER_PIXEL must equal 2.0")
	_check(is_equal_approx(TacticalUnits.PIXELS_PER_KM, 0.5), "T1: PIXELS_PER_KM must equal 0.5")
	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(160.0), 320.0), "T1: Destroyer 160 px/s must equal 320.0 km/s")
	_check(is_equal_approx(TacticalUnits.km_per_sec_to_px_per_sec(240.0), 120.0), "T1: Cruiser 240 km/s must equal 120.0 px/s")
	_check(TacticalUnits.format_speed_km_s(128.0) == "256.0 km/s", "T1: format_speed_km_s(128) expected '256.0 km/s'")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	_check(is_equal_approx(sector.grid_extent, 4800.0), "T1: BattleSector.grid_extent must be 4800.0 (got %.1f)" % sector.grid_extent)
	_check(is_equal_approx(sector.grid_spacing, 250.0), "T1: BattleSector.grid_spacing must be 250.0 (got %.1f)" % sector.grid_spacing)

	var hud: TacticalHUD = sector.tactical_hud
	sector.select_squadron_by_click(1, false)
	hud.refresh_all()
	_check(hud.profile_speed_label.text.ends_with("km/s"), "T1: Unit Profile speed label must display 'km/s' (got '%s')" % hud.profile_speed_label.text)

	# Verify deadband + smoothing suppresses minor < 1.5 km/s jitter.
	hud.reset_profile_speed_smoothing()
	var latched: String = hud.update_profile_speed_readout(100.0, 0.0, true) # 200.0 km/s
	_check(latched == "AVG SPEED: 200.0 km/s", "T1: initial speed latch expected 'AVG SPEED: 200.0 km/s', got '%s'" % latched)
	var after_jitter: String = hud.update_profile_speed_readout(100.4, 0.25, false) # +0.8 km/s (< 1.5 km/s deadband)
	_check(after_jitter == latched, "T1: < 1.5 km/s jitter must NOT flicker displayed speed (got '%s')" % after_jitter)
	var after_large_step: String = latched
	for _k: int in range(6):
		after_large_step = hud.update_profile_speed_readout(120.0, 0.25, false) # 240.0 km/s
	_check(after_large_step != latched and after_large_step.ends_with("km/s"), "T1: sustained large speed shift must update readout")
	var zero_snap: String = hud.update_profile_speed_readout(0.2, 0.0, true) # 0.4 km/s -> 0.0 km/s
	_check(zero_snap == "AVG SPEED: 0.0 km/s", "T1: sub-1.0 km/s speed must snap to 'AVG SPEED: 0.0 km/s', got '%s'" % zero_snap)

	await _cleanup_sector(sector)


## TEST 2: Relative-Velocity Intra-Squadron Lookahead, Wide-Arc Obstacle Detour & Group Queue-Tail Preview
func _test_2_relative_lookahead_wide_arc_and_group_tail() -> void:
	print("--- Test 2: Relative-Velocity Lookahead, Wide-Arc Detour & Group Queue-Tail ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2800.0 + float(existing.squadron_id) * 600.0, -2400.0)
		_snap_squadron_to_slots(existing)

	# 2a. Mixed Squadron (1 BB + 4 DD) in CLOSE interval advancing straight at equal cruise velocity -> zero false dives!
	var sq_mix: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(-600.0, -1400.0))
	CommandBus.issue_interval_order(sq_mix.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq_mix)
	sector.rebuild_spatial_grid()

	CommandBus.issue_move_order(sq_mix.squadron_id, Vector2(600.0, -1400.0), 0.0)
	var any_false_dive: bool = false
	for _step: int in range(180): # 3.0s straight cruise
		_step_sector(sector, STEP_DT)
		for ship: ShipUnit in sq_mix.ships:
			if ship.is_intra_squadron_underpassing:
				any_false_dive = true
				break
		if any_false_dive:
			break
	_check(not any_false_dive, "T2a: mixed BB+DD in CLOSE advancing at equal velocity must NOT false-dive")

	# 2b. Wide-Arc Obstacle Detour across ObstacleCircle & ObstacleSquare (Pass-Through OFF).
	var sq_detour: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 0, Vector2(180.0, 380.0))
	sq_detour.rotation = 0.0
	_snap_squadron_to_slots(sq_detour)
	CommandBus.issue_pass_through_order(sq_detour.squadron_id, false)

	var obs_circle: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	var obs_square: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle

	var circle_path: PackedVector2Array = sq_detour.sample_predicted_path(Vector2(920.0, 380.0), 0.0, 48)
	_check(_verify_wide_arc_path(circle_path, obs_circle, "T2b-circle"), "T2b: ObstacleCircle detour path must clear obstacle smoothly as a wide arc")

	sq_detour.global_position = Vector2(180.0, -320.0)
	var square_path: PackedVector2Array = sq_detour.sample_predicted_path(Vector2(960.0, -320.0), 0.0, 48)
	_check(_verify_wide_arc_path(square_path, obs_square, "T2b-square"), "T2b: ObstacleSquare detour path must clear obstacle smoothly as a wide arc")

	# 2c. Group Shift+Right-Click preview from queue tail.
	var g1: SquadronAnchor = sector.get_squadron_by_id(1)
	var g2: SquadronAnchor = sector.get_squadron_by_id(2)
	g1.global_position = Vector2(-1800.0, 1200.0)
	g2.global_position = Vector2(-1800.0, 1500.0)
	_snap_squadron_to_slots(g1)
	_snap_squadron_to_slots(g2)

	var grp_ids: Array[int] = [1, 2]
	var leg1_dest: Vector2 = Vector2(-1100.0, 1350.0)
	CommandBus.issue_group_move_order(grp_ids, leg1_dest, 0.0, false, false)

	var grp_list: Array[SquadronAnchor] = [g1, g2]
	var preview_from_live: PackedVector2Array = GroupAnchor.sample_group_path(grp_list, Vector2(-600.0, 1650.0), 0.0, 24, false)
	var preview_from_tail: PackedVector2Array = GroupAnchor.sample_group_path(grp_list, Vector2(-600.0, 1650.0), 0.0, 24, true)
	_check(preview_from_live.size() >= 2 and preview_from_tail.size() >= 2, "T2c: Group preview paths must be non-empty")
	if preview_from_live.size() >= 2 and preview_from_tail.size() >= 2:
		_check(preview_from_tail[0].distance_to(leg1_dest) < 40.0, "T2c: Group queue-tail preview must start near leg1 destination (dist=%.1f)" % preview_from_tail[0].distance_to(leg1_dest))
		_check(preview_from_tail[0].distance_to(preview_from_live[0]) > 400.0, "T2c: Queue-tail preview origin must differ from live centroid")

	await _cleanup_sector(sector)


func _verify_wide_arc_path(pts: PackedVector2Array, obs: SectorObstacle, label: String) -> bool:
	if pts.size() < 6:
		return false
	var any_inside: bool = false
	var max_turn_rad: float = 0.0
	for i: int in range(pts.size()):
		if obs.is_point_inside(pts[i], 20.0):
			any_inside = true
	for i: int in range(1, pts.size() - 1):
		var v1: Vector2 = pts[i] - pts[i - 1]
		var v2: Vector2 = pts[i + 1] - pts[i]
		if v1.length_squared() > 4.0 and v2.length_squared() > 4.0:
			max_turn_rad = maxf(max_turn_rad, absf(v1.angle_to(v2)))
	if any_inside:
		print("[WARN] %s: path penetrated obstacle interior" % label)
		return false
	if max_turn_rad > deg_to_rad(42.0):
		print("[WARN] %s: sharp kink detected (max step turn = %.1f deg)" % [label, rad_to_deg(max_turn_rad)])
		return false
	return true


## TEST 3: Pre-F5 Inspector Squadron Setup Config
func _test_3_pre_f5_inspector_squadron_setup() -> void:
	print("--- Test 3: Pre-F5 Inspector Squadron Setup Config ---")
	var e_bb: ShipGroupEntry = ShipGroupEntry.new()
	e_bb.ship_class = ShipGroupEntry.ShipClassPreset.BATTLESHIP
	e_bb.quantity = 1
	var e_ca: ShipGroupEntry = ShipGroupEntry.new()
	e_ca.ship_class = ShipGroupEntry.ShipClassPreset.CRUISER
	e_ca.quantity = 2
	var e_dd: ShipGroupEntry = ShipGroupEntry.new()
	e_dd.ship_class = ShipGroupEntry.ShipClassPreset.DESTROYER
	e_dd.quantity = 5

	var cfg: SquadronSetupConfig = SquadronSetupConfig.new()
	cfg.squadron_name = "TF-Alpha"
	cfg.spawn_position = Vector2(-420.0, -200.0)
	var groups: Array[ShipGroupEntry] = [e_bb, e_ca, e_dd]
	cfg.ship_groups = groups

	_check(cfg.get_total_ship_count() == 8, "T3: SquadronSetupConfig total count expected 8, got %d" % cfg.get_total_ship_count())
	_check(cfg.roster_summary.contains("Total: 8 Ships") and cfg.roster_summary.contains("1 Battleship") and cfg.roster_summary.contains("2 Cruiser") and cfg.roster_summary.contains("5 Destroyer"), "T3: roster_summary mismatch ('%s')" % cfg.roster_summary)
	var built: Array[ShipData] = cfg.build_ship_roster()
	_check(built.size() == 8, "T3: build_ship_roster() expected 8 entries, got %d" % built.size())

	# Verify BattleSector spawns cleanly from squadron_configs and clamps 1..10.
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	_check(sector.squadrons.size() == 3, "T3: default BattleSector.tscn inspector setup must spawn 3 Squadrons (got %d)" % sector.squadrons.size())
	_check(sector.get_squadron_by_id(1).get_alive_ship_count() == 12, "T3: SQ-1 must have 12 Destroyers")
	_check(sector.get_squadron_by_id(2).get_alive_ship_count() == 8, "T3: SQ-2 must have 8 ships (1 BB + 1 CA + 6 DD)")
	_check(sector.get_squadron_by_id(3).get_alive_ship_count() == 6, "T3: SQ-3 must have 6 Destroyers")

	# Test clamping initial_squadron_count up to 10 (15 -> clamped to 10) and applying setup cleanly.
	sector.initial_squadron_count = 15
	_check(sector.initial_squadron_count == 10 and sector.squadron_configs.size() == 10, "T3: initial_squadron_count must clamp at 10")
	sector.apply_inspector_squadron_setup()
	sector._discover_squadrons()
	_check(sector.squadrons.size() == 10, "T3: apply_inspector_squadron_setup() must spawn 10 Squadrons with zero duplicates")

	await _cleanup_sector(sector)


## TEST 4: Main Menu (ESC + Pause) & Temporary Keybinding + Default Reset
func _test_4_main_menu_and_temporary_keybinding() -> void:
	print("--- Test 4: Main Menu (ESC + Pause) & Temporary Keybinding ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var menu: MainMenu = sector.main_menu
	_check(menu != null, "T4: MainMenu must be instantiated inside BattleSector.tscn")
	if menu == null:
		await _cleanup_sector(sector)
		return

	_check(not menu.is_menu_open(), "T4: MainMenu must start closed")

	# Open MainMenu while at 3.0x -> pauses SimulationClock!
	menu.open_menu()
	_check(menu.is_menu_open(), "T4: MainMenu must be open")
	_check(SimulationClock.is_paused(), "T4: opening MainMenu must pause SimulationClock")

	# Rebind toggle_pause -> KEY_F9 and verify InputMap live.
	menu.show_keybinding_panel()
	menu.rebind_action_to_keycode("toggle_pause", KEY_F9)
	var f9_ev: InputEventKey = InputEventKey.new()
	f9_ev.keycode = KEY_F9
	f9_ev.physical_keycode = KEY_F9
	_check(InputMap.action_has_event("toggle_pause", f9_ev), "T4: rebinding toggle_pause to KEY_F9 must update InputMap")

	# Click Default -> restores toggle_pause back to KEY_P!
	menu.reset_to_default_bindings()
	var p_ev: InputEventKey = InputEventKey.new()
	p_ev.keycode = KEY_P
	p_ev.physical_keycode = KEY_P
	_check(not InputMap.action_has_event("toggle_pause", f9_ev), "T4: Default reset must clear temporary KEY_F9 binding")
	_check(menu.get_action_binding_text("toggle_pause").to_upper() == "P", "T4: Default reset must restore toggle_pause to P (got '%s')" % menu.get_action_binding_text("toggle_pause"))

	# Resume -> closes menu and restores 3.0x speed!
	menu.click_resume()
	_check(not menu.is_menu_open(), "T4: Resume must close MainMenu")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T4: Resume must restore pre-menu 3.0x speed (got %.1f)" % SimulationClock.current_time_scale)

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	await _cleanup_sector(sector)


## TEST 5: Custom UI Theme & SpriteHitboxGenerator
func _test_5_custom_theme_and_sprite_hitbox() -> void:
	print("--- Test 5: Custom UI Theme & SpriteHitboxGenerator ---")
	var loaded_theme: Theme = ResourceLoader.load(TACTICAL_THEME_PATH) as Theme
	_check(loaded_theme != null, "T5: tactical_ui_theme.tres must load cleanly")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	_check(sector.tactical_hud.root_control.theme != null, "T5: TacticalHUD RootControl must have Theme assigned")
	_check(sector.main_menu.root_control.theme != null, "T5: MainMenu RootControl must have Theme assigned")

	# Build an in-memory 64x32 transparent-bordered diamond/arrow sprite ImageTexture.
	var img: Image = Image.create(64, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y: int in range(6, 26):
		var dy: float = absf(float(y) - 16.0) / 10.0
		var x_min: int = int(round(10.0 + dy * 18.0))
		var x_max: int = int(round(58.0 - dy * 24.0))
		for x: int in range(x_min, maxi(x_min, x_max)):
			img.set_pixel(x, y, Color(0.8, 0.9, 1.0, 1.0))

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	SpriteHitboxGenerator.clear_cache()
	_check(not SpriteHitboxGenerator.has_cached(tex, 2.0), "T5: cache must start empty for new texture")

	var poly1: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(tex, 2.0)
	_check(poly1.size() >= 3, "T5: generated simplified polygon must have >= 3 vertices (got %d)" % poly1.size())
	_check(SpriteHitboxGenerator.has_cached(tex, 2.0), "T5: polygon must be cached after first generation")

	var bound_r: float = SpriteHitboxGenerator.compute_bounding_radius(poly1)
	_check(bound_r > 12.0 and bound_r < 38.0, "T5: polygon bounding radius should match centered opaque sprite bounds (got %.1f)" % bound_r)

	var poly2: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(tex, 2.0)
	_check(poly2.size() == poly1.size(), "T5: cached second call must return identical polygon")

	# Assign hull_sprite to a ShipData copy on a ShipUnit and verify HullSprite + active_hitbox_polygon switch cleanly.
	var ship: ShipUnit = sector.get_squadron_by_id(1).ships[0]
	var sprite_data: ShipData = ship.ship_data.duplicate() as ShipData
	sprite_data.hull_sprite = tex
	sprite_data.hitbox_epsilon = 2.0
	ship.ship_data = sprite_data
	ship.apply_ship_data_visuals()

	_check(ship.hull_sprite_node.visible and ship.hull_sprite_node.texture == tex, "T5: ShipUnit must display HullSprite when hull_sprite is set")
	_check(not ship.hull_polygon.visible and not ship.bridge_polygon.visible, "T5: ShipUnit must hide fallback polygons when hull_sprite is set")
	_check(ship.active_hitbox_polygon.size() == poly1.size(), "T5: ShipUnit active_hitbox_polygon must match generated sprite hitbox")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean Headless Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6: NavBarPanel elevated bottom margin must remain -56.0")

	var bad_focus_buttons: Array[String] = []
	_collect_bad_focus_buttons(hud.root_control, bad_focus_buttons)
	_check(bad_focus_buttons.is_empty(), "T6: all TacticalHUD buttons must have FOCUS_NONE (found: %s)" % ", ".join(bad_focus_buttons))

	_step_sector(sector, 15.0 * STEP_DT)
	await _cleanup_sector(sector)


func _collect_bad_focus_buttons(node: Node, out_names: Array[String]) -> void:
	if node is BaseButton:
		var btn: BaseButton = node as BaseButton
		if btn.focus_mode != Control.FOCUS_NONE:
			out_names.append(btn.name)
	for child: Node in node.get_children():
		_collect_bad_focus_buttons(child, out_names)
```

---

## `tests/verify_m1_7e_hotfix.gd`

```gdscript
extends Node

## Automated Headless Verification Suite for Milestone 1.7e-hotfix:
## 1. FleetSetupPopup Default State (1 SQ, Paused), +/- Clamping (1..10), Live Card Totals & Mixed Rows
## 2. FleetSetupPopup Confirm (2 Custom Squadrons -> Exact Spawn + 1x Resume) & Load Default (3 SQ)
## 3. Custom Ship Auto-Discovery via ShipDataRegistry & FleetSetupPopup Dropdown (with clean temp cleanup)
## 4. BattleSector.reset_to_default_squadrons(), ShipData km/s Preview & DesignerCategorySpec Integrity
## 5. Non-Regression & Clean Teardown (zero orphan nodes, zero errors)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const DOCK_SCENE: PackedScene = preload("res://addons/fleet_object_designer/object_designer_dock.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.7e-hotfix Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_popup_default_state_and_card_controls()
	await _test_2_popup_confirm_and_load_default()
	await _test_3_custom_ship_auto_discovery()
	await _test_4_default_reset_shipdata_preview_and_designer_spec()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7e-hotfix TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7e-hotfix VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for f: String in _failures:
			push_error("FAIL: %s" % f)
		get_tree().quit(1)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if sector != null and is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## TEST 1: Popup Default State & Card Controls
func _test_1_popup_default_state_and_card_controls() -> void:
	print("--- Test 1: FleetSetupPopup Default State, Clamping & Card Totals ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var popup: FleetSetupPopup = sector.fleet_setup_popup
	_check(popup != null, "T1: BattleSector must instantiate FleetSetupPopup")
	if popup == null:
		await _cleanup_sector(sector)
		return

	# Headless startup must NOT block automatically.
	_check(not popup.is_popup_open(), "T1: Headless mode must not block with open popup on startup")
	_check(sector.squadrons.size() == 3, "T1: Headless startup must still spawn 3 default Squadrons")

	# Open popup -> must start at 1 Squadron and pause SimulationClock.
	popup.open_popup(true)
	_check(popup.is_popup_open(), "T1: open_popup() must show popup")
	_check(popup.get_squadron_count() == 1, "T1: Popup must start at 1 Squadron (got %d)" % popup.get_squadron_count())
	_check(SimulationClock.is_paused(), "T1: Opening FleetSetupPopup must pause SimulationClock")

	# Clamp + up to 10
	for _i: int in range(15):
		popup.increment_squadron_count()
	_check(popup.get_squadron_count() == 10, "T1: Squadron count must clamp at 10 (got %d)" % popup.get_squadron_count())

	# Clamp - down to 1
	for _i: int in range(15):
		popup.decrement_squadron_count()
	_check(popup.get_squadron_count() == 1, "T1: Squadron count must clamp at 1 (got %d)" % popup.get_squadron_count())

	# Set custom Squadron name, Ship Type, Quantity & add second mixed row -> verify live footer total.
	popup.set_card_name(0, "Vanguard-1")
	popup.set_card_row(0, 0, 2, "2") # 2 Battleships
	_check(popup.get_card_total_ships(0) == 2, "T1: Card total expected 2, got %d" % popup.get_card_total_ships(0))
	_check(popup.get_card_total_label_text(0) == "Total: 2 Ships", "T1: Card footer expected 'Total: 2 Ships', got '%s'" % popup.get_card_total_label_text(0))

	popup.add_ship_row_to_card(0, 0, 5) # + 5 Destroyers
	_check(popup.get_card_total_ships(0) == 7, "T1: Mixed card total expected 7, got %d" % popup.get_card_total_ships(0))
	_check(popup.get_card_total_label_text(0) == "Total: 7 Ships", "T1: Mixed card footer expected 'Total: 7 Ships', got '%s'" % popup.get_card_total_label_text(0))

	await _cleanup_sector(sector)


## TEST 2: Popup Confirm (Custom 2 SQ) & Load Default (3 SQ)
func _test_2_popup_confirm_and_load_default() -> void:
	print("--- Test 2: Popup Confirm Custom Fleet & Load Default (3 SQ) ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	popup.increment_squadron_count() # 2 Squadrons

	popup.set_card_name(0, "Alpha-Taskforce")
	popup.set_card_row(0, 0, 1, "3") # 3 Cruisers
	popup.add_ship_row_to_card(0, 0, 4) # + 4 Destroyers = 7 Ships

	popup.set_card_name(1, "Heavy-Line")
	popup.set_card_row(1, 0, 2, "2") # 2 Battleships

	popup.confirm_setup()
	await get_tree().process_frame

	_check(not popup.is_popup_open(), "T2: Confirm must close popup")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_NORMAL), "T2: Confirm must resume SimulationClock to 1x")
	_check(sector.squadrons.size() == 2, "T2: Confirm must spawn exact 2 Squadrons (got %d)" % sector.squadrons.size())
	if sector.squadrons.size() == 2:
		var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
		var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
		_check(sq1.squadron_name == "Alpha-Taskforce" and sq1.get_alive_ship_count() == 7, "T2: SQ-1 mismatch (%s, %d)" % [sq1.squadron_name, sq1.get_alive_ship_count()])
		_check(sq2.squadron_name == "Heavy-Line" and sq2.get_alive_ship_count() == 2, "T2: SQ-2 mismatch (%s, %d)" % [sq2.squadron_name, sq2.get_alive_ship_count()])
		var c1: Vector3i = sq1.get_class_counts()
		var c2: Vector3i = sq2.get_class_counts()
		_check(c1.x == 4 and c1.y == 3 and c1.z == 0, "T2: SQ-1 class counts expected 4 DD + 3 CA, got %s" % str(c1))
		_check(c2.x == 0 and c2.y == 0 and c2.z == 2, "T2: SQ-2 class counts expected 2 BB, got %s" % str(c2))

	# Re-open popup -> Load Default (3 SQ) -> Confirm
	popup.open_popup(false)
	popup.load_default_3_squadrons()
	_check(popup.get_squadron_count() == 3, "T2: Load Default must populate 3 Squadron cards")
	_check(popup.get_card_total_ships(0) == 12, "T2: Default SQ-1 card expected 12 ships")
	_check(popup.get_card_total_ships(1) == 8, "T2: Default SQ-2 card expected 8 ships")
	_check(popup.get_card_total_ships(2) == 6, "T2: Default SQ-3 card expected 6 ships")

	popup.confirm_setup()
	await get_tree().process_frame

	_check(sector.squadrons.size() == 3, "T2: Default Confirm must spawn 3 Squadrons")
	if sector.squadrons.size() == 3:
		var d1: SquadronAnchor = sector.get_squadron_by_id(1)
		var d2: SquadronAnchor = sector.get_squadron_by_id(2)
		var d3: SquadronAnchor = sector.get_squadron_by_id(3)
		_check(d1.get_alive_ship_count() == 12 and d1.get_class_counts() == Vector3i(12, 0, 0), "T2: Default SQ-1 must be 12 DD")
		_check(d2.get_alive_ship_count() == 8 and d2.get_class_counts() == Vector3i(6, 1, 1), "T2: Default SQ-2 must be 1 BB + 1 CA + 6 DD")
		_check(d3.get_alive_ship_count() == 6 and d3.get_class_counts() == Vector3i(6, 0, 0), "T2: Default SQ-3 must be 6 DD")

	await _cleanup_sector(sector)


## TEST 3: Custom Ship Auto-Discovery (with strict temporary file cleanup)
func _test_3_custom_ship_auto_discovery() -> void:
	print("--- Test 3: Custom Ship Auto-Discovery via ShipDataRegistry & Popup Dropdown ---")
	var temp_res_path: String = "res://data/custom_ships/test_frigate_temp.tres"
	var abs_temp_path: String = ProjectSettings.globalize_path(temp_res_path)
	var abs_dir: String = ProjectSettings.globalize_path("res://data/custom_ships")
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)

	var custom_sd: ShipData = ShipData.new()
	custom_sd.ship_class_name = "Temp Frigate"
	custom_sd.ship_size_tier = 1
	custom_sd.max_speed = 150.0
	custom_sd.visual_scale = 1.15
	custom_sd.refresh_speed_preview()
	var save_err: Error = ResourceSaver.save(custom_sd, temp_res_path)
	_check(save_err == OK, "T3: Failed to save temporary custom ShipData (err=%d)" % save_err)

	var all_ships: Array[ShipData] = ShipDataRegistry.get_all_ship_datas()
	var found_in_registry: bool = false
	for sd: ShipData in all_ships:
		if sd.ship_class_name == "Temp Frigate":
			found_in_registry = true
			break
	_check(found_in_registry, "T3: ShipDataRegistry.get_all_ship_datas() must auto-discover Temp Frigate")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	popup.refresh_available_ships()
	var dropdown_names: Array[String] = popup.get_dropdown_ship_names(0)
	var found_in_dropdown: bool = false
	for n: String in dropdown_names:
		if n.contains("Temp Frigate"):
			found_in_dropdown = true
			break
	_check(found_in_dropdown, "T3: FleetSetupPopup Ship Type dropdown must include Temp Frigate (items=%s)" % str(dropdown_names))

	# Clean up temp file BEFORE finishing test so repo stays spotless.
	var rm_err: Error = DirAccess.remove_absolute(abs_temp_path)
	_check(rm_err == OK and not FileAccess.file_exists(temp_res_path), "T3: Temporary custom ship file must be deleted cleanly")

	await _cleanup_sector(sector)


## TEST 4: In-Game Reset to Default, ShipData km/s Preview & Object Designer Spec Integrity
func _test_4_default_reset_shipdata_preview_and_designer_spec() -> void:
	print("--- Test 4: Reset Default (3 SQ), ShipData km/s Preview & DesignerCategorySpec ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# First spawn 1 custom Squadron, then trigger reset_to_default_squadrons().
	var custom_specs: Array[Dictionary] = [
		{
			"name": "Solo-Cruisers",
			"entries": [{"ship_data": BattleSector.CRUISER_DATA, "quantity": 4}],
		}
	]
	sector.spawn_from_setup_specs(custom_specs)
	await get_tree().process_frame
	_check(sector.squadrons.size() == 1 and sector.get_squadron_by_id(1).get_alive_ship_count() == 4, "T4: Custom spawn expected 1 SQ with 4 ships")

	sector.reset_to_default_squadrons()
	await get_tree().process_frame
	_check(sector.squadrons.size() == 3, "T4: reset_to_default_squadrons() must restore 3 Squadrons")
	_check(sector.get_squadron_by_id(1).get_alive_ship_count() == 12, "T4: Reset SQ-1 must have 12 Destroyers")
	_check(sector.get_squadron_by_id(2).get_alive_ship_count() == 8, "T4: Reset SQ-2 must have 8 ships")
	_check(sector.get_squadron_by_id(3).get_alive_ship_count() == 6, "T4: Reset SQ-3 must have 6 Destroyers")

	# Verify ShipData km/s preview calculation (160 px/s -> 320.0 km/s).
	var dd: ShipData = load("res://data/destroyer.tres") as ShipData
	_check(dd != null and dd.is_default_ship, "T4: destroyer.tres must load with is_default_ship == true")
	dd.refresh_speed_preview()
	_check(dd.speed_preview_kms.contains("320.0 km/s"), "T4: Destroyer speed_preview_kms must contain '320.0 km/s' (got '%s')" % dd.speed_preview_kms)

	# Verify DesignerCategorySpec & ObjectDesignerDock instantiate cleanly with 5 category tabs.
	var cats: Array[DesignerCategorySpec] = DesignerCategorySpec.build_default_categories()
	_check(cats.size() == 5, "T4: DesignerCategorySpec must register 5 tabs (Ships, Obstacles, Weapons, Wings, Traits)")
	_check(cats[0].display_name == "Ships" and cats[0].is_implemented and cats[0].list_items().size() >= 3, "T4: Ships category must be active with >= 3 default items")
	_check(cats[1].display_name == "Obstacles" and cats[1].is_implemented and cats[1].list_items().size() >= 3, "T4: Obstacles category must be active with >= 3 default items")
	_check(not cats[2].is_implemented and not cats[3].is_implemented and not cats[4].is_implemented, "T4: Weapons, Wings, Traits must be template placeholders")

	var dock: ObjectDesignerDock = DOCK_SCENE.instantiate() as ObjectDesignerDock
	_check(dock != null, "T4: ObjectDesignerDock.tscn must instantiate cleanly")
	if dock != null:
		add_child(dock)
		await get_tree().process_frame
		_check(dock.category_tabs.get_tab_count() == 5, "T4: ObjectDesignerDock must build 5 tabs")
		dock.queue_free()
		await get_tree().process_frame

	await _cleanup_sector(sector)
```

---

## `tests/verify_m1_8.gd`

```gdscript
extends Node

## Automated Headless Verification Suite for Milestone 1.8:
## 1. Group WAIT Fix: mixed wait_for_stragglers -> "WAIT MIX", click WAIT -> ALL false ("NO WAIT"),
##    and GroupAnchor.is_group_waiting_for_stragglers() == false.
## 2. Carrier Class & ShipDataRegistry Integration (tier 4, 72 px/s = 144 km/s, is_carrier == true,
##    custom_ships auto-discovery, FleetSetupPopup spawns Carrier Squadron cleanly).
## 3. Hybrid Air Wing Sub-Menu & Group Aggregation (2 Carrier Squadrons -> AIR WINGS enabled,
##    AirWingPanel opens above NavBar without hiding main Unit Cards 1-10, hides Arrow Pad,
##    aggregates Wing Cards from BOTH Squadrons).
## 4. Wing Orders & Strike Craft Layer Isolation (CAP, STRIKE toward DummyTarget, INTERCEPT,
##    RECALL; 1x & 3x SimulationClock; 520 km/s Fighter / 420 km/s Bomber; ZERO Ship underpass
##    triggered even flying directly over Ships; RECALL docks cleanly back to DOCKED).
## 5. Non-Regression & Clean Teardown.

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.8 Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_group_wait_fix()
	await _test_2_carrier_class_and_registry()
	await _test_3_air_wing_submenu_and_group_aggregation()
	await _test_4_wing_orders_and_layer_isolation()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.8 TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.8 VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for f: String in _failures:
			push_error("FAIL: %s" % f)
		get_tree().quit(1)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if sector != null and is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_physics_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().physics_frame


## TEST 1: Group WAIT ON / WAIT MIX / NO WAIT & GroupAnchor throttling skip
func _test_1_group_wait_fix() -> void:
	print("--- Test 1: Group WAIT Fix (Mixed State, Uniform Toggle, GroupAnchor) ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var hud: TacticalHUD = sector.tactical_hud

	# Set mixed states: SQ-1 = false, SQ-2 = true
	CommandBus.issue_wait_toggle_order(1, false)
	CommandBus.issue_wait_toggle_order(2, true)
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	await get_tree().process_frame

	_check(not sq1.wait_for_stragglers and sq2.wait_for_stragglers, "T1: Precondition mixed wait states failed")
	_check(hud.wait_button.text == "WAIT MIX", "T1: Mixed Group must display 'WAIT MIX' (got '%s')" % hud.wait_button.text)

	# Click WAIT -> must set ALL selected Squadrons uniformly to false ("NO WAIT")
	hud.click_wait_toggle()
	await get_tree().process_frame
	_check(not sq1.wait_for_stragglers and not sq2.wait_for_stragglers, "T1: Clicking WAIT MIX must set ALL selected to false")
	_check(hud.wait_button.text == "NO WAIT", "T1: Uniform false Group must display 'NO WAIT' (got '%s')" % hud.wait_button.text)

	# Issue Group move -> verify GroupAnchor.is_group_waiting_for_stragglers() == false
	var g_ids: Array[int] = [1, 2]
	CommandBus.issue_group_move_order(g_ids, Vector2(300.0, 40.0), 0.0, false, false)
	await get_tree().process_frame
	_check(not sector.group_anchors.is_empty(), "T1: Expected active GroupAnchor")
	if not sector.group_anchors.is_empty():
		var grp: GroupAnchor = sector.group_anchors[0]
		_check(not grp.is_group_waiting_for_stragglers(), "T1: GroupAnchor.is_group_waiting_for_stragglers() must be false when all members NO WAIT")

	# Click WAIT again -> sets ALL selected back to true ("WAIT ON")
	hud.click_wait_toggle()
	await get_tree().process_frame
	_check(sq1.wait_for_stragglers and sq2.wait_for_stragglers, "T1: Clicking NO WAIT must set ALL selected to true")
	_check(hud.wait_button.text == "WAIT ON", "T1: Uniform true Group must display 'WAIT ON' (got '%s')" % hud.wait_button.text)
	if not sector.group_anchors.is_empty():
		_check(sector.group_anchors[0].is_group_waiting_for_stragglers(), "T1: GroupAnchor.is_group_waiting_for_stragglers() must be true when members WAIT ON")

	await _cleanup_sector(sector)


## TEST 2: Carrier Class & Registry Integration + FleetSetupPopup Spawn
func _test_2_carrier_class_and_registry() -> void:
	print("--- Test 2: Carrier Class, ShipDataRegistry & FleetSetupPopup Spawn ---")
	var cv_data: ShipData = load("res://data/carrier.tres") as ShipData
	_check(cv_data != null, "T2: carrier.tres must load cleanly")
	if cv_data != null:
		_check(cv_data.ship_class_name == "Carrier", "T2: ship_class_name must be 'Carrier'")
		_check(cv_data.ship_size_tier == 4, "T2: Carrier ship_size_tier must be 4")
		_check(is_equal_approx(cv_data.max_speed, 72.0), "T2: Carrier max_speed must be 72.0 px/s")
		_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(cv_data.max_speed), 144.0), "T2: Carrier max speed must be 144.0 km/s")
		_check(cv_data.is_carrier and not cv_data.is_combat_ship, "T2: Carrier must have is_carrier=true and is_combat_ship=false")
		_check(cv_data.fighter_wing_capacity == 2 and cv_data.bomber_wing_capacity == 1, "T2: Carrier capacities must be 2 Fighter + 1 Bomber")

	var defaults: Array[ShipData] = ShipDataRegistry.get_default_ship_datas()
	_check(defaults.size() == 4 and defaults[3].ship_class_name == "Carrier", "T2: Default ships must be [DD, CA, BB, Carrier]")

	var all_ships: Array[ShipData] = ShipDataRegistry.get_all_ship_datas()
	var has_carrier: bool = false
	var custom_count: int = ShipDataRegistry.get_custom_ship_datas().size()
	for sd: ShipData in all_ships:
		if sd.ship_class_name == "Carrier":
			has_carrier = true
	_check(has_carrier and all_ships.size() == 4 + custom_count, "T2: ShipDataRegistry must include Carrier + all custom_ships (%d custom)" % custom_count)

	# Spawn Carrier Squadron through FleetSetupPopup!
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	var cv_idx: int = ShipDataRegistry.find_ship_index_by_data(all_ships, cv_data)
	popup.set_card_name(0, "CV-Group-1")
	popup.set_card_row(0, 0, cv_idx, "1")
	popup.add_ship_row_to_card(0, 0, 3) # + 3 Destroyers
	popup.confirm_setup()
	await get_tree().process_frame

	_check(sector.squadrons.size() == 1, "T2: FleetSetupPopup must spawn 1 Carrier Squadron")
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	_check(sq1 != null and sq1.has_carriers() and sq1.get_carrier_count() == 1, "T2: Spawned Squadron must contain 1 Carrier")
	_check(sq1.get_air_wings().size() == 3, "T2: 1 Carrier must spawn 3 Air Wings (2 FTR + 1 BMB), got %d" % sq1.get_air_wings().size())

	await _cleanup_sector(sector)


## TEST 3: Hybrid Air Wing Sub-Menu & Group Aggregation
func _test_3_air_wing_submenu_and_group_aggregation() -> void:
	print("--- Test 3: Hybrid Air Wing Sub-Menu & Multi-Squadron Group Aggregation ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Default SQ-1 (12 DD) has no Carriers -> AIR WINGS button must be disabled.
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame
	_check(hud.air_wings_button.disabled, "T3: AIR WINGS button must be disabled when 0 Carriers selected")

	# Spawn 2 Carrier Squadrons (each 1 Carrier + 2 Destroyers -> 3 Wings each = 6 total Wings)
	var cv_specs: Array[Dictionary] = [
		{
			"name": "CV-1",
			"spawn_pos": Vector2(-320.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 2},
			],
		},
		{
			"name": "CV-2",
			"spawn_pos": Vector2(40.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 2},
			],
		},
	]
	sector.spawn_from_setup_specs(cv_specs)
	await get_tree().process_frame

	# Select Group [1, 2]
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	await get_tree().process_frame

	_check(not hud.air_wings_button.disabled, "T3: AIR WINGS button must enable when Group has Carriers")
	_check(hud.air_wings_button.text.contains("(6)"), "T3: AIR WINGS button must show aggregated count (6), got '%s'" % hud.air_wings_button.text)

	hud.open_air_wing_panel()
	await get_tree().process_frame
	_check(hud.is_air_wing_panel_open() and hud.air_wing_panel.visible, "T3: AirWingPanel must open")
	_check(hud.nav_bar_panel.visible and hud.unit_cards_container.visible, "T3: Main NavBar & Unit Cards 1-10 must stay visible while AirWingPanel is open")
	_check(not hud.arrow_pad_panel.visible, "T3: Arrow Pad must auto-hide while AirWingPanel is open")
	_check(hud.wing_cards_row.get_child_count() == 6, "T3: AirWingPanel must aggregate all 6 Wing Cards from both Squadrons (got %d)" % hud.wing_cards_row.get_child_count())

	# Closing AirWingPanel restores Arrow Pad.
	hud.close_air_wing_panel()
	await get_tree().process_frame
	_check(not hud.is_air_wing_panel_open() and hud.arrow_pad_panel.visible, "T3: Closing AirWingPanel must restore Arrow Pad")

	await _cleanup_sector(sector)


## TEST 4: Wing Orders (CAP, STRIKE, INTERCEPT, RECALL) & Strike Craft Layer Isolation
func _test_4_wing_orders_and_layer_isolation() -> void:
	print("--- Test 4: Wing Orders, 1x/3x Speeds, Layer Isolation & Recall Docking ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Spawn SQ-1 with 1 Carrier + 2 Battleships + 3 Destroyers directly in flight path
	var specs: Array[Dictionary] = [
		{
			"name": "CV-Strike",
			"spawn_pos": Vector2(-220.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.BATTLESHIP_DATA, "quantity": 2},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 3},
			],
		}
	]
	sector.spawn_from_setup_specs(specs)
	await get_tree().process_frame

	var sq: SquadronAnchor = sector.get_squadron_by_id(1)
	var wings: Array[StrikeWingUnit] = sq.get_air_wings()
	_check(wings.size() == 3, "T4: Expected 3 Wings (2 FTR, 1 BMB)")

	var fighter: StrikeWingUnit = null
	var bomber: StrikeWingUnit = null
	for w: StrikeWingUnit in wings:
		_check(w.current_order == StrikeWingUnit.WingOrder.DOCKED and not w.visible, "T4: Wings must start DOCKED and hidden")
		_check(w.z_index == 15, "T4: Wings must live on z_index 15 Strike Craft Layer")
		if w.wing_type == StrikeWingUnit.WingType.FIGHTER and fighter == null:
			fighter = w
		elif w.wing_type == StrikeWingUnit.WingType.BOMBER and bomber == null:
			bomber = w

	_check(fighter != null and bomber != null, "T4: Must have both Fighter and Bomber Wings")
	if fighter == null or bomber == null:
		await _cleanup_sector(sector)
		return

	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(fighter.get_max_speed()), 520.0), "T4: Fighter speed must be 520 km/s")
	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(bomber.get_max_speed()), 420.0), "T4: Bomber speed must be 420 km/s")

	# Open AirWingPanel and issue CAP via HUD!
	hud.open_air_wing_panel()
	hud.select_all_air_wings()
	hud.click_wing_order_cap()
	await _step_physics_frames(25)

	_check(fighter.current_order == StrikeWingUnit.WingOrder.CAP and fighter.visible, "T4: CAP must launch Fighter Wing")
	_check(bomber.current_order == StrikeWingUnit.WingOrder.CAP and bomber.visible, "T4: CAP must launch Bomber Wing")

	# Issue STRIKE toward DummyTarget via BattleSector Wing Right-Click (must NOT move main Ships!)
	var anchor_before_rc: Vector2 = sq.global_position
	var dummy: DummyTarget = sector.get_node_or_null("DummyTarget") as DummyTarget
	var strike_pos: Vector2 = dummy.global_position if dummy != null else Vector2(860.0, 40.0)
	hud.click_wing_card(bomber.get_instance_id(), false)
	hud.click_wing_order_strike() # arms STRIKE
	var handled_rc: bool = sector.handle_wing_right_click_order(strike_pos)
	_check(handled_rc, "T4: Right-Click while AirWingPanel open must dispatch Wing order")
	_check(not sq.has_active_order() and sq.global_position.distance_to(anchor_before_rc) < 1.0, "T4: Wing Right-Click must NOT move main Ships")
	_check(bomber.current_order == StrikeWingUnit.WingOrder.STRIKE, "T4: Bomber must enter STRIKE order")

	# Issue INTERCEPT for Fighter directly across a Battleship's position to verify ZERO Ship underpass!
	var bb_ship: ShipUnit = null
	for sh: ShipUnit in sq.ships:
		if sh.ship_data != null and sh.ship_data.ship_size_tier == 3:
			bb_ship = sh
			break
	var flyover_pos: Vector2 = bb_ship.global_position if bb_ship != null else Vector2(200.0, 40.0)
	CommandBus.issue_wing_order([fighter.get_instance_id()], StrikeWingUnit.WingOrder.INTERCEPT, flyover_pos, null)
	_check(fighter.current_order == StrikeWingUnit.WingOrder.INTERCEPT, "T4: Fighter must enter INTERCEPT order")

	# Simulate at 1x then 3x; fly Fighter directly across Battleship and verify ZERO ships enter underpass!
	var any_ship_underpassed: bool = false
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	for _f: int in range(30):
		await get_tree().physics_frame
		for sh: ShipUnit in sq.ships:
			if is_instance_valid(sh) and sh.is_underpassing():
				any_ship_underpassed = true

	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	for _f: int in range(30):
		await get_tree().physics_frame
		for sh: ShipUnit in sq.ships:
			if is_instance_valid(sh) and sh.is_underpassing():
				any_ship_underpassed = true

	_check(fighter.current_speed > 200.0, "T4: Fighter must accelerate near 260 px/s (got %.1f)" % fighter.current_speed)
	_check(bomber.current_speed > 170.0, "T4: Bomber must accelerate near 210 px/s (got %.1f)" % bomber.current_speed)
	_check(not any_ship_underpassed, "T4: Wings flying over Ships must NEVER trigger Ship 3-Phase Underpass")

	# RECALL all Wings at 3x speed -> verify they fly home and dock cleanly to DOCKED!
	hud.select_all_air_wings()
	hud.click_wing_order_recall()
	_check(fighter.current_order == StrikeWingUnit.WingOrder.RECALL and bomber.current_order == StrikeWingUnit.WingOrder.RECALL, "T4: Wings must enter RECALL order")

	var docked_all: bool = false
	for _tick: int in range(180):
		await get_tree().physics_frame
		var all_d: bool = true
		for w: StrikeWingUnit in wings:
			if w.current_order != StrikeWingUnit.WingOrder.DOCKED:
				all_d = false
				break
		if all_d:
			docked_all = true
			break

	_check(docked_all, "T4: RECALL must return all Wings cleanly to DOCKED state on parent Carrier")
	for w: StrikeWingUnit in wings:
		_check(not w.visible, "T4: Docked Wing must be hidden after RECALL")

	await _cleanup_sector(sector)
```

---

## `tests/verify_m1_9.gd`

```gdscript
extends Node

## Automated Headless Verification Suite for Milestone 1.9 (Millennial Sin: Battlefleet):
## 1. Tactical Minimap & 1.5x Magnifier (220x220 <-> 330x330, zero Config [v] overlap, click camera pan)
## 2. Bound Group (GROUP) Unified Formation (Ctrl+1..0 unlocks Line/Column/Wedge/Dispersed (GROUP),
##    pooling all ships from SQ-1 & SQ-2 into one unified mega-formation)
## 3. Independent Group Move vs 3 Cohesive Exceptions (default non-unified Group moves independently
##    at each Squadron's own speed; Alt+Left-Drag+Ctrl rotation, Arrow Pad hold, and (GROUP) move cohesively)
## 4. Control Polish (R Lock Facing, F & double-tap 1 Focus, wings_must_detour around Asteroid Cluster,
##    Unit Profile MAX CAP, FrigateV1 440 km/s balance, >= 520px popup spawn spacing, Co-op hooks)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.9 Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_tactical_minimap_and_magnifier()
	await _test_2_bound_group_unified_formation()
	await _test_3_independent_group_move_vs_cohesive_exceptions()
	await _test_4_control_polish_wing_detour_and_frigate_balance()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.9 TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.9 VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for f: String in _failures:
			push_error("FAIL: %s" % f)
		get_tree().quit(1)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if sector != null and is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_physics_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().physics_frame


## TEST 1: Tactical Minimap, 1.5x Magnifier, Zero Overlap & Camera Pan
func _test_1_tactical_minimap_and_magnifier() -> void:
	print("--- Test 1: Tactical Minimap, 1.5x Magnifier & Zero Config Overlap ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	_check(hud.tactical_minimap != null and hud.minimap_container != null, "T1: TacticalMinimap must exist in TacticalHUD")
	var w_1x: float = hud.minimap_container.offset_right - hud.minimap_container.offset_left
	var h_1x: float = hud.minimap_container.offset_bottom - hud.minimap_container.offset_top
	_check(is_equal_approx(w_1x, 220.0) and is_equal_approx(h_1x, 220.0), "T1: Default minimap must be 220x220 (got %.0fx%.0f)" % [w_1x, h_1x])
	_check(hud.sandbox_config_anchor.offset_right < hud.minimap_container.offset_left, "T1: Config [v] must NOT overlap Minimap at 1.0x")

	hud.toggle_minimap_magnify()
	await get_tree().process_frame
	var w_15x: float = hud.minimap_container.offset_right - hud.minimap_container.offset_left
	var h_15x: float = hud.minimap_container.offset_bottom - hud.minimap_container.offset_top
	_check(hud.is_minimap_magnified() and is_equal_approx(w_15x, 330.0) and is_equal_approx(h_15x, 330.0), "T1: Magnified minimap must be 330x330 (got %.0fx%.0f)" % [w_15x, h_15x])
	_check(hud.sandbox_config_anchor.offset_right < hud.minimap_container.offset_left, "T1: Config [v] must NOT overlap Minimap at 1.5x")

	# Click inside minimap -> CameraRig._target_position must pan toward clicked world position.
	var clicked_world: Vector2 = hud.tactical_minimap.click_minimap_left(Vector2(280.0, 60.0))
	_check(sector.camera_rig._target_position.distance_to(clicked_world) < 2.0, "T1: Left-clicking Minimap must update CameraRig._target_position")

	hud.toggle_minimap_magnify()
	_check(not hud.is_minimap_magnified(), "T1: Second toggle must restore 1.0x minimap")
	await _cleanup_sector(sector)


## TEST 2: Bound Custom Group (GROUP) Unified Mega-Formation
func _test_2_bound_group_unified_formation() -> void:
	print("--- Test 2: Bound Custom Group (GROUP) Unified Mega-Formation ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Select [1, 2] without binding -> must NOT be bound group yet.
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	_check(not sector.is_selection_bound_group(), "T2: Unbound Group must report is_selection_bound_group() == false")

	# Bind [1, 2] to Ctrl+1
	sector.handle_number_hotkey(1, true, false, false)
	_check(sector.is_selection_bound_group(), "T2: Ctrl+1 bound Group must report is_selection_bound_group() == true")

	# Open FORMATION Sub-Menu -> verify all 4 (GROUP) options exist!
	hud.toggle_submenu("formation", hud.formation_button)
	await get_tree().process_frame
	var labels: Array[String] = []
	for child: Node in hud.submenu_row.get_children():
		if child is Button:
			labels.append((child as Button).text)
	for req: String in ["Line (GROUP)", "Column (GROUP)", "Wedge (GROUP)", "Dispersed (GROUP)"]:
		_check(labels.has(req), "T2: Formation Sub-Menu missing '%s' (found: %s)" % [req, str(labels)])

	# Issue Line (GROUP) unified formation
	CommandBus.issue_group_unified_formation_order([1, 2], CommandBus.FormationType.LINE)
	await _step_physics_frames(10)

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var ugrp: GroupAnchor = sector.get_active_unified_group_for_selection([sq1, sq2])
	_check(ugrp != null and ugrp.is_unified_formation, "T2: Line (GROUP) must activate persistent unified GroupAnchor")
	_check(sq1.is_unified_group_slots_active() and sq2.is_unified_group_slots_active(), "T2: Both SQ-1 & SQ-2 must be in unified slot mode")
	var expected_pooled: int = sq1.get_alive_ship_count() + sq2.get_alive_ship_count()
	_check(ugrp != null and ugrp._unified_ship_offsets.size() == expected_pooled, "T2: Unified GroupAnchor must pool all %d ships (got %d)" % [expected_pooled, ugrp._unified_ship_offsets.size() if ugrp != null else 0])

	await _cleanup_sector(sector)


## TEST 3: Independent Group Move vs 3 Cohesive Exceptions
func _test_3_independent_group_move_vs_cohesive_exceptions() -> void:
	print("--- Test 3: Independent Group Move vs 3 Cohesive Exceptions ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Spawn SQ-1 (6 fast Destroyers: 320 km/s) and SQ-2 (2 slow Carriers: 144 km/s)
	var specs: Array[Dictionary] = [
		{
			"name": "Fast-DD",
			"spawn_pos": Vector2(-500.0, -100.0),
			"entries": [{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 6}],
		},
		{
			"name": "Slow-CV",
			"spawn_pos": Vector2(-500.0, 220.0),
			"entries": [{"ship_data": BattleSector.CARRIER_DATA, "quantity": 2}],
		},
	]
	sector.spawn_from_setup_specs(specs)
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)

	# 1. Default Non-Unified Group Right-Click Move -> MUST move independently (fast DD outpaces slow CV!)
	var start_x1: float = sq1.global_position.x
	var start_x2: float = sq2.global_position.x
	sector.handle_right_click_order(Vector2(1800.0, 60.0), Vector2(1900.0, 60.0), false)
	_check(sector.group_anchors.is_empty(), "T3: Default non-unified Group Right-Click must NOT bind a slow cohesive GroupAnchor")

	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	await _step_physics_frames(55)
	var dx1: float = sq1.global_position.x - start_x1
	var dx2: float = sq2.global_position.x - start_x2
	_check(dx1 > dx2 * 1.35, "T3: Fast Destroyer SQ-1 must outpace slow Carrier SQ-2 independently (dx1=%.1f, dx2=%.1f)" % [dx1, dx2])

	# 2. Exception 3: Alt + Left-Drag (+ Ctrl rotation) -> MUST move cohesively via GroupAnchor
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	sector.begin_formation_drag_at(Vector2(0.0, 0.0))
	sector.update_formation_drag_at(Vector2(260.0, 80.0), false)
	sector.update_formation_drag_at(Vector2(340.0, 80.0), true) # Ctrl rotation delta
	var committed_drag: bool = sector.commit_formation_drag(false)
	_check(committed_drag and not sector.group_anchors.is_empty(), "T3: Alt+Ctrl+Left-Drag must commit cohesive GroupAnchor move")

	# 3. Exception 2: Arrow Pad Hold moves both Squadrons cohesively by equal displacement
	var p1_before: Vector2 = sq1.global_position
	var p2_before: Vector2 = sq2.global_position
	sector.begin_arrow_pad_hold(Vector2(1.0, 0.0), 0.0)
	sector.step_arrow_pad_hold(0.5)
	sector.end_arrow_pad_hold(false)
	var step1: Vector2 = sq1.global_position - p1_before
	var step2: Vector2 = sq2.global_position - p2_before
	_check(step1.length() > 8.0 and step1.distance_to(step2) < 2.0, "T3: Arrow Pad hold must move Group cohesively by equal step")

	# 4. Exception 1: Bound Group with (GROUP) formation moves cohesively on Right-Click!
	sector.handle_number_hotkey(2, true, false, false)
	CommandBus.issue_group_unified_formation_order([1, 2], CommandBus.FormationType.WEDGE)
	await _step_physics_frames(4)
	sector.handle_right_click_order(Vector2(1200.0, 100.0), Vector2(1300.0, 100.0), false)
	var active_ugrp: GroupAnchor = sector.get_active_unified_group_for_selection([sq1, sq2])
	_check(active_ugrp != null and active_ugrp._is_moving, "T3: Bound Group with (GROUP) formation must move cohesively via GroupAnchor")

	await _cleanup_sector(sector)


## TEST 4: Control Polish (R, F/Double-Tap, wings_must_detour, MAX CAP, FrigateV1, >=520px spacing, Co-op Hooks)
func _test_4_control_polish_wing_detour_and_frigate_balance() -> void:
	print("--- Test 4: Control Polish, Wing Detour, MAX CAP, FrigateV1 & Co-op Hooks ---")
	_check(InputMap.has_action("focus_selected"), "T4: InputMap must define focus_selected (F)")
	_check(InputMap.has_action("toggle_lock_facing"), "T4: InputMap must define toggle_lock_facing (R)")

	# Verify FrigateV1.tres balanced stats (440 km/s, armor 40, visual_scale 0.80, avoid 40).
	var frig: ShipData = load("res://data/custom_ships/FrigateV1.tres") as ShipData
	_check(frig != null, "T4: FrigateV1.tres must load cleanly")
	if frig != null:
		_check(is_equal_approx(frig.max_speed, 220.0) and is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(frig.max_speed), 440.0), "T4: FrigateV1 must be 220 px/s = 440 km/s")
		_check(is_equal_approx(frig.armor_rating, 40.0) and is_equal_approx(frig.visual_scale, 0.80), "T4: FrigateV1 armor=40 and visual_scale=0.80")

	# Verify ObstacleData.wings_must_detour flags.
	var obs_circle_data: ObstacleData = load("res://data/obstacle_circle.tres") as ObstacleData
	var obs_square_data: ObstacleData = load("res://data/obstacle_square.tres") as ObstacleData
	var obs_tri_data: ObstacleData = load("res://data/obstacle_triangle.tres") as ObstacleData
	_check(obs_circle_data != null and obs_circle_data.wings_must_detour, "T4: Asteroid Cluster must have wings_must_detour == true")
	_check(obs_square_data != null and obs_square_data.wings_must_detour, "T4: Debris Reef must have wings_must_detour == true")
	_check(obs_tri_data != null and not obs_tri_data.wings_must_detour, "T4: Ion Shoal must have wings_must_detour == false")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Verify Unit Profile MAX CAP readout & Co-op hooks.
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	_check(hud.profile_max_cap_label.text.contains("MAX CAP:") and hud.profile_max_cap_label.text.contains("km/s"), "T4: Unit Profile must display MAX CAP in km/s (got '%s')" % hud.profile_max_cap_label.text)
	_check(CommandBus.active_battle_id == 0 and sq1.battle_id == 0 and sq1.owner_peer_id == 1 and sq1.controller_peer_id == 1, "T4: Co-op instance hooks must default cleanly")

	# Verify R hotkey toggle_lock_facing_on_selected()
	_check(not sq1.lock_facing, "T4: SQ-1 lock_facing starts false")
	sector.toggle_lock_facing_on_selected()
	_check(sq1.lock_facing, "T4: toggle_lock_facing_on_selected() must turn lock_facing ON")
	sector.toggle_lock_facing_on_selected()
	_check(not sq1.lock_facing, "T4: second toggle must turn lock_facing OFF")

	# Verify F focus_camera_on_selection() & double-tap 1
	sector.camera_rig.focus_world_position(Vector2(2000.0, 2000.0))
	sector.handle_number_hotkey(1, false, false, false)
	sector.handle_number_hotkey(1, false, false, false) # double-tap within 350ms
	var expected_fs: Vector2 = sq1.flagship.global_position
	_check(sector.camera_rig._target_position.distance_to(expected_fs) < 2.0, "T4: Double-tap 1 must focus CameraRig on SQ-1 Flagship")

	# Verify StrikeWingUnit detours around Asteroid Cluster (ObstacleCircle at 520, 380, r=115).
	var cv_specs: Array[Dictionary] = [
		{
			"name": "CV-Detour",
			"spawn_pos": Vector2(180.0, 380.0),
			"entries": [{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1}],
		}
	]
	sector.spawn_from_setup_specs(cv_specs)
	await get_tree().process_frame
	var cv_sq: SquadronAnchor = sector.get_squadron_by_id(1)
	var wing: StrikeWingUnit = cv_sq.get_air_wings()[0]
	var obs_circle: SectorObstacle = sector.get_node_or_null("ObstacleCircle") as SectorObstacle
	_check(obs_circle != null, "T4: ObstacleCircle must exist in BattleSector")

	CommandBus.issue_wing_order([wing.get_instance_id()], StrikeWingUnit.WingOrder.INTERCEPT, Vector2(920.0, 380.0), null)
	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	var penetrated_core: bool = false
	var deflected_laterally: bool = false
	for _t: int in range(60):
		await get_tree().physics_frame
		if obs_circle != null and obs_circle.is_point_inside(wing.global_position, 0.0):
			penetrated_core = true
		if absf(wing.global_position.y - 380.0) > 60.0:
			deflected_laterally = true
	_check(not penetrated_core and deflected_laterally, "T4: StrikeWingUnit must detour cleanly around Asteroid Cluster (penetrated=%s, deflected=%s)" % [str(penetrated_core), str(deflected_laterally)])

	# Verify >= 520 px default spacing when spawning 5 Squadrons via FleetSetupPopup specs.
	var five_specs: Array[Dictionary] = []
	for k: int in range(5):
		five_specs.append({"name": "SQ-%d" % (k + 1), "entries": [{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 4}]})
	sector.spawn_from_setup_specs(five_specs)
	await get_tree().process_frame
	var min_sq_dist: float = INF
	for i: int in range(sector.squadrons.size()):
		for j: int in range(i + 1, sector.squadrons.size()):
			min_sq_dist = minf(min_sq_dist, sector.squadrons[i].global_position.distance_to(sector.squadrons[j].global_position))
	_check(min_sq_dist >= 520.0, "T4: 5 spawned Squadrons must have >= 520 px spacing (min=%.1f)" % min_sq_dist)

	await _cleanup_sector(sector)
```

---

## `scenes/sector/BattleSector.tscn`

```ini
[gd_scene format=3 uid="uid://dbn2gnvlelp4l"]

[ext_resource type="Script" uid="uid://c84wq0pyhwsna" path="res://scenes/sector/BattleSector.gd" id="1_battle_sector"]
[ext_resource type="PackedScene" path="res://scenes/sector/CameraRig.tscn" id="2_camera_rig"]
[ext_resource type="PackedScene" path="res://scenes/sector/SectorObstacle.tscn" id="4_sector_obstacle"]
[ext_resource type="PackedScene" uid="uid://tpvbqjferhq" path="res://scenes/ui/TacticalHUD.tscn" id="5_tactical_hud"]
[ext_resource type="Resource" path="res://data/obstacle_square.tres" id="9_obs_square"]
[ext_resource type="Resource" path="res://data/obstacle_triangle.tres" id="10_obs_triangle"]
[ext_resource type="Resource" path="res://data/obstacle_circle.tres" id="11_obs_circle"]
[ext_resource type="PackedScene" path="res://scenes/sector/DummyTarget.tscn" id="13_dummy_target"]
[ext_resource type="PackedScene" path="res://scenes/ui/MainMenu.tscn" id="14_main_menu"]
[ext_resource type="Script" uid="uid://w1tob4w6c4ka" path="res://data/ShipGroupEntry.gd" id="15_ship_group_entry"]
[ext_resource type="Script" uid="uid://bvm2817612shn" path="res://data/SquadronSetupConfig.gd" id="16_squadron_setup_cfg"]
[ext_resource type="PackedScene" path="res://scenes/ui/FleetSetupPopup.tscn" id="17_fleet_setup_popup"]

[sub_resource type="Resource" id="ShipGroupEntry_sq1_dd"]
script = ExtResource("15_ship_group_entry")
quantity = 12

[sub_resource type="Resource" id="SquadronSetupConfig_sq1"]
script = ExtResource("16_squadron_setup_cfg")
spawn_position = Vector2(-360, 40)
ship_groups = Array[ExtResource("15_ship_group_entry")]([SubResource("ShipGroupEntry_sq1_dd")])
roster_summary = "Total: 12 Ships (12 Destroyer)"

[sub_resource type="Resource" id="ShipGroupEntry_sq2_bb"]
script = ExtResource("15_ship_group_entry")
ship_class = 2
quantity = 1

[sub_resource type="Resource" id="ShipGroupEntry_sq2_ca"]
script = ExtResource("15_ship_group_entry")
ship_class = 1
quantity = 1

[sub_resource type="Resource" id="ShipGroupEntry_sq2_dd"]
script = ExtResource("15_ship_group_entry")
quantity = 6

[sub_resource type="Resource" id="SquadronSetupConfig_sq2"]
script = ExtResource("16_squadron_setup_cfg")
squadron_name = "SQ-2"
spawn_position = Vector2(-90, 40)
ship_groups = Array[ExtResource("15_ship_group_entry")]([SubResource("ShipGroupEntry_sq2_bb"), SubResource("ShipGroupEntry_sq2_ca"), SubResource("ShipGroupEntry_sq2_dd")])
roster_summary = "Total: 8 Ships (1 Battleship, 1 Cruiser, 6 Destroyer)"

[sub_resource type="Resource" id="ShipGroupEntry_sq3_dd"]
script = ExtResource("15_ship_group_entry")
quantity = 6

[sub_resource type="Resource" id="SquadronSetupConfig_sq3"]
script = ExtResource("16_squadron_setup_cfg")
squadron_name = "SQ-3"
spawn_position = Vector2(200, 40)
ship_groups = Array[ExtResource("15_ship_group_entry")]([SubResource("ShipGroupEntry_sq3_dd")])
roster_summary = "Total: 6 Ships (6 Destroyer)"

[node name="BattleSector" type="Node2D" unique_id=2001624285]
script = ExtResource("1_battle_sector")
squadron_configs = Array[ExtResource("16_squadron_setup_cfg")]([SubResource("SquadronSetupConfig_sq1"), SubResource("SquadronSetupConfig_sq2"), SubResource("SquadronSetupConfig_sq3")])
total_fleet_summary = "Fleet: 3 Squadrons | 26 Ships"

[node name="CameraRig" parent="." unique_id=1058850971 instance=ExtResource("2_camera_rig")]
zoom = Vector2(0.75, 0.75)

[node name="ObstacleTriangle" parent="." unique_id=1047269413 instance=ExtResource("4_sector_obstacle")]
position = Vector2(-680, -340)
shape_type = 1
obstacle_data = ExtResource("10_obs_triangle")

[node name="ObstacleSquare" parent="." unique_id=1112387093 instance=ExtResource("4_sector_obstacle")]
position = Vector2(560, -320)
obstacle_data = ExtResource("9_obs_square")

[node name="ObstacleCircle" parent="." unique_id=128643654 instance=ExtResource("4_sector_obstacle")]
position = Vector2(520, 380)
shape_type = 2
obstacle_data = ExtResource("11_obs_circle")
radius = 115.0

[node name="DummyTarget" parent="." unique_id=1615732459 instance=ExtResource("13_dummy_target")]
position = Vector2(860, 40)
patrol_enabled = true

[node name="TacticalHUD" parent="." unique_id=618986111 instance=ExtResource("5_tactical_hud")]

[node name="MainMenu" parent="." unique_id=154513869 instance=ExtResource("14_main_menu")]

[node name="FleetSetupPopup" parent="." unique_id=597901322 instance=ExtResource("17_fleet_setup_popup")]
```

---

## `scenes/sector/CameraRig.tscn`

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/sector/CameraRig.gd" id="1_camera_rig"]

[node name="CameraRig" type="Camera2D"]
script = ExtResource("1_camera_rig")
```

---

## `scenes/sector/DummyTarget.tscn`

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/sector/DummyTarget.gd" id="1_dummy_target"]

[node name="DummyTarget" type="Node2D"]
script = ExtResource("1_dummy_target")
```

---

## `scenes/sector/SectorObstacle.tscn`

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/sector/SectorObstacle.gd" id="1_obstacle"]

[node name="SectorObstacle" type="Node2D"]
script = ExtResource("1_obstacle")

[node name="ShapePolygon" type="Polygon2D" parent="."]
color = Color(0.14, 0.19, 0.27, 0.9)
```

---

## `scenes/ui/FleetSetupPopup.tscn`

```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/ui/FleetSetupPopup.gd" id="1_fleet_setup"]
[ext_resource type="Theme" path="res://assets/themes/tactical_ui_theme.tres" id="2_tactical_theme"]

[node name="FleetSetupPopup" type="CanvasLayer"]
layer = 25
script = ExtResource("1_fleet_setup")

[node name="RootControl" type="Control" parent="."]
visible = false
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0
theme = ExtResource("2_tactical_theme")

[node name="Backdrop" type="ColorRect" parent="RootControl"]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0
color = Color(0.02, 0.04, 0.07, 0.80)

[node name="CenterBox" type="CenterContainer" parent="RootControl"]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0

[node name="PopupPanel" type="PanelContainer" parent="RootControl/CenterBox"]
custom_minimum_size = Vector2(1140, 560)
layout_mode = 2
mouse_filter = 0

[node name="PopupMargin" type="MarginContainer" parent="RootControl/CenterBox/PopupPanel"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 18
theme_override_constants/margin_top = 16
theme_override_constants/margin_right = 18
theme_override_constants/margin_bottom = 16

[node name="PopupVBox" type="VBoxContainer" parent="RootControl/CenterBox/PopupPanel/PopupMargin"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 14

[node name="HeaderBar" type="HBoxContainer" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 10

[node name="TitleLabel" type="Label" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
theme_override_colors/font_color = Color(0.32, 0.94, 1, 1)
theme_override_font_sizes/font_size = 20
text = "PRE-BATTLE FLEET SETUP"

[node name="SqDecButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
custom_minimum_size = Vector2(36, 34)
layout_mode = 2
tooltip_text = "Remove a Squadron card (min 1)"
focus_mode = 0
text = "-"

[node name="SqCountLabel" type="Label" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
custom_minimum_size = Vector2(138, 34)
layout_mode = 2
mouse_filter = 0
text = "Squadrons: 1 / 10"
horizontal_alignment = 1
vertical_alignment = 1

[node name="SqIncButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
custom_minimum_size = Vector2(36, 34)
layout_mode = 2
tooltip_text = "Add a Squadron card (max 10)"
focus_mode = 0
text = "+"

[node name="HeaderSep" type="VSeparator" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
layout_mode = 2
mouse_filter = 0

[node name="LoadDefaultButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
custom_minimum_size = Vector2(156, 34)
layout_mode = 2
tooltip_text = "Load the 3 standard default test Squadrons (SQ-1: 12 DD, SQ-2: 1 BB + 1 CA + 6 DD, SQ-3: 6 DD)"
focus_mode = 0
text = "Load Default (3 SQ)"

[node name="RefreshShipsButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar"]
custom_minimum_size = Vector2(124, 34)
layout_mode = 2
tooltip_text = "Re-scan res://data/ and res://data/custom_ships/ for newly created ShipData (.tres) files"
focus_mode = 0
text = "Refresh Ships"

[node name="HeaderDivider" type="HSeparator" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
layout_mode = 2
mouse_filter = 0

[node name="HintLabel" type="Label" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
layout_mode = 2
mouse_filter = 0
theme_override_colors/font_color = Color(0.68, 0.78, 0.88, 1)
text = "Configure 1-10 temporary test Squadrons below. Choose Ship Type & Quantity per card, or click 'Load Default (3 SQ)'."

[node name="CardsScroll" type="ScrollContainer" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
custom_minimum_size = Vector2(0, 360)
layout_mode = 2
size_flags_vertical = 3
mouse_filter = 0
vertical_scroll_mode = 0

[node name="CardsRow" type="HBoxContainer" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/CardsScroll"]
layout_mode = 2
size_flags_vertical = 3
mouse_filter = 0
theme_override_constants/separation = 12

[node name="FooterDivider" type="HSeparator" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
layout_mode = 2
mouse_filter = 0

[node name="ActionBar" type="HBoxContainer" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 28
alignment = 1

[node name="ExitButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar"]
custom_minimum_size = Vector2(156, 42)
layout_mode = 2
tooltip_text = "Exit the test application immediately"
focus_mode = 0
text = "Exit"

[node name="ConfirmButton" type="Button" parent="RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar"]
custom_minimum_size = Vector2(196, 42)
layout_mode = 2
tooltip_text = "Spawn configured Squadrons and begin tactical sandbox at 1x speed"
focus_mode = 0
text = "Confirm"
```

---

## `scenes/ui/MainMenu.tscn`

```ini
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scenes/ui/MainMenu.gd" id="1_main_menu"]
[ext_resource type="Theme" path="res://assets/themes/tactical_ui_theme.tres" id="2_tactical_theme"]

[node name="MainMenu" type="CanvasLayer"]
layer = 20
script = ExtResource("1_main_menu")

[node name="RootControl" type="Control" parent="."]
visible = false
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0
theme = ExtResource("2_tactical_theme")

[node name="DimBackdrop" type="ColorRect" parent="RootControl"]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0
color = Color(0.01, 0.02, 0.05, 0.72)

[node name="CenterBox" type="CenterContainer" parent="RootControl"]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0

[node name="MenuPanel" type="PanelContainer" parent="RootControl/CenterBox"]
custom_minimum_size = Vector2(380, 0)
layout_mode = 2
mouse_filter = 0

[node name="MenuMargin" type="MarginContainer" parent="RootControl/CenterBox/MenuPanel"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 22
theme_override_constants/margin_top = 20
theme_override_constants/margin_right = 22
theme_override_constants/margin_bottom = 20

[node name="MainVBox" type="VBoxContainer" parent="RootControl/CenterBox/MenuPanel/MenuMargin"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 12

[node name="TitleLabel" type="Label" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
layout_mode = 2
mouse_filter = 0
text = "MILLENNIAL SIN: BATTLEFLEET"
horizontal_alignment = 1

[node name="SubtitleLabel" type="Label" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
layout_mode = 2
mouse_filter = 0
text = "TACTICAL MENU"
horizontal_alignment = 1

[node name="Divider" type="HSeparator" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
layout_mode = 2
mouse_filter = 0

[node name="ResumeButton" type="Button" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
custom_minimum_size = Vector2(0, 42)
layout_mode = 2
focus_mode = 0
text = "Resume"

[node name="KeybindingButton" type="Button" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
custom_minimum_size = Vector2(0, 42)
layout_mode = 2
focus_mode = 0
text = "Keybinding"

[node name="ExitButton" type="Button" parent="RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox"]
custom_minimum_size = Vector2(0, 42)
layout_mode = 2
focus_mode = 0
text = "Exit"

[node name="KeybindingVBox" type="VBoxContainer" parent="RootControl/CenterBox/MenuPanel/MenuMargin"]
visible = false
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 10

[node name="KeybindTitle" type="Label" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox"]
layout_mode = 2
mouse_filter = 0
text = "KEYBINDINGS (SESSION ONLY)"
horizontal_alignment = 1

[node name="KeybindDivider" type="HSeparator" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox"]
layout_mode = 2
mouse_filter = 0

[node name="KeybindGrid" type="GridContainer" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/h_separation = 14
theme_override_constants/v_separation = 6
columns = 2

[node name="FooterDivider" type="HSeparator" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox"]
layout_mode = 2
mouse_filter = 0

[node name="KeybindFooter" type="HBoxContainer" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 10

[node name="DefaultButton" type="Button" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter"]
custom_minimum_size = Vector2(0, 36)
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
text = "Default"

[node name="BackButton" type="Button" parent="RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter"]
custom_minimum_size = Vector2(0, 36)
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
text = "Back"
```

---

## `scenes/ui/TacticalHUD.tscn`

```ini
[gd_scene format=3 uid="uid://tpvbqjferhq"]

[ext_resource type="Script" uid="uid://dt6qpnyf0iylt" path="res://scenes/ui/TacticalHUD.gd" id="1_tactical_hud"]
[ext_resource type="Theme" path="res://assets/themes/tactical_ui_theme.tres" id="2_tactical_theme"]
[ext_resource type="Script" path="res://scenes/ui/TacticalMinimap.gd" id="3_tactical_minimap"]

[node name="TacticalHUD" type="CanvasLayer" unique_id=1623380123]
layer = 10
script = ExtResource("1_tactical_hud")

[node name="RootControl" type="Control" parent="." unique_id=1714732075]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("2_tactical_theme")

[node name="NavBarPanel" type="PanelContainer" parent="RootControl" unique_id=274913934]
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -450.0
offset_top = -194.0
offset_right = 450.0
offset_bottom = -56.0
grow_horizontal = 2
grow_vertical = 0
scale = Vector2(0.85, 0.85)

[node name="NavMargin" type="MarginContainer" parent="RootControl/NavBarPanel" unique_id=892043032]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 10
theme_override_constants/margin_top = 8
theme_override_constants/margin_right = 10
theme_override_constants/margin_bottom = 8

[node name="NavVBox" type="VBoxContainer" parent="RootControl/NavBarPanel/NavMargin" unique_id=725712514]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 8

[node name="CommandRow" type="HBoxContainer" parent="RootControl/NavBarPanel/NavMargin/NavVBox" unique_id=502227766]
custom_minimum_size = Vector2(0, 38)
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6
alignment = 1

[node name="StopButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=936705145]
custom_minimum_size = Vector2(68, 38)
layout_mode = 2
tooltip_text = "STOP: Cancel active paths and reform each Squadron around its Flagship"
focus_mode = 0
text = "STOP"

[node name="FormationButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=2146611651]
custom_minimum_size = Vector2(108, 38)
layout_mode = 2
tooltip_text = "Open Formation Sub-Menu: Line, Column, Wedge, Dispersed"
focus_mode = 0
text = "FORMATION
LINE"

[node name="IntervalButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=944139266]
custom_minimum_size = Vector2(102, 38)
layout_mode = 2
tooltip_text = "Open Interval Sub-Menu: Close, Compact, Standard, Loose, Independent"
focus_mode = 0
text = "INTERVAL
STANDARD"

[node name="CompositionButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=992118663]
custom_minimum_size = Vector2(114, 38)
layout_mode = 2
tooltip_text = "Open Composition Sub-Menu: Capital Lead, Cruiser Lead, Destroyer Screen, Balanced, Citadel, Bulwark"
focus_mode = 0
text = "COMPOSITION
BALANCED"

[node name="FlagshipButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=610363612]
custom_minimum_size = Vector2(96, 38)
layout_mode = 2
tooltip_text = "Open Flagship Position Sub-Menu: Front, Center, Rear (overrides Composition)"
focus_mode = 0
text = "FLAGSHIP
FRONT"

[node name="RanksBox" type="HBoxContainer" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=780603561]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="RankDecButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox" unique_id=1809541797]
custom_minimum_size = Vector2(30, 38)
layout_mode = 2
tooltip_text = "Decrease Formation Ranks (-)"
focus_mode = 0
text = "-"

[node name="RankLabel" type="Label" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox" unique_id=2091952905]
custom_minimum_size = Vector2(54, 38)
layout_mode = 2
mouse_filter = 0
text = "RANKS
R2"
horizontal_alignment = 1
vertical_alignment = 1

[node name="RankIncButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox" unique_id=1297545540]
custom_minimum_size = Vector2(30, 38)
layout_mode = 2
tooltip_text = "Increase Formation Ranks (+)"
focus_mode = 0
text = "+"

[node name="WaitButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=491488339]
custom_minimum_size = Vector2(84, 38)
layout_mode = 2
tooltip_text = "Toggle Wait-for-Stragglers (ON: 25% floor, Flagship never ignored)"
focus_mode = 0
text = "WAIT ON"

[node name="PassButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow" unique_id=72895386]
custom_minimum_size = Vector2(84, 38)
layout_mode = 2
tooltip_text = "Toggle Pass-Through Obstacles & Friendlies (OFF = Detour, ON = Cut Straight)"
focus_mode = 0
text = "AVOID"

[node name="AirWingsButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow"]
custom_minimum_size = Vector2(102, 38)
layout_mode = 2
tooltip_text = "Open Hybrid Air Wings Control Panel (requires 1+ Carrier in selected Squadron/Group)"
focus_mode = 0
disabled = true
text = "AIR WINGS"

[node name="TimeSep" type="VSeparator" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow"]
layout_mode = 2
mouse_filter = 0

[node name="TimeControlBox" type="HBoxContainer" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="TimePauseButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox"]
custom_minimum_size = Vector2(36, 38)
layout_mode = 2
tooltip_text = "Pause Simulation (0x) [P]"
focus_mode = 0
text = "||"

[node name="TimeNormalButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox"]
custom_minimum_size = Vector2(36, 38)
layout_mode = 2
tooltip_text = "Normal Speed (1x)"
focus_mode = 0
text = ">"

[node name="TimeFastButton" type="Button" parent="RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox"]
custom_minimum_size = Vector2(44, 38)
layout_mode = 2
tooltip_text = "Fast Speed (3x)"
focus_mode = 0
text = ">>>"

[node name="UnitCardsRow" type="HBoxContainer" parent="RootControl/NavBarPanel/NavMargin/NavVBox" unique_id=1609920580]
custom_minimum_size = Vector2(0, 74)
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6
alignment = 1

[node name="SubMenuPanel" type="PanelContainer" parent="RootControl" unique_id=745647135]
visible = false
layout_mode = 0
offset_left = 700.0
offset_top = 800.0
offset_right = 1100.0
offset_bottom = 848.0
scale = Vector2(0.85, 0.85)

[node name="SubMenuMargin" type="MarginContainer" parent="RootControl/SubMenuPanel" unique_id=1293431501]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 8
theme_override_constants/margin_top = 6
theme_override_constants/margin_right = 8
theme_override_constants/margin_bottom = 6

[node name="SubMenuRow" type="HBoxContainer" parent="RootControl/SubMenuPanel/SubMenuMargin" unique_id=1093574328]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="AirWingPanel" type="PanelContainer" parent="RootControl"]
visible = false
z_index = 5
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -450.0
offset_top = -302.0
offset_right = 450.0
offset_bottom = -204.0
grow_horizontal = 2
grow_vertical = 0
scale = Vector2(0.85, 0.85)
mouse_filter = 0

[node name="AirWingMargin" type="MarginContainer" parent="RootControl/AirWingPanel"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 10
theme_override_constants/margin_top = 8
theme_override_constants/margin_right = 10
theme_override_constants/margin_bottom = 8

[node name="AirWingHBox" type="HBoxContainer" parent="RootControl/AirWingPanel/AirWingMargin"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 8

[node name="AllWingsButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox"]
custom_minimum_size = Vector2(68, 62)
layout_mode = 2
tooltip_text = "Select ALL Fighter & Bomber Wings across the selected Squadron/Group"
focus_mode = 0
text = "ALL
WINGS"

[node name="WingCardsScroll" type="ScrollContainer" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox"]
custom_minimum_size = Vector2(440, 68)
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
vertical_scroll_mode = 0

[node name="WingCardsRow" type="HBoxContainer" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingCardsScroll"]
layout_mode = 2
size_flags_vertical = 3
mouse_filter = 0
theme_override_constants/separation = 6

[node name="WingSep" type="VSeparator" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox"]
layout_mode = 2
mouse_filter = 0

[node name="WingOrdersRow" type="HBoxContainer" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="WingCapButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow"]
custom_minimum_size = Vector2(68, 62)
layout_mode = 2
tooltip_text = "CAP: Launch & orbit parent Carrier on Combat Air Patrol"
focus_mode = 0
text = "CAP"

[node name="WingInterceptButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow"]
custom_minimum_size = Vector2(86, 62)
layout_mode = 2
tooltip_text = "INTERCEPT: Pursue target Wings/area (locks target or Right-Click map)"
focus_mode = 0
text = "INTERCEPT"

[node name="WingStrikeButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow"]
custom_minimum_size = Vector2(76, 62)
layout_mode = 2
tooltip_text = "STRIKE: High-speed attack run on target Ship/Object (locks target or Right-Click map)"
focus_mode = 0
text = "STRIKE"

[node name="WingRecallButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow"]
custom_minimum_size = Vector2(74, 62)
layout_mode = 2
tooltip_text = "RECALL: Return selected Wings to parent Carrier bay (DOCKED)"
focus_mode = 0
text = "RECALL"

[node name="WingCloseButton" type="Button" parent="RootControl/AirWingPanel/AirWingMargin/AirWingHBox/WingOrdersRow"]
custom_minimum_size = Vector2(30, 62)
layout_mode = 2
tooltip_text = "Close Air Wings Panel"
focus_mode = 0
text = "X"

[node name="ArrowPadPanel" type="PanelContainer" parent="RootControl" unique_id=741377953]
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -74.0
offset_top = -270.0
offset_right = 74.0
offset_bottom = -184.0
grow_horizontal = 2
grow_vertical = 0
scale = Vector2(0.85, 0.85)

[node name="ArrowMargin" type="MarginContainer" parent="RootControl/ArrowPadPanel" unique_id=132189111]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 6
theme_override_constants/margin_top = 6
theme_override_constants/margin_right = 6
theme_override_constants/margin_bottom = 6

[node name="ArrowGrid" type="GridContainer" parent="RootControl/ArrowPadPanel/ArrowMargin" unique_id=2091990130]
layout_mode = 2
mouse_filter = 0
theme_override_constants/h_separation = 4
theme_override_constants/v_separation = 4
columns = 3

[node name="RotPortButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=890349511]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Rotate Port (-15 deg)"
focus_mode = 0
text = "↺"

[node name="NudgeUpButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=1021834626]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Advance Forward (RCS Nudge)"
focus_mode = 0
text = "↑"

[node name="RotStbdButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=1876253047]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Rotate Starboard (+15 deg)"
focus_mode = 0
text = "↻"

[node name="NudgePortButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=1889917782]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Slide Port (Left RCS Nudge)"
focus_mode = 0
text = "←"

[node name="NudgeDownButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=2068533867]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Fallback Astern (RCS Nudge)"
focus_mode = 0
text = "↓"

[node name="NudgeStbdButton" type="Button" parent="RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid" unique_id=915087753]
custom_minimum_size = Vector2(40, 34)
layout_mode = 2
tooltip_text = "Slide Starboard (Right RCS Nudge)"
focus_mode = 0
text = "→"

[node name="SpeedPanel" type="PanelContainer" parent="RootControl" unique_id=2113859761]
layout_mode = 1
anchors_preset = 2
anchor_top = 1.0
anchor_bottom = 1.0
offset_left = 18.0
offset_top = -176.0
offset_right = 204.0
offset_bottom = -56.0
grow_vertical = 0
scale = Vector2(0.85, 0.85)

[node name="SpeedMargin" type="MarginContainer" parent="RootControl/SpeedPanel" unique_id=1353526990]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 8
theme_override_constants/margin_top = 8
theme_override_constants/margin_right = 8
theme_override_constants/margin_bottom = 8

[node name="SpeedVBox" type="VBoxContainer" parent="RootControl/SpeedPanel/SpeedMargin" unique_id=1626075134]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="SpeedRow" type="HBoxContainer" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox" unique_id=1644149582]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="SpeedDecButton" type="Button" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow" unique_id=1015972492]
custom_minimum_size = Vector2(36, 34)
layout_mode = 2
tooltip_text = "Decrease Squadron/Group Speed Limit (25% steps)"
focus_mode = 0
text = "-"

[node name="SpeedLabel" type="Label" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow" unique_id=587259225]
custom_minimum_size = Vector2(74, 34)
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "100%"
horizontal_alignment = 1
vertical_alignment = 1

[node name="SpeedIncButton" type="Button" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow" unique_id=1278084627]
custom_minimum_size = Vector2(36, 34)
layout_mode = 2
tooltip_text = "Increase Squadron/Group Speed Limit (25% steps)"
focus_mode = 0
text = "+"

[node name="LockFacingButton" type="Button" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox" unique_id=1929902036]
custom_minimum_size = Vector2(0, 34)
layout_mode = 2
tooltip_text = "Lock Facing / Reverse Movement (<= 50% speed when reversing without spinning nose)"
focus_mode = 0
text = "LOCK FACING"

[node name="LockStatusLabel" type="Label" parent="RootControl/SpeedPanel/SpeedMargin/SpeedVBox"]
visible = false
layout_mode = 2
mouse_filter = 0
text = "NO TARGET LOCKED"
horizontal_alignment = 1
vertical_alignment = 1

[node name="UnitProfilePanel" type="PanelContainer" parent="RootControl"]
layout_mode = 1
anchors_preset = 3
anchor_left = 1.0
anchor_top = 1.0
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = -260.0
offset_top = -188.0
offset_right = -18.0
offset_bottom = -56.0
grow_horizontal = 0
grow_vertical = 0
scale = Vector2(0.85, 0.85)

[node name="ProfileMargin" type="MarginContainer" parent="RootControl/UnitProfilePanel"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 10
theme_override_constants/margin_top = 8
theme_override_constants/margin_right = 10
theme_override_constants/margin_bottom = 8

[node name="ProfileVBox" type="VBoxContainer" parent="RootControl/UnitProfilePanel/ProfileMargin"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 5

[node name="ProfileHeaderLabel" type="Label" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
layout_mode = 2
mouse_filter = 0
text = "SQ-1"

[node name="ProfileDivider" type="HSeparator" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
layout_mode = 2
mouse_filter = 0

[node name="ProfileSpeedLabel" type="Label" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
layout_mode = 2
mouse_filter = 0
text = "AVG SPEED: 0.0 km/s"

[node name="ProfileMaxCapLabel" type="Label" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
layout_mode = 2
mouse_filter = 0
text = "MAX CAP: 0.0 km/s"

[node name="ProfileRosterLabel" type="Label" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
layout_mode = 2
mouse_filter = 0
text = "Destroyer: 0"

[node name="FutureCombatMetricsContainer" type="VBoxContainer" parent="RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox"]
visible = false
layout_mode = 2
mouse_filter = 0

[node name="MinimapContainer" type="PanelContainer" parent="RootControl"]
layout_mode = 1
anchors_preset = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -232.0
offset_top = 12.0
offset_right = -12.0
offset_bottom = 232.0
grow_horizontal = 0
mouse_filter = 0

[node name="TacticalMinimap" type="Control" parent="RootControl/MinimapContainer"]
layout_mode = 2
mouse_filter = 0
script = ExtResource("3_tactical_minimap")

[node name="MinimapMagnifyButton" type="Button" parent="RootControl/MinimapContainer/TacticalMinimap"]
layout_mode = 0
offset_left = 6.0
offset_top = 6.0
offset_right = 56.0
offset_bottom = 30.0
tooltip_text = "Toggle Tactical Minimap Size (1.0x / 1.5x)"
focus_mode = 0
text = "1.5x"

[node name="SandboxConfigAnchor" type="MarginContainer" parent="RootControl" unique_id=91087565]
layout_mode = 1
anchors_preset = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -564.0
offset_top = 12.0
offset_right = -246.0
offset_bottom = 520.0
grow_horizontal = 0
mouse_filter = 2

[node name="ConfigVBox" type="VBoxContainer" parent="RootControl/SandboxConfigAnchor" unique_id=2142169469]
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 6

[node name="ConfigToggleButton" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox" unique_id=748234627]
custom_minimum_size = Vector2(120, 32)
layout_mode = 2
size_flags_horizontal = 8
tooltip_text = "Toggle Sandbox Config Panel (1-10 Squadrons, Templates, Live Roster & Tuning)"
focus_mode = 0
text = "Config [v]"

[node name="ConfigPanel" type="PanelContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox" unique_id=1864644828]
visible = false
layout_mode = 2

[node name="ConfigMargin" type="MarginContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel" unique_id=290675921]
layout_mode = 2
mouse_filter = 0
theme_override_constants/margin_left = 10
theme_override_constants/margin_top = 10
theme_override_constants/margin_right = 10
theme_override_constants/margin_bottom = 10

[node name="ConfigRows" type="VBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin" unique_id=899194943]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 8

[node name="FleetSetupRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="FleetSetupPopupBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow"]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Re-open Pre-Battle Fleet Setup Popup (1-10 custom or default Squadrons)"
focus_mode = 0
text = "Fleet Setup Popup"

[node name="ResetDefaultBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow"]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Immediately reset back to the 3 Default Test Squadrons"
focus_mode = 0
text = "Reset Default (3 SQ)"

[node name="SquadronCountRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=270205506]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="SqCountLabel" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow" unique_id=1632109502]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Squadrons: 3 / 10"

[node name="AddSqButton" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow" unique_id=792898768]
custom_minimum_size = Vector2(46, 28)
layout_mode = 2
focus_mode = 0
text = "+ SQ"

[node name="RemoveSqButton" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow" unique_id=1131340627]
custom_minimum_size = Vector2(46, 28)
layout_mode = 2
focus_mode = 0
text = "- SQ"

[node name="TargetSqRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=180280664]
layout_mode = 2
mouse_filter = 0

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TargetSqRow" unique_id=1287113698]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Edit Squadron"

[node name="TargetSqOption" type="OptionButton" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TargetSqRow" unique_id=1598647078]
custom_minimum_size = Vector2(110, 28)
layout_mode = 2
focus_mode = 0

[node name="TemplateGrid" type="GridContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=445676135]
layout_mode = 2
mouse_filter = 0
theme_override_constants/h_separation = 6
theme_override_constants/v_separation = 6
columns = 2

[node name="TplDestroyerBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid" unique_id=1085039729]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Apply 8 Destroyers"
focus_mode = 0
text = "Destroyer Sq"

[node name="TplCruiserBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid" unique_id=1382201730]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Apply 4 Cruisers"
focus_mode = 0
text = "Cruiser Sq"

[node name="TplBattleshipBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid" unique_id=2117741472]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Apply 2 Battleships"
focus_mode = 0
text = "Battleship Sq"

[node name="TplMixedBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid" unique_id=1512032266]
custom_minimum_size = Vector2(0, 28)
layout_mode = 2
size_flags_horizontal = 3
tooltip_text = "Apply 1 Battleship + 2 Cruisers + 5 Destroyers"
focus_mode = 0
text = "Mixed Taskforce"

[node name="DestroyerRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=1306280913]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow" unique_id=1616454454]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Destroyers"

[node name="DdDecBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow" unique_id=713146053]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "-1"

[node name="DestroyerSpin" type="SpinBox" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow" unique_id=159300882]
custom_minimum_size = Vector2(72, 26)
layout_mode = 2
max_value = 30.0
value = 12.0

[node name="DdIncBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow" unique_id=2108722158]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "+1"

[node name="CruiserRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=1247615002]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow" unique_id=590128838]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Cruisers"

[node name="CaDecBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow" unique_id=1570683311]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "-1"

[node name="CruiserSpin" type="SpinBox" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow" unique_id=1267026780]
custom_minimum_size = Vector2(72, 26)
layout_mode = 2
max_value = 20.0

[node name="CaIncBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow" unique_id=38394317]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "+1"

[node name="BattleshipRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=726490490]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow" unique_id=57311446]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Battleships"

[node name="BbDecBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow" unique_id=488496138]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "-1"

[node name="BattleshipSpin" type="SpinBox" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow" unique_id=1322400708]
custom_minimum_size = Vector2(72, 26)
layout_mode = 2
max_value = 15.0

[node name="BbIncBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow" unique_id=116840178]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "+1"

[node name="CarrierRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows"]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 4

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Carriers"

[node name="CvDecBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow"]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "-1"

[node name="CarrierSpin" type="SpinBox" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow"]
custom_minimum_size = Vector2(72, 26)
layout_mode = 2
max_value = 6.0

[node name="CvIncBtn" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CarrierRow"]
custom_minimum_size = Vector2(28, 26)
layout_mode = 2
focus_mode = 0
text = "+1"

[node name="ApplyRosterButton" type="Button" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=1727097409]
custom_minimum_size = Vector2(0, 30)
layout_mode = 2
focus_mode = 0
text = "Apply Roster"

[node name="UnderpassScaleRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=144884131]
layout_mode = 2
mouse_filter = 0
theme_override_constants/separation = 6

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow" unique_id=931492241]
layout_mode = 2
mouse_filter = 0
text = "Underpass Scale"

[node name="UnderpassScaleSlider" type="HSlider" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow" unique_id=1829325775]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 4
focus_mode = 0
min_value = 0.3
max_value = 0.95
step = 0.05
value = 0.5

[node name="UnderpassScaleLabel" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow" unique_id=1995864272]
custom_minimum_size = Vector2(40, 0)
layout_mode = 2
mouse_filter = 0
text = "0.50x"
horizontal_alignment = 2

[node name="TimeoutRow" type="HBoxContainer" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=1701135340]
layout_mode = 2
mouse_filter = 0

[node name="Label" type="Label" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TimeoutRow" unique_id=1701665845]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 0
text = "Straggler Timeout (s)"

[node name="StragglerTimeoutSpin" type="SpinBox" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TimeoutRow" unique_id=1480232569]
custom_minimum_size = Vector2(80, 26)
layout_mode = 2
min_value = 0.5
max_value = 15.0
step = 0.5
value = 3.0

[node name="SameClassUnderpassCheck" type="CheckButton" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows" unique_id=981432227]
layout_mode = 2
focus_mode = 0
button_pressed = true
text = "Same-Class Underpass"

[node name="DummyPatrolCheck" type="CheckButton" parent="RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows"]
layout_mode = 2
focus_mode = 0
text = "Dummy Patrol"
```

---

## `scenes/units/ShipUnit.tscn`

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scenes/units/ShipUnit.gd" id="1_ship_unit"]

[node name="ShipUnit" type="Node2D"]
script = ExtResource("1_ship_unit")

[node name="HullPolygon" type="Polygon2D" parent="."]
color = Color(0.68, 0.78, 0.88, 1)
polygon = PackedVector2Array(24, 0, 14, 6, -4, 8, -18, 6, -22, 3, -20, 0, -22, -3, -18, -6, -4, -8, 14, -6)

[node name="BridgePolygon" type="Polygon2D" parent="."]
color = Color(0.32, 0.56, 0.78, 1)
polygon = PackedVector2Array(12, 0, 4, 3, -8, 3, -10, 0, -8, -3, 4, -3)

[node name="HullSprite" type="Sprite2D" parent="."]
visible = false
```

---

## `scenes/units/SquadronAnchor.tscn`

```ini
[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scenes/units/SquadronAnchor.gd" id="1_squadron_anchor"]
[ext_resource type="PackedScene" path="res://scenes/units/ShipUnit.tscn" id="2_ship_unit"]
[ext_resource type="Resource" path="res://data/destroyer.tres" id="3_destroyer_data"]

[node name="SquadronAnchor" type="Node2D"]
script = ExtResource("1_squadron_anchor")
ship_scene = ExtResource("2_ship_unit")
default_ship_data = ExtResource("3_destroyer_data")
```

---

## `scenes/units/StrikeWingUnit.tscn`

```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/units/StrikeWingUnit.gd" id="1_strike_wing"]

[node name="StrikeWingUnit" type="Node2D"]
top_level = true
z_index = 15
script = ExtResource("1_strike_wing")
```

---

## `addons/fleet_object_designer/object_designer_dock.tscn`

```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://addons/fleet_object_designer/object_designer_dock.gd" id="1_dock_script"]

[node name="Object Designer" type="Control"]
custom_minimum_size = Vector2(280, 320)
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_dock_script")

[node name="Margin" type="MarginContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/margin_left = 6
theme_override_constants/margin_top = 6
theme_override_constants/margin_right = 6
theme_override_constants/margin_bottom = 6

[node name="MainVBox" type="VBoxContainer" parent="Margin"]
layout_mode = 2
theme_override_constants/separation = 6

[node name="HeaderLabel" type="Label" parent="Margin/MainVBox"]
layout_mode = 2
text = "Fleet Object Designer"

[node name="CategoryTabs" type="TabContainer" parent="Margin/MainVBox"]
layout_mode = 2
size_flags_vertical = 3

[node name="StatusLabel" type="Label" parent="Margin/MainVBox"]
layout_mode = 2
text = "Ready. Click any item to edit in Godot's Inspector."
autowrap_mode = 3
```

---

## `addons/fleet_object_designer/plugin.cfg`

```ini
[plugin]

name="Fleet Object Designer"
description="Modular Godot Editor Dock template for creating, duplicating, editing, and resetting ShipData, ObstacleData, and future Weapons/Wings/Traits resources via Godot's native Inspector."
author="Space Fleet RTT"
version="1.0"
script="plugin.gd"
```

