# Project Alpha — contributor guardrails

These rules apply to AI agents and human contributors.

## Engine

- Target **Godot 4.8-stable** only.
- The owner runs `Godot_v4.8-stable_win64.exe` for the editor and `Godot_v4.8-stable_win64_console.exe --headless` for automated tests.
- Do not bump the engine version, renderer, or `config/features` without an explicit milestone decision.

## Folder structure

| Path | Purpose |
| --- | --- |
| `scenes/` | Godot scenes (`.tscn`). Human-owned layout. |
| `scripts/` | GDScript gameplay, resources, and helpers. |
| `data/` | Starter `.tres` resource files and other tunable data. |
| `tests/` | Automated headless test suites. |
| `docs/` | Specs and the milestone source of truth (`docs/milestones.md`). |

Keep new files in these folders. Do not invent parallel trees.

## Division of labor

**AI handles:**

- GDScript gameplay logic, state machines, and math
- Custom `Resource` classes and starter `.tres` data files
- Automated headless test suites

**Human handles:**

- Complex `.tscn` layout, lighting, and camera feel
- UI polish and Inspector content entries
- Balancing after playtest

## Coding style

- Write small, focused scripts with clear names.
- Comment *why* a choice exists, not what the next line does.
- Prefer the simplest design that meets the current milestone. No speculative frameworks.

## Scenes and signals

- Wire nodes with signals or `@export` references.
- Do not use brittle `get_node("../../...")` paths.
- Do not edit complex `.tscn` files. AI may create a brand-new, minimal starter scene when a milestone needs one.

## Inspector-editable data

Put gameplay tunables in custom `Resource` scripts:

- Use `@export_group` to organize Inspector sections.
- Use `@export_range` for numeric bounds.
- Duplicate and tweak `.tres` files in the Inspector without touching code.

Flight feel, ship class stats, upgrade modifiers, and asteroid field generation all belong in resources, not hard-coded constants.

## Saves

Version every save format from the first save implementation. Include a format version field and a documented migration path before changing the schema.

## Milestone loop

1. Branch per milestone from `main`.
2. Open a draft PR.
3. Run automated headless tests.
4. Close Godot before switching branches.
5. Playtest in Godot.
6. Fix round if needed.
7. Squash-merge to `main`.

`docs/milestones.md` is the single source of truth for scope. Implement only the current milestone.
