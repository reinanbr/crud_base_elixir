defmodule CrudBaseWeb.UserController do
  use CrudBaseWeb, :controller

  alias CrudBase.Accounts
  alias CrudBase.Guardian

  action_fallback CrudBaseWeb.FallbackController

  def register(conn, %{"username" => username, "password" => password}) do
    case Accounts.create_user(%{username: username, password: password}) do
      {:ok, user} ->
        conn
        |> put_status(:created)
        |> json(%{
          message: "User created successfully",
          user: %{
            id: user.id,
            username: user.username,
            balance: user.balance
          }
        })
      
      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: translate_errors(changeset)})
    end
  end

  def register(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Username and password are required"})
  end

  def login(conn, %{"username" => username, "password" => password}) do
    case Guardian.authenticate(username, password) do
      {:ok, user, token} ->
        conn
        |> json(%{
          message: "Login successful",
          user: %{
            id: user.id,
            username: user.username,
            balance: user.balance
          },
          token: token
        })
      
      {:error, :invalid_credentials} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Invalid credentials"})
    end
  end

  def login(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Username and password are required"})
  end

  def balance(conn, _params) do
    user = conn.assigns.current_user
    
    conn
    |> json(%{
      balance: user.balance,
      username: user.username
    })
  end

  def buy(conn, %{"amount" => amount}) when is_number(amount) do
    user = conn.assigns.current_user
    
    case Accounts.process_buy(user, amount) do
      {:ok, {updated_user, transaction}} ->
        conn
        |> json(%{
          message: "Purchase completed successfully",
          transaction: %{
            id: transaction.id,
            type: transaction.type,
            amount: transaction.amount,
            timestamp: transaction.timestamp
          },
          new_balance: updated_user.balance
        })
      
      {:error, :insufficient_balance} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "Insufficient balance"})
      
      {:error, reason} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "Transaction failed: #{reason}"})
    end
  end

  def buy(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Amount is required and must be a number"})
  end

  def sell(conn, %{"amount" => amount}) when is_number(amount) do
    user = conn.assigns.current_user
    
    case Accounts.process_sell(user, amount) do
      {:ok, {updated_user, transaction}} ->
        conn
        |> json(%{
          message: "Sale completed successfully",
          transaction: %{
            id: transaction.id,
            type: transaction.type,
            amount: transaction.amount,
            timestamp: transaction.timestamp
          },
          new_balance: updated_user.balance
        })
      
      {:error, reason} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{error: "Transaction failed: #{reason}"})
    end
  end

  def sell(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Amount is required and must be a number"})
  end

  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, &translate_error/1)
  end

  defp translate_error({msg, opts}) do
    Enum.reduce(opts, msg, fn {key, value}, acc ->
      String.replace(acc, "%{#{key}}", to_string(value))
    end)
  end
end
