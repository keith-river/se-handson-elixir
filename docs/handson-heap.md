# ソフトウェア評価 ガイダンス：簡易ハンズオン（Elixir・ヒープソート版・約20分）

予備実験（0週目）の流れを、**ヒープソートを題材に**、手を動かして一周する。ゴールは次の2つである。

- 「書く → 整形 → リント → テスト → 修正 → カバレッジ」という点検の流れを、実際のコマンドと出力で体験する。
- 作業の区切りごとに `git commit` して、ツールが変えた部分を **`git diff` の before/after** で確認する癖をつける。

実験の項目と流れは、[バブルソート版](handson-bubble.md)と同じである。**題材だけをヒープソートに替えた。** 事前準備（Erlang/Elixir の導入、`check-env.sh`、git の設定）と「困ったとき」も共通なので、先にバブルソート版の「2. 事前準備」を済ませておく。

ステップごとの「口頭補足（C言語の場合）」の囲みは、実演で C 言語との対応を話すためのものである。一覧は [c-vs-elixir.md](c-vs-elixir.md) にまとめてある。

## 1. この題材について

ヒープソートは、**親は子より大きい（最大ヒープ）** という配置を配列の中に作り、最大値を末尾へ取り出していく整列である。配列の添字 `i` の子は `2i+1` と `2i+2` にあたる。

1. `build`：配列全体を最大ヒープに並べ替える（後ろの親から順に `sift_down`）。
2. `extract`：先頭（最大値）を末尾と入れ替え、ヒープの範囲を1つ縮めて `sift_down` する。これを繰り返すと昇順になる。
3. `sift_down`：親が大きい子より小さければ入れ替え、子の位置で同じことを繰り返す。

このハンズオンの目的は、ヒープソートそのものの理解ではなく、**ツールで品質を点検する流れ**である。コードの中身が分からなくても、ツールが何を見つけ、何を見つけないかは体験できる。

ヒープソートの Elixir での書き方に、本編では **`:array`（Erlang 標準の配列）** を使う。リストは添字アクセスが遅く、タプルは1要素を更新するたびに全体をコピーする（試作で、1万件の整列に3秒以上かかった）ためである。

## 2. 全体の流れと時間配分

|時間|ステップ|やること|ブランチ|
|-|-|-|-|
|1.5分|0|作業ディレクトリを作り、`git init`、依存（Credo）を取得|`main`|
|2分|1|粗削り版を置いてコンパイル、コミット|`step1-draft`|
|2.5分|2|`mix format` → `git diff` で before/after|`step2-format`|
|3.5分|3|`mix credo` の指摘を読み、直すものを決めて反映|`step3-lint`|
|2.5分|4|最初のテストを実行 → **失敗する**|`step4-test`|
|2分|5|原因を直す → `git diff` → テストが通る|`step5-fix`|
|4分|6|`mix test --cover`：通っても **95.45%** → テストを足して100%|`step6-coverage`|
|2分|まとめ|ブランチ一覧と、今日の学びの確認|`main`|
|（予備）|7|ランダムテストと、関数型版との比較ベンチマーク|`step7-random-bench`|

合計20分。各ステップの最後にコミットし、次のステップの最初に `git switch -c` で新しいブランチを切る。**つまずいたら、そのステップのブランチ名を `git switch` すれば、正解の状態に戻れる**。

## 3. 配布物

|ファイル|内容|
|-|-|
|`kit/heap/step0/`、`step1/`、`step3/`〜`step7/`|各ステップで使うファイル（`cp -r` で作業ディレクトリに重ねる。ステップ2は `mix format` を実行するだけなので、ファイルはない）|
|`kit/check-env.sh`|ツールがそろっているかの点検|
|`kit/demo-auto.sh`|全工程を自動再生。`bash kit/demo-auto.sh heap ~/se-handson-demo`|
|`sample-logs/heap/`|リハーサルで得た実行ログ（この資料に載せたものと同じ）|

## 4. 台本

以降のコマンドは、すべて作業ディレクトリ `~/se-handson` で行う。出力は、リハーサル（Elixir 1.18.4／OTP 25、色なし）で実際に出たものである。

### ステップ0（1.5分）作業ディレクトリと git の準備

> **口頭補足（C言語の場合）**：「ここは、作業場所と変更の履歴（git）を整える場面です。C 言語でも Elixir でも、変更を履歴に残し、前後の差分を根拠に品質を点検できる状態にすることは、客観的な指摘を得る前提として同じです。」
> 
> 補足：C 版は `.clang-format` と `.gitignore` を置きましたが、Elixir 版は標準のビルド・依存管理ツール（`mix`）があるため、プロジェクト定義（`mix.exs`）と、フォーマッタ・リンタの設定ファイルを置きます。評価観点の違いはありません。

```
export KIT_DIR=~/se-handson-elixir/kit/heap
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
2058b71 chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加
(終了コード: 0)
```

`mix.exs` には、チームの規約として **カバレッジ100%** が書いてある（`test_coverage: [summary: [threshold: 100]]`）。100%に届かないと、`mix test --cover` が失敗する（ステップ6で効く）。

### ステップ1（2分）粗削り版を書く

話すこと：最初のコードは、動くかどうかも分からない「粗削り」でよい。コンパイラの警告を見て、コミットする。

> **口頭補足（C言語の場合）**：「ここはコンパイラの警告を使う場面で、言語の違いはあっても、ソフトウェア品質の特に“機械的に分かる基本的な誤り（未使用・未定義・型や構文の不整合）”を、ツールで分析し、客観的な指摘を得ることは本質的に同じです。C 言語では `gcc -Wall -Wextra` を使います。」
> 
> 補足：指摘の中身は言語で違います。C は、未初期化の変数、符号付き・符号なしの比較、暗黙の型変換といった、言語の危険な部分を警告します。Elixir は動的型付けなので、型の不整合の多くは実行するまで分かりません（近年の Elixir は一部の型の矛盾をコンパイル時に警告しますが、C のような網羅的な型検査ではありません）。また、`--warnings-as-errors` は警告を失敗扱いにする指定で、gcc の `-Werror` に相当します（C 版では使っていません）。
> 
> どちらも「警告が出ない＝正しい」ではない点が重要です。比較の向きの誤りは、どちらでも見つかりません。

```
git switch -c step1-draft
cp -r $KIT_DIR/step1/. .
cat lib/heap_sort.ex          # bat lib/heap_sort.ex でもよい
mix compile --force --warnings-as-errors
git add -A
git commit -m "feat: ヒープソート粗削り版"
```

```
$ mix compile --force --warnings-as-errors
Compiling 1 file (.ex)
Generated se_handson app
(終了コード: 0)
```

**警告は出ない。つまり、コンパイラを通ったことは正しさを保証しない。**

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
diff --git a/lib/heap_sort.ex b/lib/heap_sort.ex
index 49e79c5..96c500f 100644
--- a/lib/heap_sort.ex
+++ b/lib/heap_sort.ex
@@ -1,46 +1,50 @@
 defmodule HeapSort do
-def sort(list) do
-n = length(list)
-heap = :array.from_list(list)
-heap = build(heap, n, div(n, 2) - 1)
-heap = extract(heap, n - 1)
-:array.to_list(heap)
-end
+  def sort(list) do
+    n = length(list)
+    heap = :array.from_list(list)
+    heap = build(heap, n, div(n, 2) - 1)
+    heap = extract(heap, n - 1)
+    :array.to_list(heap)
+  end
 
-def build(heap, _n, i) when i < 0, do: heap
-def build(heap, n, i) do
-build(sift_down(heap, i, n), n, i - 1)
-end
+  def build(heap, _n, i) when i < 0, do: heap
 
-def extract(heap, last) when last < 1, do: heap
-def extract(heap, last) do
-heap = swap(heap, 0, last)
-extract(sift_down(heap, 0, last), last - 1)
-end
+  def build(heap, n, i) do
+    build(sift_down(heap, i, n), n, i - 1)
+  end
 
-def sift_down(heap, i, n) when 2 * i + 1 >= n do
-heap
-end
-def sift_down(heap, i, n) do
+  def extract(heap, last) when last < 1, do: heap
+
+  def extract(heap, last) do
+    heap = swap(heap, 0, last)
+    extract(sift_down(heap, 0, last), last - 1)
+  end
+
+  def sift_down(heap, i, n) when 2 * i + 1 >= n do
+    heap
+  end
+
+  def sift_down(heap, i, n) do
     child = pick_child(heap, 2 * i + 1, n)
-        if :array.get(i, heap) > :array.get(child, heap) do
-swap(heap, i, child) |> sift_down(child, n)
-else
-heap
-end
-end
 
-def pick_child(heap, left, n) do
-if left + 1 < n and :array.get(left + 1, heap) < :array.get(left, heap) do
-left + 1
-else
-left
-end
-end
+    if :array.get(i, heap) > :array.get(child, heap) do
+      swap(heap, i, child) |> sift_down(child, n)
+    else
+      heap
+    end
+  end
 
-def swap(heap, a, b) do
-x = :array.get(a, heap)
-heap = :array.set(a, :array.get(b, heap), heap)
-:array.set(b, x, heap)
-end
+  def pick_child(heap, left, n) do
+    if left + 1 < n and :array.get(left + 1, heap) < :array.get(left, heap) do
+      left + 1
+    else
+      left
+    end
+  end
+
+  def swap(heap, a, b) do
+    x = :array.get(a, heap)
+    heap = :array.set(a, :array.get(b, heap), heap)
+    :array.set(b, x, heap)
+  end
 end
(終了コード: 0)
```

インデントがそろっていないので、ほぼ全行が変わったように見える。`-w`（空白を無視）を付けると、実質の変更だけが見える。

```
git diff -w
```

```
$ git diff -w
diff --git a/lib/heap_sort.ex b/lib/heap_sort.ex
index 49e79c5..96c500f 100644
--- a/lib/heap_sort.ex
+++ b/lib/heap_sort.ex
@@ -8,11 +8,13 @@ heap = extract(heap, n - 1)
   end
 
   def build(heap, _n, i) when i < 0, do: heap
+
   def build(heap, n, i) do
     build(sift_down(heap, i, n), n, i - 1)
   end
 
   def extract(heap, last) when last < 1, do: heap
+
   def extract(heap, last) do
     heap = swap(heap, 0, last)
     extract(sift_down(heap, 0, last), last - 1)
@@ -21,8 +23,10 @@ end
   def sift_down(heap, i, n) when 2 * i + 1 >= n do
     heap
   end
+
   def sift_down(heap, i, n) do
     child = pick_child(heap, 2 * i + 1, n)
+
     if :array.get(i, heap) > :array.get(child, heap) do
       swap(heap, i, child) |> sift_down(child, n)
     else
(終了コード: 0)
```

```
git add -A
git commit -m "style: mix format を適用（整形のみ）"
```

### ステップ3（3.5分）リンタ：Credo

話すこと：Credo は、オプトインのチェックも含めて**ほぼ全部のチェックを有効**にしてある。目的に合わない指摘も出るので、**1件ずつ「直す・直さない」を決めて、理由を残す**ことが大事である。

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
┃ [R] ↗ Use a function call when a pipeline is only one function long.
┃       lib/heap_sort.ex:31:28 #(HeapSort.sift_down)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:45:7 #(HeapSort.swap)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:37:7 #(HeapSort.pick_child)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:27:7 #(HeapSort.sift_down)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:23:7 #(HeapSort.sift_down)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:12:7 #(HeapSort.build)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:10:7 #(HeapSort.build)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:18:7 #(HeapSort.extract)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:16:7 #(HeapSort.extract)
┃ [R] → Functions should have a @spec type specification.
┃       lib/heap_sort.ex:2:7 #(HeapSort.sort)
┃ [R] → Modules should have a @moduledoc tag.
┃       lib/heap_sort.ex:1:11 #(HeapSort)

  Refactoring opportunities                                                     
┃ 
┃ [F] → Pipe chain should start with a raw value.
┃       lib/heap_sort.ex:31:28 #(HeapSort.sift_down)
┃ [F] → Variable "heap" was declared more than once.
┃       lib/heap_sort.ex:6:5 #(HeapSort.sort)
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/heap_sort.ex:38:5 #(HeapSort.pick_child)
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/heap_sort.ex:30:5 #(HeapSort.sift_down)

Please report incorrect results: https://github.com/rrrene/credo/issues

Analysis took 0.1 seconds (0.06s to load, 0.08s running 104 checks on 2 files)
10 mods/funs, found 4 refactoring opportunities, 11 code readability issues.

Use `mix credo explain` to explain issues, `mix credo --help` for options.
(終了コード: 12)
```

終了コードが 0 でない（12）のは、指摘があるためである。今回の判断は次のとおり（ここを学生と一緒に読む）：

|チェック（Credo の表示）|指摘の内容|対応|理由|
|-|-|-|-|
|Modules should have a @moduledoc tag|モジュールの説明がない|直す|`@moduledoc` を足す|
|Functions should have a @spec type specification（9件）|型仕様がない|直す（公開関数）|公開の `sort/1` に `@spec` を付ける。残りの8件は内部用なので `defp`（非公開）にして、対象から外す|
|Use a function call when a pipeline is only one function long／Pipe chain should start with a raw value|`swap(...) \|> sift_down(...)` が、パイプとして不自然|直す|普通の関数呼び出し `sift_down(swap(...), ...)` に書き直す|
|Variable "heap" was declared more than once|`heap` を何度も束縛し直している|見送り|配列を段階的に更新していく書き方で、別名を付けると、どれが最新か分かりにくくなる|
|Consider using `cond` instead of `if/else`（2件）|`if/else` より `cond` を勧める|見送り|分岐は2つだけで、`if/else` のほうが読みやすい|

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
┃ [F] → Variable "heap" was declared more than once.
┃       lib/heap_sort.ex:11:5 #(HeapSort.sort)
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/heap_sort.ex:43:5 #(HeapSort.pick_child)
┃ [F] ↘ Consider using `cond` instead of `if/else`.
┃       lib/heap_sort.ex:35:5 #(HeapSort.sift_down)

Please report incorrect results: https://github.com/rrrene/credo/issues

Analysis took 0.1 seconds (0.05s to load, 0.07s running 104 checks on 2 files)
10 mods/funs, found 3 refactoring opportunities.

Use `mix credo explain` to explain issues, `mix credo --help` for options.
(終了コード: 8)
```

残った3件は「見送り」と決めたものだけである。差分は次のとおり：

```
git diff
```

```
$ git diff
diff --git a/lib/heap_sort.ex b/lib/heap_sort.ex
index 96c500f..2940da8 100644
--- a/lib/heap_sort.ex
+++ b/lib/heap_sort.ex
@@ -1,4 +1,9 @@
 defmodule HeapSort do
+  @moduledoc """
+  ヒープソート（:array を配列として使い、親子の添字で整列する）。
+  """
+
+  @spec sort([number()]) :: [number()]
   def sort(list) do
     n = length(list)
     heap = :array.from_list(list)
@@ -7,34 +12,34 @@ defmodule HeapSort do
     :array.to_list(heap)
   end
 
-  def build(heap, _n, i) when i < 0, do: heap
+  defp build(heap, _n, i) when i < 0, do: heap
 
-  def build(heap, n, i) do
+  defp build(heap, n, i) do
     build(sift_down(heap, i, n), n, i - 1)
   end
 
-  def extract(heap, last) when last < 1, do: heap
+  defp extract(heap, last) when last < 1, do: heap
 
-  def extract(heap, last) do
+  defp extract(heap, last) do
     heap = swap(heap, 0, last)
     extract(sift_down(heap, 0, last), last - 1)
   end
 
-  def sift_down(heap, i, n) when 2 * i + 1 >= n do
+  defp sift_down(heap, i, n) when 2 * i + 1 >= n do
     heap
   end
 
-  def sift_down(heap, i, n) do
+  defp sift_down(heap, i, n) do
     child = pick_child(heap, 2 * i + 1, n)
 
     if :array.get(i, heap) > :array.get(child, heap) do
-      swap(heap, i, child) |> sift_down(child, n)
+      sift_down(swap(heap, i, child), child, n)
     else
       heap
     end
   end
 
-  def pick_child(heap, left, n) do
+  defp pick_child(heap, left, n) do
     if left + 1 < n and :array.get(left + 1, heap) < :array.get(left, heap) do
       left + 1
     else
@@ -42,7 +47,7 @@ defmodule HeapSort do
     end
   end
 
-  def swap(heap, a, b) do
+  defp swap(heap, a, b) do
     x = :array.get(a, heap)
     heap = :array.set(a, :array.get(b, heap), heap)
     :array.set(b, x, heap)
(終了コード: 0)
```

```
git add -A
git commit -m "refactor: credo の指摘に対応（@moduledoc、@spec、非公開関数化、パイプ）"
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
Running ExUnit with seed: 875868, max_cases: 4



  1) test 昇順にそろったリストは、そのまま変わらない (HeapSortTest)
     test/heap_sort_test.exs:4
     Assertion with == failed
     code:  assert HeapSort.sort(input) == expect
     left:  [5, 4, 3, 2, 1]
     right: [1, 2, 3, 4, 5]
     stacktrace:
       test/heap_sort_test.exs:7: (test)


Finished in 0.02 seconds (0.00s async, 0.02s sync)
1 test, 1 failure
(終了コード: 2)
```

**失敗する。** 整形もリントも通ったのに、中身が間違っていた、という場面である。`[1, 2, 3, 4, 5]` を渡したのに `[5, 4, 3, 2, 1]` が返っている（降順）。原因は、`sift_down` と `pick_child` の**比較の向き**が逆で、最大ヒープではなく最小ヒープを作っていることである。失敗したままコミットしておく。

```
git add -A
git commit -m "test: 最初のテストを追加（失敗する）"
```

### ステップ5（2分）修正する

話すこと：2か所の比較の向きを直す。ついでに、リストでない値や要素数0〜1のリストでも落ちないよう、先頭で戻す節を足す。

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
diff --git a/lib/heap_sort.ex b/lib/heap_sort.ex
index 2940da8..3829b51 100644
--- a/lib/heap_sort.ex
+++ b/lib/heap_sort.ex
@@ -4,6 +4,10 @@ defmodule HeapSort do
   """
 
   @spec sort([number()]) :: [number()]
+  def sort(list) when not is_list(list) or length(list) < 2 do
+    list
+  end
+
   def sort(list) do
     n = length(list)
     heap = :array.from_list(list)
@@ -32,7 +36,7 @@ defmodule HeapSort do
   defp sift_down(heap, i, n) do
     child = pick_child(heap, 2 * i + 1, n)
 
-    if :array.get(i, heap) > :array.get(child, heap) do
+    if :array.get(i, heap) < :array.get(child, heap) do
       sift_down(swap(heap, i, child), child, n)
     else
       heap
@@ -40,7 +44,7 @@ defmodule HeapSort do
   end
 
   defp pick_child(heap, left, n) do
-    if left + 1 < n and :array.get(left + 1, heap) < :array.get(left, heap) do
+    if left + 1 < n and :array.get(left + 1, heap) > :array.get(left, heap) do
       left + 1
     else
       left
(終了コード: 0)
```

```
mix test
```

```
$ mix test
Compiling 1 file (.ex)
Generated se_handson app
Running ExUnit with seed: 699850, max_cases: 4

.
Finished in 0.01 seconds (0.00s async, 0.01s sync)
1 test, 0 failures
(終了コード: 0)
```

```
git add -A
git commit -m "fix: 比較の向きを修正（降順→昇順）、リスト以外・短いリストを早期return"
```

### ステップ6（4分）カバレッジ：テストが通っても安心できない

話すこと：「テストが通った」は「テストが実行した範囲で通った」にすぎない。**どの行が一度も実行されていないか**を調べる。

> **口頭補足（C言語の場合）**：「ここはカバレッジの計測を使う場面で、言語の違いはあっても、ソフトウェア品質の特に“テストの網羅度（テストが何を確かめていないか）”を、ツールで分析し、客観的な指摘を得ることは本質的に同じです。C 言語では `gcov` と `lcov` を使います。」（ヒープソート版では、規約の100%に届かない 95.45% を見せます）
> 
> 補足：評価観点に違いがあります。C の `gcov` は、行・分岐・関数の3つを出し、`-b` で「分岐を一度でも通ったか」まで分かります。Erlang の `:cover` は、行（式）の単位のみで、分岐の網羅率は出ません（`if/else` の各本体を別の行に書けば、行ごとの実行回数で補えます）。また、集計は節の先頭行などの粒度になるため、同じ題材でも、C 版と Elixir 版の数値は、言語をまたいで単純には比べられません。
> 
> しきい値も違います。Mix は既定で90%を下回ると失敗（終了コード3）にしますが、C 版のツールにはしきい値の標準がありません（CI などで別に決めます）。本題材は `mix.exs` で100%を指定してあります。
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
Running ExUnit with seed: 294679, max_cases: 4

.
Finished in 0.01 seconds (0.00s async, 0.01s sync)
1 test, 0 failures

Generating cover results ...

Percentage | Module
-----------|--------------------------
    95.45% | HeapSort
-----------|--------------------------
    95.45% | Total

Coverage test failed, threshold not met:

    Coverage:   95.45%
    Threshold: 100.00%

Generated HTML coverage results in "cover" directory
(終了コード: 3)
```

テストは通り、カバレッジも **95.45%** と高い。しかし、規約の100%に届かず、終了コード3で失敗する。どの行かは、`tools/covlines.exs` で見る（`#####` が一度も実行されていない行）：

```
mix test --cover --export-coverage default
mix run --no-start tools/covlines.exs HeapSort lib/heap_sort.ex
```

```
$ mix run --no-start tools/covlines.exs HeapSort lib/heap_sort.ex
Compiling 1 file (.ex)
Generated se_handson app
        -:   1:defmodule HeapSort do
        -:   2:  @moduledoc """
        -:   3:  ヒープソート（:array を配列として使い、親子の添字で整列する）。
        -:   4:  """
        -:   5:
        -:   6:  @spec sort([number()]) :: [number()]
        -:   7:  def sort(list) when not is_list(list) or length(list) < 2 do
    #####:   8:    list
        -:   9:  end
        -:  10:
        -:  11:  def sort(list) do
        1:  12:    n = length(list)
        1:  13:    heap = :array.from_list(list)
        1:  14:    heap = build(heap, n, div(n, 2) - 1)
        1:  15:    heap = extract(heap, n - 1)
        1:  16:    :array.to_list(heap)
        -:  17:  end
        -:  18:
        1:  19:  defp build(heap, _n, i) when i < 0, do: heap
        -:  20:
        -:  21:  defp build(heap, n, i) do
        2:  22:    build(sift_down(heap, i, n), n, i - 1)
        -:  23:  end
        -:  24:
        1:  25:  defp extract(heap, last) when last < 1, do: heap
        -:  26:
        -:  27:  defp extract(heap, last) do
        4:  28:    heap = swap(heap, 0, last)
        4:  29:    extract(sift_down(heap, 0, last), last - 1)
        -:  30:  end
        -:  31:
        -:  32:  defp sift_down(heap, i, n) when 2 * i + 1 >= n do
        5:  33:    heap
        -:  34:  end
        -:  35:
        -:  36:  defp sift_down(heap, i, n) do
        7:  37:    child = pick_child(heap, 2 * i + 1, n)
        -:  38:
        7:  39:    if :array.get(i, heap) < :array.get(child, heap) do
        6:  40:      sift_down(swap(heap, i, child), child, n)
        -:  41:    else
        1:  42:      heap
        -:  43:    end
        -:  44:  end
        -:  45:
        -:  46:  defp pick_child(heap, left, n) do
        7:  47:    if left + 1 < n and :array.get(left + 1, heap) > :array.get(left, heap) do
        2:  48:      left + 1
        -:  49:    else
        5:  50:      left
        -:  51:    end
        -:  52:  end
        -:  53:
        -:  54:  defp swap(heap, a, b) do
       10:  55:    x = :array.get(a, heap)
       10:  56:    heap = :array.set(a, :array.get(b, heap), heap)
       10:  57:    :array.set(b, x, heap)
        -:  58:  end
        -:  59:end

Lines executed:95.45% of 22
(終了コード: 0)
```

実行されていないのは、`sort` の早期 return（8行目）の1行だけである。**95%でも、残りの1行は、ステップ5で足した「リストでない値」を扱う経路**で、テストしていないと、不具合が見つからないまま残る。逆順、負数と重複、要素2個・1個・0個、`nil` のテストを足す。

```
rm -rf cover
cp -r $KIT_DIR/step6/test .
git diff --stat
```

```
$ git diff --stat
 test/heap_sort_test.exs | 30 ++++++++++++++++++++++++++----
 1 file changed, 26 insertions(+), 4 deletions(-)
(終了コード: 0)
```

```
mix test --trace --seed 0 --cover
```

```
$ mix test --trace --seed 0 --cover
Cover compiling modules ...
Running ExUnit with seed: 0, max_cases: 1


HeapSortTest [test/heap_sort_test.exs]
  * test sorted：昇順にそろったリストは、そのまま変わらない (1.7ms) [L#4]
  * test reversed：逆順のリストが昇順になる (0.01ms) [L#8]
  * test mixed：負数と重複を含むリストが昇順になる (0.01ms) [L#12]
  * test two elements：要素が2個 (0.00ms) [L#16]
  * test one element：要素が1個 (0.00ms) [L#20]
  * test empty：空のリスト (0.00ms) [L#24]
  * test nil：リストでない値は、そのまま返る（落ちない） (0.00ms) [L#28]

Finished in 0.01 seconds (0.00s async, 0.01s sync)
7 tests, 0 failures

Generating cover results ...

Percentage | Module
-----------|--------------------------
   100.00% | HeapSort
-----------|--------------------------
   100.00% | Total

Generated HTML coverage results in "cover" directory
(終了コード: 0)
```

```
mix test --cover --export-coverage default
mix run --no-start tools/covlines.exs HeapSort lib/heap_sort.ex
```

```
$ mix run --no-start tools/covlines.exs HeapSort lib/heap_sort.ex
        -:   1:defmodule HeapSort do
        -:   2:  @moduledoc """
        -:   3:  ヒープソート（:array を配列として使い、親子の添字で整列する）。
        -:   4:  """
        -:   5:
        -:   6:  @spec sort([number()]) :: [number()]
        -:   7:  def sort(list) when not is_list(list) or length(list) < 2 do
        3:   8:    list
        -:   9:  end
        -:  10:
        -:  11:  def sort(list) do
        4:  12:    n = length(list)
        4:  13:    heap = :array.from_list(list)
        4:  14:    heap = build(heap, n, div(n, 2) - 1)
        4:  15:    heap = extract(heap, n - 1)
        4:  16:    :array.to_list(heap)
        -:  17:  end
        -:  18:
        4:  19:  defp build(heap, _n, i) when i < 0, do: heap
        -:  20:
        -:  21:  defp build(heap, n, i) do
        8:  22:    build(sift_down(heap, i, n), n, i - 1)
        -:  23:  end
        -:  24:
        4:  25:  defp extract(heap, last) when last < 1, do: heap
        -:  26:
        -:  27:  defp extract(heap, last) do
       14:  28:    heap = swap(heap, 0, last)
       14:  29:    extract(sift_down(heap, 0, last), last - 1)
        -:  30:  end
        -:  31:
        -:  32:  defp sift_down(heap, i, n) when 2 * i + 1 >= n do
       15:  33:    heap
        -:  34:  end
        -:  35:
        -:  36:  defp sift_down(heap, i, n) do
       22:  37:    child = pick_child(heap, 2 * i + 1, n)
        -:  38:
       22:  39:    if :array.get(i, heap) < :array.get(child, heap) do
       15:  40:      sift_down(swap(heap, i, child), child, n)
        -:  41:    else
        7:  42:      heap
        -:  43:    end
        -:  44:  end
        -:  45:
        -:  46:  defp pick_child(heap, left, n) do
       22:  47:    if left + 1 < n and :array.get(left + 1, heap) > :array.get(left, heap) do
        5:  48:      left + 1
        -:  49:    else
       17:  50:      left
        -:  51:    end
        -:  52:  end
        -:  53:
        -:  54:  defp swap(heap, a, b) do
       29:  55:    x = :array.get(a, heap)
       29:  56:    heap = :array.set(a, :array.get(b, heap), heap)
       29:  57:    :array.set(b, x, heap)
        -:  58:  end
        -:  59:end

Lines executed:100.00% of 22
(終了コード: 0)
```

```
git add -A
git commit -m "test: 未実行の経路を網羅するテストを追加（行カバレッジ100%）"
```

注意点：

- **カバレッジ100%は、正しさの保証ではない**。実行されたかどうかしか見ていない。これが、ステップ7の「ランダムテスト」へつながる。
- **Elixir の `:cover` は分岐カバレッジを出さない。** ただし、`if/else` の各本体を別の行に書けば、その行ごとの実行回数は出る（上の `left + 1`／`left` など）。

### まとめ（2分）

```
git switch main
git merge --ff-only step6-coverage
git log --oneline --graph --all --decorate
git branch -v
```

```
$ git log --oneline --graph --all --decorate
* 425df6e (step7-random-bench) test: ランダムテスト（配列版・関数型版）とベンチマークを追加
* 0b83c38 (HEAD -> main, step6-coverage) test: 未実行の経路を網羅するテストを追加（行カバレッジ100%）
* d3f61e0 (step5-fix) fix: 比較の向きを修正（降順→昇順）、リスト以外・短いリストを早期return
* edd8cfc (step4-test) test: 最初のテストを追加（失敗する）
* dd61b67 (step3-lint) refactor: credo の指摘に対応（@moduledoc、@spec、非公開関数化、パイプ）
* 4eb6399 (step2-format) style: mix format を適用（整形のみ）
* 526e67e (step1-draft) feat: ヒープソート粗削り版
* 2058b71 chore: mix プロジェクト、.formatter.exs、.credo.exs、.gitignore を追加
(終了コード: 0)
```

話すこと：ステップごとに残したブランチを見ると、「何をしたら何が変わったか」が全部たどれる。実験のレポートも、この履歴と `git diff` を根拠にして書く。

> **口頭補足（C言語の場合）**：「今日は、言語は Elixir でしたが、点検の流れは C と同じです。静的に調べる（コンパイラ・フォーマッタ・リンタ）、動かして調べる（テスト）、調べた範囲を測る（カバレッジ）という3つの役割で、各ツールが何を見つけ、何を見つけられないかを確かめました。道具が変わっても、この役割分担を押さえておけば、他の言語でも同じ考え方で客観的な指摘を得られます。」
> 
> 言語・ツール間の違いは、[docs/c-vs-elixir.md](c-vs-elixir.md) に表でまとめてあります。

```
git diff step1-draft step3-lint     # 粗削り版 → リント反映版
git diff step4-test step5-fix       # 修正の前後（バグ修正）
git diff -w step1-draft step2-format
```

### ステップ7（予備／各自）ランダムテストと、関数型版との比較

時間が余ったとき、または各自で試す。乱数で大量の入力を作って `Enum.sort/1` と比べる。さらに、**配列を使わない関数型版（`HeapSortFunctional`、左偏ヒープ）** を加えて、同じ入力で比べる。

> **口頭補足（C言語の場合）**：「ここはランダムテストと性能測定の場面で、言語の違いはあっても、ソフトウェア品質の特に“思いつかない入力への耐性（堅牢性）”と“性能（計算量）”を、ツールで客観的に確かめることは本質的に同じです。C 言語では `qsort` と比べ、`clock_gettime` で時間を測ります。」
> 
> 補足：Elixir には、性質を満たすか大量に確かめるライブラリ（StreamData）や、計測のライブラリ（Benchee）が一般的ですが、ここでは標準機能（`:rand`、`:timer.tc`）だけで最小限に書いています。
> 
> 測定は、BEAM の JIT やガベージコレクションの影響で、ばらつきます。最小値を採り、絶対値ではなく、データが2倍になったときの増え方（約4倍なら $O(n^2)$）で比べます。ヒープソートは約2〜2.5倍で、$O(n \log n)$ に近い増え方です。

```
git switch -c step7-random-bench
cp -r $KIT_DIR/step7/. .
mix test test/heap_sort_random_test.exs
mix run bench/heap_bench.exs
```

```
$ mix test test/heap_sort_random_test.exs
Compiling 1 file (.ex)
Generated se_handson app
Running ExUnit with seed: 996525, max_cases: 4

HeapSort: trials = 10000, failures = 0
.HeapSortFunctional: trials = 10000, failures = 0
.
Finished in 0.1 seconds (0.00s async, 0.1s sync)
2 tests, 0 failures
(終了コード: 0)
```

```
$ mix run bench/heap_bench.exs
Compiling 1 file (.ex)
Generated se_handson app
size,array,functional
1000,0.002085,0.000349
10000,0.046864,0.006267
100000,1.130400,0.183317
200000,2.715412,0.379397
(終了コード: 0)
```

読み取れること：

- どちらも、データが2倍になると時間は約2〜2.5倍で、$O(n \log n)$ らしい振る舞いである（バブルソートは約4倍）。
- **配列版のほうが、関数型版より遅い。** 手続き的に書いたほうが速いとは限らない。Elixir の不変データでは、配列風の更新に費用がかかる。
- 測定値は環境で変わる。ベンチマークは20万件までにしてある（全体で十数秒）。

## 5. 振り返り：今日の道具が見つけたこと

|ステップ|道具|見つけたこと|見つけられなかったこと|
|-|-|-|-|
|1|`mix compile --warnings-as-errors`|（警告なし）|比較の向きの間違い|
|2|`mix format`|見た目の不揃い|挙動|
|3|`mix credo`|`@moduledoc`・`@spec` の欠落、不自然なパイプ|比較の向きの間違い|
|4|ExUnit|昇順にならないこと（バグ）|試していない入力の不具合|
|6|`mix test --cover`、`covlines.exs`|テストが実行していない行（95%でも1行）|実行された行が正しいか|
|7|ランダムテスト|固定のテストで思いつかない入力の不具合|（このコードでは見つからなかった）|

## 6. バブルソート版から変えた点と、確認してほしい点

- **実験項目は同じ。** 題材だけを替えた。粗削り版は、親子の添字を使う手続き的な書き方（C 言語のヒープソートを素直に写した形）で、仕込んだバグは「比較の向きの誤り（降順になる）」である。
- **カバレッジの規約を100%にした。** バブルソート版は Mix の既定（90%）のままで、75%→100% の話だった。ヒープソート版は、`mix.exs` で100%を指定して、95.45% でも失敗する形にした。
- **Credo の指摘が違う。** 不自然なパイプ、再束縛、`if/else`→`cond` が加わる。「直す／見送る」を決める演習の形は同じである。
- **配列に `:array` を使った理由。** タプル版を試作したところ、1万件で3秒以上かかり（`put_elem` が毎回タプル全体をコピーする）、実験の題材として不向きだった。
- **動作確認の範囲。** 全工程を通して、終了コードと件数を確かめた環境は、Linux（Elixir 1.18.4／OTP 25、1.20.5／OTP 27）である。**Debian 12、macOS、WSL は、ヒープソート版では未確認**（バブルソート版は確認済み）。`sample-logs/heap/elixir-1.20.5-otp27/` に実ログがある。
- **バージョンによる出力の違い。** Elixir 1.19 以降ではカバレッジ表が罫線付きに、1.20 では `mix test` の最終行が `Result: 1 passed` の形に変わる。件数・パーセンテージ・終了コードは同じである。コミットハッシュ、seed、実行時間は毎回変わる。
