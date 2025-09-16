defmodule CrudBase.Repo do
  use Ecto.Repo,
    otp_app: :crud_base,
    adapter: Ecto.Adapters.SQLite3
end
