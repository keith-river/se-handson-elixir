# データサイズを変えて、実行時間（最小値）を測る。
:rand.seed(:exsss, {1, 2, 3})
IO.puts("size,best_time")

for size <- [100, 200, 500, 1000, 2000, 5000, 10_000, 20_000] do
  list = for _ <- 1..size, do: :rand.uniform(1_000_000)
  reps = if size >= 5000, do: 3, else: 5

  best =
    1..reps
    |> Enum.map(fn _ -> elem(:timer.tc(fn -> BubbleSort.sort(list) end), 0) end)
    |> Enum.min()

  IO.puts("#{size},#{:erlang.float_to_binary(best / 1_000_000, decimals: 6)}")
end
