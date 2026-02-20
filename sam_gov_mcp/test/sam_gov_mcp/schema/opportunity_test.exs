defmodule SamGovMcp.Schema.OpportunityTest do
  use ExUnit.Case, async: true

  alias SamGovMcp.Schema.{
    Address,
    Award,
    Awardee,
    Link,
    Opportunity,
    PointOfContact,
    SearchResponse
  }

  describe "Opportunity.from_api/1" do
    test "parses a full opportunity from API JSON" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert opp.title == "Test Contracting Opportunity"
      assert opp.solicitation_number == "SOL-2024-001"
      assert opp.type == "Solicitation"
      assert opp.base_type == "Presolicitation"
      assert opp.posted_date == "2024-01-15 00:00:00"
      assert opp.archive_date == "2024-07-15"
      assert opp.archive_type == "autocustom"
      assert opp.response_deadline == "2024-03-15"
      assert opp.set_aside == "Total Small Business Set-Aside (FAR 19.5)"
      assert opp.set_aside_code == "SBA"
      assert opp.naics_code == "541512"
      assert opp.classification_code == "D306"
      assert opp.active == "Yes"
      assert opp.organization_type == "OFFICE"
      assert opp.ui_link == "https://sam.gov/opp/abc123/view"
    end

    test "parses award data" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert %Award{} = opp.award
      assert opp.award.number == "GS-35F-0001X"
      assert opp.award.amount == 1_500_000.00
      assert opp.award.date == "2024-02-01"

      assert %Awardee{} = opp.award.awardee
      assert opp.award.awardee.name == "Acme Federal Solutions LLC"
      assert opp.award.awardee.uei_sam == "025114695AST"

      assert %Address{} = opp.award.awardee.location
      assert opp.award.awardee.location.city_name == "Arlington"
      assert opp.award.awardee.location.state_code == "VA"
      assert opp.award.awardee.location.zip == "22201"
    end

    test "parses point of contact" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert [%PointOfContact{} = contact] = opp.point_of_contact
      assert contact.type == "primary"
      assert contact.fullname == "Jane Smith"
      assert contact.email == "jane.smith@gsa.gov"
      assert contact.phone == "202-555-0100"
    end

    test "parses place of performance" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert %Address{} = opp.place_of_performance
      assert opp.place_of_performance.city_name == "Washington"
      assert opp.place_of_performance.state_code == "DC"
      assert opp.place_of_performance.zip == "20405"
    end

    test "parses office address" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert %Address{} = opp.office_address
      assert opp.office_address.city_name == "Washington"
      assert opp.office_address.state_code == "DC"
      assert opp.office_address.zip == "20405"
    end

    test "parses links" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert [%Link{} = link] = opp.links
      assert link.rel == "self"
      assert link.href =~ "api.sam.gov"
    end

    test "parses resource links" do
      json = SamGovMcp.Fixtures.sample_opportunity_json()
      opp = Opportunity.from_api(json)

      assert [url] = opp.resource_links
      assert url =~ "download"
    end

    test "handles nil nested objects gracefully" do
      json = %{
        "title" => "Minimal Opportunity",
        "award" => nil,
        "pointOfContact" => nil,
        "placeOfPerformance" => nil,
        "officeAddress" => nil,
        "links" => nil,
        "resourceLinks" => nil
      }

      opp = Opportunity.from_api(json)

      assert opp.title == "Minimal Opportunity"
      assert opp.award == nil
      assert opp.point_of_contact == nil
      assert opp.place_of_performance == nil
      assert opp.office_address == nil
      assert opp.links == nil
      assert opp.resource_links == nil
    end
  end

  describe "SearchResponse.from_api/1" do
    test "parses a search response with opportunities" do
      json = SamGovMcp.Fixtures.sample_search_response_json()
      response = SearchResponse.from_api(json)

      assert response.total_records == 1
      assert response.limit == 10
      assert response.offset == 0
      assert length(response.opportunities) == 1
      assert hd(response.opportunities).title == "Test Contracting Opportunity"
    end

    test "parses an empty search response" do
      json = SamGovMcp.Fixtures.sample_empty_response_json()
      response = SearchResponse.from_api(json)

      assert response.total_records == 0
      assert response.opportunities == []
    end
  end
end
