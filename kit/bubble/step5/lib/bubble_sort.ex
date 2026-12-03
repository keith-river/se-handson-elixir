defmodule BubbleSort do
  @moduledoc """
  バブルソート。
  """

  @spec sort([number()]) :: [number()]
  def sort(list) when not is_list(list) or length(list) < 2 do
    list
  end

  def sort(list) do
    loop(list, length(list))
  end

  defp loop(list, count) do
    if count == 0 do
      list
    else
      loop(pass(list), count - 1)
    end
  end

  defp pass([a, b | rest]) when a > b do
    [b | pass([a | rest])]
  end

  defp pass([a, b | rest]) do
    [a | pass([b | rest])]
  end

  defp pass(other), do: other
end
