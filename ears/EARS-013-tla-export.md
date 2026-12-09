---
provides:
  - REQ-U001
  - REQ-U002
  - REQ-U003
  - REQ-U004
  - REQ-U005
  - REQ-W001
  - REQ-W002
  - REQ-W003
  - REQ-E001
  - REQ-E002
  - REQ-E003
requires:
  - EARS-006
  - EARS-010
---
# EARS-013: TLA+ Export (engrosser)

**Status:** Active
**Date:** 2026-12-09

FSM グラフを TLA+ 仕様（`.tla`）と TLC 設定（`.cfg`）に清書する要件。
状態は単一変数 `state` の値、エッジは `Next` の選言肢に対応させる。

---

## 不変条件

1. REQ-U001: The generated spec SHALL declare exactly one variable `state` whose domain `States` equals the set of non-group node IDs
2. REQ-U002: Each edge between non-group nodes SHALL produce exactly one disjunct `state = "<from>" /\ state' = "<to>"` in `Next`
3. REQ-U003: Nodes with no outgoing edge SHALL form the set `Terminal`, and `Spec` SHALL allow stuttering in `Terminal` via `Done`, so that intended end states are not reported as deadlock
4. REQ-U004: The module name SHALL be derived from the file name as a valid TLA+ identifier, and the `.tla` and `.cfg` file names SHALL equal it
5. REQ-U005: The `.cfg` SHALL specify `SPECIFICATION Spec` and `INVARIANT TypeOK`

## 敵対条件

1. REQ-W001: System SHALL NOT emit node names or edge labels as TLA+ values; values SHALL be node IDs, and non-ASCII text SHALL appear only inside block comments
2. REQ-W002: System SHALL NOT export a spec when there are no non-group nodes — it SHALL report an error
3. REQ-W003: System SHALL NOT change FSM data or `isDirty` during export

## Event-driven requirements

1. REQ-E001: When the user clicks the "TLA+" toolbar button, the system SHALL download `<Module>.tla` and `<Module>.cfg`
2. REQ-E002: When a non-group node is selected at export time, `Init` SHALL be that node; otherwise `Init` SHALL be the set of nodes with no incoming edge, or the first node if every node has an incoming edge
3. REQ-E003: When edges touching group nodes are skipped, the system SHALL tell the user how many were skipped
