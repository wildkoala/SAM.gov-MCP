defmodule SamGovMcp.SchemaTest do
  use ExUnit.Case, async: true

  alias SamGovMcp.Schema.{Awardee, Link, PointOfContact}

  describe "Awardee.from_api/1" do
    test "returns nil for nil input" do
      assert Awardee.from_api(nil) == nil
    end

    test "parses map input" do
      data = %{"name" => "Acme", "ueiSAM" => "ABC123", "location" => nil}
      result = Awardee.from_api(data)
      assert result.name == "Acme"
      assert result.uei_sam == "ABC123"
      assert result.location == nil
    end
  end

  describe "Link.from_api/1" do
    test "returns nil for nil input" do
      assert Link.from_api(nil) == nil
    end

    test "parses map input" do
      data = %{"rel" => "self", "href" => "https://example.com"}
      result = Link.from_api(data)
      assert result.rel == "self"
      assert result.href == "https://example.com"
    end
  end

  describe "PointOfContact.from_api/1" do
    test "returns nil for nil input" do
      assert PointOfContact.from_api(nil) == nil
    end

    test "parses map input" do
      data = %{
        "type" => "primary",
        "title" => "CO",
        "fullname" => "Jane",
        "email" => "jane@test.com",
        "phone" => "555-0100",
        "fax" => "555-0101",
        "additionalInfo" => %{"note" => "test"}
      }

      result = PointOfContact.from_api(data)
      assert result.type == "primary"
      assert result.fullname == "Jane"
      assert result.email == "jane@test.com"
    end
  end
end
