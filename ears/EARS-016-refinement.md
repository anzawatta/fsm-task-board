---
provides:
  - REQ-U001
  - REQ-U002
  - REQ-U003
  - REQ-U004
  - REQ-W001
  - REQ-W002
  - REQ-E001
  - REQ-E002
requires:
  - EARS-010
  - EARS-013
  - EARS-015
---
# EARS-016: refinement 検査（group = 抽象状態）

**Status:** Active
**Date:** 2026-12-09

group を抽象状態、`parentId` を refinement mapping とみなし、「子ノード間の遷移（実装）」が「group 間の矢印（抽象仕様）」で説明できるかを TLC で検査する要件。

- 実装 = 既存の `<Module>.tla`（EARS-013）
- 抽象 = group ノードと group 間エッジだけから作る `<Module>_abs.tla`
- 検査 = `<Module>_refine.tla` で `Spec => Abs!ASpec`

同じ group の中で閉じた遷移は、写像を通すと抽象状態が変わらないので、抽象側では stuttering として扱われる。

---

## 不変条件

1. REQ-U001: The refinement mapping SHALL be derived only from each text node's `parentId`: a text node maps to the group it directly belongs to
2. REQ-U002: The abstract spec SHALL consist of the group nodes as states and the edges whose both ends are group nodes as its next-state relation, and SHALL permit stuttering (`[][ANext]_astate`)
3. REQ-U003: The abstract initial states SHALL be the groups that the implementation's initial states map to
4. REQ-U004: The refinement check SHALL be generated without changing the content of `<Module>.tla` and `<Module>.cfg` (EARS-013 output stays as is)

## 敵対条件

1. REQ-W001: If any text node does not belong to a group, the CLI SHALL skip the refinement check and report the node IDs, rather than guessing a mapping for them
2. REQ-W002: If there are groups with children but no edge between groups, the CLI SHALL skip the refinement check and report that the abstract spec is missing

## Event-driven requirements

1. REQ-E001: When the input has at least one text node inside a group, the CLI SHALL additionally write `<Module>_abs.tla`, `<Module>_refine.tla`, and `<Module>_refine.cfg` (`SPECIFICATION Spec`, `PROPERTY Refines`, `CHECK_DEADLOCK FALSE`)
2. REQ-E002: When checking is enabled, the CLI SHALL run TLC on `<Module>_refine` and print one line: refines, violated with the counterexample state sequence, or undetermined; a violation SHALL count as a failure for the exit code (EARS-015 REQ-E004)

## 既知の限界（未対応）

- 入れ子の group は直接の親にだけ写す。多段 refinement（A ⇒ B ⇒ C）はしない
- `core/engrosser.js` は `engrossRefinement` を再エクスポートしておらず、ブラウザからは使えない（EARS-015 REQ-U002 との差分）
- 変数が1つ（`state`）の FSM だけが対象。直積状態や履歴変数を要る写像は扱わない
