---
provides:
  - REQ-U001
  - REQ-U002
  - REQ-U003
  - REQ-U004
  - REQ-U005
  - REQ-U006
  - REQ-U007
  - REQ-U008
  - REQ-W001
  - REQ-W002
  - REQ-W003
  - REQ-W004
  - REQ-S001
  - REQ-S002
  - REQ-E001
  - REQ-E002
  - REQ-E003
  - REQ-E004
  - REQ-E005
  - REQ-E006
requires:
  - EARS-006
  - EARS-013
---
# EARS-014: Routes

**Status:** Active
**Date:** 2026-12-09

ボード上に名前付きの経路（エッジ列）を保存し、TLC で「その経路が Init から到達でき、
最後までたどれるか」を確かめる要件。

---

## 不変条件

1. REQ-U001: The FSM model SHALL hold `routes` as a flat array, separate from `nodes` and `edges`
2. REQ-U002: Each route SHALL have a unique ID of the form `r{N}`
3. REQ-U003: Each serialized route SHALL include exactly `id`, `name`, `edges` (array of edge IDs in traversal order); the top-level `routes` key SHALL be omitted when there are no routes
4. REQ-U004: The route module SHALL be named `<Module>_routes`, SHALL `EXTENDS` the FSM module, and SHALL reuse its `Init` and `Next`
5. REQ-U005: The route module SHALL add a history variable `step` and SHALL allow free movement by `Next` while `step = 0` (`Wander`) and route-following moves that also satisfy `Next` (`Follow`)
6. REQ-U006: The invariant `RouteNotCompleted` SHALL be violated exactly when the selected route has been walked to its end
8. REQ-U008: For each route, the system SHALL report every discontinuity: a step whose edge does not start at the node where the previous step ended
7. REQ-U007: The route `.cfg` SHALL set `CONSTANT Route`, check `INVARIANT RouteNotCompleted`, and disable deadlock checking

## 敵対条件

1. REQ-W001: System SHALL NOT save a route whose name does not match `[A-Za-z][A-Za-z0-9_]*`
2. REQ-W002: System SHALL NOT save two routes with the same name, nor a route with no edges
3. REQ-W003: System SHALL NOT silently accept JSON whose `routes` value is present but not an array — it SHALL report a schema error and abort
4. REQ-W004: System SHALL NOT emit a route that references a missing edge or an edge touching a group node; it SHALL skip it and report it

## State-driven requirements

1. REQ-S001: While route mode is active, clicked edges SHALL be appended to the draft route and highlighted with their step numbers
2. REQ-S002: While a saved route is selected, its edges SHALL be highlighted with their step numbers

## Event-driven requirements

1. REQ-E001: When the user clicks "+ Route", the system SHALL enter route mode and leave edge mode
2. REQ-E002: When the user presses Enter in route mode, the system SHALL ask for a route name and save the draft
3. REQ-E003: When the user presses Escape in route mode, the system SHALL discard the draft; Backspace SHALL remove the last edge of the draft
4. REQ-E004: When the user deletes the selected route, the system SHALL ask for confirmation and remove only the route, not its edges
5. REQ-E005: When exporting TLA+ and at least one valid route exists, the system SHALL also download `<Module>_routes.tla`
6. REQ-E006: When a route check finishes, the system SHALL print a one-line verdict after the raw TLC output: reachable (invariant violated), not reachable (no error), or undetermined (any other outcome)
