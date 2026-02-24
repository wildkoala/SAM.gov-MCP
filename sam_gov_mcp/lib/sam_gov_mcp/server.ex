defmodule SamGovMcp.Server do
  use Hermes.Server,
    name: "sam-gov-mcp",
    version: "0.1.0",
    capabilities: [:tools]

  require Logger

  alias Hermes.MCP.Error
  alias SamGovMcp.Client
  alias SamGovMcp.Schema.SearchParams

  @impl true
  def init(_client_info, frame) do
    {:ok,
     frame
     |> register_tool("search_opportunities",
       description: "Search for federal contracting opportunities on SAM.gov",
       input_schema: %{
         posted_from:
           {:required, :string,
            description:
              "Start date for posted date range (MM/dd/yyyy). Required. Max 1 year range."},
         posted_to:
           {:required, :string,
            description:
              "End date for posted date range (MM/dd/yyyy). Required. Max 1 year range."},
         keyword:
           {:optional, :string, description: "Search keyword to filter by opportunity title"},
         ptype:
           {:optional, :string,
            description:
              "Procurement type code: u=Justification, p=Pre-solicitation, a=Award, r=Sources Sought, s=Special Notice, o=Solicitation, g=Sale of Surplus, k=Combined Synopsis/Solicitation, i=Intent to Bundle"},
         state:
           {:optional, :string, description: "Place of performance state code (e.g. 'CA', 'NY')"},
         zip: {:optional, :string, description: "Place of performance ZIP code"},
         naics_code: {:optional, :string, description: "NAICS code (up to 6 digits)"},
         classification_code: {:optional, :string, description: "Classification code"},
         set_aside:
           {:optional, :string,
            description: "Set-aside code (e.g. SBA, 8A, HZC, SDVOSBC, WOSB, EDWOSB, VSA)"},
         organization_code: {:optional, :string, description: "Organization code"},
         organization_name:
           {:optional, :string, description: "Organization name (supports general search)"},
         solicitation_number: {:optional, :string, description: "Solicitation number"},
         notice_id: {:optional, :string, description: "Notice ID"},
         rdl_from: {:optional, :string, description: "Response deadline from date (MM/dd/yyyy)"},
         rdl_to: {:optional, :string, description: "Response deadline to date (MM/dd/yyyy)"},
         limit:
           {:optional, :integer, description: "Number of records per page (max 1000, default 10)"},
         offset: {:optional, :integer, description: "Page offset (default 0)"}
       }
     )
     |> register_tool("get_opportunity",
       description:
         "Get a specific federal contracting opportunity by notice ID or solicitation number",
       input_schema: %{
         notice_id: {:optional, :string, description: "The notice ID of the opportunity"},
         solicitation_number:
           {:optional, :string, description: "The solicitation number of the opportunity"}
       }
     )}
  end

  @impl true
  def handle_tool_call("search_opportunities", args, frame) do
    api_key = Application.get_env(:sam_gov_mcp, :sam_api_key)

    params = %SearchParams{
      api_key: api_key,
      posted_from: args[:posted_from],
      posted_to: args[:posted_to],
      title: args[:keyword],
      ptype: args[:ptype],
      state: args[:state],
      zip: args[:zip],
      ncode: args[:naics_code],
      ccode: args[:classification_code],
      type_of_set_aside: args[:set_aside],
      organization_code: args[:organization_code],
      organization_name: args[:organization_name],
      solnum: args[:solicitation_number],
      noticeid: args[:notice_id],
      rdl_from: args[:rdl_from],
      rdl_to: args[:rdl_to],
      limit: args[:limit] || 10,
      offset: args[:offset] || 0
    }

    case Client.impl().search(params) do
      {:ok, response} ->
        {:reply, format_search_response(response), frame}

      {:error, reason} ->
        {:error, Error.execution(format_error(reason)), frame}
    end
  end

  def handle_tool_call("get_opportunity", args, frame) do
    notice_id = args[:notice_id]
    solnum = args[:solicitation_number]

    if is_nil(notice_id) and is_nil(solnum) do
      {:error, Error.execution("Either notice_id or solicitation_number is required"), frame}
    else
      api_key = Application.get_env(:sam_gov_mcp, :sam_api_key)

      today = Date.utc_today()
      one_year_ago = Date.add(today, -365)

      params = %SearchParams{
        api_key: api_key,
        noticeid: notice_id,
        solnum: solnum,
        posted_from: format_date(one_year_ago),
        posted_to: format_date(today),
        limit: 1,
        offset: 0
      }

      case Client.impl().search(params) do
        {:ok, response} ->
          case response.opportunities do
            [opportunity | _] ->
              {:reply, format_opportunity_detail(opportunity), frame}

            [] ->
              {:error, Error.execution("No opportunity found matching the given criteria"), frame}
          end

        {:error, reason} ->
          {:error, Error.execution(format_error(reason)), frame}
      end
    end
  end

  defp format_date(%Date{} = date) do
    "#{String.pad_leading(to_string(date.month), 2, "0")}/#{String.pad_leading(to_string(date.day), 2, "0")}/#{date.year}"
  end

  defp format_search_response(response) do
    header =
      "Found #{response.total_records} opportunities (showing #{length(response.opportunities)} results, offset #{response.offset}):\n\n"

    opportunities =
      response.opportunities
      |> Enum.with_index(1)
      |> Enum.map_join("\n---\n", fn {opp, idx} ->
        format_opportunity_summary(opp, idx)
      end)

    header <> opportunities
  end

  defp format_opportunity_summary(opp, idx) do
    lines = [
      "#{idx}. #{opp.title || "Untitled"}",
      "   Solicitation: #{opp.solicitation_number || "N/A"}",
      "   Type: #{opp.type || "N/A"} | Posted: #{opp.posted_date || "N/A"}",
      "   Set-Aside: #{opp.set_aside || "None"} | NAICS: #{opp.naics_code || "N/A"}",
      "   Organization: #{opp.full_parent_path_name || "N/A"}",
      "   Active: #{opp.active || "N/A"}"
    ]

    lines = if opp.ui_link, do: lines ++ ["   Link: #{opp.ui_link}"], else: lines
    Enum.join(lines, "\n")
  end

  defp format_opportunity_detail(opp) do
    sections = [
      "# #{opp.title || "Untitled"}",
      "",
      "**Solicitation Number:** #{opp.solicitation_number || "N/A"}",
      "**Type:** #{opp.type || "N/A"} (Base: #{opp.base_type || "N/A"})",
      "**Posted Date:** #{opp.posted_date || "N/A"}",
      "**Archive Date:** #{opp.archive_date || "N/A"}",
      "**Response Deadline:** #{opp.response_deadline || "N/A"}",
      "**Active:** #{opp.active || "N/A"}",
      "**Set-Aside:** #{opp.set_aside || "None"} (#{opp.set_aside_code || "N/A"})",
      "**NAICS Code:** #{opp.naics_code || "N/A"}",
      "**Classification Code:** #{opp.classification_code || "N/A"}",
      "**Organization:** #{opp.full_parent_path_name || "N/A"}",
      "**Organization Type:** #{opp.organization_type || "N/A"}"
    ]

    sections =
      sections ++
        format_award_section(opp.award) ++
        format_contacts_section(opp.point_of_contact) ++
        format_address_section("Place of Performance", opp.place_of_performance) ++
        format_links_section(opp)

    Enum.join(sections, "\n")
  end

  defp format_award_section(nil), do: []

  defp format_award_section(award) do
    lines = [
      "",
      "## Award Information",
      "**Award Number:** #{award.number || "N/A"}",
      "**Amount:** #{format_amount(award.amount)}",
      "**Date:** #{award.date || "N/A"}"
    ]

    case award.awardee do
      nil ->
        lines

      awardee ->
        lines ++
          [
            "**Awardee:** #{awardee.name || "N/A"}",
            "**UEI SAM:** #{awardee.uei_sam || "N/A"}"
          ]
    end
  end

  defp format_amount(nil), do: "N/A"

  defp format_amount(amount) when is_number(amount),
    do: "$#{:erlang.float_to_binary(amount / 1, decimals: 2)}"

  defp format_contacts_section(nil), do: []
  defp format_contacts_section([]), do: []

  defp format_contacts_section(contacts) do
    ["", "## Points of Contact"] ++
      Enum.flat_map(contacts, fn contact ->
        [
          "- **#{contact.type || "Contact"}:** #{contact.fullname || "N/A"} | #{contact.email || "N/A"} | #{contact.phone || "N/A"}"
        ]
      end)
  end

  defp format_address_section(_label, nil), do: []

  defp format_address_section(label, addr) do
    parts =
      [addr.city_name, addr.state_code || addr.state_name, addr.zip, addr.country_name]
      |> Enum.reject(&is_nil/1)
      |> Enum.join(", ")

    if parts == "", do: [], else: ["", "**#{label}:** #{parts}"]
  end

  defp format_links_section(opp) do
    links = []
    links = if opp.ui_link, do: links ++ ["**SAM.gov Link:** #{opp.ui_link}"], else: links

    links =
      if opp.description_url,
        do: links ++ ["**Description:** #{opp.description_url}"],
        else: links

    links =
      if opp.additional_info_link,
        do: links ++ ["**Additional Info:** #{opp.additional_info_link}"],
        else: links

    case links do
      [] -> []
      _ -> ["", "## Links" | links]
    end
  end

  defp format_error(:unauthorized), do: "Authentication failed. Check your SAM_API_KEY."

  defp format_error(:forbidden),
    do: "Access forbidden. Your API key may lack required permissions."

  defp format_error(:not_found), do: "SAM.gov API endpoint not found."
  defp format_error(:rate_limited), do: "Rate limited by SAM.gov API. Please try again later."

  defp format_error({:unexpected_status, status, _body}),
    do: "SAM.gov API returned unexpected status #{status}."

  defp format_error({:request_failed, reason}),
    do: "Request to SAM.gov failed: #{inspect(reason)}"

  defp format_error(reason), do: "An error occurred: #{inspect(reason)}"
end
