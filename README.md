# se-handson-elixir：ソフトウェア評価ハンズオン（Elixir・約20分）

「書く → 整形 → リント → テスト（失敗）→ 修正 → カバレッジ」の点検の流れを、
コマンドと `git diff` の before/after で一周する教材です。題材を2つ用意しています。

|題材|手順書|特徴|
|-|-|-|
|バブルソート|[docs/handson-bubble.md](docs/handson-bubble.md)|C 言語版と実験項目が同じ。カバレッジ 75% → 100%|
|ヒープソート|[docs/handson-heap.md](docs/handson-heap.md)|同じ実験項目。コードが難しいため、ツールの結果を手がかりに点検する練習になる。カバレッジ 95.45% → 100%（規約は100%）|

|目的|ツール|
|-|-|
|コンパイラ警告|`mix compile --warnings-as-errors`|
|フォーマッタ|`mix format`|
|リンタ|Credo|
|テスト|ExUnit|
|カバレッジ|`mix test --cover`（Erlang `:cover`）と `tools/covlines.exs`|

## クイックスタート

Elixir 1.15 以上（確認済み：Linux 1.18.4／OTP 25 と 1.20.5／OTP 27、Debian 12 1.18.6／OTP 27、macOS 1.20.5／OTP 29、WSL 1.19.7／OTP 28。ヒープソート版は Linux のみ）を入れてから：

```
git clone https://github.com/keith-river/se-handson-elixir.git ~/se-handson-elixir
bash ~/se-handson-elixir/kit/check-env.sh      # 環境の点検（Hex と Credo の取得にネットワークが必要）
```

- 自動再生（全ブランチ入りの完成版リポジトリを作る）：
  `bash kit/demo-auto.sh bubble ~/se-handson-demo` または `bash kit/demo-auto.sh heap ~/se-handson-demo`
- 実行ログの実例：[sample-logs/](sample-logs/)

## 構成

```
docs/             手順書（バブルソート版、ヒープソート版）と、C 言語との対応表（c-vs-elixir.md）
kit/bubble/       バブルソート版の配布物（step0〜step7）
kit/heap/         ヒープソート版の配布物（step0〜step7）
kit/check-env.sh  環境の点検
kit/demo-auto.sh  全工程の自動再生（題材を指定）
sample-logs/      リハーサルで得た実ログ（題材別、Elixir 1.18.4 と 1.20.5）
```

## 既知の制限

- 分岐カバレッジは出ません（Erlang `:cover` は行単位のみ）。
- ヒープソート版は、Debian 12、macOS、WSL では未確認です（バブルソート版は確認済み）。

## ライセンス

MIT（[LICENSE](LICENSE)）。
