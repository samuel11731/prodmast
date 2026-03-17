defmodule Prodmast.Repo do
  use Ecto.Repo,
    otp_app: :prodmast,
    adapter: Ecto.Adapters.Postgres
end
