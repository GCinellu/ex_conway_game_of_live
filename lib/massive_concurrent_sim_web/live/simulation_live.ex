defmodule MassiveConcurrentSimWeb.SimulationLive do
  use Phoenix.LiveView
  alias MassiveConcurrentSim.World

  @refresh_interval 500

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket),
      do: Phoenix.PubSub.subscribe(MassiveConcurrentSim.PubSub, "world:updates")

    {:ok, assign(socket, tick: 0, entities: World.get_entities())}
  end

  @impl true
  def handle_info({:world_update, entities, tick}, socket) do
    {:noreply, assign(socket, entities: entities, tick: tick)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="p-4">
      <h1 class="text-xl font-bold mb-2">Conway’s Game of Life (Elixir + LiveView)</h1>
      <p class="mb-4">Tick: <%= @tick %></p>

      <div class="grid gap-[1px] bg-gray-300"
           style="grid-template-columns: repeat(50, 10px); width: fit-content;">
        <%= for y <- 1..50, x <- 1..50 do %>
          <% alive = Enum.any?(@entities, fn e -> e.x == x and e.y == y and e.alive? end) %>
          <div class={"w-[10px] h-[10px] #{if alive, do: "bg-green-500", else: "bg-gray-100"}"}></div>
        <% end %>
      </div>
    </div>
    """
  end
end

