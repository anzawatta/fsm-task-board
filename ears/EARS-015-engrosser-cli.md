---
provides:
  - REQ-U001
  - REQ-U002
  - REQ-W001
  - REQ-E001
  - REQ-E002
  - REQ-E003
  - REQ-E004
  - REQ-E005
requires:
  - EARS-013
  - EARS-014
---
# EARS-015: engrosser CLI

**Status:** Active
**Date:** 2026-12-09

`engrosser.mjs` 1 ファイルで、FSM JSON から TLA+ を書き出し、TLC で型検査とルート検査を一括で回す要件。

---

## 不変条件

1. REQ-U001: `engrosser.mjs` SHALL be a single file that both exports the conversion functions and runs as a CLI only when executed directly by Node
2. REQ-U002: The browser SHALL use the same conversion functions via `core/engrosser.js`, which only re-exports from `engrosser.mjs`

## 敵対条件

1. REQ-W001: The CLI SHALL NOT leave TLC trace-exploration files (`*_TTrace_*`) in the output directory

## Event-driven requirements

1. REQ-E001: When run as `node engrosser.mjs <file.json>`, the CLI SHALL write `<Module>.tla`, `<Module>.cfg`, and, if routes exist, `<Module>_routes.tla` into the output directory (default `./tla`)
2. REQ-E002: When checking is enabled, the CLI SHALL run TLC on the main spec and print `TypeOK` success with the number of distinct states, or the first TLC error
3. REQ-E003: When checking is enabled, the CLI SHALL check every route (or only those given by `--route`) and print one line per route: reachable with the witness state sequence, not reachable, or undetermined
4. REQ-E004: The CLI SHALL exit with 0 when everything passes, 1 when any check fails or any route is not reachable, and 2 on usage or environment errors (e.g. missing `tla2tools.jar`)
5. REQ-E005: When a route has discontinuities, the CLI SHALL report the step number, edge ID, the node reached so far, and the node the edge starts from, and SHALL NOT run TLC for that route; when a continuous route is not reachable, it SHALL name the route's start node
