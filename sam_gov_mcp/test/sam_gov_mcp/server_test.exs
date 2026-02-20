defmodule SamGovMcp.ServerTest do
  use ExUnit.Case

  import Mox

  alias SamGovMcp.Schema.{Opportunity, SearchResponse}

  setup :verify_on_exit!

  setup do
    Application.put_env(:sam_gov_mcp, :sam_api_key, "test-api-key")
    :ok
  end

  defp sample_response do
    %SearchResponse{
      total_records: 1,
      limit: 10,
      offset: 0,
      opportunities: [
        %Opportunity{
          title: "Test Opportunity",
          solicitation_number: "SOL-001",
          type: "Solicitation",
          base_type: "Presolicitation",
          posted_date: "2024-01-15",
          active: "Yes",
          naics_code: "541512",
          set_aside: "SBA",
          full_parent_path_name: "GSA",
          ui_link: "https://sam.gov/opp/test/view"
        }
      ]
    }
  end

  defp empty_response do
    %SearchResponse{
      total_records: 0,
      limit: 10,
      offset: 0,
      opportunities: []
    }
  end

  describe "search_opportunities tool" do
    test "returns formatted results on success" do
      SamGovMcp.ClientMock
      |> expect(:search, fn params ->
        assert params.api_key == "test-api-key"
        assert params.posted_from == "01/01/2024"
        assert params.posted_to == "06/01/2024"
        assert params.title == "IT services"
        assert params.limit == 10
        assert params.offset == 0
        {:ok, sample_response()}
      end)

      frame = build_frame()

      args = %{
        posted_from: "01/01/2024",
        posted_to: "06/01/2024",
        keyword: "IT services"
      }

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert result =~ "Found 1 opportunities"
      assert result =~ "Test Opportunity"
      assert result =~ "SOL-001"
    end

    test "passes optional filters correctly" do
      SamGovMcp.ClientMock
      |> expect(:search, fn params ->
        assert params.ptype == "o"
        assert params.state == "CA"
        assert params.ncode == "541512"
        assert params.type_of_set_aside == "SBA"
        {:ok, sample_response()}
      end)

      frame = build_frame()

      args = %{
        posted_from: "01/01/2024",
        posted_to: "06/01/2024",
        ptype: "o",
        state: "CA",
        naics_code: "541512",
        set_aside: "SBA"
      }

      assert {:reply, _result, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)
    end

    test "returns error message on API failure" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params ->
        {:error, :unauthorized}
      end)

      frame = build_frame()

      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, message, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "Authentication failed"
    end
  end

  describe "get_opportunity tool" do
    test "returns detailed opportunity by notice_id" do
      SamGovMcp.ClientMock
      |> expect(:search, fn params ->
        assert params.noticeid == "abc123"
        assert params.limit == 1
        {:ok, sample_response()}
      end)

      frame = build_frame()
      args = %{notice_id: "abc123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Test Opportunity"
      assert result =~ "SOL-001"
    end

    test "returns detailed opportunity by solicitation_number" do
      SamGovMcp.ClientMock
      |> expect(:search, fn params ->
        assert params.solnum == "SOL-001"
        assert params.limit == 1
        {:ok, sample_response()}
      end)

      frame = build_frame()
      args = %{solicitation_number: "SOL-001"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Test Opportunity"
    end

    test "returns error when neither notice_id nor solicitation_number provided" do
      frame = build_frame()
      args = %{}

      assert {:error, message, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert message =~ "Either notice_id or solicitation_number is required"
    end

    test "returns error when no opportunity found" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params ->
        {:ok, empty_response()}
      end)

      frame = build_frame()
      args = %{notice_id: "nonexistent"}

      assert {:error, message, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert message =~ "No opportunity found"
    end
  end

  defp build_frame do
    %Hermes.Server.Frame{
      assigns: %{},
      initialized: true,
      private: %{},
      request: nil,
      transport: nil
    }
  end
end
