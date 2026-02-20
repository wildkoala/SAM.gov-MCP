defmodule SamGovMcp.Plug.BearerAuthTest do
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  alias SamGovMcp.Plug.BearerAuth

  setup do
    original = Application.get_env(:sam_gov_mcp, :mcp_auth_token)
    on_exit(fn -> Application.put_env(:sam_gov_mcp, :mcp_auth_token, original) end)
    :ok
  end

  describe "when no auth token is configured" do
    test "allows all requests through" do
      Application.put_env(:sam_gov_mcp, :mcp_auth_token, nil)

      conn =
        :post
        |> conn("/mcp", "")
        |> BearerAuth.call(BearerAuth.init([]))

      refute conn.halted
    end

    test "allows requests when token is empty string" do
      Application.put_env(:sam_gov_mcp, :mcp_auth_token, "")

      conn =
        :post
        |> conn("/mcp", "")
        |> BearerAuth.call(BearerAuth.init([]))

      refute conn.halted
    end
  end

  describe "when auth token is configured" do
    setup do
      Application.put_env(:sam_gov_mcp, :mcp_auth_token, "secret-token-123")
      :ok
    end

    test "allows requests with valid Bearer token" do
      conn =
        :post
        |> conn("/mcp", "")
        |> put_req_header("authorization", "Bearer secret-token-123")
        |> BearerAuth.call(BearerAuth.init([]))

      refute conn.halted
    end

    test "rejects requests with wrong Bearer token" do
      conn =
        :post
        |> conn("/mcp", "")
        |> put_req_header("authorization", "Bearer wrong-token")
        |> BearerAuth.call(BearerAuth.init([]))

      assert conn.halted
      assert conn.status == 401
    end

    test "rejects requests with no Authorization header" do
      conn =
        :post
        |> conn("/mcp", "")
        |> BearerAuth.call(BearerAuth.init([]))

      assert conn.halted
      assert conn.status == 401
    end

    test "rejects requests with non-Bearer auth scheme" do
      conn =
        :post
        |> conn("/mcp", "")
        |> put_req_header("authorization", "Basic dXNlcjpwYXNz")
        |> BearerAuth.call(BearerAuth.init([]))

      assert conn.halted
      assert conn.status == 401
    end
  end
end
