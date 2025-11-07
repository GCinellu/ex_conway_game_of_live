defmodule MassiveConcurrentSim.World do
  use GenServer
  alias MassiveConcurrentSim.WorldSupervisor
  alias MassiveConcurrentSim.Entity

  @tick_interval 100

  def start_link(_), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)

  @impl true
  def init(_) do
    schedule_tick()
    {:ok, %{entities: spawn_entities(300)}}
  end

  def handle_info(:tick, state) do
    Enum.each(state.entities, fn pid -> send(pid, :tick) end)
    schedule_tick()
    {:noreply, state}
  end

  defp schedule_tick(), do: Process.send_after(self(), :tick, @tick_interval)

  defp spawn_entities(n) do
    Enum.map(1..n, fn _ ->
      WorldSupervisor.start_entity(%{
        id: UUID.uuid4(),
        x: :rand.uniform(50),
        y: :rand.uniform(50),
        energy: 100,
        age: 0
      })
      |> elem(1)
    end)
  end

  def get_entities do
    GenServer.call(__MODULE__, :get_entities)
  end

  @impl true
  def handle_call(:get_entities, _from, state) do
    data = Enum.map(state.entities, &Entity.get_state/1)
    {:reply, data, state}
  end
end
