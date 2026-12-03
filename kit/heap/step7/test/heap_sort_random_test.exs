defmodule HeapSortRandomTest do
  use ExUnit.Case

  @trials 10_000

  for module <- [HeapSort, HeapSortFunctional] do
    test "#{inspect(module)}：ランダムな入力で、Enum.sort/1 と同じ結果になる" do
      :rand.seed(:exsss, {1, 2, 3})
      module = unquote(module)

      failures =
        Enum.count(1..@trials, fn _ ->
          size = :rand.uniform(30) - 1
          list = for _ <- 1..size//1, do: :rand.uniform(201) - 101
          module.sort(list) != Enum.sort(list)
        end)

      IO.puts("#{inspect(module)}: trials = #{@trials}, failures = #{failures}")
      assert failures == 0
    end
  end
end
