defmodule CrudBase.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CrudBaseWeb.Telemetry,
      CrudBase.Repo,
      {DNSCluster, query: Application.get_env(:crud_base, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CrudBase.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: CrudBase.Finch},
      # Start a worker by calling: CrudBase.Worker.start_link(arg)
      # {CrudBase.Worker, arg},
      # Start to serve requests, typically the last entry
      CrudBaseWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: CrudBase.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    CrudBaseWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
