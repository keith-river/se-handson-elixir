defmodule HeapSort do
def sort(list) do
n = length(list)
heap = :array.from_list(list)
heap = build(heap, n, div(n, 2) - 1)
heap = extract(heap, n - 1)
:array.to_list(heap)
end

def build(heap, _n, i) when i < 0, do: heap
def build(heap, n, i) do
build(sift_down(heap, i, n), n, i - 1)
end

def extract(heap, last) when last < 1, do: heap
def extract(heap, last) do
heap = swap(heap, 0, last)
extract(sift_down(heap, 0, last), last - 1)
end

def sift_down(heap, i, n) when 2 * i + 1 >= n do
heap
end
def sift_down(heap, i, n) do
    child = pick_child(heap, 2 * i + 1, n)
        if :array.get(i, heap) > :array.get(child, heap) do
swap(heap, i, child) |> sift_down(child, n)
else
heap
end
end

def pick_child(heap, left, n) do
if left + 1 < n and :array.get(left + 1, heap) < :array.get(left, heap) do
left + 1
else
left
end
end

def swap(heap, a, b) do
x = :array.get(a, heap)
heap = :array.set(a, :array.get(b, heap), heap)
:array.set(b, x, heap)
end
end
