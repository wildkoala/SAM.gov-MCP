defmodule SamGovMcp.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    port = Application.get_env(:sam_gov_mcp, :port, 4000)

    children = [
      Hermes.Server.Registry,
      {SamGovMcp.Server, transport: :streamable_http},
      {Bandit, plug: SamGovMcp.Router, port: port, ip: {127, 0, 0, 1}}
    ]

    opts = [strategy: :one_for_one, name: SamGovMcp.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
