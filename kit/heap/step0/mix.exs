defmodule SeHandson.MixProject do
  use Mix.Project

  def project do
    [
      app: :se_handson,
      version: "0.1.0",
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      # チームの規約：カバレッジは100%（下回ると mix test --cover が失敗する）
      test_coverage: [summary: [threshold: 100]]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [
      {:credo, "~> 1.7", only: :dev, runtime: false}
    ]
  end
end
