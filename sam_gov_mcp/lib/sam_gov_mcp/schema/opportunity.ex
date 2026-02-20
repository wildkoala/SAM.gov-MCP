defmodule SamGovMcp.Schema.Opportunity do
  alias SamGovMcp.Schema.{Address, Award, Link, PointOfContact}

  @type t :: %__MODULE__{
          title: String.t() | nil,
          solicitation_number: String.t() | nil,
          type: String.t() | nil,
          base_type: String.t() | nil,
          posted_date: String.t() | nil,
          archive_date: String.t() | nil,
          archive_type: String.t() | nil,
          response_deadline: String.t() | nil,
          set_aside: String.t() | nil,
          set_aside_code: String.t() | nil,
          naics_code: String.t() | nil,
          classification_code: String.t() | nil,
          active: String.t() | nil,
          description_url: String.t() | nil,
          ui_link: String.t() | nil,
          additional_info_link: String.t() | nil,
          organization_type: String.t() | nil,
          full_parent_path_name: String.t() | nil,
          full_parent_path_code: String.t() | nil,
          award: Award.t() | nil,
          point_of_contact: [PointOfContact.t()] | nil,
          place_of_performance: Address.t() | nil,
          office_address: Address.t() | nil,
          resource_links: [String.t()] | nil,
          links: [Link.t()] | nil
        }

  @derive Jason.Encoder
  defstruct [
    :title,
    :solicitation_number,
    :type,
    :base_type,
    :posted_date,
    :archive_date,
    :archive_type,
    :response_deadline,
    :set_aside,
    :set_aside_code,
    :naics_code,
    :classification_code,
    :active,
    :description_url,
    :ui_link,
    :additional_info_link,
    :organization_type,
    :full_parent_path_name,
    :full_parent_path_code,
    :award,
    :point_of_contact,
    :place_of_performance,
    :office_address,
    :resource_links,
    :links
  ]

  @spec from_api(map()) :: t()
  def from_api(data) when is_map(data) do
    %__MODULE__{
      title: data["title"],
      solicitation_number: data["solicitationNumber"],
      type: data["type"],
      base_type: data["baseType"],
      posted_date: data["postedDate"],
      archive_date: data["archiveDate"],
      archive_type: data["archiveType"],
      response_deadline: data["responseDeadLine"],
      set_aside: data["typeOfSetAside"],
      set_aside_code: data["typeOfSetAsideDescription"],
      naics_code: data["naicsCode"],
      classification_code: data["classificationCode"],
      active: data["active"],
      description_url: data["description"],
      ui_link: data["uiLink"],
      additional_info_link: data["additionalInfoLink"],
      organization_type: data["organizationType"],
      full_parent_path_name: data["fullParentPathName"],
      full_parent_path_code: data["fullParentPathCode"],
      award: Award.from_api(data["award"]),
      point_of_contact: parse_contacts(data["pointOfContact"]),
      place_of_performance: Address.from_api(data["placeOfPerformance"]),
      office_address: parse_office_address(data["officeAddress"]),
      resource_links: data["resourceLinks"],
      links: parse_links(data["links"])
    }
  end

  defp parse_contacts(nil), do: nil

  defp parse_contacts(contacts) when is_list(contacts),
    do: Enum.map(contacts, &PointOfContact.from_api/1)

  defp parse_links(nil), do: nil
  defp parse_links(links) when is_list(links), do: Enum.map(links, &Link.from_api/1)

  defp parse_office_address(nil), do: nil

  defp parse_office_address(data) when is_map(data) do
    %Address{
      city_name: data["city"],
      state_code: data["state"],
      zip: data["zipcode"] || data["zip"]
    }
  end
end
