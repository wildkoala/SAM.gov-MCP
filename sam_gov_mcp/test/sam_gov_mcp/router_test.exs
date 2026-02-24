defmodule SamGovMcp.RouterTest do
  use ExUnit.Case, async: true

  import Plug.Test
  alias SamGovMcp.Router

  test "routes /mcp requests through the plug pipeline" do
    conn = conn(:get, "/mcp")
    conn = Router.call(conn, Router.init([]))
    assert conn.status != nil
  end

  test "routes root requests through the plug pipeline" do
    conn = conn(:get, "/")
    conn = Router.call(conn, Router.init([]))
    assert conn.status != nil
  end
end
