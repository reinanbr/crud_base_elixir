defmodule CrudBase.Guardian do
  use Guardian, otp_app: :crud_base

  alias CrudBase.Accounts.User

  def subject_for_token(%User{id: id}, _claims) do
    {:ok, to_string(id)}
  end

  def subject_for_token(_, _) do
    {:error, :reason_for_error}
  end

  def resource_from_claims(%{"sub" => id}) do
    case CrudBase.Repo.get(User, id) do
      nil -> {:error, :resource_not_found}
      user -> {:ok, user}
    end
  end

  def resource_from_claims(_claims) do
    {:error, :reason_for_error}
  end

  def authenticate(username, password) do
    with {:ok, user} <- get_user_by_username(username),
         true <- User.verify_password(user, password) do
      create_token(user)
    else
      {:error, :user_not_found} -> {:error, :invalid_credentials}
      false -> {:error, :invalid_credentials}
      error -> error
    end
  end

  def create_token(user) do
    {:ok, token, _claims} = encode_and_sign(user, %{}, ttl: {24, :hours})
    {:ok, user, token}
  end

  defp get_user_by_username(username) do
    case CrudBase.Repo.get_by(User, username: username) do
      nil -> {:error, :user_not_found}
      user -> {:ok, user}
    end
  end
end
