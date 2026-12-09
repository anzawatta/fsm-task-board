// ============================================================
// TLA+ EXPORT — engrosser の出力をダウンロード
// ============================================================

import FSM from '../core/fsm.js';
import { uiState } from '../core/state.js';
import { engross } from '../core/engrosser.js';

function download(name, text) {
  const url = URL.createObjectURL(new Blob([text], { type: 'text/plain' }));
  const a = document.createElement('a');
  a.href = url;
  a.download = name;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 0);
}

// @see EARS-013#REQ-E001
// @see EARS-013#REQ-E002
// @see EARS-013#REQ-E003
// @see EARS-013#REQ-W003
export function exportTLA() {
  let result;
  try {
    const sel = uiState.selectedNodeId;
    const initId = sel && FSM.nodes[sel] && (FSM.nodes[sel].type || 'text') !== 'group' ? sel : null;
    result = engross(JSON.parse(FSM.toJSON()), { moduleName: uiState.fileName, initId });
  } catch (e) {
    alert('TLA+ export failed: ' + e.message);
    return;
  }
  download(result.moduleName + '.tla', result.tla);
  download(result.moduleName + '.cfg', result.cfg);
  if (result.skippedEdges > 0) {
    alert(`TLA+ export: ${result.skippedEdges} edge(s) touching group nodes were skipped.`);
  }
}
