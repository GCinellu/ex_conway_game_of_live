defmodule MassiveConcurrentSim.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # MassiveConcurrentSimWeb.Telemetry,
      # MassiveConcurrentSim.Repo,
      # {DNSCluster, query: Application.get_env(:massive_concurrent_sim, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: MassiveConcurrentSim.PubSub},
      # Start the Finch HTTP client for sending emails
      # {Finch, name: MassiveConcurrentSim.Finch},
      # Start a worker by calling: MassiveConcurrentSim.Worker.start_link(arg)
      # {MassiveConcurrentSim.Worker, arg},
      # Start to serve requests, typically the last entry
      MassiveConcurrentSim.WorldSupervisor,
      MassiveConcurrentSim.World,
      MassiveConcurrentSimWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MassiveConcurrentSim.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MassiveConcurrentSimWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
