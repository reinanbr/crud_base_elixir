defmodule CrudBase.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias CrudBase.Repo

  alias CrudBase.Accounts.{User, Transaction}

  @doc """
  Returns the list of users.
  """
  def list_users do
    Repo.all(User)
  end

  @doc """
  Gets a single user.
  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Gets a user by username.
  """
  def get_user_by_username(username) do
    Repo.get_by(User, username: username)
  end

  @doc """
  Creates a user.
  """
  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a user.
  """
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Updates a user's balance.
  """
  def update_user_balance(%User{} = user, attrs) do
    user
    |> User.balance_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a user.
  """
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.
  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  @doc """
  Returns the list of transactions.
  """
  def list_transactions do
    Repo.all(Transaction)
  end

  @doc """
  Gets a single transaction.
  """
  def get_transaction!(id), do: Repo.get!(Transaction, id)

  @doc """
  Gets all transactions for a user.
  """
  def list_user_transactions(user_id) do
    from(t in Transaction, where: t.user_id == ^user_id)
    |> Repo.all()
  end

  @doc """
  Creates a transaction.
  """
  def create_transaction(attrs \\ %{}) do
    %Transaction{}
    |> Transaction.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a transaction.
  """
  def update_transaction(%Transaction{} = transaction, attrs) do
    transaction
    |> Transaction.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a transaction.
  """
  def delete_transaction(%Transaction{} = transaction) do
    Repo.delete(transaction)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking transaction changes.
  """
  def change_transaction(%Transaction{} = transaction, attrs \\ %{}) do
    Transaction.changeset(transaction, attrs)
  end

  @doc """
  Handles a buy transaction - debits from user balance and creates transaction record.
  """
  def process_buy(user, amount) when is_float(amount) and amount > 0 do
    if user.balance >= amount do
      Repo.transaction(fn ->
        # Update user balance
        new_balance = user.balance - amount
        {:ok, updated_user} = update_user_balance(user, %{balance: new_balance})

        # Create transaction record
        {:ok, transaction} = create_transaction(%{
          type: "buy",
          amount: amount,
          user_id: user.id
        })

        {updated_user, transaction}
      end)
    else
      {:error, :insufficient_balance}
    end
  end

  @doc """
  Handles a sell transaction - credits to user balance and creates transaction record.
  """
  def process_sell(user, amount) when is_float(amount) and amount > 0 do
    Repo.transaction(fn ->
      # Update user balance
      new_balance = user.balance + amount
      {:ok, updated_user} = update_user_balance(user, %{balance: new_balance})

      # Create transaction record
      {:ok, transaction} = create_transaction(%{
        type: "sell",
        amount: amount,
        user_id: user.id
      })

      {updated_user, transaction}
    end)
  end
end
