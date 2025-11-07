defmodule MassiveConcurrentSim.World do
  use GenServer

  @tick_interval 100   # how fast the world updates (ms)
  @grid_size 50        # grid width and height
  @alive_chance 0.2    # 20% of cells start alive

  def start_link(_), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)

  @impl true
  def init(_) do
    grid = spawn_initial_grid()
    schedule_tick()
    {:ok, %{grid: grid, tick: 0}}
  end

  # Called every tick
  @impl true
  def handle_info(:tick, %{grid: grid, tick: tick} = state) do
    new_grid = evolve(grid)
    broadcast_update(new_grid, tick + 1)
    schedule_tick()
    {:noreply, %{state | grid: new_grid, tick: tick + 1}}
  end

  @impl true
  def handle_call(:get_entities, _from, %{grid: grid} = state) do
    # Convert grid map to list of structs for LiveView
    entities =
      Enum.map(grid, fn {{x, y}, alive?} ->
        %{x: x, y: y, alive?: alive?}
      end)

    {:reply, entities, state}
  end

  # External API
  def get_entities(), do: GenServer.call(__MODULE__, :get_entities)

  # --- Private Helpers ---

  defp spawn_initial_grid do
    for x <- 1..@grid_size, y <- 1..@grid_size, into: %{} do
      {{x, y}, :rand.uniform() < @alive_chance}
    end
  end

  defp evolve(grid) do
    for x <- 1..@grid_size, y <- 1..@grid_size, into: %{} do
      alive = Map.get(grid, {x, y})
      neighbors = count_alive_neighbors(grid, x, y)

      new_alive =
        cond do
          alive and neighbors in [2, 3] -> true
          not alive and neighbors == 3 -> true
          true -> false
        end

      {{x, y}, new_alive}
    end
  end

  defp count_alive_neighbors(grid, x, y) do
    directions =
      for dx <- -1..1,
          dy <- -1..1,
          not (dx == 0 and dy == 0),
          do: {dx, dy}

    Enum.count(directions, fn {dx, dy} ->
      Map.get(grid, {x + dx, y + dy}, false)
    end)
  end

  defp schedule_tick(), do: Process.send_after(self(), :tick, @tick_interval)

  defp broadcast_update(grid, tick) do
    entities =
      Enum.map(grid, fn {{x, y}, alive?} -> %{x: x, y: y, alive?: alive?} end)

    Phoenix.PubSub.broadcast(
      MassiveConcurrentSim.PubSub,
      "world:updates",
      {:world_update, entities, tick}
    )
  end
end

