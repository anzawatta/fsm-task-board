# TLA+ 連携（engrosser）— 次の作業者向けガイド

ブランチ `feat-engrosser` で追加した、ボードの FSM を TLA+ に清書して TLC で検査する仕組みのまとめ。
要件の正は `ears/EARS-013`〜`016`。このファイルは全体像と、触るときの勘所を書く。

---

## 1. 一言で

**ボードに描いた図 = TLA+ 仕様**。`engrosser.mjs` が JSON から `.tla` / `.cfg` を生成し、TLC（`tla2tools.jar`）で3種類の検査を回す。

| 検査 | ボード上の表現 | 生成モジュール | 問い | EARS |
|---|---|---|---|---|
| 型検査 | ノードとエッジ | `<M>.tla` | 図は閉じているか、全状態に届くか | 013 |
| ルート検査 | Route（エッジ列） | `<M>_routes.tla` | この経路は Init から通れるか | 014 |
| refinement 検査 | group と group 間エッジ | `<M>_abs.tla` / `<M>_refine.tla` | 子の動きは group 間の矢印で説明できるか | 016 |

CLI の振る舞い（終了コード、出力の1行表示など）は EARS-015。

---

## 2. 使い方

```bash
node engrosser.mjs <fsm.json>            # tla/ に書き出して TLC まで実行
task check -- <fsm.json>                 # 同じ（Taskfile）
node engrosser.mjs <fsm.json> --no-check # 書き出しのみ
node engrosser.mjs <fsm.json> --route NAME --verbose
node engrosser.mjs <fsm.json> --init s3  # Init にするノードを指定
```

- 前提: Node, Java, リポジトリ直下の `tla2tools.jar`（`--jar` または `$TLA2TOOLS` で変更可）
- 終了コード: 0 = 全部OK / 1 = どれか失敗 / 2 = 使い方・環境のエラー
- ブラウザ: ツールバーの **TLA+** ボタンで `.tla` / `.cfg` をダウンロードできる（選択中のノードが Init になる）。**TLC はブラウザでは回らない**

### サンプル

- `examples/traffic-refinement.json` — 信号機の2層版（refinement のデモ）。`toYellow`（g2→g3）を消すと ❌ になる
- `cve-lifecycle.json` — CVE/NVD のライフサイクル（ルート検査の題材）

---

## 3. ファイル配置

| ファイル | 役割 |
|---|---|
| `engrosser.mjs` | **変換の本体＋CLI（1ファイル）**。DOM 非依存。直接実行時だけ CLI が動く |
| `core/engrosser.js` | ブラウザ向けの再エクスポートだけ（EARS-015 REQ-U002） |
| `interaction/tla-export.js` | TLA+ ボタン → ダウンロード |
| `interaction/events.js`（Routes 節）, `core/state.js` | Route の記録 UI（`routeMode` / `routeDraft` / `activeRouteId`） |
| `core/fsm.js` | `routes` の保持・serialize・検証 |
| `ui/renderer.js` | ルートのハイライト（歩数表示） |
| `tla/`（gitignore） | CLI の既定出力先 |

`.gitignore` で `*.tla` `*.cfg` `*_TTrace_*` `tla/` `tla2tools.jar` を除外している。**`.tla` は生成物でコミットしない**。直下に散らばっている `*_TTrace_*` や `CveLive*.tla` は、手で TLC を回していた頃の残骸。

---

## 4. 変換の規則（触る前に知っておくこと）

### 4.1 本体（`engross`）

- 変数は `state` ひとつ。状態値はノード名（識別子として有効なら）、ダメならノード ID（`assignValues`）
- エッジのラベルが識別子なら同名のアクションにまとめる。そうでなければ `Next` にインラインで書く（`actionName`）
- Init は入次数 0 のノード（無ければ先頭）。`--init` で上書きできる
- 終端（出次数 0）は `Done == state \in Terminal /\ UNCHANGED state`。デッドロック扱いにしない
- **group ノードとそれに触れるエッジは本体から除外**する。`(group edges skipped: N)` はその件数。refinement 側ではこのエッジを抽象仕様として使うので、表示の文言は紛らわしい（未解決）

### 4.2 ルート（`engrossRoutes`）

- **witness 方式**: 不変条件 `RouteNotCompleted == step < Len(Path)` を TLC に「わざと破らせ」、反例トレース = 実際に通れる経路として読む
  - violated → ✅ 通れる（トレースを表示）
  - No error → ❌ 通れない
- `step` は**履歴変数**。`Wander`（step=0 の間は `Next` で自由に動く）で出発点まで行き、`Follow` で経路をなぞる
- エッジ列がつながっていない場合は TLC を回す前に静的に検出し、何歩目かを報告する（REQ-U008 / EARS-015 REQ-E005）

### 4.3 refinement（`engrossRefinement`）

- 写像は `parentId` そのもの: `absState == CASE state = "子" -> "親group" [] ...`
- 抽象仕様 = group を状態、group 間エッジを `ANext` とし、`[][ANext]_astate` で stuttering を許す
- `<M>_refine.tla` は `EXTENDS <M>` して `Abs == INSTANCE <M>_abs WITH astate <- absState`、`PROPERTY Refines`（= `Abs!ASpec`）を検査する
- **同じ group の中の遷移は absState が変わらない = 抽象側から見れば stuttering**。これが仕組みの肝
- 抽象側の Init は「実装の Init が写る先」
- スキップする条件: group に入っていない状態がある / group 間エッジがない（推測で写像を作らない）

---

## 5. 既知の限界・TODO

- [ ] `core/engrosser.js` が `engrossRefinement` を再エクスポートしていない（EARS-015 REQ-U002 とずれている）。ブラウザ側に refinement が無い
- [ ] 入れ子の group は直接の親にしか写さない（多段 refinement なし）
- [ ] 単一変数 FSM のみ。直積状態や、履歴変数・予言変数が要る写像は扱わない
- [ ] `(group edges skipped)` の文言
- [ ] 自動テストなし。動作確認は CLI の実行結果（✅/❌）とボードの目視で行った
- [ ] ボードは group 間エッジを描けるが、ファイルを外部で書き換えた後に古い画面から Save すると上書きされる（実際に起きた）。JSON を直接編集したら、ボードで開き直してから触ること

---

## 6. 背景

- 名前の由来: engrosser = 清書人。図（下書き）を TLA+（正式な文書）に清書する
- 想定している用途: Claude Code のタスク管理用の図を、そのまま設計の検査器にすること
- 学習の流れ（TLA+ 講座）: 第1回 = 状態と遷移・TLC・公平性・witness、第2回 = stuttering と refinement（このブランチの EARS-016）、第3回（予定） = 写像に履歴変数・予言変数が要る場合
