defmodule MassiveConcurrentSim.Repo do
  use Ecto.Repo,
    otp_app: :massive_concurrent_sim,
    adapter: Ecto.Adapters.Postgres
end
