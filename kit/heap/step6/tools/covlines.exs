# gcov 風に、ソースの各行が何回実行されたかを表示する。
# 使い方: mix test --cover --export-coverage default
#         mix run --no-start tools/covlines.exs BubbleSort lib/bubble_sort.ex
[module_name, source_path] = System.argv()
module = Module.concat([module_name])

Mix.ensure_application!(:tools)

# :cover が出す「Analysis includes data from ...」の行を表示しない
{:ok, quiet_io} = StringIO.open("")
terminal = Process.group_leader()
Process.group_leader(self(), quiet_io)
:cover.start()
:ok = :cover.import(~c"cover/default.coverdata")
{:ok, calls} = :cover.analyse(module, :calls, :line)
Process.group_leader(self(), terminal)

counts =
  for {{^module, line}, count} <- calls, line > 0, into: %{} do
    {line, count}
  end

source = source_path |> File.read!() |> String.split("\n")
source = if List.last(source) == "", do: Enum.drop(source, -1), else: source

for {text, index} <- Enum.with_index(source, 1) do
  mark =
    case Map.get(counts, index) do
      nil -> "-"
      0 -> "#####"
      count -> Integer.to_string(count)
    end

  IO.puts(
    String.pad_leading(mark, 9) <>
      ":" <> String.pad_leading(Integer.to_string(index), 4) <> ":" <> text
  )
end

total = map_size(counts)
covered = Enum.count(counts, fn {_line, count} -> count > 0 end)
percent = if total == 0, do: 0.0, else: covered * 100 / total

IO.puts(
  "\nLines executed:" <>
    :erlang.float_to_binary(percent, decimals: 2) <> "% of #{total}"
)
