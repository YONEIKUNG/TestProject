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
