#!/usr/bin/env bash
# ツールがそろっているかの点検（事前に各自1回だけ実行する）
KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
ng=0
ok() { echo "OK   $1"; }
bad() { echo "NG   $1"; ng=1; }

for cmd in git erl elixir mix; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd ($(command -v "$cmd"))"; else bad "$cmd が見つかりません"; fi
done
[ "$ng" = 1 ] && { echo "→ 先に Erlang/OTP と Elixir を入れてください（README の「事前準備」）"; exit 1; }

ver=$(elixir -e 'IO.puts(System.version())' 2>/dev/null)
echo "     Elixir $ver / OTP $(erl -noshell -eval 'io:format("~s",[erlang:system_info(otp_release)]),halt().')"
case "$ver" in 1.1[5-9].*|1.[2-9][0-9].*) ok "Elixir 1.15 以上" ;; *) bad "Elixir 1.15 以上が必要です（今は $ver）" ;; esac

if elixir -e 'true = Code.ensure_loaded?(:cover)' >/dev/null 2>&1; then
  ok "カバレッジ計測（cover）"
else
  bad "カバレッジ計測（Erlang の tools/cover）が使えません"
fi

# Hex と依存パッケージ（credo）を先に用意しておく（ハンズオン中に待たないため）
mix local.hex --if-missing --force >/dev/null 2>&1 && ok "Hex" || bad "Hex の導入に失敗（ネットワークを確認）"
tmp=$(mktemp -d)
cp -r "$KIT_DIR"/bubble/step0/. "$tmp"/
if (cd "$tmp" && mix deps.get >/dev/null 2>&1 && mix deps.compile >/dev/null 2>&1); then
  ok "リンタ（credo）"
else
  bad "credo の取得・コンパイルに失敗（ネットワークを確認）"
fi
if (cd "$tmp" && mix format --check-formatted >/dev/null 2>&1); then ok "フォーマッタ（mix format）"; else bad "mix format が動きません"; fi
rm -rf "$tmp"

# git のコミット者情報（未設定だと、ハンズオンのコミットがすべて失敗する）
if [ -n "$(git config --get user.name)" ] && [ -n "$(git config --get user.email)" ]; then
  ok "git の user.name / user.email"
else
  bad "git の user.name / user.email が未設定（git config --global user.name \"名前\" と user.email を設定）"
fi

[ "$ng" = 0 ] && echo "準備完了" || { echo "上の NG を解消してください"; exit 1; }
