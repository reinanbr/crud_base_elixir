defmodule CrudBaseWeb.AuthPlug do
  import Plug.Conn
  import Phoenix.Controller

  def init(opts), do: opts

  def call(conn, _opts) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] ->
        case CrudBase.Guardian.decode_and_verify(token) do
          {:ok, claims} ->
            case CrudBase.Guardian.resource_from_claims(claims) do
              {:ok, user} ->
                assign(conn, :current_user, user)
              {:error, _reason} ->
                conn
                |> put_status(:unauthorized)
                |> json(%{error: "Invalid token"})
                |> halt()
            end
          {:error, _reason} ->
            conn
            |> put_status(:unauthorized)
            |> json(%{error: "Invalid token"})
            |> halt()
        end
      _ ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Authorization header missing"})
        |> halt()
    end
  end
end
