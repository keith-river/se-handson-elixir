# ソフトウェア評価 ガイダンス：簡易ハンズオン（Elixir版・約20分）

予備実験（0週目）の流れを、バブルソートを題材に、**手を動かして一周**する。ゴールは次の2つである。

- 「書く → 整形 → リント → テスト → 修正 → カバレッジ」という点検の流れを、実際のコマンドと出力で体験する。
- 作業の区切りごとに `git commit` して、ツールが変えた部分を **`git diff` の before/after** で確認する癖をつける。

実験の項目と流れは C 言語版と同じで、**言語を Elixir に、ツールを Elixir 用に置き換えた**だけである。git の使い方も同じで、使うのは `init`、`switch -c`、`add`、`commit`、`diff`、`log` だけ。**ステップごとにブランチを切って**、各段階の成果物をリポジトリに残す。

## 1. 全体の流れと時間配分

|時間|ステップ|やること|ブランチ|
|-|-|-|-|
|1.5分|0|作業ディレクトリを作り、`git init`、依存（Credo）を取得|`main`|
|2分|1|粗削り版を置いてコンパイル、コミット|`step1-draft`|
|2.5分|2|`mix format` → `git diff` で before/after|`step2-format`|
|3.5分|3|`mix credo` の指摘を読み、直すものを決めて反映|`step3-lint`|
|2.5分|4|最初のテストを実行 → **失敗する**|`step4-test`|
|2分|5|原因を直す → `git diff` → テストが通る|`step5-fix`|
|4分|6|`mix test --cover`：通っても **75%** → テストを足して100%|`step6-coverage`|
|2分|まとめ|ブランチ一覧と、今日の学びの確認|`main`|
|（予備）|7|ランダムテストとベンチマーク（時間があれば／各自で）|`step7-random-bench`|

合計20分。各ステップの最後にコミットし、次のステップの最初に `git switch -c` で新しいブランチを切る。**つまずいたら、そのステップのブランチ名を `git switch` すれば、正解の状態に戻れる**（「5. 困ったとき」を参照）。

ステップごとの「口頭補足（C言語の場合）」の囲みは、実演で C 言語との対応を話すためのものである。一覧は [c-vs-elixir.md](c-vs-elixir.md) にまとめてある。

### C 言語版とのツール対応

|目的|C 言語版|Elixir 版|
|-|-|-|
|コンパイラの警告|`gcc -Wall -Wextra`|`mix compile --force --warnings-as-errors`|
|フォーマッタ|`clang-format`|`mix format`（`.formatter.exs`）|
|リンタ|`clang-tidy -checks='*'`|`mix credo`（`.credo.exs`、`strict: true`、オプトインのチェックも全部有効）|
|テスト|`assert` を使った自作 `main`|ExUnit（`mix test`）|
|カバレッジ|`gcov`／`lcov`（行・分岐）|`mix test --cover`（Erlang の `:cover`。**行のみ**）と、行ごとの回数を出す `tools/covlines.exs`|
|ランダムテスト|`qsort` と比較|`Enum.sort/1` と比較|
|ベンチマーク|`clock_gettime`|`:timer.tc`|

## 2. 事前準備（配布物と環境）

このリポジトリの `kit/` が配布物である（バブルソート版は `kit/bubble/`）。

|ファイル|内容|
|-|-|
|`kit/bubble/step0/`、`step1/`、`step3/`〜`step7/`|各ステップで使うファイル（`cp -r` で作業ディレクトリに重ねる。ステップ2は `mix format` を実行するだけなので、ファイルはない）|
|`kit/check-env.sh`|ツールがそろっているかの点検|
|`kit/demo-auto.sh`|ハンズオン全工程を自動再生（リハーサル・非常用）。`bash kit/demo-auto.sh bubble <出力先>`|
|`sample-logs/bubble/`|リハーサルで得た実行ログ（この資料に載せたものと同じ）|

### Erlang/OTP と Elixir を入れる

**Elixir 1.15 以上**が必要である（動作確認は 1.18.4／OTP 25 と 1.20.5／OTP 27）。

- Mac：`brew install elixir`（Erlang も一緒に入る）。
- Linux／WSL：ディストリビューション標準のパッケージは古いことが多い。公式の [Install 手順](https://elixir-lang.org/install.html) か、バージョン管理ツール（`mise`、`asdf`）で入れる。
- Windows：WSL（Ubuntu）の中で上の手順に従うのを勧める。

### 事前に各自で1回だけ

```
git clone https://github.com/keith-river/se-handson-elixir.git ~/se-handson-elixir
bash ~/se-handson-elixir/kit/check-env.sh
git config --global user.name  "あなたの名前"
git config --global user.email "you@example.com"
```

`check-env.sh` は Hex（パッケージマネージャ）の導入と、Credo の取得・コンパイルまで試す。**ネットワークが必要**なので、会場で初めて実行せず、事前に済ませる。git の `user.name`／`user.email` が設定されているかも点検する（未設定だと、コミットがすべて失敗する）。最後に `準備完了` と出れば完了である。

**ロケール**：`warning: the VM is running with native name encoding of latin1` と出たら、ターミナルのロケールが UTF-8 でない。`export LANG=C.UTF-8`（Mac は `en_US.UTF-8`）を設定する。日本語のテスト名が文字化けする原因にもなる。

## 3. 台本

以降のコマンドは、すべて作業ディレクトリ `~/se-handson` で行う。出力は、リハーサル（Elixir 1.18.4／OTP 25、色なし）で実際に出たものである。バージョンが違うと文言が少し変わる（「6. 変えた点」を参照）。

### ステップ0（1.5分）作業ディレクトリと git の準備

話すこと：作業場所を固定する。ここにだけファイルを置き、変更の履歴を git に残す。ビルドで自動的にできる `_build/` や `deps/` は `.gitignore` に書いて、履歴に入れない。

> **口頭補足（C言語の場合）**：「ここは、作業場所と変更の履歴（git）を整える場面です。C 言語でも Elixir でも、変更を履歴に残し、前後の差分を根拠に品質を点検できる状態にすることは、客観的な指摘を得る前提として同じです。」
> 
> 補足：C 版は `.clang-format` と `.gitignore` を置きましたが、Elixir 版は標準のビルド・依存管理ツール（`mix`）があるため、プロジェクト定義（`mix.exs`）と、フォーマッタ・リンタの設定ファイルを置きます。評価観点の違いはありません。

```
export KIT_DIR=~/se-handson-elixir/kit/bubble
mkdir ~/se-handson && cd ~/se-handson
git init -b main
cp -r $KIT_DIR/step0/. .
mix deps.get
git add -A
git commit -m "chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加"
git log --oneline
```

```
$ git log --oneline
8b6effb chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加
(終了コード: 0)
```

`mix.exs`（プロジェクト定義。依存は Credo だけ）、`.formatter.exs`（チームの規約：1行80桁）、`.credo.exs`（リンタの設定）、`.gitignore` が入る。`mix deps.get` が作る `mix.lock` も一緒にコミットされる。

### ステップ1（2分）粗削り版を書く

話すこと：最初のコードは、動くかどうかも分からない「粗削り」でよい。まずコンパイラの警告を見て、コミットする。

> **口頭補足（C言語の場合）**：「ここはコンパイラの警告を使う場面で、言語の違いはあっても、ソフトウェア品質の特に“機械的に分かる基本的な誤り（未使用・未定義・型や構文の不整合）”を、ツールで分析し、客観的な指摘を得ることは本質的に同じです。C 言語では `gcc -Wall -Wextra` を使います。」
> 
> 補足：指摘の中身は言語で違います。C は、未初期化の変数、符号付き・符号なしの比較、暗黙の型変換といった、言語の危険な部分を警告します。Elixir は動的型付けなので、型の不整合の多くは実行するまで分かりません（近年の Elixir は一部の型の矛盾をコンパイル時に警告しますが、C のような網羅的な型検査ではありません）。また、`--warnings-as-errors` は警告を失敗扱いにする指定で、gcc の `-Werror` に相当します（C 版では使っていません）。
> 
> どちらも「警告が出ない＝正しい」ではない点が重要です。比較の向きの誤りは、どちらでも見つかりません。

```
git switch -c step1-draft
cp -r $KIT_DIR/step1/. .
cat lib/bubble_sort.ex          # bat lib/bubble_sort.ex でもよい
mix compile --force --warnings-as-errors
git add -A
git commit -m "feat: バブルソート粗削り版"
```

```
$ mix compile --force --warnings-as-errors
Compiling 1 file (.ex)
Generated se_handson app
(終了コード: 0)
```

**警告は出ない。つまり、コンパイラを通ったことは正しさを保証しない**（後のステップで効いてくる）。`--warnings-as-errors` は、警告が1件でもあれば失敗にする指定である。

### ステップ2（2.5分）フォーマッタ：mix format

話すこと：見た目の整形は機械に任せる。**整形しただけで挙動は変わらない**ことを、差分で確かめる。

> **口頭補足（C言語の場合）**：「ここはフォーマッタを使う場面で、言語の違いはあっても、ソフトウェア品質の特に“書式の一貫性（読みやすさ、レビューのしやすさ）”を、ツールで機械的に整え、差分で客観的に確かめることは本質的に同じです。C 言語では `clang-format` を使います。」
> 
> 補足：評価観点は同じですが、「規約を決める手間」が違います。`clang-format` はインデント幅や波括弧の位置など設定項目が多く、チームで規約を決める必要があります。`mix format` は Elixir 公式の整形で、設定はほぼ行の長さだけ（インデントは2スペース固定）なので、規約をめぐる議論がほとんど要りません。
> 
> どちらも、整形だけで挙動が変わらないことを `git diff`（`-w` で空白を無視）で確かめます。

```
git switch -c step2-format
mix format
git diff
```

```
$ git diff
diff --git a/lib/bubble_sort.ex b/lib/bubble_sort.ex
index 9f7ddce..b03ef89 100644
--- a/lib/bubble_sort.ex
+++ b/lib/bubble_sort.ex
@@ -1,21 +1,23 @@
 defmodule BubbleSort do
-def sort(list) do
-loop(list, length(list))
-end
+  def sort(list) do
+    loop(list, length(list))
+  end
 
-def loop(list, count) do
-if count == 0 do
-list
-else
-  loop(pass(list), count - 1)
-end
-end
+  def loop(list, count) do
+    if count == 0 do
+      list
+    else
+      loop(pass(list), count - 1)
+    end
+  end
 
-def pass([a, b | rest]) when a < b do
-[b | pass([a | rest])]
-end
-def pass([a, b | rest]) do
-        [a | pass([b | rest])]
-end
-def pass(other), do: other
+  def pass([a, b | rest]) when a < b do
+    [b | pass([a | rest])]
+  end
+
+  def pass([a, b | rest]) do
+    [a | pass([b | rest])]
+  end
+
+  def pass(other), do: other
 end
(終了コード: 0)
```

粗削り版はインデントがそろっていないので、ほぼ全行が変わったように見える。空白を無視する `-w` を付けると、実質の変更は空行の挿入だけだと分かる。

```
git diff -w
```

```
$ git diff -w
diff --git a/lib/bubble_sort.ex b/lib/bubble_sort.ex
index 9f7ddce..b03ef89 100644
--- a/lib/bubble_sort.ex
+++ b/lib/bubble_sort.ex
@@ -14,8 +14,10 @@ end
   def pass([a, b | rest]) when a < b do
     [b | pass([a | rest])]
   end
+
   def pass([a, b | rest]) do
     [a | pass([b | rest])]
   end
+
   def pass(other), do: other
 end
(終了コード: 0)
```

```
git add -A
git commit -m "style: mix format を適用（整形のみ）"
```

### ステップ3（3.5分）リンタ：Credo

話すこと：このリポジトリの Credo は、オプトインのチェックも含めて**ほぼ全部のチェックを有効**にしてある（C 版の `-checks='*'` に相当）。目的に合わない指摘も出るので、**1件ずつ「直す・直さない」を決めて、理由を残す**ことが大事である。

> **口頭補足（C言語の場合）**：「ここはリンタを使う場面で、言語の違いはあっても、ソフトウェア品質の特に“保守性・可読性・不具合の兆候（コードの臭い）”を、静的解析のツールで分析し、客観的な指摘を得ることは本質的に同じです。C 言語では `clang-tidy` を使います。」
> 
> 補足：指摘の性質が違います。`clang-tidy` は、命名、未初期化の変数、ポインタやメモリの扱いなど、C 特有の安全性に関わる指摘が中心です（今回の出力には出ていませんが、バッファや整数のオーバーフローを調べるチェックもあります）。Elixir は VM がメモリを管理するため、その種の問題は起きず、Credo の指摘は、文書化（`@moduledoc`）、型仕様（`@spec`）、パイプの使い方、`if/else` と `cond` の選択といった、可読性・設計・慣用句が中心になります。
> 
> 共通するのは、全チェックを有効にすると目的に合わない指摘も出ることです。C 版では `altera-unroll-loops`（FPGA 向け）、Elixir 版では `cond` の勧めが、その例です。1件ずつ「直す・見送る」を決めて、理由を残す作業は、どちらでも同じです。

```
git switch -c step3-lint
mix credo
```

```
$ mix credo
Checking 2 source files ...

  Code Readability                                                              
┃ 
┃ [R] → Functions should have a @spec type specification.
┃       lib/bubble_sort.ex:22:7 #(BubbleSort.pass)
┃ [R] → Functions should have a @spec type specification.
┃       lib/bubble_sort.ex:18:7 #(BubbleSort.pass)
┃ [R] → Functions should have a @spec type specification.
┃       lib/bubble_sort.ex:14:7 #(BubbleSort.pass)
┃ [R] → Functions should have a @spec type specification.
┃       lib/bubble_sort.ex:6:7 #(BubbleSort.loop)
┃ [R] → Functions should have a @spec type specification.
┃       lib/bubble_sort.ex:2:7 #(BubbleSort.sort)
┃ [R] → Modules should have a @moduledoc tag.
┃       lib/bubble_sort.ex:1:11 #(BubbleSort)

  Refactoring opportunities                                                     
┃ 
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/bubble_sort.ex:7:5 #(BubbleSort.loop)

Please report incorrect results: https://github.com/rrrene/credo/issues

Analysis took 0.08 seconds (0.03s to load, 0.05s running 104 checks on 2 files)
6 mods/funs, found 1 refactoring opportunity, 6 code readability issues.

Use `mix credo explain` to explain issues, `mix credo --help` for options.
(終了コード: 12)
```

終了コードが 0 でない（12）のは、指摘があるためである。今回の判断は次のとおり（ここを学生と一緒に読む）：

|チェック（Credo の表示）|指摘の内容|対応|理由|
|-|-|-|-|
|Modules should have a @moduledoc tag|モジュールの説明がない|直す|`@moduledoc` を足す。何をするモジュールかを書く|
|Functions should have a @spec type specification（5件）|型仕様がない|直す（公開関数）|公開の `sort/1` には `@spec` を付ける。残りの4件は、内部用の関数なので `defp`（非公開）にして、指摘の対象から外す|
|Consider using `cond` instead of `if/else`|`if/else` より `cond` を勧める|見送り|分岐は2つだけで、`if/else` のほうが読みやすい。好みの範囲|

反映したファイルを置いて、もう一度リンタをかけ、差分を見る。

```
cp -r $KIT_DIR/step3/. .
mix credo
```

```
$ mix credo
Checking 2 source files ...

  Refactoring opportunities                                                     
┃ 
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/bubble_sort.ex:12:5 #(BubbleSort.loop)

Please report incorrect results: https://github.com/rrrene/credo/issues

Analysis took 0.08 seconds (0.03s to load, 0.05s running 104 checks on 2 files)
6 mods/funs, found 1 refactoring opportunity.

Use `mix credo explain` to explain issues, `mix credo --help` for options.
(終了コード: 8)
```

残った1件は「見送り」と決めたものだけである。差分は次のとおり：

```
git diff
```

```
$ git diff
diff --git a/lib/bubble_sort.ex b/lib/bubble_sort.ex
index b03ef89..b3c14e5 100644
--- a/lib/bubble_sort.ex
+++ b/lib/bubble_sort.ex
@@ -1,9 +1,14 @@
 defmodule BubbleSort do
+  @moduledoc """
+  バブルソート。
+  """
+
+  @spec sort([number()]) :: [number()]
   def sort(list) do
     loop(list, length(list))
   end
 
-  def loop(list, count) do
+  defp loop(list, count) do
     if count == 0 do
       list
     else
@@ -11,13 +16,13 @@ defmodule BubbleSort do
     end
   end
 
-  def pass([a, b | rest]) when a < b do
+  defp pass([a, b | rest]) when a < b do
     [b | pass([a | rest])]
   end
 
-  def pass([a, b | rest]) do
+  defp pass([a, b | rest]) do
     [a | pass([b | rest])]
   end
 
-  def pass(other), do: other
+  defp pass(other), do: other
 end
(終了コード: 0)
```

```
git add -A
git commit -m "refactor: credo の指摘に対応（@moduledoc、@spec、非公開関数化）"
```

### ステップ4（2.5分）テストを書く：ここで落ちる

話すこと：テストは「期待値を先に決めて、実際の出力と比べる」プログラムである。まず最小の1ケース（昇順にそろったリストは、そのまま変わらない）を試す。

> **口頭補足（C言語の場合）**：「ここはテストを使う場面で、言語の違いはあっても、ソフトウェア品質の特に“機能の正しさ（仕様どおりに動くか）”を、実際に動かして客観的に確かめることは本質的に同じです。C 言語では `assert` と `memcmp` で自作のテストを書きます。ここで初めて、整形もリントも見つけられなかった不具合が見つかります。」
> 
> 補足：テストを書く道具が違います。C 版の `assert` は、失敗するとプログラムが異常終了して（終了コード134）、何が違ったかは自分で調べます。Elixir の ExUnit は、期待値と実際の値を `left`／`right` で並べて表示し、1つのテストが落ちても残りを続けます。
> 
> また、C では範囲外アクセスなどの未定義動作によって、不具合があるのにテストが「たまたま通る」ことがあります。Elixir は不変データで副作用が少なく、範囲外は例外として表に出るため、テストの結果が安定しやすい傾向があります。

```
git switch -c step4-test
cp -r $KIT_DIR/step4/. .
mix test
```

```
$ mix test
Compiling 1 file (.ex)
Generated se_handson app
Running ExUnit with seed: 231008, max_cases: 4



  1) test 昇順にそろったリストは、そのまま変わらない (BubbleSortTest)
     test/bubble_sort_test.exs:4
     Assertion with == failed
     code:  assert BubbleSort.sort(input) == expect
     left:  [5, 4, 3, 2, 1]
     right: [1, 2, 3, 4, 5]
     stacktrace:
       test/bubble_sort_test.exs:7: (test)


Finished in 0.01 seconds (0.00s async, 0.01s sync)
1 test, 1 failure
(終了コード: 2)
```

**失敗する。** 整形もリントも通ったのに、中身が間違っていた、という場面である。`left` が実際の結果、`right` が期待値で、`[1, 2, 3, 4, 5]` を渡したのに `[5, 4, 3, 2, 1]` が返っている。「昇順」のはずが `pass([a, b | rest]) when a < b` で、前が小さいと入れ替える＝**降順**になっている。ここで、テストが落ちたこと自体を記録するために、失敗したままコミットしておく。

```
git add -A
git commit -m "test: 最初のテストを追加（失敗する）"
```

### ステップ5（2分）修正する

話すこと：原因は比較の向き。ついでに、リストでない値や要素数0〜1のリストでも落ちないよう、先頭で戻す。差分は小さいので、`git diff` でそのまま読める。

> **口頭補足（C言語の場合）**：「ここは欠陥を直して、その差分で確かめる場面です。言語が違っても、ツールの客観的な指摘（失敗したテスト）を根拠に修正して、変更の前後を `git diff` で追跡できることは、本質的に同じです。」
> 
> 補足：入力の防御の書き方が違います。C は `NULL` と要素数を `if` で調べて `return` します。Elixir はパターンマッチとガード（`when`）で、節を分けて書きます。なお、Elixir には想定外の入力を無理に処理せず、落として監視側に任せる流儀（let it crash）もあります。ここでは、C 版と同じ振る舞い（そのまま返す）に揃えてあります。

```
git switch -c step5-fix
cp -r $KIT_DIR/step5/. .
git diff
```

```
$ git diff
diff --git a/lib/bubble_sort.ex b/lib/bubble_sort.ex
index b3c14e5..6a117cb 100644
--- a/lib/bubble_sort.ex
+++ b/lib/bubble_sort.ex
@@ -4,6 +4,10 @@ defmodule BubbleSort do
   """
 
   @spec sort([number()]) :: [number()]
+  def sort(list) when not is_list(list) or length(list) < 2 do
+    list
+  end
+
   def sort(list) do
     loop(list, length(list))
   end
@@ -16,7 +20,7 @@ defmodule BubbleSort do
     end
   end
 
-  defp pass([a, b | rest]) when a < b do
+  defp pass([a, b | rest]) when a > b do
     [b | pass([a | rest])]
   end
 
(終了コード: 0)
```

```
mix test
```

```
$ mix test
Compiling 1 file (.ex)
Running ExUnit with seed: 795751, max_cases: 4

.
Finished in 0.00 seconds (0.00s async, 0.00s sync)
1 test, 0 failures
(終了コード: 0)
```

```
git add -A
git commit -m "fix: 比較の向きを修正（降順→昇順）、リスト以外・短いリストを早期return"
```

### ステップ6（4分）カバレッジ：テストが通っても安心できない

話すこと：「テストが通った」は「テストが実行した範囲で通った」にすぎない。**どの行が一度も実行されていないか**を調べる。

> **口頭補足（C言語の場合）**：「ここはカバレッジの計測を使う場面で、言語の違いはあっても、ソフトウェア品質の特に“テストの網羅度（テストが何を確かめていないか）”を、ツールで分析し、客観的な指摘を得ることは本質的に同じです。C 言語では `gcov` と `lcov` を使います。」
> 
> 補足：評価観点に違いがあります。C の `gcov` は、行・分岐・関数の3つを出し、`-b` で「分岐を一度でも通ったか」まで分かります。Erlang の `:cover` は、行（式）の単位のみで、分岐の網羅率は出ません（`if/else` の各本体を別の行に書けば、行ごとの実行回数で補えます）。また、集計は節の先頭行などの粒度になるため、同じ題材でも、C 版と Elixir 版の数値（C 版は 63.64%、Elixir 版は 75.00%）は、単純に比べられません。
> 
> しきい値も違います。Mix は既定で90%を下回ると失敗（終了コード3）にしますが、C 版のツールにはしきい値の標準がありません（CI などで別に決めます）。
> 
> どちらも、カバレッジ100%は正しさの保証ではなく、「実行されたか」しか見ていない点は同じです。

```
git switch -c step6-coverage
cp -r $KIT_DIR/step6/tools .
mix test --cover
```

```
$ mix test --cover
Cover compiling modules ...
Running ExUnit with seed: 368873, max_cases: 4

.
Finished in 0.00 seconds (0.00s async, 0.00s sync)
1 test, 0 failures

Generating cover results ...

Percentage | Module
-----------|--------------------------
    75.00% | BubbleSort
-----------|--------------------------
    75.00% | Total

Coverage test failed, threshold not met:

    Coverage:   75.00%
    Threshold:  90.00%

Generated HTML coverage results in "cover" directory
(終了コード: 3)
```

テストは通ったのに、カバレッジは **75.00%** である。Mix は既定で90%を下回ると失敗（終了コード3）にするので、ここで落ちる。どの行かは、配布の `tools/covlines.exs` で見る（C 版の `gcov` の出力と同じ形式で、`#####` が一度も実行されていない行）：

```
mix test --cover --export-coverage default
mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex
```

```
$ mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex
Compiling 1 file (.ex)
Generated se_handson app
        -:   1:defmodule BubbleSort do
        -:   2:  @moduledoc """
        -:   3:  バブルソート。
        -:   4:  """
        -:   5:
        -:   6:  @spec sort([number()]) :: [number()]
        -:   7:  def sort(list) when not is_list(list) or length(list) < 2 do
    #####:   8:    list
        -:   9:  end
        -:  10:
        -:  11:  def sort(list) do
        1:  12:    loop(list, length(list))
        -:  13:  end
        -:  14:
        -:  15:  defp loop(list, count) do
        6:  16:    if count == 0 do
        1:  17:      list
        -:  18:    else
        5:  19:      loop(pass(list), count - 1)
        -:  20:    end
        -:  21:  end
        -:  22:
    #####:  23:  defp pass([a, b | rest]) when a > b do
        -:  24:    [b | pass([a | rest])]
        -:  25:  end
        -:  26:
       20:  27:  defp pass([a, b | rest]) do
        -:  28:    [a | pass([b | rest])]
        -:  29:  end
        -:  30:
        5:  31:  defp pass(other), do: other
        -:  32:end

Lines executed:75.00% of 8
(終了コード: 0)
```

`sort` の早期 return と、入れ替える側の `pass`（`when a > b`）が実行されていない。昇順のリストしか試していないので、入れ替えが一度も起きなかった。逆順、負数と重複、要素1個、0個、リストでない値（`nil`）のテストを足す。

```
rm -rf cover
cp -r $KIT_DIR/step6/test .
git diff --stat
```

```
$ git diff --stat
 test/bubble_sort_test.exs | 26 ++++++++++++++++++++++----
 1 file changed, 22 insertions(+), 4 deletions(-)
(終了コード: 0)
```

```
mix test --trace --seed 0 --cover
```

```
$ mix test --trace --seed 0 --cover
Cover compiling modules ...
Running ExUnit with seed: 0, max_cases: 1


BubbleSortTest [test/bubble_sort_test.exs]
  * test sorted：昇順にそろったリストは、そのまま変わらない (0.00ms) [L#4]
  * test reversed：逆順のリストが昇順になる (0.00ms) [L#8]
  * test mixed：負数と重複を含むリストが昇順になる (0.00ms) [L#12]
  * test one element：要素が1個 (0.00ms) [L#16]
  * test empty：空のリスト (0.00ms) [L#20]
  * test nil：リストでない値は、そのまま返る（落ちない） (0.00ms) [L#24]

Finished in 0.01 seconds (0.00s async, 0.01s sync)
6 tests, 0 failures

Generating cover results ...

Percentage | Module
-----------|--------------------------
   100.00% | BubbleSort
-----------|--------------------------
   100.00% | Total

Generated HTML coverage results in "cover" directory
(終了コード: 0)
```

```
mix test --cover --export-coverage default
mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex
```

```
$ mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex
        -:   1:defmodule BubbleSort do
        -:   2:  @moduledoc """
        -:   3:  バブルソート。
        -:   4:  """
        -:   5:
        -:   6:  @spec sort([number()]) :: [number()]
        -:   7:  def sort(list) when not is_list(list) or length(list) < 2 do
        3:   8:    list
        -:   9:  end
        -:  10:
        -:  11:  def sort(list) do
        3:  12:    loop(list, length(list))
        -:  13:  end
        -:  14:
        -:  15:  defp loop(list, count) do
       19:  16:    if count == 0 do
        3:  17:      list
        -:  18:    else
       16:  19:      loop(pass(list), count - 1)
        -:  20:    end
        -:  21:  end
        -:  22:
       19:  23:  defp pass([a, b | rest]) when a > b do
        -:  24:    [b | pass([a | rest])]
        -:  25:  end
        -:  26:
       51:  27:  defp pass([a, b | rest]) do
        -:  28:    [a | pass([b | rest])]
        -:  29:  end
        -:  30:
       16:  31:  defp pass(other), do: other
        -:  32:end

Lines executed:100.00% of 8
(終了コード: 0)
```

行カバレッジは100%になった。

```
git add -A
git commit -m "test: 分岐を網羅するテストを追加（行カバレッジ100%）"
```

注意点：

- **カバレッジ100%は、正しさの保証ではない**。実行されたかどうかしか見ていない（結果が正しいかは、テストの期待値次第）。これが、0週目以降の「ランダムテスト」へつながる。
- **Elixir の `:cover` は分岐カバレッジを出さない**。C 版の「分岐100%」に当たる指標はない。代わりに、`if` の本体ではなく**関数の節（clause）ごと**に実行回数が付くので、このコードでは `if` を避けてガード付きの節で書いてある。

### まとめ（2分）

```
git switch main
git merge --ff-only step6-coverage
git log --oneline --graph --all --decorate
git branch -v
```

```
$ git log --oneline --graph --all --decorate
* 3a06c35 (step7-random-bench) test: ランダムテストとベンチマークを追加
* a3cb20a (HEAD -> main, step6-coverage) test: 分岐を網羅するテストを追加（行カバレッジ100%）
* 626bcde (step5-fix) fix: 比較の向きを修正（降順→昇順）、リスト以外・短いリストを早期return
* f6f56c0 (step4-test) test: 最初のテストを追加（失敗する）
* be9cd7e (step3-lint) refactor: credo の指摘に対応（@moduledoc、@spec、非公開関数化）
* 5299da7 (step2-format) style: mix format を適用（整形のみ）
* 6d000e6 (step1-draft) feat: バブルソート粗削り版
* 8b6effb chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加
(終了コード: 0)
```

話すこと：ステップごとに残したブランチを見ると、「何をしたら何が変わったか」が全部たどれる。実験のレポートも、この履歴と `git diff` を根拠にして書く。差分を見るのはいつでもできる：

> **口頭補足（C言語の場合）**：「今日は、言語は Elixir でしたが、点検の流れは C と同じです。静的に調べる（コンパイラ・フォーマッタ・リンタ）、動かして調べる（テスト）、調べた範囲を測る（カバレッジ）という3つの役割で、各ツールが何を見つけ、何を見つけられないかを確かめました。道具が変わっても、この役割分担を押さえておけば、他の言語でも同じ考え方で客観的な指摘を得られます。」
> 
> 言語・ツール間の違いは、[docs/c-vs-elixir.md](c-vs-elixir.md) に表でまとめてあります。

```
git diff step1-draft step3-lint     # 粗削り版 → リント反映版
git diff step4-test step5-fix       # 修正の前後（バグ修正）
git diff -w step1-draft step2-format
```

### ステップ7（予備／各自）ランダムテストとベンチマーク

時間が余ったとき、または各自で試す。固定のテストでは試せない入力を、乱数で大量に作って `Enum.sort/1` と比べる。さらに、データサイズを変えて実行時間を測る。

> **口頭補足（C言語の場合）**：「ここはランダムテストと性能測定の場面で、言語の違いはあっても、ソフトウェア品質の特に“思いつかない入力への耐性（堅牢性）”と“性能（計算量）”を、ツールで客観的に確かめることは本質的に同じです。C 言語では `qsort` と比べ、`clock_gettime` で時間を測ります。」
> 
> 補足：Elixir には、性質を満たすか大量に確かめるライブラリ（StreamData）や、計測のライブラリ（Benchee）が一般的ですが、ここでは標準機能（`:rand`、`:timer.tc`）だけで最小限に書いています。
> 
> 測定は、BEAM の JIT やガベージコレクションの影響で、ばらつきます。最小値を採り、絶対値ではなく、データが2倍になったときの増え方（約4倍なら $O(n^2)$）で比べます。

```
git switch -c step7-random-bench
cp -r $KIT_DIR/step7/. .
mix test test/bubble_sort_random_test.exs
mix run bench/bubble_bench.exs
```

```
$ mix test test/bubble_sort_random_test.exs
Running ExUnit with seed: 311922, max_cases: 4

trials = 10000, failures = 0
.
Finished in 0.05 seconds (0.00s async, 0.05s sync)
1 test, 0 failures
(終了コード: 0)
```

```
$ mix run bench/bubble_bench.exs
size,best_time
100,0.000068
200,0.000280
500,0.001730
1000,0.007020
2000,0.029849
5000,0.232151
10000,0.926769
20000,4.079960
(終了コード: 0)
```

データサイズが2倍になると、時間は約4倍になる。$O(n^2)$ らしい振る舞いである。ベンチマークは $N \le 20000$ に絞ってある（20000で4〜7秒ほど）。測定値は環境で変わる。

## 4. 振り返り：今日の道具が見つけたこと

|ステップ|道具|見つけたこと|見つけられなかったこと|
|-|-|-|-|
|1|`mix compile --warnings-as-errors`|（警告なし）|比較の向きの間違い|
|2|`mix format`|見た目の不揃い|挙動|
|3|`mix credo`|`@moduledoc`・`@spec` の欠落、公開範囲|比較の向きの間違い|
|4|ExUnit|昇順にならないこと（バグ）|試していない入力の不具合|
|6|`mix test --cover`、`covlines.exs`|テストが実行していない行|実行された行が正しいか|

## 5. 困ったとき

- 途中で手が止まったら、そのステップの**ブランチ名を指定して正解に戻る**：
  ```
  git switch step3-lint        # 未コミットの変更があると拒否される。その場合は下の2行
  git restore .                # 作業中の変更を捨てる（戻せない）
  git switch step3-lint
  ```
- どうしても進まない場合や、デモを一気に見せたい場合は、自動再生を使う（完成版のリポジトリが全ブランチ入りでできる）：
  ```
  bash ~/se-handson-elixir/kit/demo-auto.sh bubble ~/se-handson-demo
  ```
  新しいディレクトリを作り、ステップ0〜7をすべて自動で実行して、同じブランチを作る。
- `Author identity unknown` と出てコミットできない：`git config --global user.name "名前"` と `git config --global user.email "you@example.com"` を設定する。自動再生は、既存の出力先があると中断するので、`rm -rf ~/se-handson-demo` してからやり直す。
- `mix deps.get` が止まる／失敗する：ネットワークを確認する。Hex の導入を聞かれたら `Y`（`mix local.hex --force` を先に実行しておく）。
- 色付きの出力で見づらいとき：`NO_COLOR=1 mix credo` のように実行する。
- `error: The following untracked working tree files would be overwritten` などと出たら、`git status` で状態を確認して、不要なファイルは消す。
- `mix test --cover` が終了コード3で終わるのは、カバレッジが既定のしきい値（90%）に届かないためで、異常ではない。

## 6. C 言語版から変えた点と、確認してほしい点

- **実験項目は C 版と同じ**で、題材のバグ（粗削り版は降順に整列する）も踏襲した。粗削り版は、C 版のループを素直に Elixir へ写した再帰（`pass` が先頭から隣り合う2要素を比べる）である。`mix compile --warnings-as-errors` では警告が出ないところも同じである。
- **分岐カバレッジはない。** C 版は「行63.6%、分岐70%」と出たが、Elixir（Erlang の `:cover`）は行（式）単位のみである。また、集計は**節の先頭行**に付くため、`covlines.exs` の表示は gcov とは粒度が少し違う。
- **インデントの規約は固定。** `mix format` はインデントを2スペースに固定するので、C 版の「インデント4」に当たる設定は、行の長さ（`line_length: 80`）だけである。
- **Credo の指摘の中身が違う。** C 版は命名の短さ・未初期化変数が中心だったが、Elixir 版は `@moduledoc`・`@spec`・公開範囲が中心になる。「直す／見送る」を決める演習の形は同じにした。
- **ツールが Hex（hex.pm）から Credo を取得する。** 事前準備でネットワークが必要になる点が、C 版（OS のパッケージ）と違う。
- **バージョンによる出力の違い。** Elixir 1.19 以降ではカバレッジ表が罫線付き（`| Percentage | Module |`）に、1.20 では `mix test` の最終行が `1 test, 1 failure` から `Result: 0/1 passed` に変わる。件数・パーセンテージ・終了コードは同じである（`sample-logs/bubble/elixir-1.20.5-otp27/` に実ログがある）。コミットハッシュとテストの seed、実行時間は毎回変わる。
- **動作確認の範囲。** 全工程を通して、手順書のログと件数・終了コードが一致することを確かめた環境は次のとおり：Linux（Elixir 1.18.4／OTP 25、1.20.5／OTP 27）、Debian 12（Elixir 1.18.6／OTP 27、sudo なしで導入）、macOS（Apple Silicon、Elixir 1.20.5／OTP 29）、WSL（Elixir 1.19.7／OTP 28）。それでも環境差はありうるので、事前に `check-env.sh` で確認してほしい。
- **Credo は実際の Hex から取得した版でも、ステップ3の出力（指摘の件数・文言・終了コード）が本資料のログと一致した**（Debian 12、macOS で確認）。
