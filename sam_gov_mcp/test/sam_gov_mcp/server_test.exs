defmodule SamGovMcp.ServerTest do
  use ExUnit.Case

  import Mox

  alias SamGovMcp.Schema.{
    Address,
    Award,
    Awardee,
    Link,
    Opportunity,
    PointOfContact,
    SearchResponse
  }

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

  describe "init/2" do
    test "registers tools and returns ok" do
      frame = build_frame()
      assert {:ok, new_frame} = SamGovMcp.Server.init(%{}, frame)
      assert new_frame != nil
    end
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

      assert {:error, %{message: message}, _frame} =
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

      assert {:error, %{message: message}, _frame} =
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

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert message =~ "No opportunity found"
    end
  end

  defp detailed_response do
    %SearchResponse{
      total_records: 1,
      limit: 1,
      offset: 0,
      opportunities: [
        %Opportunity{
          title: "Detailed Opportunity",
          solicitation_number: "SOL-DETAIL",
          type: "Solicitation",
          base_type: "Presolicitation",
          posted_date: "2024-01-15",
          archive_date: "2024-07-15",
          response_deadline: "2024-03-15",
          active: "Yes",
          set_aside: "SBA",
          set_aside_code: "SBA",
          naics_code: "541512",
          classification_code: "D306",
          organization_type: "OFFICE",
          full_parent_path_name: "GSA",
          ui_link: "https://sam.gov/opp/test/view",
          description_url: "https://api.sam.gov/desc",
          additional_info_link: "https://sam.gov/additional",
          award: %Award{
            number: "GS-35F-0001X",
            amount: 1_500_000.00,
            date: "2024-02-01",
            awardee: %Awardee{
              name: "Acme Federal Solutions",
              uei_sam: "025114695AST",
              location: %Address{city_name: "Arlington", state_code: "VA", zip: "22201"}
            }
          },
          point_of_contact: [
            %PointOfContact{
              type: "primary",
              fullname: "Jane Smith",
              email: "jane@gsa.gov",
              phone: "202-555-0100"
            }
          ],
          place_of_performance: %Address{
            city_name: "Washington",
            state_code: "DC",
            zip: "20405",
            country_name: "United States"
          },
          links: [%Link{rel: "self", href: "https://api.sam.gov/self"}]
        }
      ]
    }
  end

  defp minimal_opportunity_response do
    %SearchResponse{
      total_records: 1,
      limit: 10,
      offset: 0,
      opportunities: [
        %Opportunity{
          title: "Minimal Opportunity",
          solicitation_number: nil,
          ui_link: nil,
          award: nil,
          point_of_contact: [],
          place_of_performance: nil
        }
      ]
    }
  end

  describe "search_opportunities formatting" do
    test "formats opportunity without ui_link" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params ->
        {:ok, minimal_opportunity_response()}
      end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert result =~ "Minimal Opportunity"
      refute result =~ "Link:"
    end

    test "returns error on forbidden" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, :forbidden} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "Access forbidden"
    end

    test "returns error on not_found" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, :not_found} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "not found"
    end

    test "returns error on rate_limited" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, :rate_limited} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "Rate limited"
    end

    test "returns error on unexpected_status" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, {:unexpected_status, 500, "error"}} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "unexpected status 500"
    end

    test "returns error on request_failed" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, {:request_failed, :econnrefused}} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "Request to SAM.gov failed"
    end

    test "returns error on unknown error" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, :something_weird} end)

      frame = build_frame()
      args = %{posted_from: "01/01/2024", posted_to: "06/01/2024"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("search_opportunities", args, frame)

      assert message =~ "An error occurred"
    end
  end

  describe "get_opportunity detail formatting" do
    test "formats full detail with award, contacts, address, and links" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:ok, detailed_response()} end)

      frame = build_frame()
      args = %{notice_id: "abc123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Detailed Opportunity"
      assert result =~ "Award Information"
      assert result =~ "GS-35F-0001X"
      assert result =~ "$1500000.00"
      assert result =~ "Acme Federal Solutions"
      assert result =~ "025114695AST"
      assert result =~ "Points of Contact"
      assert result =~ "Jane Smith"
      assert result =~ "Washington, DC, 20405, United States"
      assert result =~ "Links"
      assert result =~ "sam.gov/opp/test/view"
      assert result =~ "api.sam.gov/desc"
      assert result =~ "sam.gov/additional"
    end

    test "formats detail with minimal data (no award, no contacts, no address)" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:ok, minimal_opportunity_response()} end)

      frame = build_frame()
      args = %{notice_id: "min123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Minimal Opportunity"
      refute result =~ "Award Information"
      refute result =~ "Points of Contact"
      refute result =~ "Links"
    end

    test "formats award without awardee" do
      response = %SearchResponse{
        total_records: 1,
        limit: 1,
        offset: 0,
        opportunities: [
          %Opportunity{
            title: "Award No Awardee",
            award: %Award{number: "AW-001", amount: 50000.0, date: "2024-01-01", awardee: nil},
            point_of_contact: nil,
            place_of_performance: nil
          }
        ]
      }

      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:ok, response} end)

      frame = build_frame()
      args = %{notice_id: "aw123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Award Information"
      assert result =~ "AW-001"
      refute result =~ "Awardee:"
    end

    test "formats amount as N/A when nil" do
      response = %SearchResponse{
        total_records: 1,
        limit: 1,
        offset: 0,
        opportunities: [
          %Opportunity{
            title: "Nil Amount",
            award: %Award{number: "AW-002", amount: nil, date: nil, awardee: nil}
          }
        ]
      }

      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:ok, response} end)

      frame = build_frame()
      args = %{notice_id: "na123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "**Amount:** N/A"
    end

    test "formats detail with empty address (all nil fields)" do
      response = %SearchResponse{
        total_records: 1,
        limit: 1,
        offset: 0,
        opportunities: [
          %Opportunity{
            title: "Empty Address Opp",
            place_of_performance: %Address{
              city_name: nil,
              state_code: nil,
              state_name: nil,
              zip: nil,
              country_name: nil
            }
          }
        ]
      }

      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:ok, response} end)

      frame = build_frame()
      args = %{notice_id: "ea123"}

      assert {:reply, result, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert result =~ "Empty Address Opp"
      refute result =~ "Place of Performance"
    end

    test "returns error on API failure in get_opportunity" do
      SamGovMcp.ClientMock
      |> expect(:search, fn _params -> {:error, :rate_limited} end)

      frame = build_frame()
      args = %{notice_id: "fail123"}

      assert {:error, %{message: message}, _frame} =
               SamGovMcp.Server.handle_tool_call("get_opportunity", args, frame)

      assert message =~ "Rate limited"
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
