defmodule MassiveConcurrentSimWeb.SimulationLive do
  use Phoenix.LiveView
  alias MassiveConcurrentSim.World

  @refresh_interval 200

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket),
      do: Phoenix.PubSub.subscribe(MassiveConcurrentSim.PubSub, "world:updates")

    {:ok, assign(socket, tick: 0, entities: [])}
  end

  @impl true
  def handle_info({:world_update, entities, tick}, socket) do
    {:noreply, push_event(socket, "draw-grid", %{entities: entities, tick: tick})}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="p-4">
      <h1 class="text-xl font-bold mb-2">Conway’s Game of Life (Canvas)</h1>
      <p id="tick" class="mb-4">Tick: <%= @tick %></p>

      <canvas id="gameCanvas"
              width="500"
              height="500"
              data-cell-size="10"
              phx-hook="GameOfLifeCanvas"
              class="border border-gray-400 rounded-md shadow-sm">
      </canvas>
    </div>
    """
  end
end

