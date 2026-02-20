defmodule SamGovMcp.Schema.Link do
  @type t :: %__MODULE__{
          rel: String.t() | nil,
          href: String.t() | nil
        }

  @derive Jason.Encoder
  defstruct [:rel, :href]

  @spec from_api(map() | nil) :: t() | nil
  def from_api(nil), do: nil

  def from_api(data) when is_map(data) do
    %__MODULE__{
      rel: data["rel"],
      href: data["href"]
    }
  end
end
