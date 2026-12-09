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
