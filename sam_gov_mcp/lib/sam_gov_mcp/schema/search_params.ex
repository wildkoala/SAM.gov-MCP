defmodule SamGovMcp.Schema.SearchParams do
  @type t :: %__MODULE__{
          api_key: String.t() | nil,
          ptype: String.t() | nil,
          solnum: String.t() | nil,
          noticeid: String.t() | nil,
          title: String.t() | nil,
          posted_from: String.t() | nil,
          posted_to: String.t() | nil,
          state: String.t() | nil,
          zip: String.t() | nil,
          organization_code: String.t() | nil,
          organization_name: String.t() | nil,
          type_of_set_aside: String.t() | nil,
          type_of_set_aside_description: String.t() | nil,
          ncode: String.t() | nil,
          ccode: String.t() | nil,
          rdl_from: String.t() | nil,
          rdl_to: String.t() | nil,
          limit: integer() | nil,
          offset: integer() | nil
        }

  defstruct [
    :api_key,
    :ptype,
    :solnum,
    :noticeid,
    :title,
    :posted_from,
    :posted_to,
    :state,
    :zip,
    :organization_code,
    :organization_name,
    :type_of_set_aside,
    :type_of_set_aside_description,
    :ncode,
    :ccode,
    :rdl_from,
    :rdl_to,
    :limit,
    :offset
  ]

  @field_to_param %{
    api_key: "api_key",
    ptype: "ptype",
    solnum: "solnum",
    noticeid: "noticeid",
    title: "title",
    posted_from: "postedFrom",
    posted_to: "postedTo",
    state: "state",
    zip: "zip",
    organization_code: "organizationCode",
    organization_name: "organizationName",
    type_of_set_aside: "typeOfSetAside",
    type_of_set_aside_description: "typeOfSetAsideDescription",
    ncode: "ncode",
    ccode: "ccode",
    rdl_from: "rdlfrom",
    rdl_to: "rdlto",
    limit: "limit",
    offset: "offset"
  }

  @spec to_query_params(t()) :: [{String.t(), String.t()}]
  def to_query_params(%__MODULE__{} = params) do
    params
    |> Map.from_struct()
    |> Enum.reduce([], fn {field, value}, acc ->
      if is_nil(value) do
        acc
      else
        param_name = Map.fetch!(@field_to_param, field)
        [{param_name, to_string(value)} | acc]
      end
    end)
    |> Enum.reverse()
  end
end
