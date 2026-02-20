defmodule SamGovMcp.Schema.Award do
  alias SamGovMcp.Schema.Awardee

  @type t :: %__MODULE__{
          number: String.t() | nil,
          amount: number() | nil,
          date: String.t() | nil,
          awardee: Awardee.t() | nil
        }

  @derive Jason.Encoder
  defstruct [:number, :amount, :date, :awardee]

  @spec from_api(map() | nil) :: t() | nil
  def from_api(nil), do: nil

  def from_api(data) when is_map(data) do
    %__MODULE__{
      number: data["number"],
      amount: data["amount"],
      date: data["date"],
      awardee: Awardee.from_api(data["awardee"])
    }
  end
end
