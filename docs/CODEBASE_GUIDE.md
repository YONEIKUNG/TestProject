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
