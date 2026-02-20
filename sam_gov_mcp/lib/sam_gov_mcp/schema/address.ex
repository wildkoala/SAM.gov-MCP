defmodule SamGovMcp.Schema.Address do
  @type t :: %__MODULE__{
          street_address: String.t() | nil,
          street_address2: String.t() | nil,
          city_code: String.t() | nil,
          city_name: String.t() | nil,
          state_code: String.t() | nil,
          state_name: String.t() | nil,
          country_code: String.t() | nil,
          country_name: String.t() | nil,
          zip: String.t() | nil
        }

  @derive Jason.Encoder
  defstruct [
    :street_address,
    :street_address2,
    :city_code,
    :city_name,
    :state_code,
    :state_name,
    :country_code,
    :country_name,
    :zip
  ]

  @spec from_api(map() | nil) :: t() | nil
  def from_api(nil), do: nil

  def from_api(data) when is_map(data) do
    %__MODULE__{
      street_address: data["streetAddress"],
      street_address2: data["streetAddress2"],
      city_code: get_in(data, ["city", "code"]),
      city_name: get_in(data, ["city", "name"]),
      state_code: get_in(data, ["state", "code"]),
      state_name: get_in(data, ["state", "name"]),
      country_code: get_in(data, ["country", "code"]),
      country_name: get_in(data, ["country", "name"]),
      zip: data["zip"]
    }
  end
end
