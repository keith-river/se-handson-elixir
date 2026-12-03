defmodule HeapSortTest do
  use ExUnit.Case

  test "sorted：昇順にそろったリストは、そのまま変わらない" do
    assert HeapSort.sort([1, 2, 3, 4, 5]) == [1, 2, 3, 4, 5]
  end

  test "reversed：逆順のリストが昇順になる" do
    assert HeapSort.sort([5, 4, 3, 2, 1]) == [1, 2, 3, 4, 5]
  end

  test "mixed：負数と重複を含むリストが昇順になる" do
    assert HeapSort.sort([3, -1, 2, 3, 0, -1]) == [-1, -1, 0, 2, 3, 3]
  end

  test "two elements：要素が2個" do
    assert HeapSort.sort([2, 1]) == [1, 2]
  end

  test "one element：要素が1個" do
    assert HeapSort.sort([42]) == [42]
  end

  test "empty：空のリスト" do
    assert HeapSort.sort([]) == []
  end

  test "nil：リストでない値は、そのまま返る（落ちない）" do
    assert HeapSort.sort(nil) == nil
  end
end
