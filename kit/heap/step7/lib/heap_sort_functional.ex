defmodule HeapSortFunctional do
  @moduledoc """
  ヒープソート（関数型版）。配列を使わず、不変の木（左偏ヒープ）を
  作って、最小値から順に取り出す。
  """

  @type heap :: nil | {pos_integer(), number(), heap(), heap()}

  @spec sort([number()]) :: [number()]
  def sort(list) when not is_list(list) or length(list) < 2, do: list

  def sort(list) do
    list
    |> Enum.reduce(nil, fn x, heap -> merge(heap, {1, x, nil, nil}) end)
    |> drain([])
    |> Enum.reverse()
  end

  @spec drain(heap(), [number()]) :: [number()]
  defp drain(nil, acc), do: acc

  defp drain({_rank, x, left, right}, acc),
    do: drain(merge(left, right), [x | acc])

  @spec merge(heap(), heap()) :: heap()
  defp merge(nil, heap), do: heap
  defp merge(heap, nil), do: heap

  defp merge({_, x, l1, r1} = h1, {_, y, _, _} = h2) do
    if x <= y, do: node(x, l1, merge(r1, h2)), else: merge(h2, h1)
  end

  @spec node(number(), heap(), heap()) :: heap()
  defp node(x, a, b) do
    if rank(a) >= rank(b),
      do: {rank(b) + 1, x, a, b},
      else: {rank(a) + 1, x, b, a}
  end

  @spec rank(heap()) :: non_neg_integer()
  defp rank(nil), do: 0
  defp rank({r, _, _, _}), do: r
end
