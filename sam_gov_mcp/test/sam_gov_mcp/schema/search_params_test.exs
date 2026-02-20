defmodule SamGovMcp.Schema.SearchParamsTest do
  use ExUnit.Case, async: true

  alias SamGovMcp.Schema.SearchParams

  describe "to_query_params/1" do
    test "converts all fields to query params" do
      params = %SearchParams{
        api_key: "test-key",
        ptype: "o",
        solnum: "SOL-001",
        noticeid: "NOTICE-001",
        title: "test search",
        posted_from: "01/01/2024",
        posted_to: "06/01/2024",
        state: "CA",
        zip: "90210",
        organization_code: "ORG001",
        organization_name: "Test Org",
        type_of_set_aside: "SBA",
        type_of_set_aside_description: "Total Small Business",
        ncode: "541512",
        ccode: "D306",
        rdl_from: "02/01/2024",
        rdl_to: "05/01/2024",
        limit: 25,
        offset: 10
      }

      result = SearchParams.to_query_params(params)

      assert {"api_key", "test-key"} in result
      assert {"ptype", "o"} in result
      assert {"solnum", "SOL-001"} in result
      assert {"noticeid", "NOTICE-001"} in result
      assert {"title", "test search"} in result
      assert {"postedFrom", "01/01/2024"} in result
      assert {"postedTo", "06/01/2024"} in result
      assert {"state", "CA"} in result
      assert {"zip", "90210"} in result
      assert {"organizationCode", "ORG001"} in result
      assert {"organizationName", "Test Org"} in result
      assert {"typeOfSetAside", "SBA"} in result
      assert {"typeOfSetAsideDescription", "Total Small Business"} in result
      assert {"ncode", "541512"} in result
      assert {"ccode", "D306"} in result
      assert {"rdlfrom", "02/01/2024"} in result
      assert {"rdlto", "05/01/2024"} in result
      assert {"limit", "25"} in result
      assert {"offset", "10"} in result
    end

    test "excludes nil fields" do
      params = %SearchParams{
        api_key: "test-key",
        posted_from: "01/01/2024",
        posted_to: "06/01/2024",
        limit: 10,
        offset: 0
      }

      result = SearchParams.to_query_params(params)

      assert length(result) == 5
      assert {"api_key", "test-key"} in result
      assert {"postedFrom", "01/01/2024"} in result
      assert {"postedTo", "06/01/2024"} in result
      assert {"limit", "10"} in result
      assert {"offset", "0"} in result
    end

    test "returns empty list for empty params" do
      params = %SearchParams{}
      result = SearchParams.to_query_params(params)
      assert result == []
    end
  end
end
