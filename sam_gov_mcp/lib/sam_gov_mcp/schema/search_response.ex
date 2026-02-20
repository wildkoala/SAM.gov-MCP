defmodule SamGovMcp.Schema.SearchResponse do
  alias SamGovMcp.Schema.Opportunity

  @type t :: %__MODULE__{
          total_records: non_neg_integer(),
          limit: non_neg_integer(),
          offset: non_neg_integer(),
          opportunities: [Opportunity.t()]
        }

  @derive Jason.Encoder
  defstruct [:total_records, :limit, :offset, opportunities: []]

  @spec from_api(map()) :: t()
  def from_api(data) when is_map(data) do
    opportunities =
      data
      |> Map.get("opportunitiesData", [])
      |> Enum.map(&Opportunity.from_api/1)

    %__MODULE__{
      total_records: data["totalRecords"] || 0,
      limit: data["limit"] || 0,
      offset: data["offset"] || 0,
      opportunities: opportunities
    }
  end
end
