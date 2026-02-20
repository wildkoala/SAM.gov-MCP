defmodule SamGovMcp.Schema.PointOfContact do
  @type t :: %__MODULE__{
          type: String.t() | nil,
          title: String.t() | nil,
          fullname: String.t() | nil,
          email: String.t() | nil,
          phone: String.t() | nil,
          fax: String.t() | nil,
          additional_info: map() | nil
        }

  @derive Jason.Encoder
  defstruct [:type, :title, :fullname, :email, :phone, :fax, :additional_info]

  @spec from_api(map() | nil) :: t() | nil
  def from_api(nil), do: nil

  def from_api(data) when is_map(data) do
    %__MODULE__{
      type: data["type"],
      title: data["title"],
      fullname: data["fullname"],
      email: data["email"],
      phone: data["phone"],
      fax: data["fax"],
      additional_info: data["additionalInfo"]
    }
  end
end
