# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :crud_base,
  ecto_repos: [CrudBase.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure Ecto to use SQLite
config :crud_base, CrudBase.Repo, adapter: Ecto.Adapters.SQLite3

# Configure Guardian for JWT
config :crud_base, CrudBase.Guardian,
  issuer: "crud_base",
  secret_key: "your-256-bit-secret-key-goes-here-change-in-production"

# Configures the endpoint
config :crud_base, CrudBaseWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CrudBaseWeb.ErrorHTML, json: CrudBaseWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CrudBase.PubSub,
  live_view: [signing_salt: "/OVxsV+b"]

# Configures the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :crud_base, CrudBase.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.17.11",
  crud_base: [
    args:
      ~w(js/app.js --bundle --target=es2017 --outdir=../priv/static/assets --external:/fonts/* --external:/images/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "3.4.3",
  crud_base: [
    args: ~w(
      --config=tailwind.config.js
      --input=css/app.css
      --output=../priv/static/assets/app.css
    ),
    cd: Path.expand("../assets", __DIR__)
  ]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
