# se-handson-elixir：ソフトウェア評価ハンズオン（Elixir版・約20分）

バブルソートを題材に、「書く → 整形 → リント → テスト（失敗）→ 修正 → カバレッジ」の点検の流れを、
コマンドと `git diff` の before/after で一周する教材です。C 言語版と**実験項目は同じ**で、言語とツールだけを Elixir 用に置き換えています。

|目的|ツール|
|-|-|
|コンパイラ警告|`mix compile --warnings-as-errors`|
|フォーマッタ|`mix format`|
|リンタ|Credo|
|テスト|ExUnit|
|カバレッジ|`mix test --cover`（Erlang `:cover`）と `tools/covlines.exs`|

## クイックスタート

Elixir 1.15 以上（確認済み：1.18.4／OTP 25、1.20.5／OTP 27）を入れてから：

```
git clone https://github.com/<your-account>/se-handson-elixir.git ~/se-handson-elixir
bash ~/se-handson-elixir/kit/check-env.sh      # 環境の点検（Hex と Credo の取得にネットワークが必要）
```

- 手順書（台本）：[docs/handson.md](docs/handson.md)
- 自動再生（全ブランチ入りの完成版リポジトリを作る）：`bash kit/demo-auto.sh ~/se-handson-demo`
- 実行ログの実例：[sample-logs/](sample-logs/)

## 構成

```
docs/handson.md   手順書（時間配分、台本、振り返り、困ったとき、C版からの変更点）
kit/              配布物（step0〜step7 のファイル、check-env.sh、demo-auto.sh）
sample-logs/      リハーサルで得た実ログ（Elixir 1.18.4 と 1.20.5）
```

## 既知の制限

- 分岐カバレッジは出ません（Erlang `:cover` は行単位のみ）。
- Linux 上で動作確認。Mac・Windows(WSL) の実機は未確認です。
- Credo は作成環境から hex.pm に届かなかったため、GitHub のソースで代用して検証しました。初回のリハーサルでステップ3の出力を確認してください。

## ライセンス

MIT（[LICENSE](LICENSE)）。
