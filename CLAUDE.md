# fsm-task-board

FSM 状態遷移図をタスクボードとして使うインタラクティブビューア。
各ステートに DoD（受け入れ条件）を持ち、状態遷移の進捗を可視化する。

## Locale

### Landmarks
- `core/fsm.js`           — FSM データモデルの真実の源。CRUD・JSON serialize/deserialize
- `core/state.js`         — グローバル UI 状態（selectedNodeId・isDirty・fileHandle 等）。全モジュール依存
- `interaction/events.js` — ユーザー操作（ドラッグ・クリック・キー）→ state 更新の入口
- `ui/renderer.js`        — state → SVG グラフ描画パイプライン
- `ui/panel.js`           — DoD CRUD・ステータストグル・guard edge 編集 UI
- `main.js`               — モジュール配線・初期化・`window` API expose
- `engrosser.mjs`         — FSM JSON → TLA+ 清書と TLC 検査の CLI（型・ルート・refinement）。全体像は `docs/tla.md`

### Districts
- `core/`        — データモデル・UI 状態管理（DOM 非依存）
- `interaction/` — ユーザー入力・ファイル I/O（File System Access API）
- `ui/`          — state → ビジュアル変換（SVG 描画・DOM 更新）
- `styles/`      — CSS 変数・レイアウト定義

### Edges
- `File System Access API` — Chromium 系のみ対応。Firefox/Safari は TypeError（設計上の割り切り）
- `fsm-tasks.json`         — ローカルファイル境界。`.gitignore` 除外
- `DOM 固定 ID`            — `#canvas` / `#panel` / `#toolbar` 等。変更時は renderer.js・panel.js 両方を確認
- セッションメモリ          — リロードで喪失。永続化は JSON export/import に依存
- ブラウザキャッシュ        — JS/CSS 変更後は **ハードリロード**（Cmd/Ctrl+Shift+R）必須。HTML だけ反映され module が旧版のままだと inline handler が `ReferenceError` を投げる

### Components
<!-- 詳細 → logs/components/fsm-task-board/（都度生成） -->
- `FSM ビューア`       — 状態遷移図の SVG 描画・ズーム・パン（renderer.js + fsm.js）
- `タスクボード UI`    — DoD チェックリスト・ステータストグル・guard edge（panel.js）
- `ファイル I/O`       — Open / Save / Save As、JSON 検証（file-io.js + state.js）
- `未保存インジケータ` — isDirty フラグ管理・ヘッダーバッジ点滅（dirty.js）

<!-- last-verified: 2026-04-26 -->

## 制限付き実行環境での検証（確認結果）

確認日 2026-11-07。HEAD d2cded0、Linux aarch64、Python 3.13.18。
書き込めるのは作業ツリーと一時領域だけで、ネットワークは許可制。

| 検証 | 走るか | 前提 |
|---|---|---|
| `task howto` / `task query` / `scripts/query-tasks.sh <json>` | 走る | task, jq。`fsm-tasks.json` は gitignore 対象なので、無ければ別の JSON を引数に渡す |
| `mcp/` の `test_canvas_diff.py`, `test_canvas_to_md.py` | 走る（15 passed） | Python 3.12 以上, pytest。ネットワーク不要 |
| `mcp/` 全体（`test_write_tools.py` を含む） | 走る（59 passed） | 一時 venv に `uv export --frozen` の結果を入れる。pypi.org と files.pythonhosted.org の許可が要る |
| `python3 -m http.server`（`task serve`） | 走る | 127.0.0.1 への bind。8080 は未確認（18080 で確認） |
| 画面の動作 | **未確認** | 自動テストなし |

- `mcp/.venv` はホスト製で使えない。触らず、一時 venv を使う。
- 一時 venv の Python は 3.13.18 である。`pyproject.toml` に版の固定（`>=3.12`）はないが、他の版での結果は未確認なので、合格は暫定とする。
- 画面の確認はホストで頼む。`task serve` を実行し、Chromium で `http://localhost:8080` を開く。
