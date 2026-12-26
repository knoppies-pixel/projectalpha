# Project Alpha — milestones

Single source of truth for scope, status, and verification.

## Project overview

Project Alpha is an arcade space-flight FPS built in **Godot 4.8-stable**.

Space flight is data-driven, inspired by No Man's Sky craft specs: ship class, installed upgrades, and other Inspector tunables determine how the craft flies. A fighter and a hauler should not feel the same, and a speed or maneuver upgrade should change the numbers the flight model actually uses.

Milestone 1 is first-person flight through a field of placeholder cube asteroids. Later milestones add combat, destruction, and the rest of the loop.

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

**Status:** Ready for implementation

### Player experience

The player sits in first person inside a simple placeholder cockpit frame in space, with a minimal crosshair and a speed/boost readout.

Flight is No Man's Sky-inspired arcade control:

- Mouse pitch and yaw
- Throttle forward, reverse, and brake
- Roll
- Boost

The ship flies through a field of drifting, tumbling placeholder cube asteroids with basic collision.

Effective flight numbers come from the equipped craft spec, not from a single hard-coded ship.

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

#### `ShipUpgradeModule`

Composable upgrade item with:

- Tier
- Additive and/or multiplicative stat modifiers

#### `ShipLoadout`

Combines:

- One `ShipClassSpec`
- An `Array[ShipUpgradeModule]`
- Control-feel tunables (mouse sensitivity, roll rate, and similar input response values)

#### `ShipStatsCalculator`

Pure function/class that computes effective flight stats from a `ShipLoadout`. Must be headless-testable with no scene tree required.

#### Starter `.tres` assets

At least:

- Two ship classes, for example `fighter.tres` and `hauler.tres`
- Two starter upgrade modules

Class and upgrade differences must be immediately testable in the Inspector by swapping resources on a loadout.

#### `AsteroidFieldConfig`

- Count
- Spawn radius
- Ship safe zone
- Min/max cube size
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

**Automated headless Godot 4.8 tests** covering:

- Craft stats computation with classes and upgrades
- Flight velocity and damping math
- Deterministic asteroid placement outside the ship safe zone

**Manual Godot editor QA checklist:**

- [ ] Project opens in Godot 4.8-stable with no missing-script errors
- [ ] First-person view shows the placeholder cockpit frame, crosshair, and speed/boost readout
- [ ] Mouse pitch/yaw, throttle, reverse, brake, roll, and boost all respond
- [ ] Swapping `fighter.tres` vs `hauler.tres` on the loadout changes flight feel
- [ ] Equipping a starter upgrade module changes the computed stats and the in-flight readout
- [ ] Cube asteroids drift and tumble; colliding with one is noticeable and does not crash the game
- [ ] Asteroids do not spawn inside the ship safe zone
- [ ] Same asteroid seed reproduces the same field layout

---

## Open decisions

_None yet. Record future milestone questions here before implementation starts._
