defmodule HeapSortTest do
  use ExUnit.Case

  test "昇順にそろったリストは、そのまま変わらない" do
    input = [1, 2, 3, 4, 5]
    expect = [1, 2, 3, 4, 5]
    assert HeapSort.sort(input) == expect
  end
end
