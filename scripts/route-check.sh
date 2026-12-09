#!/usr/bin/env bash
# @see EARS-014#REQ-E006
set -u
MOD="${1:?usage: route-check.sh <module> <route>}"
ROUTE="${2:?usage: route-check.sh <module> <route>}"
CFG=".tlc/route_${ROUTE}.cfg"
LOG=".tlc/route_${ROUTE}.log"
mkdir -p .tlc
printf 'SPECIFICATION RSpec\nCONSTANT Route = "%s"\nINVARIANT RouteNotCompleted\nCHECK_DEADLOCK FALSE\n' "$ROUTE" > "$CFG"
java -XX:+UseParallelGC -cp tla2tools.jar tlc2.TLC -metadir .tlc/states -config "$CFG" "${MOD}_routes.tla" 2>&1 | tee "$LOG"
echo
if grep -q 'Invariant RouteNotCompleted is violated' "$LOG"; then
  echo "✅ ${ROUTE}: 通れる（Init から最後まで歩ける経路を TLC が見つけた。上の State 列がその経路）"
elif grep -q 'Model checking completed. No error has been found' "$LOG"; then
  echo "❌ ${ROUTE}: 通れない（どう歩いても最後までたどれない。矢印のつながりと出発点への到達を確認）"
  exit 1
else
  echo "⚠️  ${ROUTE}: 判定できない（TLC がエラーで止まった。ルート名の綴りや、${MOD}_routes.tla の有無を確認）"
  exit 2
fi
