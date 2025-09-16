defmodule CrudBaseWeb.Router do
  use CrudBaseWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CrudBaseWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :api_auth do
    plug :accepts, ["json"]
    plug CrudBaseWeb.AuthPlug
  end

  scope "/", CrudBaseWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # API routes
  scope "/api", CrudBaseWeb do
    pipe_through :api

    # Public routes (no authentication required)
    post "/register", UserController, :register
    post "/login", UserController, :login
  end

  scope "/api", CrudBaseWeb do
    pipe_through :api_auth

    # Protected routes (authentication required)
    get "/balance", UserController, :balance
    post "/buy", UserController, :buy
    post "/sell", UserController, :sell
  end

  # Other scopes may use custom stacks.
  # scope "/api", CrudBaseWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:crud_base, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: CrudBaseWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
