defmodule MassiveConcurrentSim.WorldSupervisor do
  use DynamicSupervisor

  def start_link(_args) do
    DynamicSupervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok), do: DynamicSupervisor.init(strategy: :one_for_one)

  def start_entity(entity_state) do
    spec = {MassiveConcurrentSim.Entity, entity_state}
    DynamicSupervisor.start_child(__MODULE__, spec)
  end
end
