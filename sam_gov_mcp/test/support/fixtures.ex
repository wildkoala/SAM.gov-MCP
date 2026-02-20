defmodule SamGovMcp.Fixtures do
  def sample_opportunity_json do
    %{
      "title" => "Test Contracting Opportunity",
      "solicitationNumber" => "SOL-2024-001",
      "type" => "Solicitation",
      "baseType" => "Presolicitation",
      "postedDate" => "2024-01-15 00:00:00",
      "archiveDate" => "2024-07-15",
      "archiveType" => "autocustom",
      "responseDeadLine" => "2024-03-15",
      "typeOfSetAside" => "Total Small Business Set-Aside (FAR 19.5)",
      "typeOfSetAsideDescription" => "SBA",
      "naicsCode" => "541512",
      "classificationCode" => "D306",
      "active" => "Yes",
      "description" => "https://api.sam.gov/opportunities/v2/search?noticeid=abc123&api_key=",
      "uiLink" => "https://sam.gov/opp/abc123/view",
      "additionalInfoLink" => nil,
      "organizationType" => "OFFICE",
      "fullParentPathName" =>
        "GENERAL SERVICES ADMINISTRATION.FEDERAL ACQUISITION SERVICE.GSA/FAS CENTER FOR IT SCHEDULE PROGRAMS",
      "fullParentPathCode" => "047.4732.47QTCA",
      "award" => %{
        "number" => "GS-35F-0001X",
        "amount" => 1_500_000.00,
        "date" => "2024-02-01",
        "awardee" => %{
          "name" => "Acme Federal Solutions LLC",
          "ueiSAM" => "025114695AST",
          "location" => %{
            "streetAddress" => "123 Federal Way",
            "streetAddress2" => "Suite 100",
            "city" => %{"code" => "12345", "name" => "Arlington"},
            "state" => %{"code" => "VA", "name" => "Virginia"},
            "country" => %{"code" => "US", "name" => "United States"},
            "zip" => "22201"
          }
        }
      },
      "pointOfContact" => [
        %{
          "type" => "primary",
          "title" => "Contracting Officer",
          "fullname" => "Jane Smith",
          "email" => "jane.smith@gsa.gov",
          "phone" => "202-555-0100",
          "fax" => "202-555-0101",
          "additionalInfo" => %{"content" => "Business hours only"}
        }
      ],
      "placeOfPerformance" => %{
        "streetAddress" => "1800 F Street NW",
        "city" => %{"code" => "11001", "name" => "Washington"},
        "state" => %{"code" => "DC", "name" => "District of Columbia"},
        "country" => %{"code" => "US", "name" => "United States"},
        "zip" => "20405"
      },
      "officeAddress" => %{
        "city" => "Washington",
        "state" => "DC",
        "zipcode" => "20405"
      },
      "resourceLinks" => [
        "https://sam.gov/api/prod/opps/v3/opportunities/resources/files/abc123/download"
      ],
      "links" => [
        %{
          "rel" => "self",
          "href" => "https://api.sam.gov/opportunities/v2/search?noticeid=abc123"
        }
      ]
    }
  end

  def sample_search_response_json do
    %{
      "totalRecords" => 1,
      "limit" => 10,
      "offset" => 0,
      "opportunitiesData" => [sample_opportunity_json()]
    }
  end

  def sample_empty_response_json do
    %{
      "totalRecords" => 0,
      "limit" => 10,
      "offset" => 0,
      "opportunitiesData" => []
    }
  end
end
