# データサイズを変えて、実行時間（最小値）を測る。配列（:array）版と関数型版を比べる。
:rand.seed(:exsss, {1, 2, 3})
IO.puts("size,array,functional")

best = fn fun, list, reps ->
  1..reps
  |> Enum.map(fn _ -> elem(:timer.tc(fn -> fun.(list) end), 0) end)
  |> Enum.min()
end

fmt = fn us -> :erlang.float_to_binary(us / 1_000_000, decimals: 6) end

for size <- [1000, 10_000, 100_000, 200_000] do
  list = for _ <- 1..size, do: :rand.uniform(1_000_000)
  reps = if size >= 100_000, do: 3, else: 5
  array = best.(&HeapSort.sort/1, list, reps)
  functional = best.(&HeapSortFunctional.sort/1, list, reps)
  IO.puts("#{size},#{fmt.(array)},#{fmt.(functional)}")
end
