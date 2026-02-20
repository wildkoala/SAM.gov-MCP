defmodule SamGovMcp.Schema.Awardee do
  alias SamGovMcp.Schema.Address

  @type t :: %__MODULE__{
          name: String.t() | nil,
          uei_sam: String.t() | nil,
          location: Address.t() | nil
        }

  @derive Jason.Encoder
  defstruct [:name, :uei_sam, :location]

  @spec from_api(map() | nil) :: t() | nil
  def from_api(nil), do: nil

  def from_api(data) when is_map(data) do
    %__MODULE__{
      name: data["name"],
      uei_sam: data["ueiSAM"],
      location: Address.from_api(data["location"])
    }
  end
end
