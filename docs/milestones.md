# Project Alpha — milestones

Single source of truth for scope, status, and verification.

## Project overview

Project Alpha is an arcade space-flight FPS built in **Godot 4.8-stable**.

Space flight is data-driven, inspired by No Man's Sky craft specs: ship class, installed upgrades, and other Inspector tunables determine how the craft flies. A fighter and a hauler should not feel the same, and a speed or maneuver upgrade should change the numbers the flight model actually uses.

The loop the milestones build toward: fly out, mine asteroids, decide how long to risk staying, jump to the station, sell, upgrade, repeat.

| Milestone | Adds | Status |
| --- | --- | --- |
| M1 | Cockpit flight, craft specs and upgrades, placeholder cube asteroids | In playtest |
| M2 | Deformable voxel asteroids, three mineral tiers, mining beam, cargo hold | Next |
| M3 | Fuel, hyper-drive to the Space Station, sell / refuel / shop, failure stakes | Planned |
| M4 | Alien and pirate threats, hyper-drive interdiction, basic ship combat | Planned |

## Team workflow

| Role | Responsibility |
| --- | --- |
| Game-PM | Writes specs and milestones in this file. |
| Game-Coder | Implements the current milestone on a milestone branch. |
| Game-Reviewer | Reviews the pull request against this spec and `AGENTS.md`. |
| MC | Playtests in Godot, polishes feel, and squash-merges when the milestone is ready. |

Loop: branch per milestone → draft PR → automated headless tests → close Godot before switching branches → playtest in Godot → fix round if needed → squash-merge to `main`.

---

## Milestone 1: First-Person Space Flight & Cube Asteroids

**Status:** In playtest

### Player experience

The player sits in first person inside a simple placeholder cockpit in a starfield, with a crosshair, a speed/boost readout, and two flight cues on the reticle: an orange dot for the heading the ship is still turning toward, and a green ring for the direction it is actually travelling.

Flight is No Man's Sky-inspired arcade control:

- Mouse pitch and yaw
- Throttle forward, reverse, and brake
- Roll
- Boost

The ship flies through a field of drifting, tumbling placeholder cube asteroids with basic collision.

Effective flight numbers come from the equipped craft spec, not from a single hard-coded ship.

Starter classes stay basic: a Fighter that snaps into turns, grips, and kicks when it boosts, and a Hauler that heaves into turns, slides wide, and builds speed slowly.

### Data-driven craft specs

All of the following are Inspector-editable custom `Resource` types, with starter `.tres` files under `data/`.

#### `ShipClassSpec`

Class archetype base stats:

- Max speed
- Boost speed
- Acceleration
- Brake deceleration
- Maneuverability
- Drift damping
- Mass
- Upgrade slot count
- One `FlightFeel`

#### `FlightFeel`

How a class handles, separate from the stats a shop would show. Upgrades never edit it.

- Turn and roll rates at maneuverability 1.0, turn and roll response, steering lead
- Engine response, boost acceleration, reverse speed, coast damping
- Bounce restitution
- Cockpit view: boost field of view, cockpit lag and shift

#### `ShipUpgradeModule`

Composable upgrade item with:

- Tier
- Additive and/or multiplicative stat modifiers

#### `ShipLoadout`

Combines:

- One `ShipClassSpec`
- An `Array[ShipUpgradeModule]`
- The pilot's mouse sensitivity

#### `ShipStatsCalculator`

Pure function/class that computes effective flight stats from a `ShipLoadout`. Must be headless-testable with no scene tree required.

#### Starter `.tres` assets

At least:

- Two ship classes, for example `fighter.tres` and `hauler.tres`
- Two starter upgrade modules

Class and upgrade differences must be immediately testable in the Inspector by swapping resources on a loadout.

#### `AsteroidFieldConfig`

- Asteroid scene to spawn
- Count
- Spawn radius
- Ship safe zone
- Minimum spacing (best effort in very dense fields)
- Min/max size
- Drift speed range
- Tumble speed range
- RNG seed

### Out of scope

- Weapons and shooting
- Asteroid destruction
- Enemies
- Inventory / upgrade UI
- Audio
- Save/load
- Final cockpit art or lighting polish

### Verification

**Automated headless Godot 4.8 tests.** After a fresh clone or a new `class_name`, run the import first:

```
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

They cover:

- Craft stats computation with classes and upgrades
- Flight velocity, damping, engine spool, and bounce math
- Turning: signs, turn-rate cap, settling without overshoot, full loops
- Measured Fighter vs Hauler handling, using the shipped `.tres` data
- Deterministic asteroid placement outside the ship safe zone
- The real scene: wiring, HUD updates, asteroid motion, and a collision

**Manual Godot editor QA checklist:**

- [ ] Project opens in Godot 4.8-stable with no missing-script errors
- [ ] First-person view shows the placeholder cockpit frame, crosshair, and speed/boost readout
- [ ] Mouse pitch/yaw, throttle, reverse, brake, roll, and boost all respond
- [ ] Swapping `fighter.tres` vs `hauler.tres` on the loadout changes flight feel: turn speed, slide, boost, and stopping distance
- [ ] Equipping a starter upgrade module changes the computed stats and the in-flight readout
- [ ] The ship can loop and fly upside down with no pitch limit
- [ ] Cube asteroids drift and tumble; colliding with one is noticeable and does not crash the game
- [ ] Asteroids do not spawn inside the ship safe zone
- [ ] Same asteroid seed reproduces the same field layout

---

## Milestone 2: Voxel Asteroids & Mining

**Status:** Next

- Marching-cubes deformable asteroids in pure GDScript. Carving rebuilds the affected `ArrayMesh`.
- Three basic mineral tiers, Common, Uncommon, and Rare, each a `.tres` Resource.
- A cockpit mining beam. Mined minerals are **auto-collected** straight into the cargo hold; there are no pickups to chase.

## Milestone 3: Fuel, Station & Stakes

**Status:** Planned

- Ship fuel, which limits how long a mining trip can last.
- A **hyper-drive** jump to the Space Station, available when it is safe to leave.
- Menu-style Sell, Refuel, and Shop screens at the station.
- Extraction failure: **lose the current haul and pay medical bills and ship repairs**.
- A no-softlock floor: a failed player can always afford to fly and mine again.

## Milestone 4: Threats & Interdiction

**Status:** Planned

- Alien and pirate threats while mining.
- **Mid-hyper-drive ship scan and forced interdiction**, like No Man's Sky: a jump can be scanned and the ship pulled out of it.
- Basic ship combat and defenses.

---

## Design decisions

| Decision | Reason |
| --- | --- |
| No pitch limit | Space has no horizon. The old 85 degree limit was measured against the world, so it blocked loops and caught the nose at odd angles after a roll. |
| The mouse steers a heading that the ship chases | Rotating directly by mouse pixels made every class feel the same. Chasing a heading lets turn rate and response come from the class, while aim still lands where the mouse asked. |
| Same mouse sensitivity for every ship | Sensitivity belongs to the pilot. Handling differences come from the class. |
| Stats and handling are separate Resources | Upgrades and the M3 shop deal in `ShipClassSpec` stats. `FlightFeel` is hull character that a playtester tunes. |
| `AsteroidField` spawns a scene named in its config | Voxel asteroids replace cubes by changing one Resource. |

## Where later milestones plug in

- **New asteroid body (M2):** extend `Asteroid`, override `_build_body()`, and set the scene on `AsteroidFieldConfig`. Drift, tumble, spacing, and the safe zone already work.
- **New ship stat such as cargo or fuel capacity (M2, M3):** follow the note on `ShipStatsCalculator.STAT_MINIMUMS`. Upgrades and tests then cover it.
- **New readout (M2 onward):** extend `HudPanel` and add the node under `FlightHud`.
- **Taking the controls away from the player (M3, M4):** the ship flies from a `PilotControls` value, so a menu, jump, or interdiction can supply its own.

## Open decisions

To settle before Milestone 2 starts:

- What happens when the cargo hold is full: does the beam stop, or are minerals lost?
- Does cargo weight change how the ship flies? `mass` already affects acceleration, braking, and drift.
