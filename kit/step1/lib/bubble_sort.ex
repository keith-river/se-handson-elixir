defmodule BubbleSort do
def sort(list) do
loop(list, length(list))
end

def loop(list, count) do
if count == 0 do
list
else
  loop(pass(list), count - 1)
end
end

def pass([a, b | rest]) when a < b do
[b | pass([a | rest])]
end
def pass([a, b | rest]) do
        [a | pass([b | rest])]
end
def pass(other), do: other
end
