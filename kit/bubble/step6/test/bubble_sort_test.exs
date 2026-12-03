defmodule BubbleSortTest do
  use ExUnit.Case

  test "sorted：昇順にそろったリストは、そのまま変わらない" do
    assert BubbleSort.sort([1, 2, 3, 4, 5]) == [1, 2, 3, 4, 5]
  end

  test "reversed：逆順のリストが昇順になる" do
    assert BubbleSort.sort([5, 4, 3, 2, 1]) == [1, 2, 3, 4, 5]
  end

  test "mixed：負数と重複を含むリストが昇順になる" do
    assert BubbleSort.sort([3, -1, 2, 3, 0, -1]) == [-1, -1, 0, 2, 3, 3]
  end

  test "one element：要素が1個" do
    assert BubbleSort.sort([42]) == [42]
  end

  test "empty：空のリスト" do
    assert BubbleSort.sort([]) == []
  end

  test "nil：リストでない値は、そのまま返る（落ちない）" do
    assert BubbleSort.sort(nil) == nil
  end
end
