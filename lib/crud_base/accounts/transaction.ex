defmodule CrudBase.Accounts.Transaction do
  use Ecto.Schema
  import Ecto.Changeset

  schema "transactions" do
    field :type, :string
    field :amount, :float
    field :timestamp, :utc_datetime

    belongs_to :user, CrudBase.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(transaction, attrs) do
    transaction
    |> cast(attrs, [:type, :amount, :user_id, :timestamp])
    |> validate_required([:type, :amount, :user_id])
    |> validate_inclusion(:type, ["buy", "sell"])
    |> validate_number(:amount, greater_than: 0.0)
    |> put_timestamp()
  end

  defp put_timestamp(changeset) do
    case get_change(changeset, :timestamp) do
      nil -> put_change(changeset, :timestamp, DateTime.utc_now())
      _ -> changeset
    end
  end
end
