defmodule MassiveConcurrentSim.World do
  use GenServer
  alias MassiveConcurrentSim.{WorldSupervisor, Entity}

  @tick_interval 200
  @grid_size 50

  def start_link(_), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)

  def get_entities, do: GenServer.call(__MODULE__, :get_entities)

  @impl true
  def init(_) do
    schedule_tick()
    {:ok, %{entities: spawn_entities(), tick: 0}}
  end

  @impl true
  def handle_info(:tick, state) do
    entities_states = Enum.map(state.entities, &Entity.get_state/1)

    new_states =
      Enum.map(entities_states, fn entity ->
        alive_neighbors = count_alive_neighbors(entity, entities_states)

        new_alive =
          cond do
            entity.alive? and alive_neighbors in [2, 3] -> true
            not entity.alive? and alive_neighbors == 3 -> true
            true -> false
          end

        %{entity | alive?: new_alive}
      end)

    Enum.each(state.entities, fn pid ->
      e = Enum.find(new_states, fn s -> s.x == Entity.get_state(pid).x and s.y == Entity.get_state(pid).y end)
      send(pid, {:update, e.alive?})
    end)

    broadcast_update(%{state | tick: state.tick + 1, entities: state.entities})
    schedule_tick()
    {:noreply, %{state | tick: state.tick + 1}}
  end

  @impl true
  def handle_call(:get_entities, _from, state) do
    data = Enum.map(state.entities, &Entity.get_state/1)
    {:reply, data, state}
  end

  defp spawn_entities do
    for x <- 1..@grid_size, y <- 1..@grid_size do
      alive = :rand.uniform() < 0.2
      {:ok, pid} = WorldSupervisor.start_entity(%{x: x, y: y, alive?: alive})
      pid
    end
  end

  defp schedule_tick, do: Process.send_after(self(), :tick, @tick_interval)

  defp count_alive_neighbors(%{x: x, y: y}, all) do
    directions = for dx <- -1..1, dy <- -1..1, {dx, dy} != {0, 0}, do: {dx, dy}

    Enum.count(directions, fn {dx, dy} ->
      Enum.any?(all, fn e ->
        e.alive? and e.x == x + dx and e.y == y + dy
      end)
    end)
  end

  defp broadcast_update(state) do
    entities = Enum.map(state.entities, &Entity.get_state/1)
    Phoenix.PubSub.broadcast(MassiveConcurrentSim.PubSub, "world:updates", {:world_update, entities, state.tick})
  end
end

