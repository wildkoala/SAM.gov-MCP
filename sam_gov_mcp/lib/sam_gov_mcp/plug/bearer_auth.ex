defmodule SamGovMcp.Plug.BearerAuth do
  @moduledoc """
  Optional Bearer token authentication plug.

  When `MCP_AUTH_TOKEN` is configured, all requests must include a matching
  `Authorization: Bearer <token>` header. When not configured, all requests
  are allowed through (open access).

  This is required for LiteSkill compliance, which sends the configured
  `api_key` as a Bearer token in the Authorization header.
  """

  import Plug.Conn
  @behaviour Plug

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    case Application.get_env(:sam_gov_mcp, :mcp_auth_token) do
      nil -> conn
      "" -> conn
      expected_token -> verify_token(conn, expected_token)
    end
  end

  defp verify_token(conn, expected_token) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] when token == expected_token ->
        conn

      _ ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(401, Jason.encode!(%{"error" => "Unauthorized"}))
        |> halt()
    end
  end
end
