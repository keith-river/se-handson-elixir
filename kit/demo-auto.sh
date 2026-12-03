#!/usr/bin/env bash
# ハンズオンの全工程（ステップ0〜7）を自動で再生し、同じブランチを作る。
# 使い方: bash demo-auto.sh ~/se-handson-demo
#   LOG_DIR=<dir> を指定すると、各コマンドの出力を <dir>/<タグ>.txt に保存する。
#   DEPS_CMD='...' で依存の取得コマンドを差し替えられる（既定: mix deps.get && mix deps.compile）。
#   STEP0_HOOK=<script> で、ステップ0の直後に作業ディレクトリに対して実行するスクリプトを指定できる。
KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
export KIT_DIR
W="${1:-$HOME/se-handson-demo}"
DEPS_CMD="${DEPS_CMD:-mix deps.get && mix deps.compile}"

if [ -z "$(git config --get user.name)" ] || [ -z "$(git config --get user.email)" ]; then
  echo "git の user.name / user.email が未設定です。先に次を実行してください："
  echo '  git config --global user.name  "あなたの名前"'
  echo '  git config --global user.email "you@example.com"'
  exit 1
fi
if [ -e "$W" ]; then echo "$W は既にあります。別の場所を指定してください。"; exit 1; fi
[ -n "${LOG_DIR:-}" ] && mkdir -p "$LOG_DIR"

# run <タグ> <コマンド>：コマンドを表示して実行し、終了コードを添える
run() {
  local tag="$1" cmd="$2" out code
  out=$( { eval "$cmd"; } 2>&1 </dev/null; echo "(終了コード: $?)" )
  printf '$ %s\n%s\n\n' "$cmd" "$out"
  if [ -n "${LOG_DIR:-}" ]; then printf '$ %s\n%s\n' "$cmd" "$out" > "$LOG_DIR/$tag.txt"; fi
}
step() { printf '\n=== %s ===\n' "$1"; }
quiet() { eval "$1" >/dev/null 2>&1 </dev/null; }

step "ステップ0：作業ディレクトリと git の準備"
mkdir -p "$W" && cd "$W" || exit 1
git init -q -b main
cp -r "$KIT_DIR"/step0/. .
[ -n "${STEP0_HOOK:-}" ] && "$STEP0_HOOK" "$W"
quiet "$DEPS_CMD"
git add -A
git commit -q -m "chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加"
run s0_log "git log --oneline"

step "ステップ1：粗削り版"
git switch -q -c step1-draft
cp -r "$KIT_DIR"/step1/. .
run s1_compile "mix compile --force --warnings-as-errors"
git add -A && git commit -q -m "feat: バブルソート粗削り版"

step "ステップ2：フォーマッタ（mix format）"
git switch -q -c step2-format
quiet "mix format"
run s2_diff "git diff"
run s2_diffw "git diff -w"
git add -A && git commit -q -m "style: mix format を適用（整形のみ）"

step "ステップ3：リンタ（credo）"
git switch -q -c step3-lint
run s3_credo1 "mix credo"
cp -r "$KIT_DIR"/step3/. .
run s3_credo2 "mix credo"
run s3_diff "git diff"
git add -A && git commit -q -m "refactor: credo の指摘に対応（@moduledoc、@spec、非公開関数化）"

step "ステップ4：最初のテスト（失敗する）"
git switch -q -c step4-test
cp -r "$KIT_DIR"/step4/. .
run s4_test "mix test"
git add -A && git commit -q -m "test: 最初のテストを追加（失敗する）"

step "ステップ5：修正"
git switch -q -c step5-fix
cp -r "$KIT_DIR"/step5/. .
run s5_diff "git diff"
run s5_test "mix test"
git add -A && git commit -q -m "fix: 比較の向きを修正（降順→昇順）、リスト以外・短いリストを早期return"

step "ステップ6：カバレッジ"
git switch -q -c step6-coverage
cp -r "$KIT_DIR"/step6/tools .
run s6_cov1 "mix test --cover"
quiet "mix test --cover --export-coverage default"
run s6_lines1 "mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex"
rm -rf cover
cp -r "$KIT_DIR"/step6/test .
run s6_stat "git diff --stat"
run s6_cov2 "mix test --trace --seed 0 --cover"
quiet "mix test --cover --export-coverage default"
run s6_lines2 "mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex"
git add -A && git commit -q -m "test: 分岐を網羅するテストを追加（行カバレッジ100%）"

git switch -q main
git merge -q --ff-only step6-coverage

step "ステップ7：ランダムテストとベンチマーク"
git switch -q -c step7-random-bench
cp -r "$KIT_DIR"/step7/. .
run s7_random "mix test test/bubble_sort_random_test.exs"
run s7_bench "mix run bench/bubble_bench.exs"
git add -A && git commit -q -m "test: ランダムテストとベンチマークを追加"

git switch -q main
step "まとめ"
run s8_graph "git log --oneline --graph --all --decorate"
run s8_branch "git branch -v"
echo "完了: $W"
