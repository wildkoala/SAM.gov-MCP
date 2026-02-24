defmodule SamGovMcp.ClientTest do
  use ExUnit.Case, async: true

  alias SamGovMcp.Client
  alias SamGovMcp.Schema.SearchParams

  setup do
    bypass = Bypass.open()
    original_url = Application.get_env(:sam_gov_mcp, :sam_api_base_url)

    Application.put_env(
      :sam_gov_mcp,
      :sam_api_base_url,
      "http://localhost:#{bypass.port}/opportunities/v2/search"
    )

    on_exit(fn ->
      Application.put_env(:sam_gov_mcp, :sam_api_base_url, original_url)
    end)

    %{bypass: bypass}
  end

  defp default_params do
    %SearchParams{
      api_key: "test-key",
      posted_from: "01/01/2024",
      posted_to: "06/01/2024",
      limit: 10,
      offset: 0
    }
  end

  describe "search/1" do
    test "returns parsed response on success", %{bypass: bypass} do
      response_body = SamGovMcp.Fixtures.sample_search_response_json()

      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(response_body))
      end)

      assert {:ok, response} = Client.search(default_params())
      assert response.total_records == 1
      assert length(response.opportunities) == 1
      assert hd(response.opportunities).title == "Test Contracting Opportunity"
    end

    test "returns :unauthorized on 401", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        Plug.Conn.resp(conn, 401, "Unauthorized")
      end)

      assert {:error, :unauthorized} = Client.search(default_params())
    end

    test "returns :forbidden on 403", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        Plug.Conn.resp(conn, 403, "Forbidden")
      end)

      assert {:error, :forbidden} = Client.search(default_params())
    end

    test "returns :not_found on 404", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        Plug.Conn.resp(conn, 404, "Not Found")
      end)

      assert {:error, :not_found} = Client.search(default_params())
    end

    test "returns :rate_limited on 429", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        Plug.Conn.resp(conn, 429, "Too Many Requests")
      end)

      assert {:error, :rate_limited} = Client.search(default_params())
    end

    test "returns error tuple on unexpected status", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        Plug.Conn.resp(conn, 500, "Internal Server Error")
      end)

      assert {:error, {:unexpected_status, 500, _}} = Client.search(default_params())
    end

    test "returns error on connection failure", %{bypass: bypass} do
      Bypass.down(bypass)

      assert {:error, {:request_failed, _}} = Client.search(default_params())
    end

    test "decodes binary JSON body on 200", %{bypass: bypass} do
      response_body = SamGovMcp.Fixtures.sample_empty_response_json()

      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("text/plain")
        |> Plug.Conn.resp(200, Jason.encode!(response_body))
      end)

      assert {:ok, response} = Client.search(default_params())
      assert response.total_records == 0
    end

    test "returns :invalid_json on non-JSON binary body", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        conn
        |> Plug.Conn.put_resp_content_type("text/plain")
        |> Plug.Conn.resp(200, "not json at all")
      end)

      assert {:error, :invalid_json} = Client.search(default_params())
    end

    test "sends correct query parameters", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/opportunities/v2/search", fn conn ->
        conn = Plug.Conn.fetch_query_params(conn)
        assert conn.query_params["api_key"] == "test-key"
        assert conn.query_params["postedFrom"] == "01/01/2024"
        assert conn.query_params["postedTo"] == "06/01/2024"
        assert conn.query_params["limit"] == "10"
        assert conn.query_params["offset"] == "0"

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.resp(200, Jason.encode!(SamGovMcp.Fixtures.sample_empty_response_json()))
      end)

      assert {:ok, _} = Client.search(default_params())
    end
  end
end
