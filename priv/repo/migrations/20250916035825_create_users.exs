defmodule CrudBase.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :username, :string, null: false
      add :password_hash, :string, null: false
      add :balance, :float, default: 0.0

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:username])
  end
end
