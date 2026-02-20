defmodule SamGovMcp.Router do
  use Plug.Router

  plug(SamGovMcp.Plug.BearerAuth)
  plug(:match)
  plug(:dispatch)

  forward("/mcp",
    to: Hermes.Server.Transport.StreamableHTTP.Plug,
    init_opts: [server: SamGovMcp.Server]
  )

  forward("/",
    to: Hermes.Server.Transport.StreamableHTTP.Plug,
    init_opts: [server: SamGovMcp.Server]
  )
end
